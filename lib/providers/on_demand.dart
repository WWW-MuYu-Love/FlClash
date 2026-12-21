import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/battery.dart';
import 'package:fl_clash/plugins/ios_service.dart';
import 'package:fl_clash/plugins/wifi_ssid.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app.dart';
import 'config.dart';

part 'generated/on_demand.g.dart';

/// iOS leaves the excluded networks to the system on-demand rules, which
/// disconnect on them and reconnect elsewhere, so the list is handed over
/// whole whenever it changes and once at startup.
void syncOnDemandToSystem(
  List<String> excludeSSIDs, {
  bool userEdited = false,
}) {
  if (!system.isIOS) {
    return;
  }
  unawaited(
    iosServiceChannel.setOnDemand(excludeSSIDs, userEdited: userEdited),
  );
}

/// The iOS system tunnel options live in the VPN configuration, so
/// they are handed over whole at startup and whenever one changes;
/// a running tunnel applies them on its next restart.
void syncTunnelOptionsToSystem(VpnProps vpnProps) {
  if (!system.isIOS) {
    return;
  }
  unawaited(
    iosServiceChannel.setTunnelOptions(
      includeAllNetworks: vpnProps.iosIncludeAllNetworks,
      excludeLocalNetworks: vpnProps.iosExcludeLocalNetworks,
      excludeCellularServices: vpnProps.iosExcludeCellularServices,
      excludeApns: vpnProps.iosExcludeApns,
      enforceRoutes: vpnProps.iosEnforceRoutes,
    ),
  );
}

/// The disconnect alert switch and its texts live in the App Group,
/// where both the app and the extension read them.
void syncDisconnectNotificationToSystem(AppSettingProps appSetting) {
  if (!system.isIOS) {
    return;
  }
  final l = currentAppLocalizations;
  unawaited(
    iosServiceChannel.setDisconnectNotification(
      enabled: appSetting.iosTunnelDisconnectNotification,
      title: l.tunnelDisconnectedTitle,
      body: l.tunnelDisconnectedBody,
    ),
  );
}

@Riverpod(keepAlive: true)
class LocationPermissions extends _$LocationPermissions {
  bool _requesting = false;
  bool _autoRequested = false;

  @override
  WifiSsidPermission build() => WifiSsidPermission.denied;

  /// Only a request can tell a permanent denial apart, so a check leaves that
  /// answer in place until it sees the grant.
  Future<void> refresh() async {
    if (ref.read(isDeveloperBuildProvider)) {
      return;
    }
    final WifiSsidPermission permission;
    try {
      permission = await wifiSsidManager.checkPermission();
    } catch (error) {
      commonPrint.log(
        'checkPermission error $error',
        logLevel: LogLevel.warning,
      );
      return;
    }
    if (permission == WifiSsidPermission.granted ||
        state != WifiSsidPermission.permanentlyDenied) {
      state = permission;
    }
    if (ref.read(excludeSSIDsProvider).isEmpty) {
      _autoRequested = false;
      return;
    }
    if (permission != WifiSsidPermission.denied || _autoRequested) {
      return;
    }
    try {
      _autoRequested = await request() != null;
    } on PlatformException catch (error) {
      commonPrint.log(
        'requestPermission error $error',
        logLevel: LogLevel.warning,
      );
    }
  }

  /// Null while another request is showing, so only the caller that raised
  /// the prompt follows up on the answer.
  Future<WifiSsidPermission?> request() async {
    if (_requesting) {
      return null;
    }
    _requesting = true;
    try {
      final permission = await wifiSsidManager.requestPermission();
      state = permission;
      return permission;
    } finally {
      _requesting = false;
    }
  }
}

@riverpod
class BatteryOptimizationIgnored extends _$BatteryOptimizationIgnored {
  bool _requesting = false;

  @protected
  BatteryOptimization? get plugin => batteryOptimization;

  @override
  Stream<bool> build() => plugin?.onChanged ?? Stream.value(true);

  Future<void> request() async {
    final plugin = this.plugin;
    if (plugin == null || _requesting) {
      return;
    }
    _requesting = true;
    try {
      await plugin.requestIgnore();
    } on PlatformException catch (error) {
      commonPrint.log(
        'requestIgnoreOptimizations error $error',
        logLevel: LogLevel.warning,
      );
    } finally {
      _requesting = false;
    }
  }
}
