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

/// iOS leaves the on-demand rules to the system, which disconnects on
/// excluded networks and reconnects elsewhere, so the whole rule set is
/// handed over whenever part of it changes and once at startup.
void syncOnDemandToSystem(
  List<String> excludeSSIDs,
  VpnProps vpnProps, {
  bool userEdited = false,
}) {
  if (!system.isIOS) {
    return;
  }
  unawaited(
    iosServiceChannel.setOnDemand(
      excludedSsids: excludeSSIDs,
      wifiAction: vpnProps.iosOnDemandWifiAction,
      cellularAction: vpnProps.iosOnDemandCellularAction,
      domainRules: vpnProps.iosOnDemandDomainRules,
      userEdited: userEdited,
    ),
  );
}

/// A pasted URL becomes the bare domain the system matches on: scheme,
/// userinfo, port and path are dropped and the rest lower-cased.
String normalizeOnDemandDomain(String value) {
  var domain = value.trim().toLowerCase();
  final schemeEnd = domain.indexOf('://');
  if (schemeEnd >= 0) {
    domain = domain.substring(schemeEnd + 3);
  }
  final pathStart = domain.indexOf('/');
  if (pathStart >= 0) {
    domain = domain.substring(0, pathStart);
  }
  final userinfoEnd = domain.lastIndexOf('@');
  if (userinfoEnd >= 0) {
    domain = domain.substring(userinfoEnd + 1);
  }
  final portStart = domain.lastIndexOf(':');
  if (portStart >= 0) {
    domain = domain.substring(0, portStart);
  }
  while (domain.endsWith('.')) {
    domain = domain.substring(0, domain.length - 1);
  }
  return domain;
}

final _onDemandDomainLabel = RegExp(
  r'^(\*|[a-z0-9]([a-z0-9-]{0,61}[a-z0-9])?)$',
);

bool isValidOnDemandDomain(String domain) {
  return domain.isNotEmpty &&
      domain.length <= 253 &&
      domain.split('.').every(_onDemandDomainLabel.hasMatch);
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
