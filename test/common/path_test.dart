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

  group('iOS core file sync', () {
    late Directory home;
    late Directory coreHome;

    setUp(() {
      home = Directory(join(root.path, 'home'))..createSync();
      coreHome = Directory(join(root.path, 'core-home'))..createSync();
      File(join(home.path, 'database.sqlite')).writeAsStringSync('db');
      Directory(join(home.path, profilesDirectoryName)).createSync();
      File(
        join(home.path, profilesDirectoryName, '1.yaml'),
      ).writeAsStringSync('profile');
    });

    tearDown(() {
      for (final dir in [home, coreHome]) {
        if (dir.existsSync()) {
          dir.deleteSync(recursive: true);
        }
      }
    });

    test('mirrors profiles but never the database', () async {
      await syncIOSCoreFiles(home: home, coreHome: coreHome);

      expect(
        File(
          join(coreHome.path, profilesDirectoryName, '1.yaml'),
        ).readAsStringSync(),
        'profile',
      );
      expect(
        File(join(coreHome.path, 'database.sqlite')).existsSync(),
        isFalse,
      );
    });

    test('deletions follow, core provider cache stays', () async {
      await syncIOSCoreFiles(home: home, coreHome: coreHome);
      final cache = File(
        join(
          coreHome.path,
          profilesDirectoryName,
          providersDirectoryName,
          '1',
          'proxies',
          'cache.yaml',
        ),
      );
      await cache.parent.create(recursive: true);
      await cache.writeAsString('cache');
      File(join(home.path, profilesDirectoryName, '1.yaml')).deleteSync();

      await syncIOSCoreFiles(home: home, coreHome: coreHome);

      expect(
        File(
          join(coreHome.path, profilesDirectoryName, '1.yaml'),
        ).existsSync(),
        isFalse,
      );
      expect(cache.existsSync(), isTrue);
    });

    test('private MITM CA never overwrites the core CA', () async {
      final privateCa = File(join(home.path, mitmDirectoryName, 'ca.crt'));
      await privateCa.parent.create(recursive: true);
      await privateCa.writeAsString('stale');
      final coreCa = File(join(coreHome.path, mitmDirectoryName, 'ca.crt'));
      await coreCa.parent.create(recursive: true);
      await coreCa.writeAsString('core');

      await syncIOSCoreFiles(home: home, coreHome: coreHome);

      expect(coreCa.readAsStringSync(), 'core');
    });

    test('missing private MITM tree keeps the core CA', () async {
      final coreCa = File(join(coreHome.path, mitmDirectoryName, 'ca.crt'));
      await coreCa.parent.create(recursive: true);
      await coreCa.writeAsString('core');
      final stale = File(join(coreHome.path, mitmDirectoryName, 'stale.txt'));
      await stale.writeAsString('stale');

      await syncIOSCoreFiles(home: home, coreHome: coreHome);

      expect(coreCa.readAsStringSync(), 'core');
      expect(stale.existsSync(), isFalse);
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
