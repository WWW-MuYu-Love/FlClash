import 'package:fl_clash/views/app_icon.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_app.dart';

void main() {
  const texts = AppIconTexts(true);

  test('classic and theme dark icons keep their own labels', () {
    expect(const AppIconOption(null, 'AppIcon').label(texts), '默认');
    expect(
      const AppIconOption('AppIconDark', 'AppIconDark').label(texts),
      '深色',
    );
    expect(
      const AppIconOption(
        'AppIconThemePeachDark',
        'AppIconThemePeachDark',
      ).label(texts),
      '蜜桃粉 · 深色',
    );
    expect(appIconLabel(texts, 'AppIconDark'), '深色');
    expect(appIconLabel(texts, 'AppIconFromTheFuture'), 'AppIconFromTheFuture');
  });

  test('the default icon is marked on the preview the system shows', () {
    bool selected(String name, Brightness brightness, {bool known = true}) =>
        appIconPreviewSelected(
          known: known,
          current: null,
          name: name,
          brightness: brightness,
        );
    expect(selected('AppIconThemeLightPink', Brightness.light), isTrue);
    expect(selected('AppIconThemeLightPinkDark', Brightness.light), isFalse);
    expect(selected('AppIconThemeLightPink', Brightness.dark), isFalse);
    expect(selected('AppIconThemeLightPinkDark', Brightness.dark), isTrue);
    expect(
      selected('AppIconThemeLightPinkDark', Brightness.dark, known: false),
      isFalse,
    );
  });

  testWidgets('a failed read is shown as one, with no classic section', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    // Not iOS here, so the native read fails: the page must say so
    // instead of marking the default icon as the one in use.
    await tester.pumpWidget(
      const TestApp(
        locale: Locale('zh'),
        wrapInProviderScope: true,
        child: AppIconView(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('读取当前图标失败'), findsOneWidget);
    expect(find.text('重试'), findsOneWidget);
    expect(find.text('自动深浅色跟随主题'), findsOneWidget);
    expect(find.text('经典'), findsNothing);
    for (final label in ['默认', '紫色', '蓝色', '黑白']) {
      expect(find.text(label), findsNothing, reason: label);
    }
    expect(find.text('浅色'), findsOneWidget);
  });
}
