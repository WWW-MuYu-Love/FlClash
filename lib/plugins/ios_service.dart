import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/services.dart';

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
  /// Moves a theme-color alternate icon to the set matching [brightness]
  /// (light plate, or the Dark-suffixed black plate). The primary icon
  /// needs nothing: its asset catalog carries a dark variant the system
  /// swaps itself. Named icons have no pair and stay put.
  Future<void> syncAlternateIconAppearance(Brightness brightness) async {
    final (ok, current) = await alternateIconName();
    if (!ok || current == null || !current.startsWith('AppIconTheme')) {
      return;
    }
    final base = current.endsWith('Dark')
        ? current.substring(0, current.length - 4)
        : current;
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
