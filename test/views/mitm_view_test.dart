import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/mitm_trust.dart';
import 'package:fl_clash/core/controller.dart';
import 'package:fl_clash/core/interface.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/mitm.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:fl_clash/ui/icons/icons.dart';
import 'package:fl_clash/ui/list_item.dart';
import 'package:fl_clash/views/config/advanced.dart';
import 'package:fl_clash/views/config/mitm.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:prism_ui/prism_ui.dart';

import '../helpers/test_app.dart';
import '../helpers/test_profiles.dart';

class _MockCore extends Mock implements CoreHandlerInterface {}

class _FakeStore implements MitmTrustStore {
  _FakeStore(this.trust);

  MitmTrust trust;
  var checks = 0;
  final installed = <MitmCertificate>[];
  final removed = <MitmCertificate>[];

  @override
  Future<MitmTrustCheck> check(
    MitmCertificate ca,
    Future<String> Function() issueLeaf,
  ) async {
    checks++;
    return MitmTrustCheck(trust);
  }

  @override
  Future<MitmInstallOutcome> install(MitmCertificate ca) async {
    installed.add(ca);
    trust = MitmTrust.ready;
    return MitmInstallOutcome.installed;
  }

  @override
  Future<bool> remove(MitmCertificate ca) async {
    removed.add(ca);
    trust = MitmTrust.notInstalled;
    return true;
  }
}

final _certificate = MitmCertificate(
  pem: '-----BEGIN CERTIFICATE-----\n',
  fingerprint: 'AB:CD',
  subject: 'FlClash CA 0000ABCD',
  notBefore: DateTime.utc(2026, 10, 20, 12),
  notAfter: DateTime.utc(2036, 10, 22, 12),
);

final _renewed = _certificate.copyWith(
  fingerprint: 'EF:01',
  subject: 'FlClash CA 0000EF01',
);

void main() {
  late ProviderContainer container;
  late _MockCore core;

  setUpAll(() {
    registerFallbackValue(const MitmRules());
  });

  Mitm saved() => container.read(patchClashConfigProvider).mitm;

  Finder button(String label) => find.widgetWithText(TextButton, label);

  Future<void> pumpView(
    WidgetTester tester, {
    MitmCertificate? certificate,
    Mitm mitm = defaultMitm,
    MitmTrustStore? store,
    bool safeMode = false,
    bool running = false,
    bool? isIOS,
    Widget? child,
    Widget? view,
  }) async {
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    core = _MockCore();
    when(() => core.getMitmCertificate()).thenAnswer((_) async => certificate);
    when(
      () => core.generateMitmCertificate(),
    ).thenAnswer((_) async => _certificate);
    when(() => core.validateMitm(any())).thenAnswer((invocation) async {
      final rules = invocation.positionalArguments.single as MitmRules;
      return {
        for (final list in MitmList.values)
          list: {
            for (final (index, line) in rules.linesOf(list).indexed)
              if (line.startsWith('bad')) index: 'unknown type',
          },
      };
    });
    container = ProviderContainer(
      overrides: [
        profilesProvider.overrideWith(TestProfiles.new),
        coreHandlerProvider.overrideWithValue(CoreController.scoped(core)),
        safeModeProvider.overrideWithValue(safeMode),
        mitmTrustStoreProvider.overrideWithValue(store),
      ],
    );
    addTearDown(container.dispose);
    globalState.container = container;
    if (running) {
      container.read(runTimeProvider.notifier).update((_) => 3600);
    }
    container.listen(patchClashConfigProvider, (_, _) {});
    container
        .read(viewSizeProvider.notifier)
        .update((_) => const Size(1000, 2000));
    container.read(patchClashConfigProvider.notifier).value = PatchClashConfig(
      mitm: mitm,
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: TestApp(
          child:
              view ?? child ?? MitmOptionsView(isAndroid: false, isIOS: isIOS),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> toggleEnable(WidgetTester tester) async {
    await tester.tap(find.byType(Switch).first);
    await tester.pumpAndSettle();
  }

  testWidgets('offers a certificate until one is generated', (tester) async {
    await pumpView(tester);

    expect(
      find.text(currentAppLocalizations.regenerateCertificate),
      findsNothing,
    );
    await tester.tap(find.text(currentAppLocalizations.generateCertificate));
    await tester.pumpAndSettle();

    verify(() => core.generateMitmCertificate()).called(1);
    expect(find.text(_certificate.subject), findsOneWidget);
    expect(
      find.text(currentAppLocalizations.mitmTrustNotInstalled),
      findsOneWidget,
    );
    expect(
      find.text(currentAppLocalizations.regenerateCertificate),
      findsOneWidget,
    );
  });

  testWidgets('turning on asks first and generates a missing certificate', (
    tester,
  ) async {
    await pumpView(tester, child: const MitmEnableItem());

    await toggleEnable(tester);
    expect(find.text(currentAppLocalizations.mitmEnableTip), findsOneWidget);
    await tester.tap(button(currentAppLocalizations.cancel));
    await tester.pumpAndSettle();
    expect(saved().enable, isFalse);
    verifyNever(() => core.generateMitmCertificate());

    await toggleEnable(tester);
    await tester.tap(button(currentAppLocalizations.confirm));
    await tester.pumpAndSettle();

    expect(saved().enable, isTrue);
    verify(() => core.generateMitmCertificate()).called(1);
  });

  testWidgets('turning on keeps the certificate there is', (tester) async {
    await pumpView(
      tester,
      certificate: _certificate,
      child: const MitmEnableItem(),
    );

    await toggleEnable(tester);
    await tester.tap(button(currentAppLocalizations.confirm));
    await tester.pumpAndSettle();

    expect(saved().enable, isTrue);
    verifyNever(() => core.generateMitmCertificate());
  });

  if (rsFeature) {
    testWidgets('turning on keeps the certificate there is', (tester) async {
      await pumpView(
        tester,
        certificate: _certificate,
        view: const AdvancedConfigView(),
      );

      await toggleEnable(tester);
      await tester.tap(button(currentAppLocalizations.confirm));
      await tester.pumpAndSettle();

      expect(saved().enable, isTrue);
      verifyNever(() => core.generateMitmCertificate());
    });
  }

  if (rsFeature) {
    testWidgets('a certificate that fails to generate leaves it off', (
      tester,
    ) async {
      await pumpView(tester, view: const AdvancedConfigView());
      when(() => core.generateMitmCertificate()).thenAnswer(
        (_) => Future.error(
          const CoreMethodException(code: 'core_error', message: 'disk full'),
        ),
      );

      await toggleEnable(tester);
      await tester.tap(button(currentAppLocalizations.confirm));
      await tester.pumpAndSettle();

      expect(saved().enable, isFalse);
      expect(find.textContaining('disk full'), findsOneWidget);
    });
  }

  if (rsFeature) {
    testWidgets('turning off asks nothing', (tester) async {
      await pumpView(
        tester,
        certificate: _certificate,
        mitm: const Mitm(enable: true),
        view: const AdvancedConfigView(),
      );

      await toggleEnable(tester);

      expect(saved().enable, isFalse);
      expect(find.text(currentAppLocalizations.mitmEnableTip), findsNothing);
    });
  }

  if (rsFeature) {
    testWidgets(
      'the advanced page lists MITM and opens the rest from options',
      (tester) async {
        await pumpView(
          tester,
          certificate: _certificate,
          view: const AdvancedConfigView(),
        );

        for (final label in [
          currentAppLocalizations.httpsDecryption,
          currentAppLocalizations.mitmModules,
          currentAppLocalizations.hostname,
        ]) {
          expect(find.text(label), findsOneWidget);
        }
        expect(find.text(currentAppLocalizations.httpCapture), findsNothing);

        await tester.tap(find.text(currentAppLocalizations.options));
        await tester.pumpAndSettle();

        expect(find.text(currentAppLocalizations.httpCapture), findsNothing);
        expect(find.text(_certificate.subject), findsOneWidget);
      },
    );
  }

  testWidgets('a certificate that fails to generate leaves it off', (
    tester,
  ) async {
    await pumpView(tester, child: const MitmEnableItem());
    when(() => core.generateMitmCertificate()).thenAnswer(
      (_) => Future.error(
        const CoreMethodException(code: 'core_error', message: 'disk full'),
      ),
    );

    await toggleEnable(tester);
    await tester.tap(button(currentAppLocalizations.confirm));
    await tester.pumpAndSettle();

    expect(saved().enable, isFalse);
    expect(find.textContaining('disk full'), findsOneWidget);
  });

  testWidgets('turning off asks nothing', (tester) async {
    await pumpView(
      tester,
      certificate: _certificate,
      mitm: const Mitm(enable: true),
      child: const MitmEnableItem(),
    );

    await toggleEnable(tester);

    expect(saved().enable, isFalse);
    expect(find.text(currentAppLocalizations.mitmEnableTip), findsNothing);
  });

  group('the certificate row', () {
    Finder row() => find.text(_certificate.subject);

    GlyphIcon statusGlyph(WidgetTester tester) => tester.widget<GlyphIcon>(
      find.descendant(
        of: find.widgetWithText(ListItem, _certificate.subject),
        matching: find.byType(GlyphIcon),
      ),
    );

    Color successColor(WidgetTester tester) =>
        tester.element(row()).colorScheme.success;

    testWidgets('installs on tap where FlClash has a trust store', (
      tester,
    ) async {
      final store = _FakeStore(MitmTrust.notInstalled);
      await pumpView(tester, certificate: _certificate, store: store);
      expect(statusGlyph(tester).color, isNot(successColor(tester)));
      expect(saved().trustedFingerprint, isNull);

      await tester.tap(row());
      await tester.pumpAndSettle();

      expect(store.installed, [_certificate]);
      expect(find.text(currentAppLocalizations.mitmTrustReady), findsOneWidget);
      expect(statusGlyph(tester).color, successColor(tester));
      expect(saved().trustedFingerprint, _certificate.fingerprint);
    });

    testWidgets('trusts a certificate the store holds untrusted', (
      tester,
    ) async {
      final store = _FakeStore(MitmTrust.untrusted);
      await pumpView(tester, certificate: _certificate, store: store);

      await tester.tap(row());
      await tester.pumpAndSettle();

      expect(store.installed, [_certificate]);
    });

    testWidgets('never installs in safe mode', (tester) async {
      final store = _FakeStore(MitmTrust.notInstalled);
      await pumpView(
        tester,
        certificate: _certificate,
        store: store,
        safeMode: true,
      );

      await tester.tap(row());
      await tester.pumpAndSettle();

      expect(store.installed, isEmpty);
    });

    testWidgets('shows a trusted certificate on tap', (tester) async {
      final store = _FakeStore(MitmTrust.ready);
      await pumpView(tester, certificate: _certificate, store: store);

      await tester.tap(row());
      await tester.pumpAndSettle();

      expect(store.installed, isEmpty);
      expect(
        find.textContaining(currentAppLocalizations.validUntil('2036-10-22')),
        findsOneWidget,
      );
    });

    Future<void> openExport(WidgetTester tester) async {
      await tester.longPress(row());
      await tester.pumpAndSettle();
      await tester.tap(find.text(currentAppLocalizations.exportCertificate));
      await tester.pumpAndSettle();
    }

    testWidgets('export asks before opening the share sheet', (tester) async {
      final store = _FakeStore(MitmTrust.ready);
      await pumpView(
        tester,
        certificate: _certificate,
        store: store,
        isIOS: true,
      );

      await openExport(tester);

      expect(button(currentAppLocalizations.cancel), findsOneWidget);
      expect(button(currentAppLocalizations.confirm), findsOneWidget);
      expect(store.installed, isEmpty);
    });

    testWidgets('export opens the share sheet once confirmed', (tester) async {
      final store = _FakeStore(MitmTrust.ready);
      await pumpView(
        tester,
        certificate: _certificate,
        store: store,
        isIOS: true,
      );

      await openExport(tester);
      await tester.tap(button(currentAppLocalizations.confirm));
      await tester.pumpAndSettle();

      expect(store.installed, [_certificate]);
    });

    testWidgets('export stays put when the prompt is cancelled', (
      tester,
    ) async {
      final store = _FakeStore(MitmTrust.ready);
      await pumpView(
        tester,
        certificate: _certificate,
        store: store,
        isIOS: true,
      );

      await openExport(tester);
      await tester.tap(button(currentAppLocalizations.cancel));
      await tester.pumpAndSettle();

      expect(store.installed, isEmpty);
      expect(button(currentAppLocalizations.confirm), findsNothing);
    });
  });

  testWidgets('a trusted certificate is decrypted with', (tester) async {
    await pumpView(
      tester,
      certificate: _certificate,
      store: _FakeStore(MitmTrust.ready),
      mitm: const Mitm(enable: true),
    );

    expect(saved().trustedFingerprint, _certificate.fingerprint);
    final json = saved().coreJson(const MitmRules());
    expect(json, isNot(contains('ca-fingerprint')));
    expect(json['decrypt-tls'], isTrue);
  });

  testWidgets('regenerating swaps the trusted certificate', (tester) async {
    final store = _FakeStore(MitmTrust.ready);
    await pumpView(tester, certificate: _certificate, store: store);
    when(
      () => core.generateMitmCertificate(),
    ).thenAnswer((_) async => _renewed);

    await tester.tap(find.text(currentAppLocalizations.regenerateCertificate));
    await tester.pumpAndSettle();
    await tester.tap(button(currentAppLocalizations.confirm));
    await tester.pumpAndSettle();

    expect(store.removed, [_certificate]);
    expect(store.installed, [_renewed]);
    expect(find.text(_renewed.subject), findsOneWidget);
    expect(saved().trustedFingerprint, _renewed.fingerprint);
  });

  testWidgets('refreshes at once share one check', (tester) async {
    final store = _FakeStore(MitmTrust.ready);
    await pumpView(tester, certificate: _certificate, store: store);
    final before = store.checks;

    final trust = container.read(mitmTrustStateProvider.notifier);
    await Future.wait([trust.refresh(), trust.refresh()]);

    expect(store.checks, before + 1);
  });

  testWidgets('regenerating in safe mode leaves the trust store alone', (
    tester,
  ) async {
    final store = _FakeStore(MitmTrust.ready);
    await pumpView(
      tester,
      certificate: _certificate,
      store: store,
      safeMode: true,
    );
    when(
      () => core.generateMitmCertificate(),
    ).thenAnswer((_) async => _renewed);

    await tester.tap(find.text(currentAppLocalizations.regenerateCertificate));
    await tester.pumpAndSettle();
    await tester.tap(button(currentAppLocalizations.confirm));
    await tester.pumpAndSettle();

    expect(store.removed, isEmpty);
    expect(store.installed, isEmpty);
    expect(
      find.text(
        currentAppLocalizations.mitmOldCertificateLeftTip(_certificate.subject),
      ),
      findsOneWidget,
    );
  });

  testWidgets('the hostname list counts and marks the lines the Core skips', (
    tester,
  ) async {
    await pumpView(
      tester,
      mitm: const Mitm(hostname: ['a.com', 'bad host']),
      child: const MitmHostnameItem(),
    );

    expect(
      find.text(currentAppLocalizations.invalidOfCount(1, 2)),
      findsOneWidget,
    );
    expect(find.text(currentAppLocalizations.urlRewrite), findsNothing);
    await tester.tap(find.text(currentAppLocalizations.hostname));
    await tester.pumpAndSettle();

    expect(find.text('bad host'), findsOneWidget);
    expect(find.text('unknown type'), findsOneWidget);
  });

  testWidgets('a hostname entry takes one host', (tester) async {
    await pumpView(tester, child: const MitmHostnameItem());

    await tester.tap(find.text(currentAppLocalizations.hostname));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(currentAppLocalizations.add));
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(PopupMenu),
        matching: find.text(currentAppLocalizations.add),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), 'a.com, b.com');
    await tester.tap(button(currentAppLocalizations.confirm));
    await tester.pumpAndSettle();

    expect(
      find.text(
        currentAppLocalizations.singleValueTip(
          currentAppLocalizations.hostname,
        ),
      ),
      findsOneWidget,
    );
    expect(saved().hostname, isEmpty);
  });

  testWidgets('restart is offered while the tunnel runs with MITM on', (
    tester,
  ) async {
    await pumpView(
      tester,
      certificate: _certificate,
      mitm: const Mitm(enable: true),
      running: true,
    );

    expect(
      find.text(currentAppLocalizations.mitmRestartTunnelTip),
      findsOneWidget,
    );
    expect(
      find.text(currentAppLocalizations.mitmRestartTunnel),
      findsOneWidget,
    );
  });

  testWidgets('restart stays hidden while the tunnel is down', (tester) async {
    await pumpView(
      tester,
      certificate: _certificate,
      mitm: const Mitm(enable: true),
    );

    expect(
      find.text(currentAppLocalizations.mitmRestartTunnelTip),
      findsNothing,
    );
    expect(find.text(currentAppLocalizations.mitmRestartTunnel), findsNothing);
  });

  testWidgets('restart stays hidden while MITM is off', (tester) async {
    await pumpView(tester, certificate: _certificate, running: true);

    expect(
      find.text(currentAppLocalizations.mitmRestartTunnelTip),
      findsNothing,
    );
    expect(find.text(currentAppLocalizations.mitmRestartTunnel), findsNothing);
  });

  testWidgets('flipping a MITM switch while running shows the restart banner', (
    tester,
  ) async {
    await pumpView(
      tester,
      certificate: _certificate,
      mitm: const Mitm(enable: true),
      running: true,
    );

    expect(
      find.text(currentAppLocalizations.vpnConfigChangeDetected),
      findsNothing,
    );
    await tester.tap(find.text(currentAppLocalizations.blockQuic));
    await tester.pump();

    expect(
      find.text(currentAppLocalizations.vpnConfigChangeDetected),
      findsOneWidget,
    );
  });

  testWidgets('flipping a MITM switch while down shows no banner', (
    tester,
  ) async {
    await pumpView(
      tester,
      certificate: _certificate,
      mitm: const Mitm(enable: true),
    );

    await tester.tap(find.text(currentAppLocalizations.blockQuic));
    await tester.pump();

    expect(
      find.text(currentAppLocalizations.vpnConfigChangeDetected),
      findsNothing,
    );
  });

  testWidgets(
    'trusting the certificate while running shows the restart banner',
    (tester) async {
      final store = _FakeStore(MitmTrust.notInstalled);
      await pumpView(
        tester,
        certificate: _certificate,
        store: store,
        mitm: const Mitm(enable: true),
        running: true,
      );

      expect(
        find.text(currentAppLocalizations.mitmRestartTunnelTip),
        findsOneWidget,
      );
      store.trust = MitmTrust.ready;
      await container.read(mitmTrustStateProvider.notifier).refresh();
      await tester.pump();

      expect(
        find.text(currentAppLocalizations.mitmRestartTunnelTip),
        findsNWidgets(2),
      );
    },
  );

  if (rsFeature) {
    testWidgets('the hostname list counts and marks the lines the Core skips', (
      tester,
    ) async {
      await pumpView(
        tester,
        mitm: const Mitm(hostname: ['a.test', 'bad host']),
        view: const AdvancedConfigView(),
      );

      expect(
        find.text(currentAppLocalizations.invalidOfCount(1, 2)),
        findsOneWidget,
      );
      expect(find.text(currentAppLocalizations.urlRewrite), findsNothing);
      await tester.tap(find.text(currentAppLocalizations.hostname));
      await tester.pumpAndSettle();

      expect(find.text('bad host'), findsOneWidget);
      expect(find.text('unknown type'), findsOneWidget);
    });
  }

  if (rsFeature) {
    testWidgets('a hostname entry takes one host', (tester) async {
      await pumpView(tester, view: const AdvancedConfigView());

      await tester.tap(find.text(currentAppLocalizations.hostname));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(currentAppLocalizations.add));
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(PopupMenu),
          matching: find.text(currentAppLocalizations.add),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'a.test, b.test');
      await tester.tap(button(currentAppLocalizations.confirm));
      await tester.pumpAndSettle();

      expect(
        find.text(
          currentAppLocalizations.singleValueTip(
            currentAppLocalizations.hostname,
          ),
        ),
        findsOneWidget,
      );
      expect(saved().hostname, isEmpty);
    });
  }

  testWidgets('removing a trusted certificate asks first', (tester) async {
    final store = _FakeStore(MitmTrust.ready);
    await pumpView(
      tester,
      certificate: _certificate,
      store: store,
      mitm: const Mitm(enable: true),
      running: true,
    );

    await tester.tap(find.text(_certificate.subject));
    await tester.pumpAndSettle();

    expect(button(currentAppLocalizations.removeCertificate), findsOneWidget);
    expect(
      find.text(currentAppLocalizations.removeCertificateSuccess),
      findsNothing,
    );
    await tester.tap(button(currentAppLocalizations.close));
    await tester.pumpAndSettle();
    expect(button(currentAppLocalizations.removeCertificate), findsNothing);
  });
}
