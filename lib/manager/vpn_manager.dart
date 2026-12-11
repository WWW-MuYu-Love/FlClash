import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/service.dart';
import 'package:fl_clash/plugins/tile.dart';
import 'package:fl_clash/providers/action.dart';
import 'package:fl_clash/providers/app.dart';
import 'package:fl_clash/providers/config.dart';
import 'package:fl_clash/providers/state.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:prism_ui/banner.dart';

class VpnManager extends ConsumerStatefulWidget {
  final Widget child;

  const VpnManager({super.key, required this.child});

  @override
  ConsumerState<VpnManager> createState() => _VpnContainerState();
}

class _VpnContainerState extends ConsumerState<VpnManager> with TileListener {
  bool _flagSyncPending = false;
  Timer? _statusRefreshTimer;
  int _statusRefreshAttempts = 0;

  @override
  void initState() {
    super.initState();
    tile?.addListener(this);
    ref.listenManual(vpnOptionsProvider.select((state) => state.value), (
      prev,
      next,
    ) {
      final running = ref.read(runningVpnOptionsProvider);
      if (next == null || prev == null || running == null) {
        return;
      }
      if (running.effective == next.effective) {
        return;
      }
      if (prev.copyWith(enable: next.enable) == next) {
        unawaited(_toggleTunnelOnly(prev: prev, next: next));
        return;
      }
      _showRestartTip();
    });
    // A failed tunnel start is otherwise silent: the dashboard shows the
    // core running while the system VPN never connects.
    ref.listenManual(tunnelErrorProvider, (prev, next) {
      if (next != null && next != prev) {
        dialogs.showBanner(
          tunnelStartFailureMessage(next, currentAppLocalizations),
          level: BannerLevel.error,
        );
      }
    });
    // The tile channel's syncRunningState never fires on a cold start with
    // the tunnel already up, because Swift records the first observation
    // without notifying. The service channel's tunnelState does report it,
    // so sync the running flag from there instead.
    ref.listenManual(tunnelStateProvider, (prev, next) {
      if (next == TunnelState.connected) {
        _syncFlagIfTunnelUp();
        unawaited(_logTunnelDiagnostics());
      }
    });
    // A tunnel already connected before init finished fires the listener
    // above while setRunning still no-ops, and never fires again. Re-run
    // the sync once init completes.
    ref.listenManual(initProvider, (prev, next) {
      if (next == true) {
        _syncFlagIfTunnelUp();
      }
    });
    _scheduleDelayedStatusRefresh();
  }

  /// The launch-time manager read can be stale while the tunnel runs.
  /// Re-read it after it settles; the fresh state only ever sets the flag.
  void _scheduleDelayedStatusRefresh() {
    if (!system.isIOS) {
      return;
    }
    _statusRefreshTimer?.cancel();
    _statusRefreshTimer = Timer(
      const Duration(seconds: 2),
      _onDelayedStatusRefresh,
    );
  }

  void _onDelayedStatusRefresh() {
    _statusRefreshTimer = null;
    if (ref.read(runningVpnOptionsProvider) != null) {
      return;
    }
    if (ref.read(tunnelStateProvider) == TunnelState.connected) {
      return;
    }
    if (_statusRefreshAttempts >= 2) {
      return;
    }
    _statusRefreshAttempts++;
    unawaited(_refreshTunnelState());
    _scheduleDelayedStatusRefresh();
  }

  Future<void> _refreshTunnelState() async {
    try {
      await Service().refreshTunnelState();
    } catch (error) {
      commonPrint.log(
        'tunnel state refresh failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  String? _lastTunnelDiagnostics;

  Future<void> _logTunnelDiagnostics() async {
    if (!system.isIOS) {
      return;
    }
    try {
      final diagnostics = await Service().getTunnelDiagnostics();
      if (diagnostics == null || diagnostics == _lastTunnelDiagnostics) {
        return;
      }
      _lastTunnelDiagnostics = diagnostics;
      commonPrint.log('tunnel-probe diagnostics: $diagnostics');
    } catch (error) {
      commonPrint.log(
        'tunnel-probe diagnostics failed: ${compactError(error)}',
        logLevel: LogLevel.warning,
      );
    }
  }

  void _syncFlagIfTunnelUp() {
    if (_flagSyncPending) {
      return;
    }
    if (ref.read(runningVpnOptionsProvider) != null) {
      return;
    }
    if (ref.read(tunnelStateProvider) != TunnelState.connected) {
      return;
    }
    _flagSyncPending = true;
    unawaited(
      ref.read(setupActionProvider.notifier).setRunning(true).whenComplete(() {
        // Only allow a retry when the flag is still unset, meaning the
        // sync did not land. A set flag blocks later calls by itself.
        if (ref.read(runningVpnOptionsProvider) == null) {
          _flagSyncPending = false;
        }
      }),
    );
  }

  @override
  void dispose() {
    _statusRefreshTimer?.cancel();
    tile?.removeListener(this);
    super.dispose();
  }

  @override
  void onSyncRunningState(bool running) {
    if (!ref.read(initProvider)) {
      return;
    }
    if (running) {
      ref
          .read(vpnSettingProvider.notifier)
          .update((state) => state.copyWith(enable: true));
      if (!ref.read(isStartProvider)) {
        unawaited(ref.read(setupActionProvider.notifier).setRunning(true));
      }
      // iOS: the core lives in the extension, so a tunnel that just came
      // up means the core is back. A start failure earlier left the
      // status disconnected, which keeps the route watch from running and
      // every probe answer looking stale; report it connected again.
      if (system.isIOS) {
        ref.read(coreStatusProvider.notifier).value = CoreStatus.connected;
      }
      return;
    }
    // The tunnel went away. On iOS the core lives in the extension,
    // so a dead tunnel means the core is gone; report it disconnected
    // even when the switch was already flipped off (the guard below
    // skips only the enable=false recovery).
    if (system.isIOS) {
      ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    }
    if (!ref.read(isStartProvider) ||
        !ref.read(vpnSettingProvider).enable ||
        ref.read(suspendProvider)) {
      return;
    }
    ref
        .read(vpnSettingProvider.notifier)
        .update((state) => state.copyWith(enable: false));
  }

  void _showRestartTip() {
    dialogs.showBanner(
      currentAppLocalizations.vpnConfigChangeDetected,
      level: BannerLevel.warning,
      onTap: () {
        unawaited(ref.read(setupActionProvider.notifier).restartVpn());
      },
    );
  }

  Future<void> _toggleTunnelOnly({
    required VpnOptions prev,
    required VpnOptions next,
  }) async {
    final bool handled;
    try {
      handled = await ref
          .read(setupActionProvider.notifier)
          .setTunnelEnabled(next.enable);
    } catch (error, s) {
      commonPrint.log(
        'toggleTunnelOnly ===> ${compactError(error)}, $s',
        logLevel: LogLevel.error,
      );
      if (next.enable) {
        // The tunnel never started: put the switch back where it was.
        ref
            .read(vpnSettingProvider.notifier)
            .update((state) => state.copyWith(enable: prev.enable));
      }
      dialogs.showBanner(
        userFacingErrorMessage(error, currentAppLocalizations),
        level: BannerLevel.error,
      );
      return;
    }
    if (!handled) {
      _showRestartTip();
      return;
    }
    ref.read(runningVpnOptionsProvider.notifier).value = next;
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
  }
}
