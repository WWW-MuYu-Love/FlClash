import 'dart:async';

import 'package:drift/native.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/external_controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/database/database.dart' as db;
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod/riverpod.dart';

class MockCoreHandlerInterface extends Mock implements CoreHandlerInterface {}

class _FakeExternalControllerClient extends ExternalControllerClient {
  _FakeExternalControllerClient(this.snapshot)
    : super(baseUri: Uri.parse('http://127.0.0.1:1'));

  final ExternalControllerSnapshot? snapshot;
  int fetchConnectionsCalls = 0;
  Completer<void>? fetchGate;

  @override
  Future<ExternalControllerSnapshot?> fetchConnections() async {
    fetchConnectionsCalls++;
    await fetchGate?.future;
    return snapshot;
  }
}

const runningVersion = '0.8.96';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockCoreHandlerInterface core;
  late db.Database testDatabase;

  setUpAll(() {
    core = MockCoreHandlerInterface();
    globalState.packageInfo = PackageInfo(
      appName: 'FlClash',
      packageName: 'com.follow.clash',
      version: runningVersion,
      buildNumber: '1',
    );
  });

  setUp(() {
    reset(core);
    testDatabase = db.Database(NativeDatabase.memory());
    db.database = testDatabase;
  });

  tearDown(() async {
    await testDatabase.close();
  });

  ProviderContainer buildContainer() {
    final container = ProviderContainer(
      overrides: [
        coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('CommonAction.updateMode', () {
    test('advances through every mode and wraps back to the first', () {
      final container = buildContainer();
      final action = container.read(commonActionProvider.notifier);
      container
          .read(patchClashConfigProvider.notifier)
          .update((state) => state.copyWith(mode: Mode.values.first));

      final seen = <Mode>[container.read(patchClashConfigProvider).mode];
      for (var i = 0; i < Mode.values.length; i++) {
        action.updateMode();
        seen.add(container.read(patchClashConfigProvider).mode);
      }

      expect(seen.sublist(0, Mode.values.length), Mode.values);
      expect(seen.last, Mode.values.first, reason: 'wraps after the last mode');
    });
  });

  group('CommonAction.updateSpeedStatistics', () {
    test('toggles the tray title flag both ways', () {
      final container = buildContainer();
      final action = container.read(commonActionProvider.notifier);
      final initial = container.read(appSettingProvider).showTrayTitle;

      action.updateSpeedStatistics();
      expect(container.read(appSettingProvider).showTrayTitle, !initial);

      action.updateSpeedStatistics();
      expect(container.read(appSettingProvider).showTrayTitle, initial);
    });
  });

  group('CommonAction.updateTraffic', () {
    test('records nothing and never asks the core when 9090 is gone', () async {
      final container = buildContainer();
      final before = container.read(totalTrafficProvider);

      await container.read(commonActionProvider.notifier).updateTraffic();

      expect(container.read(trafficsProvider).list, isEmpty);
      expect(container.read(totalTrafficProvider), before);
      verifyNever(() => core.getTraffic(any()));
      verifyNever(() => core.getTotalTraffic(any()));
      verifyNever(() => core.getTraffic(any()));
      verifyNever(() => core.getTotalTraffic(any()));
    });
  });

  group('CommonAction.updateTraffic via the external controller', () {
    const snapshot = ExternalControllerSnapshot(
      uploadTotal: 5000,
      downloadTotal: 9000,
      connections: [],
    );

    (ProviderContainer, _FakeExternalControllerClient) buildExternalContainer(
      ExternalControllerSnapshot? snapshot,
    ) {
      final client = _FakeExternalControllerClient(snapshot);
      final container = ProviderContainer(
        overrides: [
          coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
          externalControllerClientProvider.overrideWithValue(client),
        ],
      );
      addTearDown(container.dispose);
      return (container, client);
    }

    test('takes the totals from 9090 and never asks the core', () async {
      final (container, client) = buildExternalContainer(snapshot);
      when(
        () => core.getTraffic(any()),
      ).thenAnswer((_) async => const Traffic(up: 10, down: 20));
      when(
        () => core.getTotalTraffic(any()),
      ).thenAnswer((_) async => const Traffic(up: 100, down: 200));

      await container.read(commonActionProvider.notifier).updateTraffic();

      expect(
        container.read(totalTrafficProvider),
        const Traffic(up: 5000, down: 9000),
      );
      expect(client.fetchConnectionsCalls, 1);
      verifyNever(() => core.getTraffic(any()));
      verifyNever(() => core.getTotalTraffic(any()));
      verifyNever(() => core.getTraffic(any()));
      verifyNever(() => core.getTotalTraffic(any()));
    });

    test('records nothing when 9090 is unreachable', () async {
      final (container, client) = buildExternalContainer(null);
      final before = container.read(totalTrafficProvider);

      await container.read(commonActionProvider.notifier).updateTraffic();

      expect(container.read(trafficsProvider).list, isEmpty);
      expect(container.read(totalTrafficProvider), before);
      expect(client.fetchConnectionsCalls, 1);
      verifyNever(() => core.getTraffic(any()));
      verifyNever(() => core.getTotalTraffic(any()));
      verifyNever(() => core.getTraffic(any()));
      verifyNever(() => core.getTotalTraffic(any()));
    });

    test(
      'drops concurrent in-flight updates while one is in progress',
      () async {
        final (container, client) = buildExternalContainer(snapshot);
        final gate = client.fetchGate = Completer<void>();

        final first = container
            .read(commonActionProvider.notifier)
            .updateTraffic();
        final second = container
            .read(commonActionProvider.notifier)
            .updateTraffic();

        await expectLater(second, completes);
        gate.complete();
        await first;

        expect(client.fetchConnectionsCalls, 1);
      },
    );
  });

  group('CommonAction.updateTraffic without 9090', () {
    (ProviderContainer, _FakeExternalControllerClient) buildNoXpcContainer() {
      final client = _FakeExternalControllerClient(null);
      final container = ProviderContainer(
        overrides: [
          coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
          externalControllerClientProvider.overrideWithValue(client),
        ],
      );
      addTearDown(container.dispose);
      return (container, client);
    }

    test('never asks the core when 9090 is unreachable', () async {
      final (container, client) = buildNoXpcContainer();

      await container.read(commonActionProvider.notifier).updateTraffic();
      await container.read(commonActionProvider.notifier).updateTraffic();

      expect(client.fetchConnectionsCalls, 2);
      expect(
        container.read(totalTrafficProvider),
        const Traffic(up: 0, down: 0),
      );
      verifyNever(() => core.getTraffic(any()));
      verifyNever(() => core.getTotalTraffic(any()));
      verifyNever(() => core.getTraffic(any()));
      verifyNever(() => core.getTotalTraffic(any()));
    });
  });

  group('CommonAction.autoCheckUpdate', () {
    test('returns without a network call when the setting is off', () async {
      final container = buildContainer();
      container
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(autoCheckUpdate: false));

      await expectLater(
        container.read(commonActionProvider.notifier).autoCheckUpdate(),
        completion(isFalse),
      );
    });
  });
}
