import 'package:fl_clash/manager/app_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    globalState.appEnv = 'stable';
  });

  Future<void> pump(WidgetTester tester, {required bool developerBuild}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          isDeveloperBuildProvider.overrideWithValue(developerBuild),
          themeSettingProvider.overrideWithBuild(
            (_, _) => const ThemeProps(primaryColor: 0xFF123456),
          ),
        ],
        child: const Directionality(
          textDirection: TextDirection.ltr,
          child: AppEnvManager(child: SizedBox(key: Key('child'))),
        ),
      ),
    );
  }

  // Tests run in debug mode, which banners DEBUG ahead of the channel
  // label (PRO on stable, PRE on pre) a release build shows.
  testWidgets('a stable build carries the environment banner', (tester) async {
    await pump(tester, developerBuild: false);

    final banner = tester.widget<Banner>(find.byType(Banner));
    expect(banner.message, 'DEBUG');
    expect(banner.color, const Color(0xFF123456));
    expect(find.byKey(const Key('child')), findsOneWidget);
  });

  testWidgets('a Developer build is bannered on any channel', (tester) async {
    await pump(tester, developerBuild: true);

    final banner = tester.widget<Banner>(find.byType(Banner));
    expect(banner.message, 'DEVELOPER');
    expect(find.byKey(const Key('child')), findsOneWidget);
  });
}
