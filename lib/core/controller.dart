import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/api/channels/unix_socket_channel.dart';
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
  static Future<void>? _toolInit;

  /// iOS tool Core for validation/conversion with the VPN off;
  /// elsewhere the main session. Never applies a config.
  Future<CoreApi> get _tool async {
    if (!system.isIOS) {
      return api;
    }
    final tool = _toolApi ??= RpcCoreApi(
      CoreClient(
        UnixSocketFrameChannel(socketMethod: 'toolCoreSocket'),
        connectTimeout: const Duration(seconds: 30),
      ),
    );
    try {
      await (_toolInit ??= _initTool(tool));
    } catch (_) {
      _toolInit = null;
      rethrow;
    }
    return tool;
  }

  Future<void> _initTool(CoreApi tool) async {
    await prepareHome();
    final status = await tool.engineStatus();
    if (status.state != EngineState.created) {
      return;
    }
    // Own home: two Cores on one home fight over its stores.
    final coreHome = await appPath.coreHomeDirPath;
    final toolHome = Directory(join(coreHome, 'tool-home'));
    await toolHome.create(recursive: true);
    for (final name in [MMDB, GEOSITE, ASN]) {
      final source = File(join(coreHome, name));
      if (await source.exists()) {
        await source.copy(join(toolHome.path, name));
      }
    }
    await tool.init(home: toolHome.path);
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
      final plain = await (await _tool).decryptConfig(
        corePath,
        ageSecretKey,
      );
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
      await (await _tool).previewProfile(
        Recipe(source: path),
        document: true,
      );
      return null;
    } on CoreMethodException catch (error) {
      if (error.kind != 'rejected') rethrow;
      return error.message;
    }
  }

  /// The in-app Core the status card's play button drives on iOS:
  /// applies the current profile to the tool Core and opens its
  /// listeners, without touching the tunnel extension.
  Future<void> startAppCore({
    required Recipe recipe,
    required Map<String, String> selection,
    required CoreOptionsArg options,
  }) async {
    final tool = await _tool;
    await tool.applyConfig(
      profile: ComposeProfile(recipe),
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
  }

  Future<void> stopAppCore() async {
    await (await _tool).stopEngine();
  }

  /// Tool Core memory, or null while it has never started: reading
  /// it must not start the Core just to fill the memory card.
  Future<CoreMemoryStats?> appCoreMemoryStats() async {
    final tool = _toolApi;
    if (!system.isIOS || tool == null || _toolInit == null) {
      return null;
    }
    try {
      await _toolInit;
      return await tool.getMemoryStats();
    } catch (_) {
      return null;
    }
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
  }) async {
    await appPath.syncCoreFiles();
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
      await _saveApplyPayload(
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
        await _saveApplyPayload(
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
  Future<void> _saveApplyPayload({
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
