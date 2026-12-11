import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';

class ExternalControllerSnapshot {
  const ExternalControllerSnapshot({
    required this.uploadTotal,
    required this.downloadTotal,
    required this.connections,
  });

  final int uploadTotal;
  final int downloadTotal;
  final List<TrackerInfo> connections;

  static ExternalControllerSnapshot? fromJson(Object? data) {
    if (data is! Map) {
      return null;
    }
    final uploadTotal = data['uploadTotal'];
    final downloadTotal = data['downloadTotal'];
    if (uploadTotal is! num || downloadTotal is! num) {
      return null;
    }
    return ExternalControllerSnapshot(
      uploadTotal: uploadTotal.toInt(),
      downloadTotal: downloadTotal.toInt(),
      connections: trackerInfosOf(data),
    );
  }
}

class ExternalTrafficSampler {
  ExternalControllerSnapshot? _previous;
  DateTime? _previousAt;

  // Per-connection last-seen byte counts behind the proxy-only totals.
  final Map<String, ({int upload, int download})> _proxySeen = {};
  int _proxyUploadTotal = 0;
  int _proxyDownloadTotal = 0;
  Traffic? _previousProxyTotal;
  DateTime? _previousProxyAt;

  // A connection first seen here is only a baseline; its bytes so far
  // would otherwise read as one second's spike.
  final Map<String, ({int upload, int download})> _nodeSeen = {};
  DateTime? _nodeSeenAt;
  Map<String, Traffic> _nodeSpeeds = {};

  Map<String, Traffic> get nodeSpeeds => _nodeSpeeds;

  void _updateNodeSpeeds(ExternalControllerSnapshot snapshot, DateTime now) {
    final previousAt = _nodeSeenAt;
    _nodeSeenAt = now;
    final elapsed = previousAt == null
        ? 0.0
        : now.difference(previousAt).inMicroseconds / 1e6;
    final speeds = <String, Traffic>{};
    final currentIds = <String>{};
    for (final connection in snapshot.connections) {
      currentIds.add(connection.id);
      final previous = _nodeSeen[connection.id];
      _nodeSeen[connection.id] = (
        upload: connection.upload,
        download: connection.download,
      );
      if (elapsed <= 0 || previous == null) {
        continue;
      }
      final upDelta = connection.upload - previous.upload;
      final downDelta = connection.download - previous.download;
      if (upDelta <= 0 && downDelta <= 0) {
        continue;
      }
      final up = upDelta > 0 ? upDelta / elapsed : 0.0;
      final down = downDelta > 0 ? downDelta / elapsed : 0.0;
      for (final name in connection.chains.toSet()) {
        final current = speeds[name];
        speeds[name] = Traffic(
          up: (current?.up ?? 0) + up,
          down: (current?.down ?? 0) + down,
        );
      }
    }
    _nodeSeen.removeWhere((id, _) => !currentIds.contains(id));
    if (elapsed > 0) {
      _nodeSpeeds = speeds;
    }
  }

  Traffic? sample(ExternalControllerSnapshot snapshot, DateTime now) {
    _updateNodeSpeeds(snapshot, now);
    final previous = _previous;
    final previousAt = _previousAt;
    _previous = snapshot;
    _previousAt = now;
    if (previous == null || previousAt == null) {
      return null;
    }
    final elapsed = now.difference(previousAt).inMicroseconds / 1e6;
    if (elapsed <= 0) {
      return null;
    }
    final upDelta = snapshot.uploadTotal - previous.uploadTotal;
    final downDelta = snapshot.downloadTotal - previous.downloadTotal;
    if (upDelta < 0 || downDelta < 0) {
      return null;
    }
    return Traffic(up: upDelta / elapsed, down: downDelta / elapsed);
  }

  // Proxy-only speed and cumulative totals, matching the App core's
  // onlyStatisticsProxy. The snapshot carries no proxy-only total, so it
  // is built from per-connection deltas: a connection counts unless its
  // chain is exactly DIRECT. A connection that closed between polls loses
  // its tail, and a reused id with smaller counters contributes nothing.
  (Traffic? instant, Traffic total) sampleProxyOnly(
    ExternalControllerSnapshot snapshot,
    DateTime now,
  ) {
    _updateNodeSpeeds(snapshot, now);
    final currentIds = <String>{};
    for (final connection in snapshot.connections) {
      if (connection.chains.firstOrNull == 'DIRECT') {
        continue;
      }
      currentIds.add(connection.id);
      final previous = _proxySeen[connection.id];
      final upDelta = connection.upload - (previous?.upload ?? 0);
      final downDelta = connection.download - (previous?.download ?? 0);
      if (upDelta > 0) {
        _proxyUploadTotal += upDelta;
      }
      if (downDelta > 0) {
        _proxyDownloadTotal += downDelta;
      }
      _proxySeen[connection.id] = (
        upload: connection.upload,
        download: connection.download,
      );
    }
    _proxySeen.removeWhere((id, _) => !currentIds.contains(id));
    final total = Traffic(up: _proxyUploadTotal, down: _proxyDownloadTotal);
    final previousTotal = _previousProxyTotal;
    final previousAt = _previousProxyAt;
    _previousProxyTotal = total;
    _previousProxyAt = now;
    if (previousTotal == null || previousAt == null) {
      return (null, total);
    }
    final elapsed = now.difference(previousAt).inMicroseconds / 1e6;
    if (elapsed <= 0) {
      return (null, total);
    }
    final upDelta = total.up - previousTotal.up;
    final downDelta = total.down - previousTotal.down;
    if (upDelta < 0 || downDelta < 0) {
      return (null, total);
    }
    return (Traffic(up: upDelta / elapsed, down: downDelta / elapsed), total);
  }
}

class ExternalControllerClient {
  ExternalControllerClient({
    required this.baseUri,
    this.secret = '',
    DateTime Function()? clock,
  }) : _http = HttpClient(),
       _clock = clock ?? DateTime.now {
    // The controller lives on localhost. Dart's HttpClient otherwise routes
    // through the iOS system proxy when it is on, so a request to 9090 is
    // sent to the mixed port and never reaches the controller.
    _http.findProxy = (_) => 'DIRECT';
  }

  final Uri baseUri;
  final String secret;
  final HttpClient _http;
  final DateTime Function() _clock;

  static const _fetchTimeout = Duration(seconds: 2);

  // The controller's listener comes up asynchronously with the extension
  // core, so the first requests after the tunnel starts hit connection
  // refused. Each refused attempt holds off the next one for 1s, then 2s,
  // then 4s; a single answered request clears the streak.
  static const _refusedBackoffs = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 4),
  ];
  int _refusedStreak = 0;
  DateTime? _refusedUntil;
  DateTime? _reachableSince;

  /// True while a connection-refused backoff is holding off new attempts.
  bool get refusedBackoffActive =>
      _refusedUntil != null && _clock().isBefore(_refusedUntil!);

  DateTime? get controllerReachableSince => _reachableSince;

  bool _skipWhileRefused() {
    if (!refusedBackoffActive) {
      return false;
    }
    _reportFailure('controller-backoff', 'backed off after refused connection');
    return true;
  }

  void _noteRefused(Object error) {
    if (!_isConnectionRefused(error)) {
      return;
    }
    _reachableSince = null;
    final backoff =
        _refusedBackoffs[_refusedStreak.clamp(0, _refusedBackoffs.length - 1)];
    _refusedStreak++;
    _refusedUntil = _clock().add(backoff);
  }

  void _noteReachable() {
    _reachableSince ??= _clock();
    _refusedStreak = 0;
    _refusedUntil = null;
    _reportSuccess('controller-backoff');
  }

  static bool _isConnectionRefused(Object error) {
    final osError = error is SocketException ? error.osError : null;
    // 61 is ECONNREFUSED on iOS/macOS, 111 on Linux, 10061 on Windows.
    return osError != null &&
        (osError.errorCode == 61 ||
            osError.errorCode == 111 ||
            osError.errorCode == 10061);
  }

  /// True when the last controller call failed with 401: the tunnel is up, only the secret is stale.
  bool unauthorized = false;

  void _noteStatus(HttpClientResponse response) {
    unauthorized = response.statusCode == HttpStatus.unauthorized;
    _noteReachable();
  }

  final Set<String> _failing = {};
  final Set<String> _updatingProviders = {};
  Future<void> _updateProviderQueue = Future.value();
  final Map<String, DateTime> _lastSuccessAt = {};
  final Map<String, DateTime> _failureSince = {};

  void _reportFailure(String key, String detail) {
    if (_failing.add(key)) {
      final now = _clock();
      _failureSince[key] = now;
      final lastOk = _lastSuccessAt[key];
      commonPrint.log('9090 $key failed: $detail', logLevel: LogLevel.warning);
      commonPrint.log(
        'tunnel-probe $key failed: $detail | failing=[${(_failing.toList()..sort()).join(',')}] refusedStreak=$_refusedStreak lastOk=${lastOk == null ? 'never' : '${now.difference(lastOk).inSeconds}s ago'}${_updatingProviders.isEmpty ? '' : ' updating=[${(_updatingProviders.toList()..sort()).join(',')}]'}',
        logLevel: LogLevel.warning,
      );
    }
  }

  void _reportSuccess(String key) {
    final now = _clock();
    _lastSuccessAt[key] = now;
    if (_failing.remove(key)) {
      final since = _failureSince.remove(key);
      commonPrint.log('9090 $key recovered');
      commonPrint.log(
        'tunnel-probe $key recovered${since == null ? '' : ' after ${now.difference(since).inSeconds}s'}',
      );
    }
  }

  static const _listenerReadyPoll = Duration(milliseconds: 100);

  /// Retries [attempt] only while the listener has never answered; once answered, a failure is final.
  Future<T?> fetchSettled<T>(
    Duration timeout,
    Future<T?> Function() attempt,
  ) async {
    final deadline = _clock().add(timeout);
    while (true) {
      final now = _clock();
      if (!now.isBefore(deadline)) {
        return null;
      }
      if (_reachableSince == null && refusedBackoffActive) {
        await _sleepUntil(now.add(_listenerReadyPoll), deadline);
        continue;
      }
      final value = await attempt();
      if (value != null) {
        return value;
      }
      if (refusedBackoffActive && _reachableSince == null) {
        continue;
      }
      return null;
    }
  }

  Future<void> _sleepUntil(DateTime until, DateTime deadline) async {
    final end = until.isBefore(deadline) ? until : deadline;
    final wait = end.difference(_clock());
    if (wait <= Duration.zero) {
      return;
    }
    await Future.delayed(wait);
  }

  // /memory ticks once a second and its first sample is zero, so reading
  // a real value takes two ticks.
  static const _memoryReadTimeout = Duration(seconds: 4);

  Future<ExternalControllerSnapshot?> fetchConnections() async {
    if (_skipWhileRefused()) {
      return null;
    }
    try {
      final request = await _http
          .getUrl(baseUri.replace(path: '/connections'))
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure('connections', 'HTTP ${response.statusCode}');
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final snapshot = ExternalControllerSnapshot.fromJson(jsonDecode(body));
      if (snapshot == null) {
        _reportFailure('connections', 'bad response');
        return null;
      }
      _reportSuccess('connections');
      return snapshot;
    } catch (error) {
      _reportFailure('connections', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  // GET /memory returns the core behind 9090's resident memory. The
  // endpoint streams one JSON object per second, and its first sample
  // is always zero, so this reads until the first non-zero `inuse`
  // and then closes the connection instead of waiting for the stream
  // to end.
  Future<int?> fetchMemory() async {
    if (_skipWhileRefused()) {
      return null;
    }
    try {
      final request = await _http
          .getUrl(baseUri.replace(path: '/memory'))
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure('memory', 'HTTP ${response.statusCode}');
        return null;
      }
      var read = 0;
      await for (final line
          in response
              .transform(utf8.decoder)
              .transform(const LineSplitter())
              .timeout(_memoryReadTimeout)) {
        read++;
        final json = jsonDecode(line);
        if (json is Map<String, Object?>) {
          final inuse = json['inuse'];
          if (inuse is num && inuse > 0) {
            _reportSuccess('memory');
            return inuse.toInt();
          }
        }
        if (read >= 3) {
          break;
        }
      }
      _reportFailure('memory', 'no non-zero sample');
      return null;
    } catch (error) {
      _reportFailure('memory', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  // GET /proxies/{name}/delay?url=<testUrl>&timeout=<ms> measures the
  // delay through the named proxy on the core behind 9090. A null return
  // means the request itself failed (the tunnel is down, the proxy does
  // not exist, or the secret is stale); the core answers 503 when the
  // test itself fails. The `expected` status range is omitted, so any
  // status counts as a success.
  Future<int?> fetchDelay({
    required String proxyName,
    required String testUrl,
    required int timeout,
  }) async {
    if (_skipWhileRefused()) {
      return null;
    }
    final httpTimeout = coreGuardFor(timeout);
    try {
      final request = await _http
          .getUrl(
            baseUri.replace(
              pathSegments: [
                ...baseUri.pathSegments,
                'proxies',
                proxyName,
                'delay',
              ],
              queryParameters: {'url': testUrl, 'timeout': '$timeout'},
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(httpTimeout);
      _noteStatus(response);
      if (response.statusCode == HttpStatus.serviceUnavailable ||
          response.statusCode == HttpStatus.gatewayTimeout) {
        final body = await response
            .transform(utf8.decoder)
            .join()
            .timeout(_fetchTimeout);
        final json = jsonDecode(body);
        final delay = json is Map<String, Object?> ? json['delay'] : null;
        if (delay is num) {
          _reportSuccess('delay');
          return delay.toInt();
        }
        _reportFailure('delay', 'HTTP ${response.statusCode}');
        return delayTimedOutValue;
      }
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure('delay', 'HTTP ${response.statusCode}');
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final json = jsonDecode(body);
      if (json is! Map<String, Object?>) {
        _reportFailure('delay', 'bad response');
        return null;
      }
      final delay = json['delay'];
      if (delay is! num) {
        _reportFailure('delay', 'no delay');
        return null;
      }
      _reportSuccess('delay');
      return delay.toInt();
    } catch (error) {
      _reportFailure('delay', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  /// GET /configs reads the routing core's live mode, which an SSID
  /// override can switch behind Dart's back.
  Future<Mode?> fetchMode() async {
    if (_skipWhileRefused()) {
      return null;
    }
    try {
      final request = await _http
          .getUrl(baseUri.replace(path: '/configs'))
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure('configs', 'HTTP ${response.statusCode}');
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final json = jsonDecode(body);
      if (json is! Map<String, Object?> || json['mode'] is! String) {
        _reportFailure('configs', 'bad response');
        return null;
      }
      final mode = Mode.values
          .where((value) => value.name == json['mode'])
          .firstOrNull;
      if (mode == null) {
        _reportFailure('configs', 'unknown mode');
        return null;
      }
      _reportSuccess('configs');
      return mode;
    } catch (error) {
      _reportFailure('configs', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  // GET /proxies returns every proxy and group the core behind 9090 holds.
  // `all` is the caller's order, then the rest in the order sent, with an
  // unlisted GLOBAL first; an empty proxy map returns empty data, not null.
  Future<ProxiesData?> fetchProxiesData({
    List<String>? orderedGroupNames,
  }) async {
    if (_skipWhileRefused()) {
      return null;
    }
    try {
      final request = await _http
          .getUrl(
            baseUri.replace(pathSegments: [...baseUri.pathSegments, 'proxies']),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure('proxies', 'HTTP ${response.statusCode}');
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final json = jsonDecode(body);
      if (json is! Map<String, Object?> || json['proxies'] is! Map) {
        _reportFailure('proxies', 'bad response');
        return null;
      }
      final proxies = Map<String, dynamic>.from(json['proxies'] as Map);
      if (proxies.isEmpty) {
        _reportSuccess('proxies');
        return const ProxiesData(proxies: {}, all: []);
      }
      final groupNames = <String>[];
      for (final name in orderedGroupNames ?? const <String>[]) {
        if (_isProxyGroup(proxies[name]) && !groupNames.contains(name)) {
          groupNames.add(name);
        }
      }
      for (final name in proxies.keys) {
        if (name == 'GLOBAL') {
          continue;
        }
        if (_isProxyGroup(proxies[name]) && !groupNames.contains(name)) {
          groupNames.add(name);
        }
      }
      // GLOBAL keeps its listed place, or leads when it was not listed.
      if (_isProxyGroup(proxies['GLOBAL']) && !groupNames.contains('GLOBAL')) {
        groupNames.insert(0, 'GLOBAL');
      }
      _reportSuccess('proxies');
      return ProxiesData(proxies: proxies, all: groupNames);
    } catch (error) {
      _reportFailure('proxies', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  static bool _isProxyGroup(Object? entry) {
    return entry is Map && GroupTypeExtension.valueList.contains(entry['type']);
  }

  // GET /rules returns the core's rule list behind 9090. RuleTable only
  // reads each rule's type and payload, which the REST shape carries.
  Future<RuleTable?> fetchRules() async {
    if (_skipWhileRefused()) {
      return null;
    }
    try {
      final request = await _http
          .getUrl(
            baseUri.replace(pathSegments: [...baseUri.pathSegments, 'rules']),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure('rules', 'HTTP ${response.statusCode}');
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final json = jsonDecode(body);
      if (json is! Map<String, Object?> || json['rules'] is! List) {
        _reportFailure('rules', 'bad response');
        return null;
      }
      _reportSuccess('rules');
      return RuleTable.fromJson(json);
    } catch (error) {
      _reportFailure('rules', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  // GET /providers/proxies and /providers/rules list the core's providers
  // behind 9090, merged with the first entry winning a shared name. Each
  // leg is tried even when the other fails, so one bad endpoint cannot
  // hide the providers the other one answers.
  Future<List<ExternalProvider>?> fetchProviders() async {
    if (_skipWhileRefused()) {
      return null;
    }
    final proxyEntries = await _fetchProviderEntries([
      'providers',
      'proxies',
    ], 'providers-proxies');
    final ruleEntries = await _fetchProviderEntries([
      'providers',
      'rules',
    ], 'providers-rules');
    if (proxyEntries == null && ruleEntries == null) {
      return null;
    }
    final providers = <ExternalProvider>[];
    final seen = <String>{};
    for (final entry in [...?proxyEntries, ...?ruleEntries]) {
      final provider = _externalProviderFromRest(entry);
      if (provider == null || !seen.add(provider.name)) {
        continue;
      }
      providers.add(provider);
    }
    return providers;
  }

  Future<ExternalProvider?> fetchProvider(String name) async {
    if (_skipWhileRefused()) {
      return null;
    }
    final providers = await fetchProviders();
    if (providers == null) {
      return null;
    }
    return providers.where((provider) => provider.name == name).firstOrNull;
  }

  Future<List<Object?>?> _fetchProviderEntries(
    List<String> segments,
    String key,
  ) async {
    if (_skipWhileRefused()) {
      return null;
    }
    try {
      final request = await _http
          .getUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, ...segments],
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure(key, 'HTTP ${response.statusCode}');
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final json = jsonDecode(body);
      if (json is! Map<String, Object?> || json['providers'] is! Map) {
        _reportFailure(key, 'bad response');
        return null;
      }
      _reportSuccess(key);
      return (json['providers'] as Map).values.toList();
    } catch (error) {
      _reportFailure(key, compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  static ExternalProvider? _externalProviderFromRest(Object? entry) {
    if (entry is! Map<String, Object?>) {
      return null;
    }
    final name = entry['name'];
    final type = entry['type'];
    final vehicleType = entry['vehicleType'];
    final updatedAt = entry['updatedAt'];
    // The Go list skips inline providers, whose vehicle type is Compatible.
    if (name is! String ||
        type is! String ||
        vehicleType is! String ||
        vehicleType == 'Compatible' ||
        updatedAt is! String) {
      return null;
    }
    final vehiclePath = _providerVehiclePath(entry);
    final mapped = <String, Object?>{
      'name': name,
      'type': type,
      'count': _providerEntryCount(entry),
      'vehicle-type': vehicleType,
      'update-at': updatedAt,
      if (entry['subscriptionInfo'] is Map<String, Object?>)
        'subscription-info': entry['subscriptionInfo'],
      'path': ?vehiclePath,
    };
    try {
      return ExternalProvider.fromJson(mapped);
    } catch (_) {
      return null;
    }
  }

  // Rule providers carry no `rules` list, only a `ruleCount`.
  static int _providerEntryCount(Map<String, Object?> entry) {
    final proxies = entry['proxies'];
    if (proxies is List) {
      return proxies.length;
    }
    final rules = entry['rules'];
    if (rules is List) {
      return rules.length;
    }
    final ruleCount = entry['ruleCount'];
    if (ruleCount is num) {
      return ruleCount.toInt();
    }
    return 0;
  }

  static String? _providerVehiclePath(Map<String, Object?> entry) {
    final vehicle = entry['vehicle'];
    if (vehicle is! Map) {
      return null;
    }
    final path = vehicle['path'];
    return path is String && path.isNotEmpty ? path : null;
  }

  // PATCH /configs applies the given fields on the core behind 9090.
  Future<bool> patchConfigs(Map<String, Object?> body) async {
    if (_skipWhileRefused()) {
      return false;
    }
    try {
      final request = await _http
          .patchUrl(baseUri.replace(path: '/configs'))
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(body));
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      await response.drain<void>();
      final ok =
          response.statusCode == HttpStatus.noContent ||
          response.statusCode == HttpStatus.ok;
      if (ok) {
        _reportSuccess('patch-configs');
      } else {
        _reportFailure('patch-configs', 'HTTP ${response.statusCode}');
      }
      return ok;
    } catch (error) {
      _reportFailure('patch-configs', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return false;
    }
  }

  Future<bool> selectProxy(String groupName, String proxyName) async {
    if (_skipWhileRefused()) {
      return false;
    }
    try {
      final request = await _http
          .putUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, 'proxies', groupName],
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({'name': proxyName}));
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      await response.drain<void>();
      final ok =
          response.statusCode == HttpStatus.noContent ||
          response.statusCode == HttpStatus.ok;
      if (ok) {
        _reportSuccess('select-proxy');
      } else {
        _reportFailure('select-proxy', 'HTTP ${response.statusCode}');
      }
      return ok;
    } catch (error) {
      _reportFailure('select-proxy', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return false;
    }
  }

  // Provider updates run one at a time: a bulk refresh fires one PUT per
  // provider, and the core behind 9090 fetches each rule set remotely, so
  // concurrent PUTs pile up in the core until its listener dies.
  Future<bool> updateProvider(String name, {required bool isRule}) async {
    final task = _updateProviderQueue.then<bool>(
      (_) => _updateProvider(name, isRule: isRule),
      onError: (_) => _updateProvider(name, isRule: isRule),
    );
    _updateProviderQueue = task.then<void>((_) {}, onError: (_) {});
    return task;
  }

  // PUT /providers/proxies/{name} or /providers/rules/{name} refreshes
  // one provider on the core behind 9090, the same Update the XPC call
  // runs. A false return means the request itself failed, or the core
  // answered that the update failed; the provider keeps its old content.
  Future<bool> _updateProvider(String name, {required bool isRule}) async {
    if (_skipWhileRefused()) {
      return false;
    }
    _updatingProviders.add(name);
    try {
      final request = await _http
          .putUrl(
            baseUri.replace(
              pathSegments: [
                ...baseUri.pathSegments,
                'providers',
                isRule ? 'rules' : 'proxies',
                name,
              ],
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      await response.drain<void>();
      final ok =
          response.statusCode == HttpStatus.noContent ||
          response.statusCode == HttpStatus.ok;
      if (ok) {
        _reportSuccess('update-provider');
      } else {
        _reportFailure('update-provider', '$name: HTTP ${response.statusCode}');
      }
      return ok;
    } catch (error) {
      _reportFailure('update-provider', '$name: ${compactError(error)}');
      _noteRefused(error);
      unauthorized = false;
      return false;
    } finally {
      _updatingProviders.remove(name);
    }
  }

  // POST /configs/geo refreshes every geo database on the core behind
  // 9090. There is no per-type REST call: the endpoint updates MMDB, ASN,
  // GEOIP and GEOSITE together, which is the same end state the per-type
  // XPC call reaches one resource at a time.
  Future<bool> updateGeoDatabases() async {
    if (_skipWhileRefused()) {
      return false;
    }
    try {
      final request = await _http
          .postUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, 'configs', 'geo'],
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      final ok =
          response.statusCode == HttpStatus.noContent ||
          response.statusCode == HttpStatus.ok;
      if (ok) {
        await response.drain<void>();
        _reportSuccess('update-geo');
      } else {
        final body = await response
            .transform(utf8.decoder)
            .join()
            .timeout(_fetchTimeout);
        _reportFailure(
          'update-geo',
          _geoUpdateFailureDetail(response.statusCode, body),
        );
      }
      return ok;
    } catch (error) {
      _reportFailure('update-geo', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return false;
    }
  }

  static String _geoUpdateFailureDetail(int statusCode, String body) {
    final prefix = 'HTTP $statusCode';
    String? message;
    try {
      final decoded = jsonDecode(body);
      if (decoded is Map<String, dynamic>) {
        final value = decoded['message'];
        if (value is String && value.isNotEmpty) {
          message = value;
        }
      }
    } catch (_) {
      message = null;
    }
    message ??= body.trim();
    return message.isEmpty ? prefix : '$prefix: $message';
  }

  // POST /route/watch is the route watch over 9090: it refreshes the
  // counters, arms the core's one-second poll while watched, and answers
  // the snapshot. Null means the controller did not answer.
  Future<RouteSnapshot?> fetchRouteWatch(bool watch) async {
    if (_skipWhileRefused()) {
      return null;
    }
    try {
      final request = await _http
          .postUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, 'route', 'watch'],
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode({'watch': watch}));
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure('route-watch', 'HTTP ${response.statusCode}');
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final json = jsonDecode(body);
      if (json is! Map<String, Object?>) {
        _reportFailure('route-watch', 'bad response');
        return null;
      }
      _reportSuccess('route-watch');
      return RouteSnapshot.fromJson(json);
    } catch (error) {
      _reportFailure('route-watch', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  // POST /reset/resolver drops the pooled connections a network change
  // leaves hanging. It is not the DELETE /connections close-all.
  Future<bool> fetchResetResolver() async {
    if (_skipWhileRefused()) {
      return false;
    }
    try {
      final request = await _http
          .postUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, 'reset', 'resolver'],
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      await response.drain<void>();
      final ok =
          response.statusCode == HttpStatus.noContent ||
          response.statusCode == HttpStatus.ok;
      if (ok) {
        _reportSuccess('reset-resolver');
      } else {
        _reportFailure('reset-resolver', 'HTTP ${response.statusCode}');
      }
      return ok;
    } catch (error) {
      _reportFailure('reset-resolver', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return false;
    }
  }

  // POST /probe/services runs the service sweep on the core behind 9090
  // and answers the checked items. A null return means the request
  // itself failed (the tunnel is down or the secret is stale).
  Future<List<ServiceCheckItem>?> fetchServiceCheck(
    ServiceCheckParams params,
  ) async {
    if (_skipWhileRefused()) {
      return null;
    }
    final httpTimeout = coreGuardFor(
      params.timeout,
      budgetFactor: serviceSweepBudgetFactor,
    );
    try {
      final request = await _http
          .postUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, 'probe', 'services'],
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(params.toJson()));
      final response = await request.close().timeout(httpTimeout);
      _noteStatus(response);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure('service-check', 'HTTP ${response.statusCode}');
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final json = jsonDecode(body);
      if (json is! List) {
        _reportFailure('service-check', 'bad response');
        return null;
      }
      _reportSuccess('service-check');
      return [
        for (final item in json)
          if (item is Map<String, Object?>) ServiceCheckItem.fromJson(item),
      ];
    } catch (error) {
      _reportFailure('service-check', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  Future<RouteCheck?> fetchRouteCheck(CheckRoutesParams params) async {
    if (_skipWhileRefused()) {
      return null;
    }
    final httpTimeout = coreGuardFor(probeTimeoutDuration.inMilliseconds);
    try {
      final request = await _http
          .postUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, 'route', 'check'],
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(params.toJson()));
      final response = await request.close().timeout(httpTimeout);
      _noteStatus(response);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure('route-check', 'HTTP ${response.statusCode}');
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final json = jsonDecode(body);
      if (json is! Map<String, Object?>) {
        _reportFailure('route-check', 'bad response');
        return null;
      }
      _reportSuccess('route-check');
      return RouteCheck.fromJson(json);
    } catch (error) {
      _reportFailure('route-check', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  // POST /probe/outbound-ip returns the outbound IP lookup from the core
  // behind 9090, or null when it cannot be reached or answers nothing.
  Future<OutboundIpResult?> fetchOutboundIp(OutboundIpParams params) async {
    if (_skipWhileRefused()) {
      return null;
    }
    final httpTimeout = coreGuardFor(params.timeout);
    try {
      final request = await _http
          .postUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, 'probe', 'outbound-ip'],
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      request.headers.contentType = ContentType.json;
      request.write(jsonEncode(params.toJson()));
      final response = await request.close().timeout(httpTimeout);
      _noteStatus(response);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure('outbound-ip', 'HTTP ${response.statusCode}');
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final json = jsonDecode(body);
      if (json is! Map<String, Object?>) {
        _reportFailure('outbound-ip', 'bad response');
        return null;
      }
      _reportSuccess('outbound-ip');
      return OutboundIpResult.fromJson(json);
    } catch (error) {
      _reportFailure('outbound-ip', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  // POST /cache/dns/flush clears the DNS cache on the core behind 9090.
  // The core answers 204; a false return means the request itself failed
  // (the tunnel is down or 9090 is unreachable).
  Future<bool> clearDnsCache() async {
    if (_skipWhileRefused()) {
      return false;
    }
    try {
      final request = await _http
          .postUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, 'cache', 'dns', 'flush'],
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      await response.drain<void>();
      final ok =
          response.statusCode == HttpStatus.noContent ||
          response.statusCode == HttpStatus.ok;
      if (ok) {
        _reportSuccess('dns-clear');
      } else {
        _reportFailure('dns-clear', 'HTTP ${response.statusCode}');
      }
      return ok;
    } catch (error) {
      _reportFailure('dns-clear', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return false;
    }
  }

  // GET /mitm/hosts returns the hosts with recorded decrypted exchanges.
  Future<MitmDecryptedHosts?> fetchMitmDecryptedHosts() async {
    if (_skipWhileRefused()) {
      return null;
    }
    try {
      final request = await _http
          .getUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, 'mitm', 'hosts'],
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure('mitm-hosts', 'HTTP ${response.statusCode}');
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final json = jsonDecode(body);
      final hosts = json is Map<String, Object?>
          ? MitmDecryptedHosts.fromJson(json)
          : null;
      if (hosts == null) {
        _reportFailure('mitm-hosts', 'bad response');
        return null;
      }
      _reportSuccess('mitm-hosts');
      // A successful read with no hosts is the invisible case: the capture
      // info stays hidden with no failure line. Log it once per streak.
      if (hosts.hosts.isEmpty) {
        _reportFailure('mitm-hosts-empty', 'no decrypted hosts');
      } else {
        _reportSuccess('mitm-hosts-empty');
      }
      return hosts;
    } catch (error) {
      _reportFailure('mitm-hosts', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  // GET /mitm/exchanges returns the recorded exchanges for one host.
  Future<MitmExchangeList?> fetchMitmExchangesByHost(String host) async {
    if (_skipWhileRefused()) {
      return null;
    }
    try {
      final request = await _http
          .getUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, 'mitm', 'exchanges'],
              queryParameters: {'host': host},
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure('mitm-exchanges', 'HTTP ${response.statusCode}');
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final json = jsonDecode(body);
      final exchanges = json is Map<String, Object?>
          ? MitmExchangeList.fromJson(json)
          : null;
      if (exchanges == null) {
        _reportFailure('mitm-exchanges', 'bad response');
        return null;
      }
      _reportSuccess('mitm-exchanges');
      return exchanges;
    } catch (error) {
      _reportFailure('mitm-exchanges', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  // GET /mitm/exchange returns one recorded exchange, or null.
  Future<MitmExchange?> fetchMitmExchange(int id) async {
    if (_skipWhileRefused()) {
      return null;
    }
    try {
      final request = await _http
          .getUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, 'mitm', 'exchange'],
              queryParameters: {'id': '$id'},
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure('mitm-exchange', 'HTTP ${response.statusCode}');
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final json = jsonDecode(body);
      final exchange = json is Map<String, Object?>
          ? MitmExchange.fromJson(json)
          : null;
      if (exchange == null) {
        _reportFailure('mitm-exchange', 'bad response');
        return null;
      }
      _reportSuccess('mitm-exchange');
      return exchange;
    } catch (error) {
      _reportFailure('mitm-exchange', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  // GET /mitm/query returns a page of the recorded exchanges, newest first.
  Future<MitmQueryPage?> fetchMitmQuery({
    int? before,
    int? since,
    required int limit,
  }) async {
    if (_skipWhileRefused()) {
      return null;
    }
    try {
      final request = await _http
          .getUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, 'mitm', 'query'],
              queryParameters: {
                if (before != null) 'before': '$before',
                if (since != null) 'since': '$since',
                'limit': '$limit',
              },
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      if (response.statusCode != HttpStatus.ok) {
        await response.drain<void>();
        _reportFailure('mitm-query', 'HTTP ${response.statusCode}');
        return null;
      }
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final json = jsonDecode(body);
      final page = json is Map<String, Object?>
          ? MitmQueryPage.fromJson(json)
          : null;
      if (page == null) {
        _reportFailure('mitm-query', 'bad response');
        return null;
      }
      _reportSuccess('mitm-query');
      return page;
    } catch (error) {
      _reportFailure('mitm-query', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  // GET /mitm/body returns one side of a recorded exchange, or null.
  Future<MitmBody?> fetchMitmBody(int id, {required bool response}) async {
    if (_skipWhileRefused()) {
      return null;
    }
    try {
      final request = await _http
          .getUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, 'mitm', 'body'],
              queryParameters: {'id': '$id', 'response': '$response'},
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final httpResponse = await request.close().timeout(_fetchTimeout);
      _noteStatus(httpResponse);
      if (httpResponse.statusCode != HttpStatus.ok) {
        await httpResponse.drain<void>();
        _reportFailure('mitm-body', 'HTTP ${httpResponse.statusCode}');
        return null;
      }
      final body = await httpResponse
          .transform(utf8.decoder)
          .join()
          .timeout(_fetchTimeout);
      final json = jsonDecode(body);
      final mitmBody = json is Map<String, Object?>
          ? MitmBody.fromJson(json)
          : null;
      if (mitmBody == null) {
        _reportFailure('mitm-body', 'bad response');
        return null;
      }
      _reportSuccess('mitm-body');
      return mitmBody;
    } catch (error) {
      _reportFailure('mitm-body', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return null;
    }
  }

  // DELETE /connections closes every connection on the core behind 9090;
  // DELETE /connections/{id} closes one. The extension core answers 204
  // even for an unknown id, so a false return means the request itself
  // failed (the tunnel is down or 9090 is unreachable).
  Future<bool> closeConnections() => _delete(['connections']);

  Future<bool> closeConnection(String id) => _delete(['connections', id]);

  Future<bool> _delete(List<String> pathSegments) async {
    if (_skipWhileRefused()) {
      return false;
    }
    try {
      final request = await _http
          .deleteUrl(
            baseUri.replace(
              pathSegments: [...baseUri.pathSegments, ...pathSegments],
            ),
          )
          .timeout(_fetchTimeout);
      if (secret.isNotEmpty) {
        request.headers.set(HttpHeaders.authorizationHeader, 'Bearer $secret');
      }
      final response = await request.close().timeout(_fetchTimeout);
      _noteStatus(response);
      await response.drain<void>();
      final ok =
          response.statusCode == HttpStatus.noContent ||
          response.statusCode == HttpStatus.ok;
      if (ok) {
        _reportSuccess('close-connections');
      } else {
        _reportFailure('close-connections', 'HTTP ${response.statusCode}');
      }
      return ok;
    } catch (error) {
      _reportFailure('close-connections', compactError(error));
      _noteRefused(error);
      unauthorized = false;
      return false;
    }
  }

  void close() {
    _http.close(force: true);
  }
}
