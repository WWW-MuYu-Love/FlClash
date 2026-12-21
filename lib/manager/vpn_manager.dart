import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/banner.dart';

final _vpnRestartTargetProvider = Provider.autoDispose<VpnRestartTarget?>((
  ref,
) {
  final view = ref.watch(androidServiceViewProvider);
  final observed = view.last;
  if (observed == null || !view.known || !observed.settled || observed.paused) {
    return null;
  }
  final id = observed.run;
  if (id == null || ref.watch(coreStatusProvider) != CoreStatus.connected) {
    return null;
  }
  final requested = ref.watch(
    vpnOptionsProvider.select((state) => state.value?.effective),
  );
  final running = observed.actual?.options.effective;
  if (requested != null && running != null && running != requested) {
    return (options: requested, id: id);
  }
  return null;
});

/// iOS settings the running tunnel only reads at start: the five
/// NEVPNProtocol switches, loopback, DNS match domains, MTU,
/// congestion controller and TUN routes. Everything else (DNS,
/// MITM, on-demand rules) applies live through the core patch or
/// the system rule sync, so it is not part of this key.
final _iosTunnelSettingsKeyProvider = Provider.autoDispose<String>((ref) {
  final vpn = ref.watch(vpnSettingProvider);
  final tun = ref.watch(
    patchClashConfigProvider.select((state) => state.tun),
  );
  final bypassPrivate = ref.watch(
    networkSettingProvider.select((state) => state.bypassPrivateRoute),
  );
  return [
    vpn.iosIncludeAllNetworks,
    vpn.iosExcludeLocalNetworks,
    vpn.iosExcludeCellularServices,
    vpn.iosExcludeApns,
    vpn.iosEnforceRoutes,
    vpn.iosLoopbackDevice,
    vpn.iosDnsMatchDomains.join(','),
    tun.mtu,
    tun.congestionController,
    tun.routeAddress.join(','),
    tun.routeExcludeAddress.join(','),
    bypassPrivate,
  ].join('|');
});

class VpnManager extends ConsumerStatefulWidget {
  final Widget child;

  const VpnManager({super.key, required this.child});

  @override
  ConsumerState<VpnManager> createState() => _VpnContainerState();
}

class _VpnContainerState extends ConsumerState<VpnManager> {
  String? _iosRunningKey;
  String? _iosBannerKey;

  @override
  void initState() {
    super.initState();
    ref.listenManual(_vpnRestartTargetProvider, (prev, next) {
      if (next != null && prev != next) {
        _showRestartTip(next);
      }
    });
    if (system.isIOS) {
      if (ref.read(isStartProvider)) {
        _iosRunningKey = ref.read(_iosTunnelSettingsKeyProvider);
      }
      ref.listenManual(isStartProvider, (prev, next) {
        _iosRunningKey = next
            ? ref.read(_iosTunnelSettingsKeyProvider)
            : null;
        _iosBannerKey = null;
      });
      ref.listenManual(_iosTunnelSettingsKeyProvider, (prev, next) {
        if (!ref.read(isStartProvider) ||
            _iosRunningKey == null ||
            next == _iosRunningKey ||
            next == _iosBannerKey) {
          return;
        }
        _iosBannerKey = next;
        dialogs.showBanner(
          currentAppLocalizations.vpnConfigChangeDetected,
          level: BannerLevel.warning,
          onTap: () {
            if (!mounted || !ref.read(isStartProvider)) return;
            unawaited(_restartIosTunnel());
          },
        );
      });
    }
  }

  Future<void> _restartIosTunnel() async {
    final setup = ref.read(setupActionProvider.notifier);
    await setup.setRunning(false);
    await setup.setRunning(true);
  }

  void _showRestartTip(VpnRestartTarget target) {
    dialogs.showBanner(
      currentAppLocalizations.vpnConfigChangeDetected,
      level: BannerLevel.warning,
      onTap: () {
        if (!mounted || ref.read(_vpnRestartTargetProvider) != target) return;
        unawaited(ref.read(setupActionProvider.notifier).restartVpn(target));
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
