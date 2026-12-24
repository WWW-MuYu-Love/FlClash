import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/api/channels/ffi_channel.dart';
import 'package:fl_clash/core/api/core_client.dart';
import 'package:fl_clash/core/api/rpc_core_api.dart';
import 'package:fl_clash/core/core.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:fl_clash/plugins/service.dart';
import 'package:flutter/foundation.dart' show debugPrint, visibleForTesting;
import 'package:flutter/services.dart';
import 'package:path/path.dart';

/// The lifecycle of the Core and its [api], with the few operations that
/// compose several calls or turn app models into API arguments.
extension type CoreController._(CoreBackend _backend) implements CoreBackend {
  static CoreController? _instance;

  factory CoreController() {
    return _instance ??= CoreController._(
      system.isMobile ? coreLib! : coreService!,
    );
  }

  @visibleForTesting
  CoreController.scoped(this._backend);

  static Future<void> ensureHomeDir() async {
    final homePath = await appPath.coreHomeDirPath;
    final homeDir = Directory(homePath);
    final isExists = await homeDir.exists();
    if (!isExists) {
      await homeDir.create(recursive: true);
    }
    await system.grantHomeDirAccess(homePath);
  }

  static Future<void> initGeo() async {
    final homePath = await appPath.coreHomeDirPath;
    const geoFileNameList = [MMDB, GEOSITE];
    try {
      for (final geoFileName in geoFileNameList) {
        final geoFile = File(join(homePath, geoFileName));
        final isExists = await geoFile.exists();
        if (isExists) {
          continue;
        }
        final asset = 'assets/data/$geoFileName';
        // rootBundle inflates the asset on the platform thread, which Android
        // shares with the UI: the files stall frames for over 100 ms.
        if (app case final app?) {
          await app.extractAsset(asset, geoFile.path);
          continue;
        }
        final data = await rootBundle.load(asset);
        final List<int> bytes = data.buffer.asUint8List();
        await geoFile.writeAsBytes(bytes, flush: true);
      }
    } catch (e) {
      commonPrint.log(
        'Failed to initialize geo data: $e',
        logLevel: LogLevel.error,
      );
      rethrow;
    }
  }

  Service? get androidService => switch (_backend) {
    final CoreLib lib => lib.androidService,
    _ => null,
  };

  /// What the Core's home needs before it reads anything, whoever
  /// runs `core.init`: on iOS the tunnel extension inits the Core
  /// itself, before `tun.start`, and the app still owes the mirror
  /// and the geo data.
  static Future<void> prepareHome() async {
    await ensureHomeDir();
    await appPath.syncCoreFiles();
    await initGeo();
  }

  Future<void> init(int version) async {
    await prepareHome();
    await api.init(home: await appPath.coreHomeDirPath, sdkInt: version);
  }

  static CoreApi? _toolApi;
  static FfiFrameChannel? _toolChannel;
  static Future<void>? _toolInit;

  /// The resident in-app Core on iOS, in this process: sessions are
  /// FFI calls into the statically linked library, no socket dial or
  /// token handshake. Elsewhere the main session.
  Future<CoreApi> get _tool async {
    if (!system.isIOS) {
      return api;
    }
    final channel = _toolChannel ??= FfiFrameChannel(
      library: NativeConcordLibrary.process,
    );
    final tool = _toolApi ??= RpcCoreApi(CoreClient(channel));
    try {
      await (_toolInit ??= _initTool(tool, channel));
    } catch (_) {
      _toolInit = null;
      rethrow;
    }
    return tool;
  }

  static ({String coreHome, String privateHome, String toolHome})?
  _toolHomes;
  static DateTime? _toolHomesAt;

  /// The mirror sync walks whole trees; init and the start right
  /// after it share one pass instead of paying it twice per launch.
  Future<({String coreHome, String privateHome, String toolHome})>
  _prepareToolHome() async {
    final cached = _toolHomes;
    final at = _toolHomesAt;
    if (cached != null &&
        at != null &&
        DateTime.now().difference(at) < const Duration(seconds: 15)) {
      return cached;
    }
    final homes = await _syncToolHome();
    _toolHomes = homes;
    _toolHomesAt = DateTime.now();
    return homes;
  }

  Future<({String coreHome, String privateHome, String toolHome})>
  _syncToolHome() async {
    await prepareHome();
    final coreHome = await appPath.coreHomeDirPath;
    final privateHome = await appPath.homeDirPath;
    // Own home: two Cores on one home fight over its stores.
    final toolHome = Directory(join(coreHome, 'tool-home'));
    await toolHome.create(recursive: true);
    try {
      await _adoptToolGeoHome(coreHome, toolHome.path);
      await syncIOSCoreFiles(
        home: Directory(coreHome),
        coreHome: toolHome,
        includeGeo: false,
      );
      await _syncToolProviders(
        Directory(join(coreHome, providersDirectoryName)),
        Directory(join(toolHome.path, providersDirectoryName)),
      );
      if (await File(join(coreHome, mitmDirectoryName, 'ca.crt')).exists()) {
        await _copyMitmHome(coreHome, toolHome.path);
      } else {
        await _copyMitmHome(toolHome.path, coreHome);
      }
    } catch (error) {
      debugPrint('failed to sync tool core files: $error');
    }
    return (
      coreHome: coreHome,
      privateHome: privateHome,
      toolHome: toolHome.path,
    );
  }

  Future<void> _syncToolProviders(Directory source, Directory target) async {
    if (!await source.exists()) {
      return;
    }
    await target.create(recursive: true);
    final entities = await source.list().toList();
    await Future.wait([
      for (final entity in entities)
        () async {
          final destination = join(target.path, basename(entity.path));
          if (entity is Directory) {
            await _syncToolProviders(entity, Directory(destination));
          } else if (entity is File) {
            final existing = File(destination);
            if (!await existing.exists() ||
                (await entity.stat()).modified.isAfter(
                  (await existing.stat()).modified,
                )) {
              await entity.copy(destination);
            }
          }
        }(),
    ]);
  }

  Future<void> _initTool(CoreApi tool, FfiFrameChannel channel) async {
    // The native side starts the Core at launch; this only waits for
    // that, then the session opens in-process with no dial.
    final started = await const MethodChannel(
      '$packageName/service',
    ).invokeMethod<bool>('toolCoreStart');
    if (started != true) {
      throw StateError('The in-app Core did not start');
    }
    channel.connect();
    final homes = await _prepareToolHome();
    final status = await tool.engineStatus();
    if (status.state != EngineState.created) {
      return;
    }
    // Geo databases are the one copy in the shared Core home, read and
    // refreshed by both Cores; everything else stays in tool-home.
    await tool.init(home: homes.toolHome, geoDir: homes.coreHome);
  }

  @visibleForTesting
  static Recipe recipeForToolHome(
    Recipe recipe, {
    required String coreHome,
    required String privateHome,
    required String toolHome,
  }) {
    String mapPath(String path) {
      if (isWithin(toolHome, path)) {
        return path;
      }
      if (isWithin(coreHome, path)) {
        return join(toolHome, relative(path, from: coreHome));
      }
      if (isWithin(privateHome, path)) {
        return join(toolHome, relative(path, from: privateHome));
      }
      return path;
    }

    Object? mapValue(Object? value) => switch (value) {
      final String text => mapPath(text),
      final List<Object?> list => [for (final item in list) mapValue(item)],
      final Map<Object?, Object?> map => {
        for (final entry in map.entries) entry.key: mapValue(entry.value),
      },
      _ => value,
    };

    PatchCondition? mapCondition(PatchCondition? condition) => condition == null
        ? null
        : condition.equal
        ? PatchCondition.equals(condition.path, mapValue(condition.value))
        : PatchCondition.isNot(condition.path, mapValue(condition.value));

    PatchEntry mapEntry(PatchEntry entry) => switch (entry.op) {
      PatchOp.replace => PatchEntry.replace(
        entry.path,
        mapValue(entry.value),
        condition: mapCondition(entry.condition),
      ),
      PatchOp.merge => PatchEntry.merge(
        entry.path,
        (mapValue(entry.value) as Map).cast<String, Object?>(),
      ),
      PatchOp.delete => PatchEntry.delete(
        entry.path,
        condition: mapCondition(entry.condition),
      ),
      PatchOp.fill => PatchEntry.fill(
        entry.path,
        condition: mapCondition(entry.condition),
      ),
      PatchOp.prepend => PatchEntry.prepend(
        entry.path,
        (mapValue(entry.value) as List).cast<Object?>(),
      ),
      PatchOp.append => PatchEntry.append(
        entry.path,
        (mapValue(entry.value) as List).cast<Object?>(),
        condition: mapCondition(entry.condition),
      ),
    };

    return Recipe(
      source: mapPath(recipe.source),
      inbounds: recipe.inbounds,
      system: recipe.system,
      script: recipe.script == null ? null : mapPath(recipe.script!),
      providers: recipe.providers == null ? null : mapPath(recipe.providers!),
      hostEffects: recipe.hostEffects,
      patch: [
        for (final entry in recipe.patch) mapEntry(entry),
        ..._toolListenerPatch(recipe.patch),
      ],
    );
  }

  static List<PatchEntry> _toolListenerPatch(List<PatchEntry> patch) {
    const portKeys = [
      'mixed-port',
      'port',
      'socks-port',
      'redir-port',
      'tproxy-port',
    ];
    final configured = <String, int>{};
    for (final entry in patch) {
      if (entry.op == PatchOp.replace &&
          entry.path.length == 1 &&
          portKeys.contains(entry.path.single) &&
          entry.value is int) {
        configured[entry.path.single] = entry.value as int;
      }
    }
    final reserved = configured.values
        .where((port) => port > 0 && port <= 65535)
        .toSet();
    final allocated = <int>{};
    int staggered(int port) {
      if (port <= 0 || port > 65535) {
        return 0;
      }
      var candidate = port + 10000;
      if (candidate > 65535) {
        candidate = port - 10000;
      }
      if (candidate < 1024) {
        candidate = 1024;
      }
      while (reserved.contains(candidate) || allocated.contains(candidate)) {
        candidate++;
        if (candidate > 65535) {
          candidate = 1024;
        }
      }
      allocated.add(candidate);
      return candidate;
    }

    return [
      for (final key in portKeys)
        PatchEntry.replace([key], staggered(configured[key] ?? 0)),
      const PatchEntry.replace(['listeners'], <Object?>[]),
      const PatchEntry.replace(['tunnels'], <Object?>[]),
      const PatchEntry.replace(['ss-config'], ''),
      const PatchEntry.replace(['vmess-config'], ''),
      const PatchEntry.replace(['tuic-server', 'enable'], false),
      const PatchEntry.replace(['dns', 'listen'], ''),
      const PatchEntry.replace(['tun', 'enable'], false),
      const PatchEntry.replace(['external-controller'], ''),
      const PatchEntry.replace(['external-controller-tls'], ''),
      const PatchEntry.replace(['external-controller-unix'], ''),
      const PatchEntry.replace(['external-controller-pipe'], ''),
    ];
  }

  static final Map<String, (DateTime, int)> _rewrittenToolSources = {};

  Future<void> _rewriteToolSource(
    String path, {
    required String coreHome,
    required String privateHome,
    required String toolHome,
  }) async {
    final file = File(path);
    if (!await file.exists()) {
      return;
    }
    try {
      final stat = await file.stat();
      if (_rewrittenToolSources[path] == (stat.modified, stat.size)) {
        return;
      }
      final text = await file.readAsString();
      final rewritten = text
          .replaceAll(
            RegExp('${RegExp.escape(coreHome)}/(?!tool-home/)'),
            '$toolHome/',
          )
          .replaceAll('$privateHome/', '$toolHome/');
      if (rewritten != text) {
        await file.writeAsString(rewritten, flush: true);
      }
      final after = await file.stat();
      _rewrittenToolSources[path] = (after.modified, after.size);
    } catch (error) {
      debugPrint('failed to rewrite tool core source paths: $error');
    }
  }

  /// An age-encrypted config is rewritten in place into its plaintext, and a
  /// share-link list into a config of its proxies.
  Future<String?> validateProfile(
    String path, [
    String ageSecretKey = '',
  ]) async {
    final file = File(path);
    await appPath.syncCoreFiles();
    final corePath = await appPath.corePathFor(path);
    if (await file.isAgeEncrypted) {
      if (ageSecretKey.isEmpty) {
        throw const AgeSecretKeyRequiredException();
      }
      final plain = await (await _tool).decryptConfig(corePath, ageSecretKey);
      await file.safeWriteAsString(plain.text ?? '');
    }
    final issue = await validateConfig(corePath);
    if (issue == null) {
      return null;
    }
    final List<Map<String, dynamic>> proxies;
    try {
      proxies = await (await _tool).convertSubscription(corePath);
    } on Exception {
      return issue;
    }
    if (proxies.isEmpty) {
      return issue;
    }
    await file.safeWriteAsString(await encodeYamlTask({'proxies': proxies}));
    return validateConfig(path);
  }

  /// Only whether the Core reads it as a config: scripts and overrides run on
  /// a saved profile before it applies, so whether it applies is the apply's.
  Future<String?> validateConfig(String path) async {
    try {
      await (await _tool).previewProfile(Recipe(source: path), document: true);
      return null;
    } on CoreMethodException catch (error) {
      if (error.kind != 'rejected') rethrow;
      return error.message;
    }
  }

  /// The resident in-app Core on iOS:
  /// applies the current profile to the tool Core and opens its
  /// listeners, without touching the tunnel extension.
  Future<void> startAppCore({
    required Recipe recipe,
    required Map<String, String> selection,
    required CoreOptionsArg options,
    void Function(ConfigCounts?)? onCounts,
  }) async {
    final tool = await _tool;
    final homes = await _prepareToolHome();
    final toolRecipe = recipeForToolHome(
      recipe,
      coreHome: homes.coreHome,
      privateHome: homes.privateHome,
      toolHome: homes.toolHome,
    );
    await _rewriteToolSource(
      toolRecipe.source,
      coreHome: homes.coreHome,
      privateHome: homes.privateHome,
      toolHome: homes.toolHome,
    );
    await tool.applyConfig(
      profile: ComposeProfile(toolRecipe),
      selection: selection,
      options: options,
      host: const HostSettings(
        externalController: '',
        secret: '',
        externalControllerCors: ControllerCorsArg(
          allowOrigins: [],
          allowPrivateNetwork: false,
        ),
        hostCredential: '',
      ),
      tailscaleInbound: const {},
    );
    await tool.startEngine();
    if (onCounts == null) {
      return;
    }
    // The config card's counts re-compose the whole profile; that
    // must not hold the start, and a failed preview only blanks them.
    unawaited(() async {
      try {
        final preview = await tool.previewProfile(toolRecipe);
        onCounts.call((
          groups: preview.proxyGroups.length,
          proxies: preview.proxies.length,
          rules: preview.rules,
        ));
      } catch (_) {
        onCounts.call(null);
      }
    }());
  }

  /// The in-app Core session, for the proxies page while the tunnel
  /// is off; only call once it is running.
  Future<CoreApi> get appCoreApi => _tool;

  Future<void> stopAppCore() async {
    await (await _tool).stopEngine();
  }

  /// The tunnel Core must capture with the same CA and resources.
  Future<void> syncAppCoreMitmHome() async {
    if (!system.isIOS) {
      return;
    }
    final coreHome = await appPath.coreHomeDirPath;
    await _copyMitmHome(join(coreHome, 'tool-home'), coreHome);
  }

  /// Geo databases are one shared copy in the Core home. A copy an
  /// older build left in tool-home only survives migration when it is
  /// newer than the shared one, then the stale copy goes.
  Future<void> _adoptToolGeoHome(String coreHome, String toolHome) async {
    for (final name in const [MMDB, ASN, GEOSITE]) {
      final stale = File(join(toolHome, name));
      if (!await stale.exists()) {
        continue;
      }
      final shared = File(join(coreHome, name));
      if (!await shared.exists() ||
          (await stale.stat()).modified.isAfter(
            (await shared.stat()).modified,
          )) {
        await stale.copy(shared.path);
      }
      await stale.delete();
    }
  }

  Future<void> _copyMitmHome(String from, String to) async {
    final source = Directory(join(from, mitmDirectoryName));
    if (!await source.exists()) {
      return;
    }
    final target = Directory(join(to, mitmDirectoryName));
    await target.create(recursive: true);
    for (final name in const ['ca.crt', 'ca.key']) {
      final file = File(join(source.path, name));
      if (await file.exists()) {
        await file.copy(join(target.path, name));
      }
    }
    await _syncToolProviders(
      Directory(join(source.path, mitmResourcesDirectoryName)),
      Directory(join(target.path, mitmResourcesDirectoryName)),
    );
  }

  Future<void> patchAppCoreMode(String mode) async {
    await (await _tool).patchConfig(ConfigPatch(mode: mode));
  }


  Future<Map<int, String>> validateProxies(
    List<Map<String, dynamic>> proxies,
  ) async {
    if (proxies.isEmpty) {
      return const {};
    }
    return (await _tool).validateProxies(proxies);
  }

  Future<Map<int, String>> validateFilters(List<String> filters) async {
    if (filters.isEmpty) {
      return const {};
    }
    return (await _tool).validateFilters(filters);
  }

  Future<List<String>> encodeShareLinks(
    List<Map<String, dynamic>> proxies,
  ) async {
    if (proxies.isEmpty) {
      return const [];
    }
    return (await _tool).encodeLinks(proxies);
  }

  Future<List<List<Map<String, dynamic>>>> decodeShareLinks(
    List<String> lines,
  ) async {
    if (lines.isEmpty) {
      return const [];
    }
    return (await _tool).decodeLinks(lines);
  }

  Future<String?> validateConfigWithData(List<int> data) async {
    final path = await appPath.coreTempFilePath;
    final file = File(path);
    try {
      await file.safeWriteAsBytes(data);
      return await validateConfig(path);
    } finally {
      await file.safeDelete();
    }
  }

  Future<List<ConfigWarning>> getConfigWarnings() async {
    final warnings = await api.lastWarnings();
    return warnings.map(warningOf).toList();
  }

  /// Throws what the apply threw. A preload that failed beside an apply that
  /// took is returned with its result, so the caller settles the apply first.
  Future<({ConfigApplyResult result, (Object, StackTrace)? preloadFailure})>
  setupConfig({
    required ApplyProfile profile,
    required Map<String, String> selection,
    required CoreOptions options,
    required HostSettings host,
    required TailscaleInbound tailscaleInbound,
    Future<void> Function()? preloadInvoke,
    int? generation,
    bool syncFiles = true,
  }) async {
    // Only a custom source is written after its recipe is built.
    if (syncFiles) {
      await appPath.syncCoreFiles();
    }
    final apply = api.applyConfig(
      profile: profile,
      selection: selection,
      options: coreOptionsArgOf(options),
      host: host,
      tailscaleInbound: tailscaleInbound.toJson(),
      generation: generation,
    );
    try {
      final (result, _) = await (
        apply,
        preloadInvoke?.call() ?? Future<void>.value(),
      ).wait;
      await saveApplyPayload(
        profile: profile,
        selection: selection,
        options: options,
        host: host,
        tailscaleInbound: tailscaleInbound,
      );
      return (result: result, preloadFailure: null);
    } on ParallelWaitError<Object?, (AsyncError?, AsyncError?)> catch (error) {
      final (applyError, preloadError) = error.errors;
      if (applyError == null) {
        final (result, _) = error.values as (ConfigApplyResult?, void);
        await saveApplyPayload(
          profile: profile,
          selection: selection,
          options: options,
          host: host,
          tailscaleInbound: tailscaleInbound,
        );
        return (
          result: result!,
          preloadFailure: (preloadError!.error, preloadError.stackTrace),
        );
      }
      if (preloadError != null) {
        commonPrint.log(
          'preload failed alongside config apply: ${compactError(preloadError.error)}',
          logLevel: coreFailureLogLevel(preloadError.error),
        );
      }
      Error.throwWithStackTrace(applyError.error, applyError.stackTrace);
    }
  }

  /// The extension applies this when the system starts the tunnel with
  /// no app to apply it; credentials stay out, so the controller and
  /// the loopback login wait for the app.
  Future<void> saveApplyPayload({
    required ApplyProfile profile,
    required Map<String, String> selection,
    required CoreOptions options,
    required HostSettings host,
    required TailscaleInbound tailscaleInbound,
  }) async {
    if (!system.isIOS) {
      return;
    }
    try {
      final (kind, fields) = profile.source;
      final payload = {
        'source': {
          kind: {
            ...fields,
            'selection': selection,
            'options': coreOptionsArgOf(options).toJson(),
            'host': {
              'externalController': '',
              'secret': '',
              'externalControllerCors': host.externalControllerCors.toJson(),
              'hostCredential': '',
            },
            'tailscaleInbound': tailscaleInbound.toJson(),
          },
        },
      };
      final home = await appPath.coreHomeDirPath;
      final target = File(join(home, 'apply_payload.json'));
      final partial = File(join(home, 'apply_payload.json.tmp'));
      await partial.writeAsString(jsonEncode(payload), flush: true);
      await partial.rename(target.path);
    } catch (error) {
      debugPrint('failed to save iOS apply payload: $error');
    }
  }

  Future<int> updateConfig(ConfigPatch patch, {int? generation}) =>
      api.patchConfig(patch, generation: generation);

  Future<ProfilePreview> previewProfile(
    Recipe recipe, {
    bool document = false,
  }) => api.previewProfile(recipe, document: document);
}

final coreController = CoreController();
