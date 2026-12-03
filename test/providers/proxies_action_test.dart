import 'dart:async';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/external_controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/database/database.dart' as db;
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/core.dart';
import 'package:fl_clash/providers/database.dart';
import 'package:fl_clash/providers/route_state.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart';
import 'package:riverpod/riverpod.dart';

import '../helpers/app_paths.dart';
import '../helpers/test_profiles.dart';

class MockCoreHandlerInterface extends Mock implements CoreHandlerInterface {}

class MockExternalControllerClient extends Mock
    implements ExternalControllerClient {}

/// Stubs a settled read to run its attempt once, as the real client does
/// once the controller has answered before.
void _stubFetchSettled<T>(MockExternalControllerClient client) {
  when(() => client.fetchSettled<T>(any(), any())).thenAnswer((
    invocation,
  ) async {
    final attempt = invocation.positionalArguments[1] as Future<T?> Function();
    return attempt();
  });
}

const _runningVpnOptions = VpnOptions(
  enable: true,
  port: 7890,
  ipv6: false,
  dnsHijacking: false,
  accessControlProps: AccessControlProps(),
  allowBypass: false,
  systemProxy: false,
  bypassDomain: [],
  stack: 'gvisor',
);

const _testUrl = 'http://delay.test';

Group _group(String name, List<Proxy> all) =>
    Group(type: GroupType.Selector, name: name, all: all);

const _proxy = Proxy(name: 'HK-01', type: 'ss');

Profile _selectedProfile(String proxyName) => Profile(
  id: 1,
  autoUpdateDuration: Duration.zero,
  selectedMap: {'Proxy': proxyName},
);

final _delayKey = delayTestKey(_testUrl, 'HK-01');

TestDelayParams _delayTest(String testUrl, [String? proxyName]) {
  var matcher = isA<TestDelayParams>().having(
    (params) => params.testUrl,
    'testUrl',
    testUrl,
  );
  if (proxyName != null) {
    matcher = matcher.having(
      (params) => params.proxyName,
      'proxyName',
      proxyName,
    );
  }
  return any(that: matcher);
}

ProviderContainer _delayContainer(ProviderContainer Function() build) {
  final container = build();
  container.read(patchClashConfigProvider.notifier).value =
      const PatchClashConfig(testUrl: _testUrl);
  return container;
}

ExternalProvider _provider(String name, {int count = 1}) => ExternalProvider(
  name: name,
  type: 'Proxy',
  count: count,
  vehicleType: 'HTTP',
  updateAt: DateTime.utc(2026),
);

ProxiesData _proxiesData() => ProxiesData(
  all: const ['Proxy', 'Direct'],
  proxies: Map<String, dynamic>.from({
    'Proxy': Map<String, dynamic>.from({
      'name': 'Proxy',
      'type': 'Selector',
      'now': 'HK-01',
      'all': ['HK-01'],
    }),
    'Direct': Map<String, dynamic>.from({'name': 'Direct', 'type': 'Direct'}),
    'HK-01': Map<String, dynamic>.from({'name': 'HK-01', 'type': 'ss'}),
  }),
);

ProxiesData _proxiesDataWithGlobal() => ProxiesData(
  all: const ['GLOBAL', 'Proxy'],
  proxies: Map<String, dynamic>.from({
    'GLOBAL': Map<String, dynamic>.from({
      'name': 'GLOBAL',
      'type': 'Selector',
      'now': 'HK-01',
      'all': ['HK-01'],
    }),
    'Proxy': Map<String, dynamic>.from({
      'name': 'Proxy',
      'type': 'Selector',
      'now': 'HK-01',
      'all': ['HK-01'],
    }),
    'HK-01': Map<String, dynamic>.from({'name': 'HK-01', 'type': 'ss'}),
  }),
);

Future<void> _waitFor(bool Function() condition) async {
  for (var i = 0; i < 50; i++) {
    if (condition()) return;
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }
  fail('condition was not met');
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late MockCoreHandlerInterface core;
  late Directory appDir;

  setUpAll(() async {
    registerFallbackValue(Duration.zero);
    registerFallbackValue(
      const ChangeProxyParams(groupName: 'G', proxyName: 'P'),
    );
    registerFallbackValue(
      const TestDelayParams(proxyName: 'P', testUrl: 'U', timeout: 0),
    );
    core = MockCoreHandlerInterface();
    loadAppLocalizations(const Locale('en'));
    appDir = Directory.systemTemp.createTempSync('proxies_action_test');
    await useAppPaths(appDir);
  });

  tearDownAll(() {
    try {
      appDir.deleteSync(recursive: true);
    } catch (_) {}
  });

  void writeProfileFile(String content) {
    final file = File(join(appDir.path, 'profiles', '1.yaml'));
    file.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  void deleteProfileFile() {
    final file = File(join(appDir.path, 'profiles', '1.yaml'));
    if (file.existsSync()) {
      file.deleteSync();
    }
  }

  void writeAppliedConfig(String content) {
    final file = File(join(appDir.path, 'config.yaml'));
    file.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  void writeScriptFile({required int id, required String content}) {
    final file = File(join(appDir.path, 'scripts', '$id.js'));
    file.createSync(recursive: true);
    file.writeAsStringSync(content);
  }

  setUp(() => reset(core));

  ProviderContainer buildContainer({
    Profile? profile,
    ExternalControllerClient? externalController,
    ClashConfig? clashConfig,
    SetupState? setupState,
  }) {
    final container = ProviderContainer(
      overrides: [
        coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
        profilesProvider.overrideWith(() => TestProfiles([?profile])),
        currentProfileIdProvider.overrideWithBuild((_, _) => profile?.id),
        if (externalController != null)
          externalControllerClientProvider.overrideWithValue(
            externalController,
          ),
        if (clashConfig != null)
          clashConfigProvider(1).overrideWith((ref) async => clashConfig),
        if (setupState != null)
          setupStateProvider(1).overrideWith((ref) async => setupState),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  ProviderContainer runningVpnContainer({
    Profile? profile,
    ExternalControllerClient? externalController,
    ClashConfig? clashConfig,
    SetupState? setupState,
  }) {
    final container = buildContainer(
      profile: profile,
      externalController: externalController,
      clashConfig: clashConfig,
      setupState: setupState,
    );
    container.read(initProvider.notifier).value = true;
    container.read(runTimeProvider.notifier).value = 1;
    container.read(runningVpnOptionsProvider.notifier).value =
        _runningVpnOptions;
    return container;
  }

  ProxiesAction actionOf(ProviderContainer container) =>
      container.read(proxiesActionProvider.notifier);

  /// A tunnel-up delay container whose 9090 answers nothing, so delay tests
  /// fall back to XPC.
  ProviderContainer delayContainerUp() {
    final externalController = MockExternalControllerClient();
    when(
      () => externalController.fetchDelay(
        proxyName: any(named: 'proxyName'),
        testUrl: any(named: 'testUrl'),
        timeout: any(named: 'timeout'),
      ),
    ).thenAnswer((_) async => null);
    return _delayContainer(
      () => runningVpnContainer(externalController: externalController),
    );
  }

  group('updateGroups', () {
    test('publishes the groups derived from core proxy data', () async {
      when(core.getProxies).thenAnswer(
        (_) async => ProxiesData(
          all: const ['Proxy', 'Direct'],
          proxies: Map<String, dynamic>.from({
            'Proxy': Map<String, dynamic>.from({
              'name': 'Proxy',
              'type': 'Selector',
              'now': 'HK-01',
              'all': ['HK-01'],
            }),
            'Direct': Map<String, dynamic>.from({
              'name': 'Direct',
              'type': 'Direct',
            }),
            'HK-01': Map<String, dynamic>.from({'name': 'HK-01', 'type': 'ss'}),
          }),
        ),
      );
      final container = buildContainer();

      await actionOf(container).updateGroups();

      final groups = container.read(groupsProvider);
      expect(groups.map((group) => group.name), ['Proxy']);
      expect(groups.single.all.map((proxy) => proxy.name), ['HK-01']);
    });

    test(
      'publishes the groups once a retry succeeds after core throws',
      () async {
        var attempt = 0;
        when(core.getProxies).thenAnswer((_) async {
          attempt++;
          if (attempt == 1) {
            throw StateError('core down');
          }
          return ProxiesData(
            all: const ['Proxy', 'Direct'],
            proxies: Map<String, dynamic>.from({
              'Proxy': Map<String, dynamic>.from({
                'name': 'Proxy',
                'type': 'Selector',
                'now': 'HK-01',
                'all': ['HK-01'],
              }),
              'Direct': Map<String, dynamic>.from({
                'name': 'Direct',
                'type': 'Direct',
              }),
              'HK-01': Map<String, dynamic>.from({
                'name': 'HK-01',
                'type': 'ss',
              }),
            }),
          );
        });
        final container = buildContainer();

        await actionOf(container).updateGroups();

        final groups = container.read(groupsProvider);
        expect(groups.map((group) => group.name), ['Proxy']);
        verify(core.getProxies).called(2);
      },
    );

    test(
      'clears the groups once retry is exhausted after core throws',
      () async {
        when(core.getProxies).thenThrow(StateError('core down'));
        final container = buildContainer();
        container.read(groupsProvider.notifier).value = [
          _group('Stale', const []),
        ];

        await actionOf(container).updateGroups();

        expect(container.read(groupsProvider), isEmpty);
        verify(core.getProxies).called(3);
      },
    );

    test('a core status change alone does not clear the groups', () {
      final container = buildContainer();
      actionOf(container);
      container.read(coreStatusProvider.notifier).value = CoreStatus.connected;
      container.read(groupsProvider.notifier).value = [
        _group('Stale', const []),
      ];

      container.read(coreStatusProvider.notifier).value =
          CoreStatus.disconnected;

      expect(container.read(groupsProvider).map((group) => group.name), [
        'Stale',
      ]);
    });

    test('reads the groups from 9090 when the tunnel is up', () async {
      final externalController = MockExternalControllerClient();
      _stubFetchSettled<ProxiesData>(externalController);
      when(
        () => externalController.fetchProxiesData(
          orderedGroupNames: any(named: 'orderedGroupNames'),
        ),
      ).thenAnswer((_) async => _proxiesData());
      final container = runningVpnContainer(
        externalController: externalController,
      );

      await actionOf(container).updateGroups();

      expect(container.read(groupsProvider).map((group) => group.name), [
        'Proxy',
      ]);
      expect(
        container.read(groupsProvider).single.all.map((proxy) => proxy.name),
        ['HK-01'],
      );
      verify(
        () => externalController.fetchProxiesData(
          orderedGroupNames: any(named: 'orderedGroupNames'),
        ),
      ).called(1);
      verifyNever(() => core.getProxies());
      final route = container.read(routeTrackerProvider);
      expect(route.live, isTrue);
      expect(route.synced, isTrue);
      expect(route.hostEpoch, 1);
    });

    test('passes the current group order to 9090', () async {
      final externalController = MockExternalControllerClient();
      _stubFetchSettled<ProxiesData>(externalController);
      List<String>? ordered;
      when(
        () => externalController.fetchProxiesData(
          orderedGroupNames: any(named: 'orderedGroupNames'),
        ),
      ).thenAnswer((invocation) async {
        ordered =
            invocation.namedArguments[#orderedGroupNames] as List<String>?;
        return _proxiesData();
      });
      final container = runningVpnContainer(
        externalController: externalController,
      );
      container.read(groupsProvider.notifier).value = [
        _group('Proxy', const []),
        _group('Auto', const []),
      ];

      await actionOf(container).updateGroups();

      expect(ordered, ['Proxy', 'Auto']);
    });

    test('configGroupOrder returns the profile file order', () async {
      writeProfileFile('''
proxy-groups:
  - name: Zebra
    type: select
    proxies: [HK-01]
  - name: Apple
    type: select
    proxies: [HK-01]
''');
      final container = buildContainer(profile: _selectedProfile('HK-01'));

      expect(await actionOf(container).configGroupOrder(), ['Zebra', 'Apple']);
    });

    test('configGroupOrder reads the file again after it changes', () async {
      writeProfileFile('''
proxy-groups:
  - name: Zebra
    type: select
    proxies: [HK-01]
  - name: Apple
    type: select
    proxies: [HK-01]
''');
      final container = buildContainer(profile: _selectedProfile('HK-01'));
      final action = actionOf(container);

      expect(await action.configGroupOrder(), ['Zebra', 'Apple']);

      writeProfileFile('''
proxy-groups:
  - name: Apple
    type: select
    proxies: [HK-01]
  - name: Zebra
    type: select
    proxies: [HK-01]
  - name: Mango
    type: select
    proxies: [HK-01]
''');

      expect(await action.configGroupOrder(), ['Apple', 'Zebra', 'Mango']);
    });

    test('groupOrderForLoad ignores a stale published order on iOS', () async {
      writeProfileFile('''
proxy-groups:
  - name: Zebra
    type: select
    proxies: [HK-01]
  - name: Apple
    type: select
    proxies: [HK-01]
''');
      final container = buildContainer(profile: _selectedProfile('HK-01'));
      container.read(groupsProvider.notifier).value = [
        _group('Apple', const []),
        _group('Zebra', const []),
      ];

      expect(await actionOf(container).groupOrderForLoad(isIOS: true), [
        'Zebra',
        'Apple',
      ]);
      expect(await actionOf(container).groupOrderForLoad(isIOS: false), [
        'Apple',
        'Zebra',
      ]);
    });

    test('configGroupOrder falls back to the stored order', () async {
      deleteProfileFile();
      const profile = Profile(
        id: 1,
        autoUpdateDuration: Duration.zero,
        type: ProfileType.custom,
      );
      final container = buildContainer(
        profile: profile,
        setupState: const SetupState(
          profileId: 1,
          profileLastUpdateDate: null,
          profileType: ProfileType.custom,
          rules: [],
          proxyGroups: [
            ProxyGroup(id: 1, name: 'Zebra', type: GroupType.Selector),
            ProxyGroup(id: 2, name: 'Apple', type: GroupType.Selector),
          ],
          addedRules: [],
          script: null,
          overrides: ProfileOverrides(),
        ),
      );

      expect(await actionOf(container).configGroupOrder(), ['Zebra', 'Apple']);
    });

    test(
      'configGroupOrder reads the applied config order for a script',
      () async {
        writeProfileFile('''
proxies:
  - name: HK-01
    type: ss
    server: example.com
    port: 8388
    cipher: aes-128-gcm
    password: pass
''');
        writeAppliedConfig('''
proxy-groups:
  - name: Mango
    type: select
    proxies: [HK-01]
  - name: Zebra
    type: select
    proxies: [HK-01]
''');
        writeScriptFile(id: 2, content: 'module.exports = {}');
        final container = buildContainer(
          profile: _selectedProfile('HK-01'),
          setupState: SetupState(
            profileId: 1,
            profileLastUpdateDate: null,
            profileType: ProfileType.url,
            rules: [],
            proxyGroups: [],
            addedRules: [],
            script: Script(
              id: 2,
              label: 'Script',
              lastUpdateTime: DateTime(2026),
            ),
            overrides: const ProfileOverrides(),
          ),
        );

        expect(await actionOf(container).configGroupOrder(), [
          'Mango',
          'Zebra',
        ]);
      },
    );

    test(
      'configGroupOrder ignores a stale applied config without a script',
      () async {
        writeProfileFile('''
proxy-groups:
  - name: Zebra
    type: select
    proxies: [HK-01]
  - name: Apple
    type: select
    proxies: [HK-01]
''');
        writeAppliedConfig('''
proxy-groups:
  - name: Mango
    type: select
    proxies: [HK-01]
''');
        final container = buildContainer(
          profile: _selectedProfile('HK-01'),
          setupState: const SetupState(
            profileId: 1,
            profileLastUpdateDate: null,
            profileType: ProfileType.url,
            rules: [],
            proxyGroups: [],
            addedRules: [],
            script: null,
            overrides: ProfileOverrides(),
          ),
        );

        expect(await actionOf(container).configGroupOrder(), [
          'Zebra',
          'Apple',
        ]);
      },
    );

    test('configGroupOrder returns null without a current profile', () async {
      final container = buildContainer();

      expect(await actionOf(container).configGroupOrder(), isNull);
    });

    test('passes no order to 9090 on the first read off iOS', () async {
      final externalController = MockExternalControllerClient();
      _stubFetchSettled<ProxiesData>(externalController);
      List<String>? ordered;
      when(
        () => externalController.fetchProxiesData(
          orderedGroupNames: any(named: 'orderedGroupNames'),
        ),
      ).thenAnswer((invocation) async {
        ordered =
            invocation.namedArguments[#orderedGroupNames] as List<String>?;
        return _proxiesData();
      });
      final container = runningVpnContainer(
        profile: _selectedProfile('HK-01'),
        externalController: externalController,
        clashConfig: const ClashConfig(
          proxyGroups: [
            ProxyGroup(id: 1, name: 'Zebra', type: GroupType.Selector),
          ],
        ),
      );

      await actionOf(container).updateGroups();

      expect(ordered, isNull);
    });

    test('clearGroupsOnProfileSwitch drops the groups on iOS only', () {
      final container = buildContainer();
      container.read(groupsProvider.notifier).value = [
        _group('Stale', const []),
      ];

      actionOf(container).clearGroupsOnProfileSwitch(isIOS: false);

      expect(container.read(groupsProvider).map((group) => group.name), [
        'Stale',
      ]);
      actionOf(container).clearGroupsOnProfileSwitch(isIOS: true);

      expect(container.read(groupsProvider), isEmpty);
    });

    test('hides GLOBAL outside global mode and shows it again', () async {
      final externalController = MockExternalControllerClient();
      _stubFetchSettled<ProxiesData>(externalController);
      when(
        () => externalController.fetchProxiesData(
          orderedGroupNames: any(named: 'orderedGroupNames'),
        ),
      ).thenAnswer((_) async => _proxiesDataWithGlobal());
      final container = runningVpnContainer(
        externalController: externalController,
      );
      container.read(patchClashConfigProvider.notifier).value =
          const PatchClashConfig(testUrl: _testUrl, mode: Mode.global);

      await actionOf(container).updateGroups();

      expect(container.read(groupsProvider).map((group) => group.name), [
        'GLOBAL',
        'Proxy',
      ]);
      container.read(patchClashConfigProvider.notifier).value =
          const PatchClashConfig(testUrl: _testUrl, mode: Mode.rule);
      debouncer.flush(FunctionTag.updateGroups);
      await _waitFor(
        () => !container
            .read(groupsProvider)
            .any((group) => group.name == 'GLOBAL'),
      );

      expect(container.read(groupsProvider).map((group) => group.name), [
        'Proxy',
      ]);
      verify(
        () => externalController.fetchProxiesData(
          orderedGroupNames: any(named: 'orderedGroupNames'),
        ),
      ).called(2);
      debouncer.cancel(FunctionTag.updateGroups);
    });

    test('an empty 9090 answer settles the read without retrying', () async {
      final externalController = MockExternalControllerClient();
      _stubFetchSettled<ProxiesData>(externalController);
      when(
        () => externalController.fetchProxiesData(
          orderedGroupNames: any(named: 'orderedGroupNames'),
        ),
      ).thenAnswer((_) async => const ProxiesData(all: [], proxies: {}));
      final container = runningVpnContainer(
        externalController: externalController,
      );
      container.read(groupsProvider.notifier).value = [
        _group('Stale', const []),
      ];

      await actionOf(container).updateGroups();

      expect(container.read(groupsProvider), isEmpty);
      verify(
        () => externalController.fetchProxiesData(
          orderedGroupNames: any(named: 'orderedGroupNames'),
        ),
      ).called(1);
      verifyNever(() => core.getProxies());
      expect(container.read(routeTrackerProvider).live, isTrue);
      debouncer.cancel(FunctionTag.updateGroups);
    });

    test('falls back to XPC when 9090 answers nothing', () async {
      final externalController = MockExternalControllerClient();
      _stubFetchSettled<ProxiesData>(externalController);
      when(
        () => externalController.fetchProxiesData(
          orderedGroupNames: any(named: 'orderedGroupNames'),
        ),
      ).thenAnswer((_) async => null);
      when(core.getProxies).thenAnswer((_) async => _proxiesData());
      final container = runningVpnContainer(
        externalController: externalController,
      );

      await actionOf(container).updateGroups();

      expect(container.read(groupsProvider).map((group) => group.name), [
        'Proxy',
      ]);
      verify(
        () => externalController.fetchProxiesData(
          orderedGroupNames: any(named: 'orderedGroupNames'),
        ),
      ).called(1);
      verify(core.getProxies).called(1);
      expect(container.read(routeTrackerProvider).live, isFalse);
    });
  });

  group('route-live recovery', () {
    test(
      'a live route re-fetches the groups and rules that failed while it was down',
      () async {
        final rules = RuleTable.of(const [(type: 'MATCH', payload: '')]);
        var ruleCalls = 0;
        when(core.getRules).thenAnswer((_) async {
          ruleCalls++;
          if (ruleCalls == 1) {
            throw const CoreMethodException(
              code: 'empty_response',
              message: 'empty network extension response',
            );
          }
          return rules;
        });
        when(core.getProxies).thenAnswer(
          (_) async => ProxiesData(
            all: const ['Proxy', 'Direct'],
            proxies: Map<String, dynamic>.from({
              'Proxy': Map<String, dynamic>.from({
                'name': 'Proxy',
                'type': 'Selector',
                'now': 'HK-01',
                'all': ['HK-01'],
              }),
              'Direct': Map<String, dynamic>.from({
                'name': 'Direct',
                'type': 'Direct',
              }),
              'HK-01': Map<String, dynamic>.from({
                'name': 'HK-01',
                'type': 'ss',
              }),
            }),
          ),
        );
        final container = buildContainer();
        container.listen(activeRulesProvider, (_, _) {}, onError: (_, _) {});
        actionOf(container);

        await expectLater(
          container.read(activeRulesProvider.future),
          throwsA(isA<CoreMethodException>()),
        );
        expect(container.read(groupsProvider), isEmpty);

        container
            .read(routeTrackerProvider.notifier)
            .applySnapshot(const RouteSnapshot(coreEpoch: 1, routeVersion: 1));

        expect(await container.read(activeRulesProvider.future), rules);
        expect(ruleCalls, 2);
        await Future<void>.delayed(const Duration(milliseconds: 800));
        expect(container.read(groupsProvider).map((group) => group.name), [
          'Proxy',
        ]);
      },
    );
  });

  group('changeProxy', () {
    setUp(() {
      when(
        () => core.changeProxy(any()),
      ).thenAnswer((_) async => const ChangeProxyResult(changed: true));
      when(core.closeConnections).thenAnswer((_) async => true);
      when(core.resetConnections).thenAnswer((_) async => true);
    });

    test('closes connections when enabled', () async {
      final externalController = MockExternalControllerClient();
      when(
        () => externalController.fetchResetResolver(),
      ).thenAnswer((_) async => false);
      when(
        () => externalController.selectProxy(any(), any()),
      ).thenAnswer((_) async => true);
      when(
        () => externalController.closeConnections(),
      ).thenAnswer((_) async => true);
      final container = runningVpnContainer(
        externalController: externalController,
      );
      container.read(appSettingProvider.notifier).value = const AppSettingProps(
        closeConnections: true,
      );

      await actionOf(
        container,
      ).changeProxy(groupName: 'Proxy', proxyName: 'HK-01');

      verify(() => externalController.closeConnections()).called(1);
      verifyNever(core.resetConnections);
      verifyNever(() => core.changeProxy(any()));
    });

    test('resets connections instead when the setting is off', () async {
      final externalController = MockExternalControllerClient();
      when(
        () => externalController.fetchResetResolver(),
      ).thenAnswer((_) async => false);
      when(
        () => externalController.selectProxy(any(), any()),
      ).thenAnswer((_) async => true);
      final container = runningVpnContainer(
        externalController: externalController,
      );
      container.read(appSettingProvider.notifier).value = const AppSettingProps(
        closeConnections: false,
      );

      await actionOf(
        container,
      ).changeProxy(groupName: 'Proxy', proxyName: 'HK-01');

      verify(core.resetConnections).called(1);
      verifyNever(() => externalController.closeConnections());
    });

    test('resets the resolver over 9090 when the setting is off', () async {
      final externalController = MockExternalControllerClient();
      when(
        () => externalController.fetchResetResolver(),
      ).thenAnswer((_) async => false);
      when(
        () => externalController.selectProxy(any(), any()),
      ).thenAnswer((_) async => true);
      when(
        () => externalController.fetchResetResolver(),
      ).thenAnswer((_) async => true);
      final container = runningVpnContainer(
        externalController: externalController,
      );
      container.read(appSettingProvider.notifier).value = const AppSettingProps(
        closeConnections: false,
      );

      await actionOf(
        container,
      ).changeProxy(groupName: 'Proxy', proxyName: 'HK-01');

      verify(() => externalController.fetchResetResolver()).called(1);
      verifyNever(core.resetConnections);
    });

    test('a failing connection reset does not fail the switch', () async {
      final externalController = MockExternalControllerClient();
      when(
        () => externalController.fetchResetResolver(),
      ).thenAnswer((_) async => false);
      when(
        () => externalController.selectProxy(any(), any()),
      ).thenAnswer((_) async => true);
      when(core.resetConnections).thenThrow(
        const CoreMethodException(
          code: 'transport_disconnected',
          message: 'Core RPC client is closed',
        ),
      );
      final container = runningVpnContainer(
        profile: _selectedProfile('HK-00'),
        externalController: externalController,
      );
      container.read(appSettingProvider.notifier).value = const AppSettingProps(
        closeConnections: false,
      );

      await actionOf(
        container,
      ).changeProxy(groupName: 'Proxy', proxyName: 'HK-01');

      verify(core.resetConnections).called(1);
      expect(container.read(currentProfileProvider)?.selectedMap, {
        'Proxy': 'HK-01',
      });
      expect(container.read(routeTrackerProvider).picks, 1);
    });

    test('skips the connection reset when the switch itself fails', () async {
      final externalController = MockExternalControllerClient();
      when(
        () => externalController.selectProxy(any(), any()),
      ).thenAnswer((_) async => false);
      when(() => core.changeProxy(any())).thenThrow(StateError('core down'));
      final container = runningVpnContainer(
        externalController: externalController,
      );

      await actionOf(
        container,
      ).changeProxy(groupName: 'Proxy', proxyName: 'HK-01');

      verifyNever(core.closeConnections);
      verifyNever(core.resetConnections);
    });

    test(
      'skips the connection reset when the Core reports no change',
      () async {
        final externalController = MockExternalControllerClient();
        when(
          () => externalController.selectProxy(any(), any()),
        ).thenAnswer((_) async => false);
        when(
          () => core.changeProxy(any()),
        ).thenAnswer((_) async => const ChangeProxyResult(changed: false));
        final container = runningVpnContainer(
          externalController: externalController,
        );

        await actionOf(
          container,
        ).changeProxy(groupName: 'Proxy', proxyName: 'HK-01');

        verifyNever(core.closeConnections);
        verifyNever(core.resetConnections);
        expect(container.read(routeTrackerProvider).picks, 0);
      },
    );

    test('rolls the selection back when the Core answers a message', () async {
      final externalController = MockExternalControllerClient();
      when(
        () => externalController.selectProxy(any(), any()),
      ).thenAnswer((_) async => false);
      when(() => core.changeProxy(any())).thenAnswer(
        (_) async => const ChangeProxyResult(message: 'proxy not exist'),
      );
      final container = runningVpnContainer(
        profile: _selectedProfile('HK-00'),
        externalController: externalController,
      );

      await actionOf(
        container,
      ).changeProxy(groupName: 'Proxy', proxyName: 'HK-01');

      verifyNever(core.closeConnections);
      expect(container.read(currentProfileProvider)?.selectedMap, {
        'Proxy': 'HK-00',
      });
    });

    test(
      'commits the selection without a core when the tunnel is down',
      () async {
        final container = buildContainer(profile: _selectedProfile('HK-00'));

        await actionOf(
          container,
        ).changeProxy(groupName: 'Proxy', proxyName: 'HK-01');

        expect(container.read(currentProfileProvider)?.selectedMap, {
          'Proxy': 'HK-01',
        });
        verifyNever(() => core.changeProxy(any()));
      },
    );

    test('falls back to XPC when 9090 does not apply it', () async {
      final externalController = MockExternalControllerClient();
      when(
        () => externalController.selectProxy(any(), any()),
      ).thenAnswer((_) async => false);
      final container = runningVpnContainer(
        profile: _selectedProfile('HK-00'),
        externalController: externalController,
      );

      await actionOf(
        container,
      ).changeProxy(groupName: 'Proxy', proxyName: 'HK-01');

      expect(container.read(currentProfileProvider)?.selectedMap, {
        'Proxy': 'HK-01',
      });
      verify(() => core.changeProxy(any())).called(1);
      verify(() => externalController.selectProxy(any(), any())).called(1);
    });

    test(
      'applies the selection through 9090 and never asks the core',
      () async {
        final externalController = MockExternalControllerClient();
        when(
          () => externalController.selectProxy(any(), any()),
        ).thenAnswer((_) async => true);
        final container = runningVpnContainer(
          profile: _selectedProfile('HK-00'),
          externalController: externalController,
        );

        await actionOf(
          container,
        ).changeProxy(groupName: 'Proxy', proxyName: 'HK-01');

        expect(container.read(currentProfileProvider)?.selectedMap, {
          'Proxy': 'HK-01',
        });
        verifyNever(() => core.changeProxy(any()));
      },
    );

    test('rolls the selection back when 9090 and XPC both fail', () async {
      final externalController = MockExternalControllerClient();
      when(
        () => externalController.selectProxy(any(), any()),
      ).thenAnswer((_) async => false);
      when(() => core.changeProxy(any())).thenThrow(StateError('core down'));
      final container = runningVpnContainer(
        profile: _selectedProfile('HK-00'),
        externalController: externalController,
      );

      await actionOf(
        container,
      ).changeProxy(groupName: 'Proxy', proxyName: 'HK-01');

      expect(container.read(currentProfileProvider)?.selectedMap, {
        'Proxy': 'HK-00',
      });
      // The switch failed outright, so no sync retry follows.
      verify(() => externalController.selectProxy(any(), any())).called(1);
    });

    test(
      'rolls back to the last selection the Core applied, not the last tap',
      () async {
        final externalController = MockExternalControllerClient();
        when(
          () => externalController.selectProxy(any(), any()),
        ).thenAnswer((_) async => false);
        when(() => core.changeProxy(any())).thenThrow(StateError('core down'));
        final container = runningVpnContainer(
          profile: _selectedProfile('HK-00'),
          externalController: externalController,
        );
        final action = actionOf(container);

        action.changeProxyDebounce('Proxy', 'HK-01');
        action.changeProxyDebounce('Proxy', 'HK-02');
        expect(container.read(currentProfileProvider)?.selectedMap, {
          'Proxy': 'HK-02',
        });

        await action.changeProxy(groupName: 'Proxy', proxyName: 'HK-02');

        expect(container.read(currentProfileProvider)?.selectedMap, {
          'Proxy': 'HK-00',
        });
        debouncer.cancel((FunctionTag.changeProxy, 'Proxy'));
      },
    );
  });

  group('proxyDelayTest', () {
    test('marks the node pending while it runs, then records it', () async {
      late ProviderContainer container;
      final observed = <bool>[];
      when(() => core.testDelay(_delayTest(_testUrl, 'HK-01'))).thenAnswer((
        _,
      ) async {
        observed.add(
          container.read(pendingDelayTestsProvider).containsKey(_delayKey),
        );
        return const Delay(name: 'HK-01', url: _testUrl, value: 128);
      });
      container = delayContainerUp();

      await actionOf(container).proxyDelayTest(_proxy);

      expect(observed, [true]);
      expect(container.read(delayDataSourceProvider)[_testUrl]?['HK-01'], 128);
      expect(container.read(pendingDelayTestsProvider), isEmpty);
    });

    test('keeps the last measurement when the Core does not answer', () async {
      when(
        () => core.testDelay(_delayTest(_testUrl, 'HK-01')),
      ).thenThrow(TimeoutException('no answer'));
      final container = delayContainerUp();
      container
          .read(delayDataSourceProvider.notifier)
          .setDelay(const Delay(name: 'HK-01', url: _testUrl, value: 42));

      await actionOf(container).proxyDelayTest(_proxy);

      expect(container.read(delayDataSourceProvider)[_testUrl]?['HK-01'], 42);
      expect(container.read(pendingDelayTestsProvider), isEmpty);
    });

    test('falls back to untested when a throwing call had no value', () async {
      when(
        () => core.testDelay(_delayTest(_testUrl, 'HK-01')),
      ).thenThrow(StateError('channel is gone'));
      final container = delayContainerUp();

      await actionOf(container).proxyDelayTest(_proxy);

      expect(container.read(delayDataSourceProvider)[_testUrl]?['HK-01'], null);
      expect(container.read(pendingDelayTestsProvider), isEmpty);
    });

    test('does nothing when the resolved proxy name is empty', () async {
      final container = buildContainer();

      await actionOf(container).proxyDelayTest(const Proxy(name: '', type: ''));

      expect(container.read(delayDataSourceProvider), isEmpty);
      expect(container.read(pendingDelayTestsProvider), isEmpty);
      verifyNever(() => core.testDelay(any()));
    });
  });

  group('delayTest', () {
    test('measures every proxy and bumps the sort counter', () async {
      when(() => core.testDelay(_delayTest(_testUrl))).thenAnswer(
        (invocation) async => Delay(
          name:
              (invocation.positionalArguments[0] as TestDelayParams).proxyName,
          url: _testUrl,
          value: 10,
        ),
      );
      final container = delayContainerUp();
      final before = container.read(sortNumProvider);

      await actionOf(
        container,
      ).delayTest(const [_proxy, Proxy(name: 'HK-02', type: 'ss')]);

      final delays = container.read(delayDataSourceProvider)[_testUrl];
      expect(delays?['HK-01'], 10);
      expect(delays?['HK-02'], 10);
      expect(container.read(sortNumProvider), before + 1);
      expect(container.read(pendingDelayTestsProvider), isEmpty);
    });

    test('lands a run of quick results in batches, not one per node', () async {
      when(() => core.testDelay(_delayTest(_testUrl))).thenAnswer(
        (invocation) async => Delay(
          name:
              (invocation.positionalArguments[0] as TestDelayParams).proxyName,
          url: _testUrl,
          value: 10,
        ),
      );
      final container = delayContainerUp();
      var delayChanges = 0;
      var pendingChanges = 0;
      container.listen(delayDataSourceProvider, (_, _) => delayChanges++);
      container.listen(pendingDelayTestsProvider, (_, _) => pendingChanges++);
      final proxies = List.generate(
        1000,
        (index) => Proxy(name: 'HK-$index', type: 'ss'),
      );

      await actionOf(container).delayTest(proxies);

      expect(
        container.read(delayDataSourceProvider)[_testUrl],
        hasLength(1000),
      );
      expect(container.read(pendingDelayTestsProvider), isEmpty);
      expect(delayChanges, 1);
      expect(pendingChanges, lessThanOrEqualTo(2));
    });

    test(
      'marks only nodes the pool runs as running, the rest queued',
      () async {
        final answers = <String, Completer<Delay>>{};
        when(() => core.testDelay(_delayTest(_testUrl))).thenAnswer(
          (invocation) => answers
              .putIfAbsent(
                (invocation.positionalArguments[0] as TestDelayParams)
                    .proxyName,
                Completer<Delay>.new,
              )
              .future,
        );
        final container = delayContainerUp();
        final proxies = List.generate(
          maxConcurrentDelayTests + 1,
          (index) => Proxy(name: 'HK-$index', type: 'ss'),
        );
        DelayTestPhase? phaseOf(int index) => container.read(
          pendingDelayTestsProvider,
        )[delayTestKey(_testUrl, 'HK-$index')];

        final run = actionOf(container).delayTest(proxies);

        expect(phaseOf(0), DelayTestPhase.running);
        expect(phaseOf(maxConcurrentDelayTests - 1), DelayTestPhase.running);
        expect(phaseOf(maxConcurrentDelayTests), DelayTestPhase.queued);

        // The 9090 attempt yields before the XPC call reaches the stub.
        await Future<void>.delayed(Duration.zero);
        answers['HK-0']!.completeError(TimeoutException('no answer'));
        await Future<void>.delayed(renderThrottleDuration * 2);

        expect(phaseOf(0), isNull);
        expect(phaseOf(maxConcurrentDelayTests), DelayTestPhase.running);

        for (final answer in answers.values) {
          if (!answer.isCompleted) {
            answer.completeError(TimeoutException('no answer'));
          }
        }
        await run;

        expect(container.read(pendingDelayTestsProvider), isEmpty);
      },
    );

    test('probes a node that appears twice only once', () async {
      when(() => core.testDelay(_delayTest(_testUrl, 'HK-01'))).thenAnswer(
        (_) async => const Delay(name: 'HK-01', url: _testUrl, value: 10),
      );
      final container = delayContainerUp();

      await actionOf(container).delayTest(const [_proxy, _proxy]);

      verify(() => core.testDelay(_delayTest(_testUrl, 'HK-01'))).called(1);
    });

    test('passes the delay test timeout setting to the core', () async {
      when(() => core.testDelay(_delayTest(_testUrl, 'HK-01'))).thenAnswer(
        (_) async => const Delay(name: 'HK-01', url: _testUrl, value: 10),
      );
      final container = delayContainerUp();
      container
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(delayTestTimeout: 2000));

      await actionOf(container).delayTest(const [_proxy]);

      verify(
        () => core.testDelay(
          const TestDelayParams(
            proxyName: 'HK-01',
            testUrl: _testUrl,
            timeout: 2000,
          ),
        ),
      ).called(1);
    });

    test('testing groups probes a shared node once per test URL', () async {
      const otherUrl = 'http://other.test';
      when(() => core.testDelay(any())).thenAnswer(
        (invocation) async => Delay(
          url: (invocation.positionalArguments[0] as TestDelayParams).testUrl,
          name:
              (invocation.positionalArguments[0] as TestDelayParams).proxyName,
          value: 10,
        ),
      );
      final container = delayContainerUp();
      final before = container.read(sortNumProvider);

      await actionOf(container).delayTestGroups([
        _group('A', const [_proxy]),
        _group('B', const [_proxy, Proxy(name: 'HK-02', type: 'ss')]),
        const Group(
          type: GroupType.URLTest,
          name: 'C',
          testUrl: otherUrl,
          all: [_proxy],
        ),
      ]);

      verify(() => core.testDelay(_delayTest(_testUrl, 'HK-01'))).called(1);
      verify(() => core.testDelay(_delayTest(_testUrl, 'HK-02'))).called(1);
      verify(() => core.testDelay(_delayTest(otherUrl, 'HK-01'))).called(1);
      expect(container.read(sortNumProvider), before + 1);
    });

    test(
      'testing a page group probes the nodes the timeout filter hides',
      () async {
        when(() => core.testDelay(_delayTest(_testUrl))).thenAnswer(
          (invocation) async => Delay(
            name: (invocation.positionalArguments[0] as TestDelayParams)
                .proxyName,
            url: _testUrl,
            value: 10,
          ),
        );
        final container = delayContainerUp();
        container
            .read(groupsProvider.notifier)
            .update(
              (_) => [
                _group('Proxy', const [
                  _proxy,
                  Proxy(name: 'HK-02', type: 'ss'),
                  Proxy(name: 'JP-01', type: 'ss'),
                ]),
              ],
            );
        container
            .read(delayDataSourceProvider.notifier)
            .setDelay(const Delay(url: _testUrl, name: 'HK-02', value: -1));
        container
            .read(proxiesStyleSettingProvider.notifier)
            .update((state) => state.copyWith(hideTimeoutProxies: true));
        container.read(queryProvider(QueryTag.proxies).notifier).value = 'HK';

        await actionOf(container).delayTestPageGroup('Proxy');

        verify(() => core.testDelay(_delayTest(_testUrl, 'HK-01'))).called(1);
        verify(() => core.testDelay(_delayTest(_testUrl, 'HK-02'))).called(1);
        verifyNever(() => core.testDelay(_delayTest(_testUrl, 'JP-01')));
      },
    );

    test(
      'a group tested away from the proxies page ignores its search',
      () async {
        when(() => core.testDelay(_delayTest(_testUrl))).thenAnswer(
          (invocation) async => Delay(
            name: (invocation.positionalArguments[0] as TestDelayParams)
                .proxyName,
            url: _testUrl,
            value: 10,
          ),
        );
        final container = delayContainerUp();
        container
            .read(groupsProvider.notifier)
            .update(
              (_) => [
                _group('Proxy', const [
                  _proxy,
                  Proxy(name: 'JP-01', type: 'ss'),
                ]),
              ],
            );
        container.listen(queryProvider(QueryTag.proxies), (_, _) {});
        container.read(queryProvider(QueryTag.proxies).notifier).value = 'HK';

        await actionOf(
          container,
        ).delayTestPageGroup('Proxy', matchSearch: false);

        verify(() => core.testDelay(_delayTest(_testUrl, 'HK-01'))).called(1);
        verify(() => core.testDelay(_delayTest(_testUrl, 'JP-01'))).called(1);
      },
    );

    test('a page group holds its testing mark until the run settles', () async {
      final release = Completer<Delay>();
      when(
        () => core.testDelay(_delayTest(_testUrl, 'HK-01')),
      ).thenAnswer((_) => release.future);
      final container = delayContainerUp();
      container
          .read(groupsProvider.notifier)
          .update(
            (_) => [
              _group('Proxy', const [_proxy]),
            ],
          );

      final run = actionOf(container).delayTestPageGroup('Proxy');
      await actionOf(container).delayTestPageGroup('Proxy');

      expect(container.read(delayTestingGroupsProvider), {'Proxy'});
      release.completeError(
        const CoreMethodException(code: 'internal_error', message: 'boom'),
      );
      await run;

      verify(() => core.testDelay(_delayTest(_testUrl, 'HK-01'))).called(1);
      expect(container.read(delayTestingGroupsProvider), isEmpty);
    });

    test('stops the run once the transport is gone', () async {
      var calls = 0;
      when(() => core.testDelay(_delayTest(_testUrl))).thenAnswer((_) async {
        calls++;
        throw const CoreMethodException(
          code: 'transport_disconnected',
          message: 'the Core is gone',
        );
      });
      final container = delayContainerUp();
      final proxies = List.generate(
        maxConcurrentDelayTests * 3,
        (index) => Proxy(name: 'HK-$index', type: 'ss'),
      );

      await actionOf(container).delayTest(proxies);

      expect(calls, lessThanOrEqualTo(maxConcurrentDelayTests));
      expect(calls, lessThan(proxies.length));
      expect(container.read(delayDataSourceProvider), isEmpty);
      expect(container.read(pendingDelayTestsProvider), isEmpty);
    });

    test('a proxy that answers nothing leaves the rest of the run', () async {
      var calls = 0;
      when(() => core.testDelay(_delayTest(_testUrl))).thenAnswer((
        invocation,
      ) async {
        calls++;
        final name =
            (invocation.positionalArguments[0] as TestDelayParams).proxyName;
        if (name == 'HK-1') {
          throw TimeoutException('no answer');
        }
        return Delay(name: name, url: _testUrl, value: 10);
      });
      final container = delayContainerUp();
      final proxies = List.generate(
        8,
        (index) => Proxy(name: 'HK-$index', type: 'ss'),
      );

      await actionOf(container).delayTest(proxies);

      expect(calls, proxies.length);
      final delays = container.read(delayDataSourceProvider)[_testUrl];
      expect(delays?.length, proxies.length - 1);
      expect(delays?['HK-1'], isNull);
      expect(container.read(pendingDelayTestsProvider), isEmpty);
    });

    test('a proxy that fails leaves the rest of the run', () async {
      var calls = 0;
      when(() => core.testDelay(_delayTest(_testUrl))).thenAnswer((
        invocation,
      ) async {
        calls++;
        final name =
            (invocation.positionalArguments[0] as TestDelayParams).proxyName;
        if (name == 'HK-1') {
          throw const CoreMethodException(
            code: 'internal_error',
            message: 'internal panic',
          );
        }
        return Delay(name: name, url: _testUrl, value: 10);
      });
      final container = delayContainerUp();
      final proxies = List.generate(
        8,
        (index) => Proxy(name: 'HK-$index', type: 'ss'),
      );

      await actionOf(container).delayTest(proxies);

      expect(calls, proxies.length);
      final delays = container.read(delayDataSourceProvider)[_testUrl];
      expect(delays?.length, proxies.length - 1);
      expect(delays?['HK-1'], isNull);
      expect(container.read(pendingDelayTestsProvider), isEmpty);
    });

    test('drops every spinner when the Core goes away mid-run', () async {
      final release = Completer<Delay>();
      when(
        () => core.testDelay(_delayTest(_testUrl)),
      ).thenAnswer((_) => release.future);
      final container = delayContainerUp();
      container.read(coreStatusProvider.notifier).value = CoreStatus.connected;

      final run = actionOf(
        container,
      ).delayTest(const [_proxy, Proxy(name: 'HK-02', type: 'ss')]);
      await Future<void>.delayed(Duration.zero);
      expect(container.read(pendingDelayTestsProvider), isNotEmpty);

      container.read(coreStatusProvider.notifier).value =
          CoreStatus.disconnected;
      expect(container.read(pendingDelayTestsProvider), isEmpty);

      release.complete(const Delay(name: 'HK-01', url: _testUrl, value: 10));
      await run;

      expect(container.read(delayDataSourceProvider), isEmpty);
      expect(container.read(pendingDelayTestsProvider), isEmpty);
    });

    test('measures the delay through 9090 when the tunnel is up', () async {
      final externalController = MockExternalControllerClient();
      when(
        () => externalController.fetchDelay(
          proxyName: any(named: 'proxyName'),
          testUrl: any(named: 'testUrl'),
          timeout: any(named: 'timeout'),
        ),
      ).thenAnswer((_) async => 42);
      final container = _delayContainer(
        () => runningVpnContainer(externalController: externalController),
      );

      await actionOf(container).delayTest(const [_proxy]);

      expect(container.read(delayDataSourceProvider)[_testUrl]?['HK-01'], 42);
      verify(
        () => externalController.fetchDelay(
          proxyName: 'HK-01',
          testUrl: _testUrl,
          timeout: any(named: 'timeout'),
        ),
      ).called(1);
      verifyNever(() => core.testDelay(any()));
    });

    test('falls back to XPC when 9090 answers nothing', () async {
      final externalController = MockExternalControllerClient();
      when(
        () => externalController.fetchDelay(
          proxyName: any(named: 'proxyName'),
          testUrl: any(named: 'testUrl'),
          timeout: any(named: 'timeout'),
        ),
      ).thenAnswer((_) async => null);
      when(() => core.testDelay(any())).thenAnswer(
        (invocation) async => Delay(
          name:
              (invocation.positionalArguments[0] as TestDelayParams).proxyName,
          url: _testUrl,
          value: 42,
        ),
      );
      final container = _delayContainer(
        () => runningVpnContainer(externalController: externalController),
      );

      await actionOf(container).delayTest(const [_proxy]);

      expect(container.read(delayDataSourceProvider)[_testUrl]?['HK-01'], 42);
      verify(() => core.testDelay(any())).called(1);
    });

    test('abandons the run when the tunnel is down', () async {
      final container = _delayContainer(buildContainer);

      await actionOf(container).delayTest(const [_proxy]);

      expect(container.read(delayDataSourceProvider), isEmpty);
      expect(container.read(pendingDelayTestsProvider), isEmpty);
      verifyNever(() => core.testDelay(any()));
    });
  });

  group('updateProvider', () {
    test(
      'stores the refreshed provider and clears the updating flag',
      () async {
        final refreshed = _provider('geo', count: 5);
        final release = Completer<void>();
        when(
          () => core.updateExternalProvider('geo'),
        ).thenAnswer((_) => release.future);
        when(
          () => core.getExternalProvider('geo'),
        ).thenAnswer((_) async => refreshed);
        final container = buildContainer();
        container.read(providersProvider.notifier).value = [_provider('geo')];

        final update = actionOf(
          container,
        ).updateProvider(_provider('geo'), showLoading: true);

        expect(container.read(isUpdatingProvider('provider_geo')), isTrue);

        release.complete();
        await update;

        expect(container.read(providersProvider), [refreshed]);
        expect(container.read(isUpdatingProvider('provider_geo')), isFalse);
      },
    );

    test(
      'reads the refreshed provider from 9090 when the tunnel is up',
      () async {
        final refreshed = _provider('geo', count: 5);
        final externalController = MockExternalControllerClient();
        _stubFetchSettled<ExternalProvider>(externalController);
        when(
          () => externalController.updateProvider(
            any(),
            isRule: any(named: 'isRule'),
          ),
        ).thenAnswer((_) async => false);
        when(
          () => externalController.fetchProvider(any()),
        ).thenAnswer((_) async => refreshed);
        when(() => core.updateExternalProvider('geo')).thenAnswer((_) async {});
        final container = runningVpnContainer(
          externalController: externalController,
        );
        container.read(providersProvider.notifier).value = [_provider('geo')];

        await actionOf(container).updateProvider(_provider('geo'));

        expect(container.read(providersProvider), [refreshed]);
        verify(() => externalController.fetchProvider('geo')).called(1);
        verifyNever(() => core.getExternalProvider(any()));
        expect(container.read(routeTrackerProvider).live, isTrue);
      },
    );

    test('updates the provider over 9090 and never calls XPC', () async {
      final refreshed = _provider('geo', count: 5);
      final externalController = MockExternalControllerClient();
      _stubFetchSettled<ExternalProvider>(externalController);
      when(
        () => externalController.updateProvider('geo', isRule: false),
      ).thenAnswer((_) async => true);
      when(
        () => externalController.fetchProvider(any()),
      ).thenAnswer((_) async => refreshed);
      final container = runningVpnContainer(
        externalController: externalController,
      );
      container.read(providersProvider.notifier).value = [_provider('geo')];

      await actionOf(container).updateProvider(_provider('geo'));

      expect(container.read(providersProvider), [refreshed]);
      verifyNever(() => core.updateExternalProvider(any()));
    });

    test('updates a rule provider through the rules route', () async {
      final rule = ExternalProvider(
        name: 'ads',
        type: 'Rule',
        count: 3,
        vehicleType: 'HTTP',
        updateAt: DateTime.utc(2026),
      );
      final externalController = MockExternalControllerClient();
      _stubFetchSettled<ExternalProvider>(externalController);
      when(
        () => externalController.updateProvider('ads', isRule: true),
      ).thenAnswer((_) async => true);
      when(
        () => externalController.fetchProvider(any()),
      ).thenAnswer((_) async => rule);
      final container = runningVpnContainer(
        externalController: externalController,
      );
      container.read(providersProvider.notifier).value = [rule];

      await actionOf(container).updateProvider(rule);

      verify(
        () => externalController.updateProvider('ads', isRule: true),
      ).called(1);
      verifyNever(() => core.updateExternalProvider(any()));
    });

    testWidgets('the stale sweep does not interrupt the provider update', (
      tester,
    ) async {
      final refreshed = _provider('geo', count: 8);
      final release = Completer<void>();
      when(
        () => core.updateExternalProvider('geo'),
      ).thenAnswer((_) => release.future);
      when(
        () => core.getExternalProvider('geo'),
      ).thenAnswer((_) async => refreshed);
      final container = buildContainer();
      container.read(updatingActionProvider.notifier);
      container.read(providersProvider.notifier).value = [_provider('geo')];

      final update = actionOf(
        container,
      ).updateProvider(_provider('geo'), showLoading: true);

      await tester.pump(updatingStaleTimeout + updatingSweepInterval);

      expect(container.read(isUpdatingProvider('provider_geo')), isFalse);

      release.complete();

      await update;
      expect(container.read(providersProvider), [refreshed]);

      await tester.pump(Duration.zero);
    });

    testWidgets('a core disconnect clears the provider updating state', (
      tester,
    ) async {
      final release = Completer<void>();
      when(
        () => core.updateExternalProvider('geo'),
      ).thenAnswer((_) => release.future);
      when(
        () => core.getExternalProvider('geo'),
      ).thenAnswer((_) async => _provider('geo'));
      final container = buildContainer();
      container.read(coreStatusProvider.notifier).value = CoreStatus.connected;

      final update = actionOf(
        container,
      ).updateProvider(_provider('geo'), showLoading: true);

      expect(container.read(isUpdatingProvider('provider_geo')), isTrue);

      container.read(coreStatusProvider.notifier).value =
          CoreStatus.disconnected;
      await tester.pump();

      expect(container.read(isUpdatingProvider('provider_geo')), isFalse);

      release.complete();
      await update;
      await tester.pump(Duration.zero);
    });

    test('surfaces the core error without storing a provider', () async {
      when(() => core.updateExternalProvider('geo')).thenThrow(
        const CoreMethodException(code: 'core_error', message: 'update failed'),
      );
      final container = buildContainer();

      await expectLater(
        actionOf(container).updateProvider(_provider('geo'), showLoading: true),
        throwsA(isA<CoreMethodException>()),
      );

      expect(container.read(providersProvider), isEmpty);
      expect(container.read(isUpdatingProvider('provider_geo')), isFalse);
      verifyNever(() => core.getExternalProvider(any()));
    });

    test('clears the updating flag when core throws', () async {
      when(
        () => core.updateExternalProvider('geo'),
      ).thenThrow(StateError('boom'));
      final container = buildContainer();

      await expectLater(
        actionOf(container).updateProvider(_provider('geo'), showLoading: true),
        throwsStateError,
      );

      expect(container.read(isUpdatingProvider('provider_geo')), isFalse);
    });
  });

  group('sideLoadExternalProvider', () {
    test('stores the provider after a successful side load', () async {
      final refreshed = _provider('rules', count: 3);
      final release = Completer<void>();
      when(
        () => core.sideLoadExternalProvider(
          providerName: 'rules',
          data: 'payload',
        ),
      ).thenAnswer((_) => release.future);
      when(
        () => core.getExternalProvider('rules'),
      ).thenAnswer((_) async => refreshed);
      final container = buildContainer();
      container.read(providersProvider.notifier).value = [_provider('rules')];

      final sideLoad = actionOf(container).sideLoadExternalProvider(
        _provider('rules'),
        'payload',
        showLoading: true,
      );

      expect(container.read(isUpdatingProvider('provider_rules')), isTrue);

      release.complete();
      await sideLoad;

      expect(container.read(providersProvider), [refreshed]);
      expect(container.read(isUpdatingProvider('provider_rules')), isFalse);
    });

    test(
      'reads the side-loaded provider from 9090 when the tunnel is up',
      () async {
        final refreshed = _provider('rules', count: 3);
        final externalController = MockExternalControllerClient();
        _stubFetchSettled<ExternalProvider>(externalController);
        when(
          () => externalController.fetchProvider(any()),
        ).thenAnswer((_) async => refreshed);
        when(
          () => core.sideLoadExternalProvider(
            providerName: 'rules',
            data: 'payload',
          ),
        ).thenAnswer((_) async {});
        final container = runningVpnContainer(
          externalController: externalController,
        );
        container.read(providersProvider.notifier).value = [_provider('rules')];

        await actionOf(
          container,
        ).sideLoadExternalProvider(_provider('rules'), 'payload');

        expect(container.read(providersProvider), [refreshed]);
        verify(() => externalController.fetchProvider('rules')).called(1);
        verifyNever(() => core.getExternalProvider(any()));
        expect(container.read(routeTrackerProvider).live, isTrue);
      },
    );

    test('surfaces the core error and skips the refresh', () async {
      when(
        () => core.sideLoadExternalProvider(providerName: 'rules', data: 'bad'),
      ).thenThrow(
        const CoreMethodException(
          code: 'core_error',
          message: 'invalid payload',
        ),
      );
      final container = buildContainer();

      await expectLater(
        actionOf(container).sideLoadExternalProvider(_provider('rules'), 'bad'),
        throwsA(isA<CoreMethodException>()),
      );
      verifyNever(() => core.getExternalProvider(any()));
    });
  });

  group('addToLocalProxies', () {
    const hongKong = CustomProxy(
      id: 5,
      definition: {'name': 'HK', 'type': 'ss', 'server': 'hk.example.com'},
    );

    late db.Database testDatabase;

    setUp(() async {
      testDatabase = db.Database(NativeDatabase.memory());
      db.database = testDatabase;
      await testDatabase.customProxies.put(hongKong.toCompanion('a0'));
    });

    tearDown(() => testDatabase.close());

    test(
      'adds the running proxy after the app proxies, without its dialer',
      () async {
        when(() => core.getProxyDefinition('SG')).thenAnswer(
          (_) async => {
            'name': 'SG',
            'type': 'ss',
            'server': 'sg.example.com',
            'dialer-proxy': 'Relay',
          },
        );

        await actionOf(buildContainer()).addToLocalProxies('SG');

        final proxies = await testDatabase.customProxiesDao.query().get();
        expect([for (final proxy in proxies) proxy.name], ['HK', 'SG']);
        expect(proxies.last.definition, {
          'name': 'SG',
          'type': 'ss',
          'server': 'sg.example.com',
        });
      },
    );

    test('adds nothing for a proxy an app proxy already holds', () async {
      when(
        () => core.getProxyDefinition('Hong Kong'),
      ).thenAnswer((_) async => {...hongKong.definition, 'name': 'Hong Kong'});

      await actionOf(buildContainer()).addToLocalProxies('Hong Kong');

      expect(await testDatabase.customProxiesDao.query().get(), [
        hongKong.copyWith(order: 'a0'),
      ]);
    });

    test('names a proxy the running config does not define', () async {
      when(() => core.getProxyDefinition('Gone')).thenAnswer((_) async => null);

      await expectLater(
        actionOf(buildContainer()).addToLocalProxies('Gone'),
        throwsA(
          isA<MessageException>().having(
            (error) => error.message,
            'message',
            currentAppLocalizations.customIssueMissingProxies('Gone'),
          ),
        ),
      );
    });
  });

  group('current profile mutations', () {
    test('updateCurrentGroupName writes the new group onto the profile', () {
      final profile = Profile.normal(label: 'p');
      final container = buildContainer(profile: profile);

      actionOf(container).updateCurrentGroupName('Proxy');

      expect(container.read(profilesProvider).single.currentGroupName, 'Proxy');
    });

    test('updateCurrentGroupName is a no-op for the same group', () {
      final profile = Profile.normal(
        label: 'p',
      ).copyWith(currentGroupName: 'Proxy');
      final container = buildContainer(profile: profile);

      actionOf(container).updateCurrentGroupName('Proxy');

      expect(container.read(profilesProvider).single, same(profile));
    });

    test('updateCurrentUnfoldSet is a no-op without a current profile', () {
      final container = buildContainer();

      expect(
        () => actionOf(container).updateCurrentUnfoldSet({'Proxy'}),
        returnsNormally,
      );
      expect(container.read(profilesProvider), isEmpty);
    });

    test('updateCurrentUnfoldSet stores the set on the current profile', () {
      final profile = Profile.normal(label: 'p');
      final container = buildContainer(profile: profile);

      actionOf(container).updateCurrentUnfoldSet({'Proxy', 'Auto'});

      expect(container.read(profilesProvider).single.unfoldSet, {
        'Proxy',
        'Auto',
      });
    });
  });
}
