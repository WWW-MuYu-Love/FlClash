import 'package:fl_clash/common/constant.dart';
import 'package:fl_clash/common/print.dart';
import 'package:fl_clash/common/system.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter/services.dart';

/// The iOS alternate home-screen icons, over the tunnel channel whose
/// native half is `TunnelPlugin.swift`. The icon sets themselves are the
/// pre-rendered `AppIcon*.appiconset`s in `ios/Runner/Assets.xcassets`,
/// named in `CFBundleAlternateIcons` in the Runner's Info.plist.
class AlternateAppIcon {
  const AlternateAppIcon();

  static const _channel = MethodChannel('$packageName/tunnel');

  /// The theme colors with a pre-rendered icon each, in picker order:
  /// `defaultPrimaryColors` as the theme page lists them, the default
  /// pink first. Both pinks take the primary icon's light-pink plate,
  /// the nearest pre-rendered one.
  static const themeColors = defaultPrimaryColors;

  /// The classic named icons, in picker order.
  static const namedIconNames = [
    'AppIconDark',
    'AppIconPurple',
    'AppIconBlue',
    'AppIconMono',
  ];

  /// One pre-rendered icon per [themeColors] entry, same order.
  static const themeIconNames = [
    'AppIconThemePeach',
    'AppIconThemeLightPink',
    'AppIconThemeRed',
    'AppIconThemeBlue',
    'AppIconThemeMagenta',
    'AppIconThemePink',
    'AppIconThemeOrange',
    'AppIconThemeYellow',
    'AppIconThemeGreen',
    'AppIconThemeGray',
  ];

  /// The theme icons on a black plate, same order.
  static const themeDarkIconNames = [
    'AppIconThemePeachDark',
    'AppIconThemeLightPinkDark',
    'AppIconThemeRedDark',
    'AppIconThemeBlueDark',
    'AppIconThemeMagentaDark',
    'AppIconThemePinkDark',
    'AppIconThemeOrangeDark',
    'AppIconThemeYellowDark',
    'AppIconThemeGreenDark',
    'AppIconThemeGrayDark',
  ];

  /// Every alternate icon declared in Info.plist, in declaration order.
  /// `tool/generate_ios_app_icons.py` writes that declaration from the
  /// same lists, and a test holds the two together.
  static const alternateIconNames = [
    ...namedIconNames,
    ...themeIconNames,
    ...themeDarkIconNames,
  ];

  /// The alternate icon in use, or null for the primary icon. The first
  /// value is false when the native side could not answer at all, so the
  /// caller does not mistake a failure for the primary icon.
  Future<(bool, String?)> alternateIconName() async {
    if (!system.isIOS) {
      return (false, null);
    }
    try {
      final name = await _channel.invokeMethod<String>('alternateIconName');
      return (true, name);
    } on PlatformException catch (error) {
      commonPrint.log(
        'iOS alternateIconName failed: ${error.message}',
        logLevel: LogLevel.warning,
      );
      return (false, null);
    } on MissingPluginException {
      return (false, null);
    }
  }

  /// Switches to the alternate icon [name], or back to the primary icon
  /// when [name] is null. Returns null on success, otherwise the failure
  /// message to show the user.
  Future<String?> setAlternateIcon(String? name) async {
    if (!system.isIOS) {
      return 'not iOS';
    }
    try {
      await _channel.invokeMethod<bool>('setAlternateIcon', {'name': name});
      return null;
    } on PlatformException catch (error) {
      commonPrint.log(
        'iOS setAlternateIcon failed: ${error.message}',
        logLevel: LogLevel.warning,
      );
      return error.message ?? error.code;
    } on MissingPluginException {
      return 'not implemented natively';
    }
  }

  /// Points the home-screen icon at the theme color and plate matching
  /// [primaryColor] and [brightness]. A custom color takes the nearest
  /// pre-rendered icon; the primary icon is not left to its catalog dark
  /// variant, which never follows a theme-color change.
  Future<void> syncAlternateIconTheme({
    int? primaryColor,
    required Brightness brightness,
  }) async {
    final (ok, current) = await alternateIconName();
    if (!ok) {
      return;
    }
    final color = primaryColor ?? themeColors.first;
    var index = themeColors.indexOf(color);
    if (index < 0) {
      var best = 1 << 62;
      for (var i = 0; i < themeColors.length; i++) {
        final candidate = themeColors[i];
        final dr = ((color >> 16) & 0xFF) - ((candidate >> 16) & 0xFF);
        final dg = ((color >> 8) & 0xFF) - ((candidate >> 8) & 0xFF);
        final db = (color & 0xFF) - (candidate & 0xFF);
        final distance = dr * dr + dg * dg + db * db;
        if (distance < best) {
          best = distance;
          index = i;
        }
      }
    }
    // The primary icon already is the light pink (light and dark), so a
    // fresh install needs no switch to the identical alternate; that
    // switch only earned the system's icon-changed alert on first launch.
    if (current == null && themeIconNames[index] == 'AppIconThemeLightPink') {
      return;
    }
    final base = themeIconNames[index];
    final target = brightness == Brightness.dark ? '${base}Dark' : base;
    if (target != current) {
      await setAlternateIcon(target);
    }
  }
}

const alternateAppIcon = AlternateAppIcon();
