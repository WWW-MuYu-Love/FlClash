import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/plugins/ios_service.dart';
import 'package:fl_clash/plugins/wifi_ssid.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/on_demand.dart';
import 'package:flutter/widgets.dart';
import 'package:fl_clash/plugins/app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:native/native.dart' show NetworkState, networkChanges;

typedef SsidReader = Future<String?> Function();

class ConnectivityManager extends ConsumerStatefulWidget {
  final Function(NetworkState state)? onConnectivityChanged;
  final Stream<NetworkState>? connectivityStream;
  final SsidReader? readSsid;
  final Widget child;

  const ConnectivityManager({
    super.key,
    this.onConnectivityChanged,
    this.connectivityStream,
    this.readSsid,
    required this.child,
  });

  @override
  ConsumerState<ConnectivityManager> createState() =>
      _ConnectivityManagerState();
}

class _ConnectivityManagerState extends ConsumerState<ConnectivityManager> {
  late final StreamSubscription subscription;
  late final SsidReader _readSsid = widget.readSsid ?? wifiSsidManager.getSsid;

  int _ssidRequestId = 0;
  DateTime? _lastLiveActivityTrafficAt;
  bool _onWifi = false;

  @override
  void initState() {
    super.initState();
    final stream =
        widget.connectivityStream ??
        (system.isAndroid ? app!.networkChanges : networkChanges());
    subscription = stream.listen(_handleResults);
    if (system.isIOS) {
      syncTunnelOptionsToSystem(ref.read(vpnSettingProvider));
      ref.listenManual(
        vpnSettingProvider.select(
          (state) => (
            state.iosIncludeAllNetworks,
            state.iosExcludeLocalNetworks,
            state.iosExcludeCellularServices,
            state.iosExcludeApns,
            state.iosEnforceRoutes,
          ),
        ),
        (previous, next) {
          if (previous != next) {
            syncTunnelOptionsToSystem(ref.read(vpnSettingProvider));
          }
        },
      );
      // The Live Activity traffic snapshot only moves while the app
      // is in the foreground; the native side throttles again.
      ref.listenManual(totalTrafficProvider, (previous, next) {
        final now = DateTime.now();
        final last = _lastLiveActivityTrafficAt;
        if (last != null && now.difference(last).inSeconds < 15) {
          return;
        }
        _lastLiveActivityTrafficAt = now;
        unawaited(
          iosServiceChannel.updateLiveActivityTraffic(
            up: next.up.toInt(),
            down: next.down.toInt(),
          ),
        );
      });
      syncDisconnectNotificationToSystem(ref.read(appSettingProvider));
      ref.listenManual(
        appSettingProvider.select(
          (state) => state.iosTunnelDisconnectNotification,
        ),
        (previous, next) {
          if (previous != next) {
            syncDisconnectNotificationToSystem(ref.read(appSettingProvider));
          }
        },
      );
      ref.listenManual(loadedLocaleProvider, (previous, next) {
        if (previous != next) {
          syncDisconnectNotificationToSystem(ref.read(appSettingProvider));
        }
      });
      syncOnDemandToSystem(
        ref.read(excludeSSIDsProvider),
        ref.read(vpnSettingProvider),
      );
      ref.listenManual(excludeSSIDsProvider, (previous, next) {
        if (previous != next) {
          syncOnDemandToSystem(
            next,
            ref.read(vpnSettingProvider),
            userEdited: true,
          );
        }
      });
      ref.listenManual(
        vpnSettingProvider.select(
          (state) => (
            state.iosOnDemandWifiAction,
            state.iosOnDemandCellularAction,
            state.iosOnDemandDomainRules,
          ),
        ),
        (previous, next) {
          if (previous == null || previous == next) {
            return;
          }
          // A restored config hands over an equal list under a new
          // identity; only a real rule change re-arms after a manual stop.
          final sameRules =
              previous.$1 == next.$1 &&
              previous.$2 == next.$2 &&
              previous.$3.length == next.$3.length &&
              [
                for (var i = 0; i < next.$3.length; i++)
                  previous.$3[i] == next.$3[i],
              ].every((same) => same);
          if (!sameRules) {
            syncOnDemandToSystem(
              ref.read(excludeSSIDsProvider),
              ref.read(vpnSettingProvider),
              userEdited: true,
            );
          }
        },
      );
    }
    ref.listenManual(excludeSSIDsProvider.select((state) => state.isNotEmpty), (
      previous,
      next,
    ) {
      if (previous != next) {
        unawaited(_updateSsid());
      }
    });
    ref.listenManual(
      locationPermissionsProvider.select(
        (permission) => permission == WifiSsidPermission.granted,
      ),
      (previous, next) {
        if (previous != next) {
          unawaited(_updateSsid());
        }
      },
    );
  }

  void _handleResults(NetworkState state) {
    _onWifi = state.wifi;
    unawaited(_updateSsid());
    widget.onConnectivityChanged?.call(state);
  }

  Future<void> _updateSsid() async {
    final requestId = ++_ssidRequestId;
    // The SSID costs a blocking platform call and a location permission on
    // Android, macOS and Windows, and nothing reads it until a network is
    // excluded.
    if (!_onWifi ||
        ref.read(isDeveloperBuildProvider) ||
        ref.read(excludeSSIDsProvider).isEmpty) {
      _publishSsid(requestId, null);
      return;
    }
    try {
      final ssid = await _readSsid();
      if (_publishSsid(requestId, ssid)) {
        commonPrint.log('Wi-fi SSID: $ssid', logLevel: LogLevel.info);
      }
    } catch (error) {
      commonPrint.log(
        'Unable to read the Wi-Fi SSID: $error',
        logLevel: LogLevel.warning,
      );
      _publishSsid(requestId, null);
    }
  }

  bool _publishSsid(int requestId, String? ssid) {
    if (requestId != _ssidRequestId || !mounted) {
      return false;
    }
    ref.read(currentSSIDProvider.notifier).value = ssid;
    return true;
  }

  @override
  void dispose() {
    subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
