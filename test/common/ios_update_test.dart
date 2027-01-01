import 'package:fl_clash/common/ios_update.dart';
import 'package:fl_clash/common/system.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('iOS release tags name their channel', () {
    expect(
      iosReleaseVersionOfTag('v0.9.7-ios.preview', preview: true),
      '0.9.7',
    );
    expect(iosReleaseVersionOfTag('v0.9.7-ios.preview', preview: false), null);
    expect(iosReleaseVersionOfTag('v0.9.7-ios', preview: false), '0.9.7');
    expect(iosReleaseVersionOfTag('v0.9.7-ios', preview: true), null);
    expect(iosReleaseVersionOfTag('v0.9.7', preview: true), null);
  });

  test('a release names the checksums file that verifies its package', () {
    expect(
      iosUpdateChecksumsName('v0.9.8-ios.preview'),
      'FlClash-0.9.8-ios.preview-SHA256SUMS',
    );
    expect(
      iosUpdateChecksumsName('v0.9.8-ios'),
      'FlClash-0.9.8-ios-SHA256SUMS',
    );
  });

  test('the build number comes from the release body', () {
    expect(
      iosReleaseBuildOfBody('**Version:** 0.9.7+2027010101\n\nnotes'),
      2027010101,
    );
    expect(iosReleaseBuildOfBody('no version line'), 0);
    expect(iosReleaseBuildOfBody(null), 0);
  });

  test('iOS updates itself, HarmonyOS does not', () {
    expect(
      HostFeature.of(HostKind.tunnelExtension),
      contains(HostFeature.selfUpdate),
    );
    expect(
      HostFeature.of(HostKind.tunnelExtension, isOhos: true),
      isNot(contains(HostFeature.selfUpdate)),
    );
  });
}
