import 'package:fl_clash/common/constant.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('stored lists lead with the two pinks, once each', () {
    expect(
      normalizePrimaryColors([
        0xFFF44847,
        defaultPrimaryColor,
        0xFFFFB1E8,
        defaultPrimaryColor,
        0xFFF44847,
      ]),
      [defaultPrimaryColor, 0xFFFFB1E8, 0xFFF44847],
    );
    expect(normalizePrimaryColors(const []), [
      defaultPrimaryColor,
      0xFFFFB1E8,
    ]);
  });
}
