import 'dart:convert';
import 'dart:io';

import 'package:fl_clash/common/alternate_app_icon.dart';
import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/views/app_icon.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:xml/xml.dart';

/// The plist declaration, the asset catalog, the picker lists and the
/// generator script name the same icons; this holds them together so a
/// new icon cannot land in only some of them.
void main() {
  const alternates = AlternateAppIcon.alternateIconNames;

  Map<String, XmlElement> dictOf(XmlElement dict) {
    final entries = <String, XmlElement>{};
    final children = dict.childElements.toList();
    for (var i = 0; i + 1 < children.length; i += 2) {
      entries[children[i].innerText] = children[i + 1];
    }
    return entries;
  }

  List<String> iconFiles(XmlElement entry) => [
    for (final file in dictOf(entry)['CFBundleIconFiles']!.childElements)
      file.innerText,
  ];

  test('Info.plist declares every alternate icon, for phone and pad', () {
    final plist = XmlDocument.parse(
      File('ios/Runner/Info.plist').readAsStringSync(),
    );
    final root = dictOf(plist.rootElement.childElements.single);
    for (final key in ['CFBundleIcons', 'CFBundleIcons~ipad']) {
      final icons = dictOf(root[key]!);
      final declared = dictOf(icons['CFBundleAlternateIcons']!);
      expect(declared.keys.toList(), alternates, reason: key);
      for (final name in alternates) {
        expect(iconFiles(declared[name]!), [name], reason: '$key $name');
        expect(
          dictOf(declared[name]!)['UIPrerenderedIcon']!.name.local,
          'false',
          reason: '$key $name',
        );
      }
      expect(iconFiles(icons['CFBundlePrimaryIcon']!), ['AppIcon']);
    }
  });

  test('the asset catalog and previews carry exactly those icons', () {
    final catalog = Directory('ios/Runner/Assets.xcassets');
    final sets = {
      for (final entity in catalog.listSync())
        if (entity.path.endsWith('.appiconset'))
          entity.path.split('/').last.replaceAll('.appiconset', ''),
    };
    expect(sets, {'AppIcon', ...alternates});
    for (final name in sets) {
      final folder = '${catalog.path}/$name.appiconset';
      final contents =
          jsonDecode(File('$folder/Contents.json').readAsStringSync())
              as Map<String, dynamic>;
      for (final image in contents['images'] as List) {
        final filename = (image as Map)['filename'] as String;
        expect(File('$folder/$filename').existsSync(), isTrue, reason: name);
      }
      expect(
        File('assets/images/$name.png').existsSync(),
        isTrue,
        reason: 'preview $name',
      );
    }
    final previews = {
      for (final entity in Directory('assets/images').listSync())
        if (entity.path.contains('/AppIcon'))
          entity.path.split('/').last.replaceAll('.png', ''),
    };
    expect(previews, {'AppIcon', ...alternates});
  });

  test('the picker offers every declared icon and no other', () {
    expect([
      for (final option in appIconOptions.skip(1)) option.name,
    ], AlternateAppIcon.namedIconNames);
    expect([
      for (final option in appIconThemeOptions) option.name,
    ], AlternateAppIcon.themeIconNames);
    expect([
      for (final option in appIconThemeDarkOptions) option.name,
    ], AlternateAppIcon.themeDarkIconNames);
    expect(appIconOptions.first.name, isNull);
    for (final option in [
      ...appIconOptions,
      ...appIconThemeOptions,
      ...appIconThemeDarkOptions,
    ]) {
      expect(option.asset, option.name ?? 'AppIcon');
    }
  });

  test('the generator script lists the same names and theme colors', () {
    final script = File('tool/generate_ios_app_icons.py').readAsStringSync();
    Map<String, int> colorsOf(String name) {
      final body = RegExp(
        '$name = \\{([^}]*)\\}',
      ).firstMatch(script)!.group(1)!;
      return {
        for (final entry in RegExp(
          r'"(\w+)": (0x[0-9A-Fa-f]+)',
        ).allMatches(body))
          entry.group(1)!: int.parse(entry.group(2)!),
      };
    }

    expect(
      colorsOf('NAMED_COLORS').keys.toList(),
      AlternateAppIcon.namedIconNames,
    );
    final theme = colorsOf('THEME_COLORS');
    expect(theme.keys.toList(), AlternateAppIcon.themeIconNames);
    expect(theme.values.toList(), [
      for (final color in defaultPrimaryColors) color & 0xFFFFFF,
    ]);
  });
}
