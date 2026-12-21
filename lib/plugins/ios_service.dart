import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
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

  /// An empty list turns the system on-demand rules off. Only a list
  /// edit counts as intent to re-arm after a manual stop paused them.
  Future<bool> setOnDemand(
    List<String> excludedSsids, {
    bool userEdited = false,
  }) {
    return _invokeBool('setOnDemand', {
      'enabled': excludedSsids.isNotEmpty,
      'excludedSsids': excludedSsids,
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
