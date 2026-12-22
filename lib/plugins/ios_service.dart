import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/services.dart';
import 'package:native/native.dart' show NetworkState;

/// iOS path changes from `ServiceChannel`'s `NWPathMonitor`; the Rust
/// network watch has no iOS side, so this is what re-reads the SSID
/// when the phone joins or leaves a Wi-Fi.
Stream<NetworkState> iosNetworkChanges() {
  return const EventChannel('$packageName/service/network')
      .receiveBroadcastStream('network')
      .map((event) {
        final state = event as Map;
        return NetworkState(
          wifi: state['wifi'] as bool,
          vpn: state['vpn'] as bool,
        );
      });
}

/// The iOS-only calls on the service channel; each answers false or empty
/// instead of throwing when the native side does not have it.
class IOSServiceChannel {
  const IOSServiceChannel();

  static const _channel = MethodChannel('$packageName/service');

  Future<bool> _invokeBool(String method, [Object? arguments]) async {
    if (!system.isIOS) {
      return false;
    }
    try {
      return await _channel.invokeMethod<bool>(method, arguments) ?? false;
    } on PlatformException catch (error) {
      commonPrint.log(
        'iOS $method failed: ${error.message}',
        logLevel: LogLevel.warning,
      );
      return false;
    } on MissingPluginException {
      commonPrint.log(
        'iOS $method is not implemented natively',
        logLevel: LogLevel.warning,
      );
      return false;
    }
  }

  /// No rule at all turns the system on-demand rules off. Only a rule
  /// edit counts as intent to re-arm after a manual stop paused them.
  Future<bool> setOnDemand({
    required List<String> excludedSsids,
    required OnDemandInterfaceAction wifiAction,
    required OnDemandInterfaceAction cellularAction,
    required List<OnDemandDomainRule> domainRules,
    bool userEdited = false,
  }) {
    final enabled =
        excludedSsids.isNotEmpty ||
        wifiAction != OnDemandInterfaceAction.off ||
        cellularAction != OnDemandInterfaceAction.off ||
        domainRules.isNotEmpty;
    return _invokeBool('setOnDemand', {
      'enabled': enabled,
      'excludedSsids': excludedSsids,
      'wifiAction': wifiAction.name,
      'cellularAction': cellularAction.name,
      'domainRules': [
        for (final rule in domainRules)
          {'domain': rule.domain, 'action': rule.action.name},
      ],
      'userEdited': userEdited,
    });
  }

  /// The system tunnel options (NEVPNProtocol); saved to the VPN
  /// configuration, so a running tunnel picks them up on restart.
  Future<bool> setTunnelOptions({
    required bool includeAllNetworks,
    required bool excludeLocalNetworks,
    required bool excludeCellularServices,
    required bool excludeApns,
    required bool enforceRoutes,
  }) {
    return _invokeBool('setTunnelOptions', {
      'includeAllNetworks': includeAllNetworks,
      'excludeLocalNetworks': excludeLocalNetworks,
      'excludeCellularServices': excludeCellularServices,
      'excludeApns': excludeApns,
      'enforceRoutes': enforceRoutes,
    });
  }

  Future<bool> requestNotificationPermission() =>
      _invokeBool('requestNotificationPermission');

  /// Stored in the App Group so the extension can read it while the
  /// app is not running; the texts are the current locale's.
  Future<bool> setDisconnectNotification({
    required bool enabled,
    required String title,
    required String body,
  }) {
    return _invokeBool('setDisconnectNotification', {
      'enabled': enabled,
      'title': title,
      'body': body,
    });
  }

  Future<bool> openAppSettings() => _invokeBool('openAppSettings');

  Future<List<String>> listFontFamilies() async {
    if (!system.isIOS) {
      return const [];
    }
    try {
      return await _channel.invokeListMethod<String>('listFontFamilies') ??
          const [];
    } on PlatformException catch (error) {
      commonPrint.log(
        'iOS listFontFamilies failed: ${error.message}',
        logLevel: LogLevel.warning,
      );
      return const [];
    } on MissingPluginException {
      commonPrint.log(
        'iOS listFontFamilies is not implemented natively',
        logLevel: LogLevel.warning,
      );
      return const [];
    }
  }

  Future<bool> clearAppGroupData() => _invokeBool('clearAppGroupData');

  /// Face ID with the device passcode as fallback
  /// (`deviceOwnerAuthentication`); false when the user cancels, fails,
  /// or the device has no passcode to fall back to.
  Future<bool> authenticate(String reason) =>
      _invokeBool('authenticate', {'reason': reason});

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
  static const _themeIconNames = [
    'AppIconThemeLightPink',
    'AppIconThemeBlue',
    'AppIconThemeRed',
    'AppIconThemePink',
    'AppIconThemeOrange',
    'AppIconThemeYellow',
    'AppIconThemeGreen',
    'AppIconThemeMagenta',
    'AppIconThemeGray',
  ];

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
    final color = primaryColor ?? defaultThemeColor;
    var index = defaultPrimaryColors.indexOf(color);
    if (index < 0) {
      var best = 1 << 62;
      for (var i = 0; i < defaultPrimaryColors.length; i++) {
        final candidate = defaultPrimaryColors[i];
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
    // The primary icon already is the default pink (light and dark), so
    // a fresh install needs no switch to the identical alternate; that
    // switch only earned the system's icon-changed alert on first launch.
    if (current == null && index == 0) {
      return;
    }
    final base = _themeIconNames[index];
    final target = brightness == Brightness.dark ? '${base}Dark' : base;
    if (target != current) {
      await setAlternateIcon(target);
    }
  }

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
}

const iosServiceChannel = IOSServiceChannel();
