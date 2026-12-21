import 'dart:io';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart';

import '../helpers/app_paths.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late Directory root;

  setUpAll(() async {
    root = Directory.systemTemp.createTempSync('path_test');
    await useAppPaths(root);
  });

  tearDownAll(() {
    if (root.existsSync()) {
      root.deleteSync(recursive: true);
    }
  });

  // The Core keeps a profile's provider files under `proxies` and `rules` of
  // the directory the recipe names, where ensureProviderDirs makes them.
  test('a recipe names the directory its provider files go under', () async {
    final recipe = await sourceRecipeOf(
      profileId: 7,
      type: ProfileType.url,
      trustInbounds: false,
      scriptId: null,
    );

    expect(recipe.source, await appPath.getProfilePath('7'));
    for (final type in const [
      proxiesProviderDirectoryName,
      rulesProviderDirectoryName,
    ]) {
      expect(
        join(recipe.providers!, type),
        await appPath.getProviderDirPath(7, type),
      );
    }
  });

  group('a source recipe', () {
    Future<Recipe> recipeOf(
      ProfileType type, {
      bool trustInbounds = false,
      int? scriptId,
    }) => sourceRecipeOf(
      profileId: 7,
      type: type,
      trustInbounds: trustInbounds,
      scriptId: scriptId,
    );

    test('holds a subscription to what an untrusted source may set', () async {
      final untrusted = await recipeOf(ProfileType.url);
      expect([untrusted.inbounds, untrusted.system], [false, false]);
      expect(untrusted.toJson()['source'], {
        'path': untrusted.source,
        'inbounds': false,
        'system': false,
      });

      final trusted = await recipeOf(ProfileType.url, trustInbounds: true);
      expect([trusted.inbounds, trusted.system], [true, false]);
    });

    test('trusts a file the user brought', () async {
      final file = await recipeOf(ProfileType.file);

      expect([file.inbounds, file.system], [true, true]);
      expect(file.toJson()['source'], {'path': file.source});
    });

    test('runs a bound script, and sends one whose file is gone', () async {
      final scripts = Directory(await appPath.scriptsDirPath)
        ..createSync(recursive: true);
      File(join(scripts.path, '3.js')).writeAsStringSync('const main = c => c');
      File(join(scripts.path, '4.js')).writeAsStringSync('');

      expect(
        (await recipeOf(ProfileType.url, scriptId: 3)).script,
        await appPath.getScriptPath('3'),
      );
      expect(
        (await recipeOf(ProfileType.url, scriptId: 5)).script,
        await appPath.getScriptPath('5'),
      );
      expect((await recipeOf(ProfileType.url, scriptId: 4)).script, isNull);
      expect((await recipeOf(ProfileType.url)).script, isNull);
    });
  });

  group('iOS legacy data migration', () {
    late Directory legacy;
    late Directory shared;

    setUp(() {
      legacy = Directory(join(root.path, 'legacy'))..createSync();
      shared = Directory(join(root.path, 'shared'))..createSync();
      File(join(legacy.path, 'database.sqlite')).writeAsStringSync('legacy');
      Directory(join(legacy.path, profilesDirectoryName)).createSync();
      File(
        join(legacy.path, profilesDirectoryName, '1.yaml'),
      ).writeAsStringSync('profile');
    });

    tearDown(() {
      for (final dir in [legacy, shared]) {
        if (dir.existsSync()) {
          dir.deleteSync(recursive: true);
        }
      }
    });

    test('copies legacy data over the empty database of a new build', () async {
      File(join(shared.path, 'database.sqlite')).writeAsStringSync('empty');
      File(join(shared.path, 'database.sqlite-wal')).writeAsStringSync('stale');

      expect(
        await migrateIOSLegacyData(legacy: legacy, shared: shared),
        isTrue,
      );
      expect(
        File(join(shared.path, 'database.sqlite')).readAsStringSync(),
        'legacy',
      );
      expect(
        File(join(shared.path, 'database.sqlite-wal')).existsSync(),
        isFalse,
      );
      expect(
        File(
          join(shared.path, profilesDirectoryName, '1.yaml'),
        ).readAsStringSync(),
        'profile',
      );
      // The marker keeps a later delete-everything from resurrecting it.
      Directory(
        join(shared.path, profilesDirectoryName),
      ).deleteSync(recursive: true);
      expect(
        await migrateIOSLegacyData(legacy: legacy, shared: shared),
        isFalse,
      );
      expect(
        Directory(join(shared.path, profilesDirectoryName)).existsSync(),
        isFalse,
      );
    });

    test('keeps profiles the new build already added', () async {
      Directory(join(shared.path, profilesDirectoryName)).createSync();
      File(
        join(shared.path, profilesDirectoryName, '2.yaml'),
      ).writeAsStringSync('new');
      File(join(shared.path, 'database.sqlite')).writeAsStringSync('new');

      expect(
        await migrateIOSLegacyData(legacy: legacy, shared: shared),
        isFalse,
      );
      expect(
        File(join(shared.path, 'database.sqlite')).readAsStringSync(),
        'new',
      );
    });

    test('does nothing without a legacy database', () async {
      File(join(legacy.path, 'database.sqlite')).deleteSync();

      expect(
        await migrateIOSLegacyData(legacy: legacy, shared: shared),
        isFalse,
      );
      expect(File(join(shared.path, 'database.sqlite')).existsSync(), isFalse);
    });
  });

  test('ensureProviderDirs creates both provider directories', () async {
    await appPath.ensureProviderDirs(9);

    for (final type in const [
      proxiesProviderDirectoryName,
      rulesProviderDirectoryName,
    ]) {
      expect(
        Directory(await appPath.getProviderDirPath(9, type)).existsSync(),
        isTrue,
      );
    }

    await expectLater(appPath.ensureProviderDirs(9), completes);
  });
}
