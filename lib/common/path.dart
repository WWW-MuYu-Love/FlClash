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

const _iosLegacyMigrationMarker = '.ios-legacy-data-migrated';

/// One-time copy of the pre-extension support directory into the App
/// Group container. Profile files are the already-migrated signal, not
/// the database: a new build creates an empty one before this runs.
@visibleForTesting
Future<bool> migrateIOSLegacyData({
  required Directory legacy,
  required Directory shared,
}) async {
  if (legacy.path == shared.path) {
    return false;
  }
  final marker = File(join(shared.path, _iosLegacyMigrationMarker));
  if (await marker.exists()) {
    return false;
  }
  if (!await File(join(legacy.path, 'database.sqlite')).exists()) {
    return false;
  }
  await shared.create(recursive: true);
  if (await _hasProfileFiles(shared)) {
    await marker.writeAsString('');
    return false;
  }
  for (final name in const [
    'database.sqlite-wal',
    'database.sqlite-shm',
    'usage.sqlite-wal',
    'usage.sqlite-shm',
  ]) {
    if (!await File(join(legacy.path, name)).exists()) {
      final stale = File(join(shared.path, name));
      if (await stale.exists()) {
        await stale.delete();
      }
    }
  }
  // Profiles last, so an interrupted copy retries whole next launch.
  await _copyLegacyTree(legacy, shared, skipProfiles: true);
  await _copyLegacyTree(
    Directory(join(legacy.path, profilesDirectoryName)),
    Directory(join(shared.path, profilesDirectoryName)),
  );
  await marker.writeAsString('');
  return true;
}

Future<bool> _hasProfileFiles(Directory shared) async {
  final profiles = Directory(join(shared.path, profilesDirectoryName));
  if (!await profiles.exists()) {
    return false;
  }
  await for (final entity in profiles.list()) {
    if (entity is File && entity.path.endsWith('.yaml')) {
      return true;
    }
  }
  return false;
}

Future<void> _copyLegacyTree(
  Directory source,
  Directory target, {
  bool skipProfiles = false,
}) async {
  if (!await source.exists()) {
    return;
  }
  await target.create(recursive: true);
  await for (final entity in source.list()) {
    final name = basename(entity.path);
    if (skipProfiles &&
        const {
          profilesDirectoryName,
          coreTempDirectoryName,
          'restore',
          'FlClash.lock',
          'backup.zip',
          _iosLegacyMigrationMarker,
        }.contains(name)) {
      continue;
    }
    if (entity is File) {
      await entity.copy(join(target.path, name));
    } else if (entity is Directory) {
      await _copyLegacyTree(entity, Directory(join(target.path, name)));
    }
  }
}

class AppPath {
  static AppPath? _instance;
  late ResolveOnce<Directory> _dataDir;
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

  /// On iOS the Core runs in the tunnel extension, which can only read the
  /// App Group container, so the data directory — home, profiles and the
  /// rest — lives there; without a group path it falls back to the app's
  /// own support directory and the extension cannot see the profiles.
  static Future<Directory> _dataDirectory() async {
    if (system.isIOS) {
      final group = await appGroupDirectory();
      if (group != null && group.isNotEmpty) {
        final shared = Directory(group);
        try {
          await migrateIOSLegacyData(
            legacy: await supportDirectory(),
            shared: shared,
          );
        } catch (_) {
          // No marker written: the next launch retries the migration.
        }
        return shared;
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
    await Future.wait([_dataDir.value, _downloadDir.value, _tempDir.value]);
  }

  void _bind() {
    _dataDir = ResolveOnce(_dataDirectory);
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
    return join(await homeDirPath, coreTempDirectoryName, 'temp$uniqueId');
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
    final directory = await homeDirPath;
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
