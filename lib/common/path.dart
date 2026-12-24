import 'dart:async';
import 'dart:io';

import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/datetime.dart';
import 'package:fl_clash/common/future.dart';
import 'package:fl_clash/common/release_asset.dart';
import 'package:fl_clash/common/snowflake.dart';
import 'package:fl_clash/common/system.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

/// The folder inside the iOS App Group container the extension Core
/// calls home, as in the formal release: app data stays in the private
/// support directory and only what the Core reads is mirrored here.
const sharedFlClashDirectoryName = 'FlClash';

/// Mirrors the files the extension Core reads from the private [home]
/// into its [coreHome]: profiles (with their provider files), scripts,
/// MITM modules/resources/CA, rule-provider cache and geo data. The
/// database and settings never leave the private directory. Provider
/// caches the Core downloaded itself are kept; everything else follows
/// the private copy, deletions included.
@visibleForTesting
Future<void> syncIOSCoreFiles({
  required Directory home,
  required Directory coreHome,
  bool includeGeo = true,
}) async {
  if (home.path == coreHome.path) {
    return;
  }
  await coreHome.create(recursive: true);
  for (final name in const [
    profilesDirectoryName,
    'scripts',
    mitmDirectoryName,
  ]) {
    await _syncTree(
      Directory(join(home.path, name)),
      Directory(join(coreHome.path, name)),
      prune: true,
      keepCoreCache: name == profilesDirectoryName,
      // The CA and downloaded module resources live only in the Core
      // home; pruning them would delete the CA before every apply.
      keepNames: name == mitmDirectoryName
          ? const {'ca.crt', 'ca.key', 'resources'}
          : const {},
    );
  }
  if (includeGeo) {
    for (final name in const [MMDB, ASN, GEOSITE]) {
      final source = File(join(home.path, name));
      if (await source.exists()) {
        await _syncFile(source, File(join(coreHome.path, name)));
      }
    }
  }
}

Future<void> _syncTree(
  Directory source,
  Directory target, {
  required bool prune,
  bool keepCoreCache = false,
  Set<String> keepNames = const {},
}) async {
  if (!await source.exists()) {
    if (prune && await target.exists()) {
      if (keepNames.isEmpty) {
        await target.delete(recursive: true);
      } else {
        await for (final entity in target.list()) {
          if (!keepNames.contains(basename(entity.path))) {
            await entity.delete(recursive: entity is Directory);
          }
        }
      }
    }
    return;
  }
  await target.create(recursive: true);
  final entities = await source.list().toList();
  final names = {for (final entity in entities) basename(entity.path)};
  // Entries are independent; walking them one await at a time made
  // every launch pay the whole tree serially.
  await Future.wait([
    for (final entity in entities)
      () async {
        final name = basename(entity.path);
        if (keepNames.contains(name)) {
          // Core-owned (the MITM CA): seed it only when absent; a stale
          // private copy must never overwrite the installed Core CA.
          final keptTarget = File(join(target.path, name));
          if (entity is File && !await keptTarget.exists()) {
            await entity.copy(keptTarget.path);
          } else if (entity is Directory &&
              !await Directory(keptTarget.path).exists()) {
            await _syncTree(entity, Directory(keptTarget.path), prune: false);
          }
          return;
        }
        if (entity is File) {
          await _syncFile(entity, File(join(target.path, name)));
        } else if (entity is Directory) {
          await _syncTree(
            entity,
            Directory(join(target.path, name)),
            prune: prune && !(keepCoreCache && name == providersDirectoryName),
          );
        }
      }(),
  ]);
  if (!prune) {
    return;
  }
  await for (final entity in target.list()) {
    final name = basename(entity.path);
    if (names.contains(name)) {
      continue;
    }
    if (keepCoreCache && name == providersDirectoryName) {
      continue;
    }
    if (keepNames.contains(name)) {
      continue;
    }
    await entity.delete(recursive: entity is Directory);
  }
}

Future<void> _syncFile(File source, File target) async {
  var copy = !await target.exists();
  if (!copy) {
    final sourceStat = await source.stat();
    final targetStat = await target.stat();
    // Only a newer source wins: a size difference alone would let a
    // stale private copy overwrite what the Core just downloaded.
    copy = sourceStat.modified.isAfter(targetStat.modified);
  }
  if (copy) {
    await target.parent.create(recursive: true);
    await source.copy(target.path);
  }
}

class AppPath {
  static AppPath? _instance;
  late ResolveOnce<Directory> _dataDir;
  late ResolveOnce<Directory> _coreHomeDir;
  late ResolveOnce<Directory?> _downloadDir;
  late ResolveOnce<Directory> _tempDir;
  Completer<Directory> cacheDir = Completer();

  @visibleForTesting
  static Future<Directory> Function() supportDirectory =
      getApplicationSupportDirectory;

  @visibleForTesting
  static Future<String?> Function() appGroupDirectory = _appGroupDirectory;

  static Future<String?> _appGroupDirectory() async {
    try {
      return await const MethodChannel(
        '$packageName/service',
      ).invokeMethod<String>('appGroupPath');
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Where the Core calls home: on iOS the FlClash folder inside the
  /// App Group container, the only place the tunnel extension can read;
  /// everywhere else the app data directory itself. Without a group
  /// path it falls back to the data directory and the extension cannot
  /// see the profiles.
  static Future<Directory> _coreHomeDirectory() async {
    if (system.isIOS) {
      final group = await appGroupDirectory();
      if (group != null && group.isNotEmpty) {
        final coreHome = Directory(join(group, sharedFlClashDirectoryName));
        await coreHome.create(recursive: true);
        return coreHome;
      }
    }
    return supportDirectory();
  }

  @visibleForTesting
  static Future<Directory> Function() temporaryDirectory =
      getTemporaryDirectory;

  @visibleForTesting
  static Future<Directory> Function() cacheDirectory =
      getApplicationCacheDirectory;

  @visibleForTesting
  static Future<Directory?> Function() downloadDirectory =
      getDownloadsDirectory;

  AppPath._internal() {
    _bind();
  }

  @visibleForTesting
  Future<void> rebind() async {
    cacheDir = Completer();
    _bind();
    await Future.wait([
      _dataDir.value,
      _coreHomeDir.value,
      _downloadDir.value,
      _tempDir.value,
    ]);
  }

  void _bind() {
    _dataDir = ResolveOnce(supportDirectory);
    _coreHomeDir = ResolveOnce(_coreHomeDirectory);
    _downloadDir = ResolveOnce(downloadDirectory);
    _tempDir = ResolveOnce(temporaryDirectory);
    cacheDirectory().then(cacheDir.complete);
  }

  factory AppPath() {
    _instance ??= AppPath._internal();
    return _instance!;
  }

  String get executableExtension {
    return system.isWindows ? '.exe' : '';
  }

  String get executableDirPath {
    final currentExecutablePath = Platform.resolvedExecutable;
    return dirname(currentExecutablePath);
  }

  String get corePath {
    return join(executableDirPath, '$coreFileName$executableExtension');
  }

  String get helperPath {
    return join(executableDirPath, '$appHelperService$executableExtension');
  }

  Future<String> get downloadDirPath async {
    final directory = await _downloadDir.value;
    return directory?.path ?? await homeDirPath;
  }

  Future<String> get homeDirPath async {
    final directory = await _dataDir.value;
    return directory.path;
  }

  Future<String> get coreHomeDirPath async {
    final directory = await _coreHomeDir.value;
    return directory.path;
  }

  /// The same file as the Core sees it: a path inside the private data
  /// directory maps to its mirror in the Core home, anything else is
  /// handed over unchanged.
  Future<String> corePathFor(String path) async {
    if (!system.isIOS) {
      return path;
    }
    final home = await homeDirPath;
    if (!isWithin(home, path)) {
      return path;
    }
    return join(await coreHomeDirPath, relative(path, from: home));
  }

  Future<void>? _syncCoreFilesFlight;
  var _syncCoreFilesAgain = false;

  /// Mirrors what the extension Core reads into its home.
  Future<void> syncCoreFiles() {
    if (!system.isIOS) {
      return Future.value();
    }
    final flight = _syncCoreFilesFlight;
    if (flight != null) {
      _syncCoreFilesAgain = true;
      return flight;
    }
    return _syncCoreFilesFlight = () async {
      try {
        do {
          _syncCoreFilesAgain = false;
          await syncIOSCoreFiles(
            home: await _dataDir.value,
            coreHome: await _coreHomeDir.value,
          );
        } while (_syncCoreFilesAgain);
      } catch (error) {
        debugPrint('failed to sync iOS core files: $error');
      } finally {
        _syncCoreFilesFlight = null;
        _syncCoreFilesAgain = false;
      }
    }();
  }

  Future<String> get databasePath async {
    final mHomeDirPath = await homeDirPath;
    return join(mHomeDirPath, 'database.sqlite');
  }

  Future<String> get usageDatabasePath async {
    final mHomeDirPath = await homeDirPath;
    return join(mHomeDirPath, 'usage.sqlite');
  }

  Future<String> get tempFilePath async {
    final mTempDir = await _tempDir.value;
    return join(mTempDir.path, 'temp$uniqueId');
  }

  /// A file the Core is asked to read: an elevated Core reads only inside its
  /// home directory, so it cannot sit in the system temporary directory.
  Future<String> get coreTempFilePath async {
    return join(await coreHomeDirPath, coreTempDirectoryName, 'temp$uniqueId');
  }

  /// On Android the app's external downloads directory, the one the system
  /// download manager can write to.
  Future<String> get updateDirPath async {
    final directory = system.isAndroid
        ? await downloadDirPath
        : (await cacheDir.future).path;
    return join(directory, 'update');
  }

  Future<String> get lockFilePath async {
    final homeDirPath = await appPath.homeDirPath;
    return join(homeDirPath, 'FlClash.lock');
  }

  Future<String> get sharedPreferencesPath async {
    final directory = await _dataDir.value;
    return join(directory.path, 'shared_preferences.json');
  }

  Future<String> get profilesPath async {
    final directory = await _dataDir.value;
    return join(directory.path, profilesDirectoryName);
  }

  Future<String> getProfilePath(String fileName) async {
    return join(await profilesPath, '$fileName.yaml');
  }

  Future<String> get profileSourcesDirPath async {
    return join(await profilesPath, profileSourcesDirectoryName);
  }

  Future<String> getProfileSourcePath(String name) async {
    return join(await profileSourcesDirPath, '$name.yaml');
  }

  Future<String> get scriptsDirPath async {
    final path = await homeDirPath;
    return join(path, 'scripts');
  }

  Future<String> getScriptPath(String fileName) async {
    return scriptPathIn(await scriptsDirPath, fileName);
  }

  static String scriptPathIn(String scriptsDir, String fileName) {
    return join(scriptsDir, '$fileName.js');
  }

  Future<String> get mitmModulesDirPath async {
    return join(await homeDirPath, mitmDirectoryName, mitmModulesDirectoryName);
  }

  Future<String> get mitmResourcesDirPath async {
    return join(
      await homeDirPath,
      mitmDirectoryName,
      mitmResourcesDirectoryName,
    );
  }

  Future<String> get providerCacheRootPath async {
    // On iOS the Core downloads rule sets into its own home; keeping
    // the cache there makes the app read what the Core wrote instead
    // of a stale private mirror.
    final directory = system.isIOS ? await coreHomeDirPath : await homeDirPath;
    return join(directory, providersDirectoryName);
  }

  Future<String> get ruleProviderCacheDirPath async {
    return join(await providerCacheRootPath, rulesProviderDirectoryName);
  }

  Future<String> getProviderCachePath(String fileName) async {
    return join(await ruleProviderCacheDirPath, fileName);
  }

  Future<String> getProvidersRootPath() async {
    final directory = await profilesPath;
    return join(directory, providersDirectoryName);
  }

  /// Where the Core keeps the files of a profile's providers, one directory
  /// per [proxiesProviderDirectoryName] and [rulesProviderDirectoryName].
  Future<String> getProfileProvidersPath(int profileId) async {
    return join(await getProvidersRootPath(), profileId.toString());
  }

  Future<String> getProviderDirPath(int profileId, String type) async {
    return join(await getProfileProvidersPath(profileId), type);
  }

  Future<void> ensureProviderDirs(int profileId) async {
    for (final type in const [
      proxiesProviderDirectoryName,
      rulesProviderDirectoryName,
    ]) {
      final directory = Directory(await getProviderDirPath(profileId, type));
      if (await directory.exists()) {
        continue;
      }
      await directory.create(recursive: true);
    }
  }

  Future<String> get tempPath async {
    final directory = await _tempDir.value;
    return directory.path;
  }
}

final appPath = AppPath();

String getBackupFileName() {
  return '${appName}_backup_${DateTime.now().show}.zip';
}

String get logFileName {
  return '${appName}_${DateTime.now().show}.log';
}
