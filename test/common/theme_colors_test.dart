import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the two pinks only lead the default list', () {
    expect(defaultPrimaryColors.take(2), [0xFFFFB7B4, 0xFFFFB1E8]);
    expect(defaultPrimaryColor, 0xFFFFB7B4);
  });

  test('a stored list keeps its own order, pinks included', () {
    expect(primaryColorsFromJson([0xFFF44847, 0xFF007AFF]), [
      0xFFF44847,
      0xFF007AFF,
    ]);
    expect(
      primaryColorsFromJson([
        0xFFF44847,
        defaultPrimaryColor,
        0xFFFFB1E8,
        defaultPrimaryColor,
        0xFFF44847,
      ]),
      [0xFFF44847, defaultPrimaryColor, 0xFFFFB1E8],
    );
    expect(primaryColorsFromJson(const []), isEmpty);
  });

  test('a fresh theme starts on the default pink, selected', () {
    expect(platformDefaultThemeProps.primaryColor, defaultPrimaryColor);
    expect(platformDefaultThemeProps.primaryColors, defaultPrimaryColors);
    expect(ThemeProps.fromJson(const {}).primaryColor, defaultPrimaryColor);
  });

  test('a stored follow-the-system choice stays null', () {
    expect(
      ThemeProps.fromJson(const {'primaryColor': null}).primaryColor,
      isNull,
    );
  });
}
