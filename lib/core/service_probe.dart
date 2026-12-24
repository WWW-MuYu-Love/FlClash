import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';

import 'api/core_api.dart';
import 'api/model_api.dart';

const directOutbound = 'DIRECT';
const routedOutbound = '';

/// The Core's name for a probe that ran out of time.
const probeErrorTimeout = 'timeout';

/// [id] must match the Core's name for the checker.
enum ServiceTarget {
  bilibili('bilibili', 'Bilibili', 'bilibili'),
  chatgpt('chatgpt', 'ChatGPT', 'openai'),
  github('github', 'GitHub', 'github'),
  google('google', 'Google', 'google'),
  youtube('youtube', 'YouTube', 'youtube'),
  claude('claude', 'Claude', 'claude'),
  gemini('gemini', 'Gemini', 'gemini'),
  netflix('netflix', 'Netflix', 'netflix'),
  disneyPlus('disney-plus', 'Disney+', 'disneyplus'),
  primeVideo('prime-video', 'Prime Video', 'primevideo'),
  spotify('spotify', 'Spotify', 'spotify'),
  tiktok('tiktok', 'TikTok', 'tiktok'),
  discord('discord', 'Discord', 'discord');

  const ServiceTarget(this.id, this.label, this.icon);

  final String id;
  final String label;
  final String icon;

  static ServiceTarget? byId(String id) {
    for (final target in values) {
      if (target.id == id) return target;
    }
    return null;
  }
}

enum ServiceProbeStatus {
  available('available'),
  unavailable('unavailable'),
  restricted('restricted'),
  disallowedIsp('disallowed-isp'),
  blocked('blocked'),
  unsupportedRegion('unsupported-region'),
  originalsOnly('originals-only'),
  comingSoon('coming-soon'),
  timeout('timeout'),
  failed('failed');

  const ServiceProbeStatus(this.id);

  final String id;

  static ServiceProbeStatus byId(String id) {
    for (final status in values) {
      if (status.id == id) return status;
    }
    return ServiceProbeStatus.failed;
  }
}

List<ServiceTarget> orderServiceTargets(List<String> order) {
  return {
    for (final id in order) ?ServiceTarget.byId(id),
    ...ServiceTarget.values,
  }.toList();
}

class ServiceCheck {
  const ServiceCheck(
    this.status, {
    this.delay,
    this.chains = const [],
    this.region,
    this.ip,
    this.checkedAt,
    this.coreEpoch = 0,
    this.routeVersion = 0,
  });

  factory ServiceCheck.of(ServiceCheckItem item) {
    return ServiceCheck(
      ServiceProbeStatus.byId(item.status),
      delay: item.delay > 0 ? item.delay : null,
      chains: item.chains,
      region: item.region.isEmpty ? null : item.region,
      ip: item.ip.isEmpty ? null : item.ip,
      checkedAt: item.checkedAt > 0
          ? DateTime.fromMillisecondsSinceEpoch(item.checkedAt)
          : null,
      coreEpoch: item.coreEpoch,
      routeVersion: item.routeVersion,
    );
  }

  final ServiceProbeStatus status;
  final int? delay;
  final List<String> chains;
  final String? region;

  /// The address the service itself saw, which a node that routes the
  /// service out another way does not share with its other traffic.
  final String? ip;
  final DateTime? checkedAt;
  final int coreEpoch;
  final int routeVersion;

  String? get node => chains.firstOrNull;

  @override
  bool operator ==(Object other) =>
      other is ServiceCheck &&
      other.status == status &&
      other.delay == delay &&
      listEquals(other.chains, chains) &&
      other.region == region &&
      other.ip == ip &&
      other.checkedAt == checkedAt &&
      other.coreEpoch == coreEpoch &&
      other.routeVersion == routeVersion;

  @override
  int get hashCode => Object.hash(
    status,
    delay,
    Object.hashAll(chains),
    region,
    ip,
    checkedAt,
    coreEpoch,
    routeVersion,
  );

  @override
  String toString() =>
      'ServiceCheck(${status.id}, delay: $delay, node: $node, region: $region, '
      'ip: $ip)';
}

/// An empty [proxyName] lets the Core route by its rules; an empty [targets]
/// checks every service.
Future<Map<ServiceTarget, ServiceCheck>> checkServices(
  CoreApi api, {
  String proxyName = '',
  List<ServiceTarget> targets = const [],
  Duration timeout = probeTimeoutDuration,
}) async {
  final coreTimeout = timeout > probeCoreMarginDuration
      ? timeout - probeCoreMarginDuration
      : timeout;
  try {
    final items = await api.probeServices(
      ServiceCheckParams(
        proxyName: proxyName,
        names: targets.map((target) => target.id).toList(),
        timeout: coreTimeout.inMilliseconds,
      ),
      guard: timeout,
    );
    return {
      for (final item in items)
        ?ServiceTarget.byId(item.name): ServiceCheck.of(item),
    };
  } on TimeoutException {
    final checkedAt = DateTime.now();
    return {
      for (final target in targets.isEmpty ? ServiceTarget.values : targets)
        target: ServiceCheck(ServiceProbeStatus.timeout, checkedAt: checkedAt),
    };
  }
}

IpInfo Function(String) _json(IpInfo Function(Map<String, dynamic>) parse) {
  return (body) => parse(jsonDecode(body) as Map<String, dynamic>);
}

final Map<String, IpInfo Function(String)> ipInfoSources = {
  'https://www.cloudflare.com/cdn-cgi/trace': IpInfo.fromCloudflareTrace,
  'https://api.ip.sb/geoip': _json(IpInfo.fromIpSbJson),
  'https://ipinfo.io/json': _json(IpInfo.fromIpInfoIoJson),
  'https://ipwho.is': _json(IpInfo.fromIpWhoIsJson),
  'https://get.geojs.io/v1/ip/geo.json': _json(IpInfo.fromGeoJsJson),
  'https://api.country.is': _json(IpInfo.fromCountryIsJson),
  'https://api.ipquery.io/?format=json': _json(IpInfo.fromIpQueryJson),
  'https://ident.me/json': _json(IpInfo.fromIdentMeJson),
};

/// Raw so the route stamp survives; [parseOutboundIp] reads the address.
Future<OutboundIpResult> lookupOutboundIp(
  CoreApi api,
  String proxyName, {
  String? reuse,
  Duration timeout = outboundIpTimeoutDuration,
}) {
  return api.probeOutboundIp(
    OutboundIpParams(
      proxyName: proxyName,
      urls: ipInfoSources.keys.toList(),
      reuse: reuse,
      timeout: timeout.inMilliseconds,
    ),
  );
}

IpInfo? parseOutboundIp(OutboundIpResult result) {
  if (result.error != null || result.body.isEmpty) {
    return null;
  }
  final parse = ipInfoSources[result.url];
  if (parse == null) return null;
  try {
    return parse(result.body);
  } on FormatException {
    return null;
  } on TypeError {
    return null;
  }
}

/// Direct checks (no core): plain HTTP for iOS at rest, no run wanted.
const _directServiceUrls = <ServiceTarget, String>{
  ServiceTarget.google: 'https://www.google.com/generate_204',
  ServiceTarget.github: 'https://github.com/',
  ServiceTarget.youtube: 'https://www.youtube.com/premium?hl=en',
  ServiceTarget.chatgpt: 'https://ios.chat.openai.com/',
  ServiceTarget.claude: 'https://claude.ai/cdn-cgi/trace',
  ServiceTarget.gemini: 'https://gemini.google.com',
  ServiceTarget.netflix: 'https://www.netflix.com/title/81280792',
  ServiceTarget.disneyPlus: 'https://www.disneyplus.com/',
  ServiceTarget.primeVideo: 'https://www.primevideo.com',
  ServiceTarget.spotify:
      'https://www.spotify.com/api/content/v1/country-selector?platform=web&format=json',
  ServiceTarget.tiktok: 'https://www.tiktok.com/',
  ServiceTarget.discord: 'https://discord.com/api/v9/auth/location-metadata',
  ServiceTarget.bilibili: 'https://www.bilibili.com/',
};

HttpClient _directClient(Duration timeout) {
  final client = HttpClient();
  client.findProxy = (_) => 'DIRECT';
  client.connectionTimeout = timeout;
  return client;
}

Future<OutboundIpResult> lookupOutboundIpDirect({
  Duration timeout = outboundIpTimeoutDuration,
}) async {
  for (final url in ipInfoSources.keys) {
    final client = _directClient(timeout);
    try {
      final stopwatch = Stopwatch()..start();
      final request = await client.getUrl(Uri.parse(url));
      final response = await request.close().timeout(timeout);
      final body = await response
          .transform(utf8.decoder)
          .join()
          .timeout(timeout);
      stopwatch.stop();
      if (response.statusCode < 200 || response.statusCode >= 300) {
        continue;
      }
      return OutboundIpResult(
        url: url,
        body: body,
        delay: stopwatch.elapsedMilliseconds,
        chains: const [directOutbound],
      );
    } catch (_) {
      continue;
    } finally {
      client.close();
    }
  }
  return const OutboundIpResult(
    error: 'failed',
    chains: [directOutbound],
  );
}

ServiceProbeStatus _statusFromCode(int code) {
  if (code >= 200 && code < 300) return ServiceProbeStatus.available;
  if (code == 401 || code == 403 || code == 429 || code == 451) {
    return ServiceProbeStatus.restricted;
  }
  return ServiceProbeStatus.unavailable;
}

IpInfo? _cachedDirectIp;
DateTime? _cachedDirectIpAt;
Future<IpInfo?>? _directIpInFlight;

Future<IpInfo?> _directIpInfo() async {
  final now = DateTime.now();
  if (_cachedDirectIp != null &&
      _cachedDirectIpAt != null &&
      now.difference(_cachedDirectIpAt!).inSeconds < 60) {
    return _cachedDirectIp;
  }
  final inFlight = _directIpInFlight;
  if (inFlight != null) return inFlight;
  final future = _fetchDirectIpInfo();
  _directIpInFlight = future;
  try {
    final info = await future;
    _cachedDirectIp = info;
    _cachedDirectIpAt = DateTime.now();
    return info;
  } finally {
    _directIpInFlight = null;
  }
}

Future<IpInfo?> _fetchDirectIpInfo() async {
  final result = await lookupOutboundIpDirect();
  return parseOutboundIp(result);
}

Future<ServiceCheck> checkServiceDirect(
  ServiceTarget target, {
  Duration timeout = probeTimeoutDuration,
}) async {
  // Every stage shares the one [timeout] budget; the address lookup runs
  // alongside and only annotates, never extends it.
  final stopwatch = Stopwatch()..start();
  IpInfo? ipInfo;
  final ipLookup = () async {
    ipInfo = await _directIpInfo().catchError((_) => null);
  }();
  Duration remaining() {
    final left = timeout - stopwatch.elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  Future<void> awaitIp() async {
    final left = remaining();
    final wait = left < const Duration(seconds: 1)
        ? left
        : const Duration(seconds: 1);
    if (wait <= Duration.zero) return;
    await ipLookup.timeout(wait, onTimeout: () {});
  }

  final client = _directClient(timeout);
  try {
    final request = await client
        .getUrl(Uri.parse(_directServiceUrls[target]!))
        .timeout(remaining());
    final response = await request.close().timeout(remaining());
    await response.drain<void>().timeout(remaining());
    final delay = stopwatch.elapsedMilliseconds;
    await awaitIp();
    return ServiceCheck(
      _statusFromCode(response.statusCode),
      delay: delay,
      chains: const [directOutbound],
      region: ipInfo?.countryCode,
      ip: ipInfo?.ip,
      checkedAt: DateTime.now(),
    );
  } on TimeoutException {
    return ServiceCheck(
      ServiceProbeStatus.timeout,
      chains: const [directOutbound],
      region: ipInfo?.countryCode,
      ip: ipInfo?.ip,
      checkedAt: DateTime.now(),
    );
  } catch (_) {
    await awaitIp();
    return ServiceCheck(
      ServiceProbeStatus.failed,
      chains: const [directOutbound],
      region: ipInfo?.countryCode,
      ip: ipInfo?.ip,
      checkedAt: DateTime.now(),
    );
  } finally {
    client.close();
  }
}
