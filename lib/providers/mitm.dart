import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:collection/collection.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/mitm_body.dart';
import 'package:fl_clash/common/mitm_module.dart';
import 'package:fl_clash/common/mitm_protobuf.dart';
import 'package:fl_clash/common/mitm_trust.dart';
import 'package:fl_clash/core/external_controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart' show compute, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' show join;
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:rust_api/rust_api.dart' show transcodeCharset;

import 'app.dart';
import 'config.dart';
import 'core.dart';
import 'database.dart';
import 'state.dart';

part 'generated/mitm.g.dart';

const _exchangesRefreshInterval = Duration(seconds: 2);

/// Lowercases a connection host and strips a port, matching the core's
/// decrypted-hosts normalization.
String normalizeMitmHost(String host) {
  final trimmed = host.trim().toLowerCase();
  final port = trimmed.lastIndexOf(':');
  if (port < 0) {
    return trimmed;
  }
  return trimmed.substring(0, port);
}

/// A MITM read goes to the extension core over 9090 first. On iOS there
/// is no XPC fallback: a dead controller answers [empty] instead.
/// With the tunnel down there is no core holding captures, so the fallback
/// answers empty there.
Future<T> _readRoutedMitm<T>({
  required Future<T?> Function() fetchVia9090,
  required Future<T> Function() readCore,
  required T empty,
}) async {
  final via9090 = await fetchVia9090();
  if (via9090 != null) {
    return via9090;
  }
  if (system.isIOS) {
    return empty;
  }
  return readCore();
}

/// Raw body reads for exporters: the decoded body provider drops the raw bytes.
Future<MitmBody?> readRoutedMitmBody({
  required ExternalControllerClient client,
  required CoreHandlerInterface coreHandler,
  required int id,
  required bool response,
}) => _readRoutedMitm(
  fetchVia9090: () => client.fetchMitmBody(id, response: response),
  readCore: () => coreHandler.getMitmBody(id, response: response),
  empty: null,
);

@riverpod
Future<Set<String>> mitmDecryptedHosts(Ref ref) async {
  // No core, no decrypted hosts: never call into the core while it is down.
  if (ref.read(coreStatusProvider) != CoreStatus.connected) {
    return const {};
  }
  final hosts = await _readRoutedMitm(
    fetchVia9090: () =>
        externalControllerUp(
          tunnelUp: ref.read(runningVpnOptionsProvider)?.enable == true,
        )
        ? ref.read(externalControllerClientProvider).fetchMitmDecryptedHosts()
        : Future.value(null),
    readCore: () => ref.read(coreHandlerProvider).getMitmDecryptedHosts(),
    empty: const MitmDecryptedHosts(),
  );
  return {for (final host in hosts.hosts) normalizeMitmHost(host)};
}

@Riverpod(keepAlive: true)
class MitmCa extends _$MitmCa {
  @override
  Future<MitmCertificate?> build() {
    ref.watch(coreStatusProvider);
    return ref.read(coreHandlerProvider).getMitmCertificate();
  }

  Future<void> generate() async {
    final certificate = await ref
        .read(coreHandlerProvider)
        .generateMitmCertificate();
    if (!ref.mounted) {
      return;
    }
    state = AsyncData(certificate);
  }
}

@Riverpod(keepAlive: true)
MitmTrustStore? mitmTrustStore(Ref ref) => mitmTrustStoreForPlatform();

/// Whether this device trusts the CA. A check records the CA it found
/// trusted, which is the one the Core decrypts HTTPS with.
@Riverpod(keepAlive: true)
class MitmTrustState extends _$MitmTrustState {
  @override
  Future<MitmTrustCheck> build() async {
    return _check(await ref.watch(mitmCaProvider.future));
  }

  Future<MitmTrustCheck> _check(MitmCertificate? ca) async {
    final store = ref.read(mitmTrustStoreProvider);
    final MitmTrustCheck check;
    if (ca == null) {
      check = const MitmTrustCheck(MitmTrust.notGenerated);
    } else if (store == null) {
      check = const MitmTrustCheck(MitmTrust.notInstalled);
    } else {
      final core = ref.read(coreHandlerProvider);
      check = await store.check(
        ca,
        () => core.issueMitmCertificate(mitmCheckHost),
      );
    }
    if (ref.mounted) {
      _record(ca, check);
    }
    return check;
  }

  void _record(MitmCertificate? ca, MitmTrustCheck check) {
    final trusted = check.trust == MitmTrust.ready ? ca?.fingerprint : null;
    if (ref.read(patchClashConfigProvider).mitm.trustedFingerprint == trusted) {
      return;
    }
    ref
        .read(patchClashConfigProvider.notifier)
        .update(
          (state) => state.copyWith(
            mitm: state.mitm.copyWith(trustedFingerprint: trusted),
          ),
        );
  }

  Future<void>? _refreshing;

  /// Calls while a check runs share it, since each check runs the platform's
  /// trust tools.
  Future<void> refresh() {
    if (state.isLoading) {
      return future.then((_) {}, onError: (_) {});
    }
    return _refreshing ??= _refresh().whenComplete(() => _refreshing = null);
  }

  Future<void> _refresh() async {
    final next = await AsyncValue.guard(
      () async => _check(await ref.read(mitmCaProvider.future)),
    );
    if (ref.mounted) {
      state = next;
    }
  }

  Future<MitmInstallOutcome?> install() async {
    final ca = await ref.read(mitmCaProvider.future);
    final store = ref.read(mitmTrustStoreProvider);
    if (ca == null || store == null || ref.read(safeModeProvider)) {
      return null;
    }
    final MitmInstallOutcome outcome;
    try {
      outcome = await store.install(ca);
    } finally {
      if (store is AndroidMitmTrustStore && ref.mounted) {
        ref.invalidate(rootAccessProvider);
      }
    }
    if (outcome == MitmInstallOutcome.installed ||
        outcome == MitmInstallOutcome.untilReboot) {
      await refresh();
    }
    return outcome;
  }

  /// Opens the CA in Safari as a downloaded profile. iOS only.
  Future<MitmInstallOutcome?> installViaSafari() async {
    final ca = await ref.read(mitmCaProvider.future);
    final store = ref.read(mitmTrustStoreProvider);
    if (ca == null ||
        store is! IOSMitmTrustStore ||
        ref.read(safeModeProvider)) {
      return null;
    }
    return store.installViaSafari(ca);
  }

  /// False when the old CA is left in the trust store for the user to remove,
  /// as safe mode always leaves it.
  Future<bool> regenerate() async {
    final old = await ref.read(mitmCaProvider.future);
    final store = ref.read(mitmTrustStoreProvider);
    final trust = state.value?.trust;
    var removed = true;
    if (old != null &&
        store != null &&
        (trust == MitmTrust.ready || trust == MitmTrust.untrusted)) {
      try {
        removed = !ref.read(safeModeProvider) && await store.remove(old);
      } catch (error) {
        commonPrint.log(
          'Removing the old MITM certificate failed: ${compactError(error)}',
          logLevel: LogLevel.warning,
        );
        removed = false;
      }
      if (store is AndroidMitmTrustStore && ref.mounted) {
        ref.invalidate(rootAccessProvider);
      }
    }
    await ref.read(mitmCaProvider.notifier).generate();
    return removed;
  }

  /// Deletes the CA files from the app-private and App Group shared MITM
  /// folders, so the Core regenerates a fresh CA on its next start. Both
  /// copies go, or the startup sync copies the survivor back. The running
  /// cores still hold the old CA in memory until they restart. Returns
  /// false when a deletion fails.
  Future<bool> remove() async {
    final dirs = <Directory>[
      Directory(join(await appPath.homeDirPath, mitmDirectoryName)),
    ];
    final shared = await appPath.sharedIOSFlClashDirPath;
    if (shared != null) {
      dirs.add(Directory(join(shared, mitmDirectoryName)));
    }
    var removed = true;
    for (final dir in dirs) {
      for (final name in [
        mitmCaCertFileName,
        mitmCaKeyFileName,
        '$mitmCaCertFileName.bak',
        '$mitmCaKeyFileName.bak',
      ]) {
        try {
          final file = File(join(dir.path, name));
          if (await file.exists()) {
            await file.delete();
          }
        } catch (error) {
          commonPrint.log(
            'Removing the MITM CA file failed: ${compactError(error)}',
            logLevel: LogLevel.warning,
          );
          removed = false;
        }
      }
    }
    return removed;
  }
}

/// Fetched again while shown, until the connection has closed and none of its
/// requests is pending. Keyed by host: the capture store never sees the
/// tracker's ids.
@riverpod
Future<MitmExchangeList> mitmExchanges(Ref ref, String host) async {
  final running = ref.watch(isStartProvider);
  final list = await _readRoutedMitm(
    fetchVia9090: () => ref
        .read(externalControllerClientProvider)
        .fetchMitmExchangesByHost(host),
    readCore: () => ref.read(coreHandlerProvider).getMitmExchangesByHost(host),
    empty: const MitmExchangeList(),
  );
  final settled =
      list.closed && !list.exchanges.any((exchange) => exchange.pending);
  if (!settled && ref.mounted && (running || !system.isIOS)) {
    final timer = Timer(_exchangesRefreshInterval, ref.invalidateSelf);
    ref.onDispose(timer.cancel);
  }
  return list;
}

@riverpod
Future<MitmExchange?> mitmExchange(Ref ref, int id) async {
  final running = !system.isIOS || ref.read(isStartProvider);
  final exchange = await _readRoutedMitm(
    fetchVia9090: () =>
        ref.read(externalControllerClientProvider).fetchMitmExchange(id),
    readCore: () => ref.read(coreHandlerProvider).getMitmExchange(id),
    empty: null,
  );
  if (exchange != null && exchange.pending && running && ref.mounted) {
    final timer = Timer(_exchangesRefreshInterval, ref.invalidateSelf);
    ref.onDispose(timer.cancel);
  }
  return exchange;
}

@riverpod
Future<MitmBodyContent?> mitmBody(
  Ref ref,
  int id, {
  required bool response,
  required String contentType,
}) async {
  final MitmBody? body = await readRoutedMitmBody(
    client: ref.read(externalControllerClientProvider),
    coreHandler: ref.read(coreHandlerProvider),
    id: id,
    response: response,
  );
  if (body == null) {
    return null;
  }
  final content = await compute(readMitmBody, (
    body,
    contentType,
    grpcOverLimitNote: currentAppLocalizations.mitmGrpcOverLimit(
      mitmGrpcInflateLimit >> 20,
    ),
  ));
  if (content.charset.isEmpty) {
    return content;
  }
  final Uint8List? utf8Bytes;
  try {
    utf8Bytes = await mitmCharsetTranscoder(
      bytes: content.bytes,
      label: content.charset,
      lossy: content.truncated,
    );
  } catch (error) {
    commonPrint.log('Reading ${content.charset} failed: $error');
    return content;
  }
  if (utf8Bytes == null) {
    return content;
  }
  return compute(readMitmCharsetText, (content, utf8Bytes, contentType));
}

typedef MitmCharsetTranscoder =
    Future<Uint8List?> Function({
      required List<int> bytes,
      required String label,
      required bool lossy,
    });

@visibleForTesting
MitmCharsetTranscoder mitmCharsetTranscoder = transcodeCharset;

/// Whether the user was told, this run, what a copied or exported request
/// can carry.
@Riverpod(keepAlive: true)
class MitmExportWarned extends _$MitmExportWarned {
  @override
  bool build() => false;

  void accept() => state = true;
}

/// Why the Core skips each of the user's hostnames, by the line.
@riverpod
Future<Map<String, String>> mitmHostnameIssues(Ref ref) async {
  final hostname = ref.watch(
    patchClashConfigProvider.select((state) => state.mitm.hostname),
  );
  final issues = await _issuesOf(ref, MitmRules(hostname: hostname));
  return issues[MitmList.hostname] ?? const {};
}

Future<Map<MitmList, Map<String, String>>> _issuesOf(
  Ref ref,
  MitmRules mitm,
) async {
  final issues = await ref.read(coreHandlerProvider).validateMitm(mitm);
  return {
    for (final MapEntry(key: list, value: lines) in issues.entries)
      list: {
        for (final MapEntry(key: index, value: issue) in lines.entries)
          mitm.linesOf(list)[index]: issue,
      },
  };
}

typedef MitmModuleDetails = ({
  MitmModuleContent content,
  Map<MitmList, Map<String, String>> issues,
});

MitmModuleContent _parseModuleSource(MitmModuleSource source) =>
    parseMitmModule(
      source.content,
      values: source.arguments,
      resources: source.resources,
    );

/// Null while the module's content is not on disk.
@riverpod
Future<MitmModuleDetails?> mitmModuleDetails(Ref ref, int id) async {
  final module = ref.watch(
    mitmModulesProvider.select(
      (state) => state.value?.firstWhereOrNull((item) => item.id == id),
    ),
  );
  if (module == null) {
    return null;
  }
  final file = File(join(await appPath.mitmModulesDirPath, module.fileName));
  if (!await file.exists()) {
    return null;
  }
  final content = await compute(
    _parseModuleSource,
    MitmModuleSource(
      content: await file.readAsString(),
      arguments: module.arguments,
      resources: module.resources,
    ),
  );
  return (content: content, issues: await _issuesOf(ref, content.mitm));
}
