part of '../action.dart';

@Riverpod(keepAlive: true)
class CommonAction extends _$CommonAction {
  CoreController get _core => ref.read(coreHandlerProvider);
  StreamSubscription<TrafficSample>? _trafficSubscription;
  var _trafficFeed = TrafficFeed.off;

  // The in-app Core engine actually running; [appCoreRunningProvider]
  // is the intent, which an excluded Wi-Fi suspends without clearing.
  var _appCoreActual = false;
  Future<void> _appCoreQueue = Future.value();

  var _modeSwitchStoppingTunnel = false;

  @override
  void build() {
    ref.onDispose(() => _trafficSubscription?.cancel());
    ref.listen(coreStatusProvider, (_, _) => _syncTrafficFeed());
    if (system.isIOS) {
      // A tunnel coming up (play button, external switch, or
      // on-demand) is a run; one going down ends the run, except a
      // VPN-mode switch to proxy-only and an excluded Wi-Fi, which
      // keep the intent for the switch back / the way out.
      ref.listen(isStartProvider, (_, next) {
        if (next) {
          _modeSwitchStoppingTunnel = false;
          ref.read(iosRunIntentProvider.notifier).value = true;
          _ensureAppCore();
        } else if (_modeSwitchStoppingTunnel) {
          _modeSwitchStoppingTunnel = false;
        } else if (!ref.read(suspendProvider)) {
          ref.read(iosRunIntentProvider.notifier).value = false;
        }
      });
      ref.listen(
        vpnSettingProvider.select((state) => state.enable),
        (previous, next) {
          if (previous != null && previous != next) {
            _onVpnModeChanged(next);
          }
        },
      );
      ref.listen(currentProfileProvider.select((profile) => profile?.id), (
        _,
        next,
      ) {
        if (next != null) {
          _ensureAppCore();
        }
      });
    }
    // Like Android: joining an excluded Wi-Fi suspends the in-app
    // Core, leaving it resumes; the intent stays either way.
    ref.listen(suspendProvider, (previous, next) {
      if (!system.isIOS) {
        return;
      }
      _ensureAppCore();
      _syncAppCore();
      if (previous == true &&
          !next &&
          ref.read(iosRunIntentProvider) &&
          ref.read(vpnSettingProvider).enable &&
          !ref.read(isStartProvider) &&
          ref.read(currentProfileProvider) != null) {
        _setTunnelRunning(true);
      }
    });
    ref.listen(
      appSettingProvider.select((state) => state.onlyStatisticsProxy),
      (_, _) => _syncTrafficFeed(),
    );
  }

  // The in-app Core dies with the process and is resident by
  // default, so a relaunch brings it back whenever a profile is
  // there; the run intent only follows a tunnel already up, so
  // launching the app never establishes one by itself.
  Future<void> restoreIosResidentCore() async {
    if (ref.read(isStartProvider)) {
      ref.read(iosRunIntentProvider.notifier).value = true;
    }
    _ensureAppCore();
    await _appCoreQueue;
  }

  void _ensureAppCore() {
    if (ref.read(currentProfileProvider) == null ||
        ref.read(appCoreRunningProvider)) {
      return;
    }
    _setAppCore(true);
  }

  void toggleRunning() {
    if (system.isIOS) {
      _toggleIosRun();
      return;
    }
    final running = !ref.read(isStartProvider);
    if (!ref.read(isDeveloperBuildProvider) && _core.androidService != null) {
      final view = ref.read(androidServiceViewProvider);
      if (running && (!view.known || view.animation == true)) return;
      ref.read(androidServiceViewProvider.notifier).animate(running);
    }
    if (running && ref.read(coreStatusProvider) == CoreStatus.disconnected) {
      ref.read(setupActionProvider.notifier).resumeOnRestart();
      unawaited(
        globalState.safeRun(ref.read(coreActionProvider.notifier).restartCore),
      );
      return;
    }
    _setTunnelRunning(running);
  }

  // Author-style master switch: VPN mode on, the play button owns
  // the tunnel; VPN mode off, the run is the resident in-app Core's
  // proxy listeners, which stay up either way for the pages.
  void _toggleIosRun() {
    final running =
        !(ref.read(iosRunIntentProvider) || ref.read(isStartProvider));
    if (running && ref.read(currentProfileProvider) == null) {
      dialogs.showBanner(
        currentAppLocalizations.noProfileVpnTip,
        level: BannerLevel.error,
      );
      return;
    }
    ref.read(iosRunIntentProvider.notifier).value = running;
    _ensureAppCore();
    final vpnMode = ref.read(vpnSettingProvider).enable;
    if ((vpnMode || !running) &&
        running != ref.read(isStartProvider) &&
        !(running && ref.read(suspendProvider))) {
      _setTunnelRunning(running);
    }
  }

  // The VPN switch only selects the mode while no run is wanted;
  // mid-run it switches the run between tunnel and proxy-only.
  void _onVpnModeChanged(bool enabled) {
    _ensureAppCore();
    if (!ref.read(iosRunIntentProvider)) {
      return;
    }
    if (enabled) {
      if (ref.read(isStartProvider) || ref.read(suspendProvider)) {
        return;
      }
      if (ref.read(currentProfileProvider) == null) {
        dialogs.showBanner(
          currentAppLocalizations.noProfileVpnTip,
          level: BannerLevel.error,
        );
        return;
      }
      _setTunnelRunning(true);
    } else if (ref.read(isStartProvider)) {
      _modeSwitchStoppingTunnel = true;
      _setTunnelRunning(false);
    }
  }

  void _setTunnelRunning(bool running) {
    unawaited(
      globalState.safeRun(
        () => ref
            .read(setupActionProvider.notifier)
            .setRunning(
              running,
              initialize: running && !ref.read(initProvider),
            ),
      ),
    );
  }

  void _setAppCore(bool running) {
    ref.read(appCoreRunningProvider.notifier).value = running;
    _syncAppCore();
  }

  /// Drives the engine to the intent, held back while an excluded
  /// Wi-Fi suspends it. Serialized so a fast join/leave cannot land
  /// out of order; a failed start clears the intent, as before.
  void _syncAppCore() {
    final task = _appCoreQueue.then((_) async {
      final target =
          ref.read(appCoreRunningProvider) && !ref.read(suspendProvider);
      if (target == _appCoreActual) {
        return;
      }
      try {
        await ref
            .read(setupActionProvider.notifier)
            .setAppCoreRunning(target);
        _appCoreActual = target;
        if (target) {
          unawaited(_afterAppCoreStarted());
        } else {
          if (ref.read(coreStatusProvider) != CoreStatus.connected) {
            ref.read(proxiesActionProvider.notifier).cancelDelayTests();
            ref.read(proxiesActionProvider.notifier).syncGroupsFeed();
            unawaited(ref.read(proxiesActionProvider.notifier).reloadGroups());
          }
        }
      } catch (_) {
        if (target) {
          ref.read(appCoreRunningProvider.notifier).value = false;
        }
        rethrow;
      }
    });
    _appCoreQueue = task.then((_) {}, onError: (_) {});
    unawaited(globalState.safeRun(() => task));
  }

  /// Re-lists groups on the started Core, then tests every delay.
  Future<void> _afterAppCoreStarted() async {
    final proxies = ref.read(proxiesActionProvider.notifier);
    proxies.syncGroupsFeed();
    if (ref.read(coreStatusProvider) == CoreStatus.connected) {
      await proxies.groupsListed();
    } else {
      await proxies.reloadGroups();
    }
    // A tunnel still rising would cancel this test window on connect.
    for (var waited = 0; waited < 30; waited++) {
      final establishing =
          ref.read(iosRunIntentProvider) &&
          ref.read(vpnSettingProvider).enable &&
          ref.read(coreStatusProvider) != CoreStatus.connected;
      if (!establishing) {
        break;
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    if (!_appCoreActual ||
        !ref.read(appCoreRunningProvider) ||
        ref.read(suspendProvider)) {
      return;
    }
    proxies.syncGroupsFeed();
    await proxies.groupsListed();
    await proxies.delayTestGroups(ref.read(groupsProvider));
  }

  /// Restarts the in-app Core alone; the tunnel extension is not
  /// touched, so a running tunnel keeps running throughout.
  Future<void> restartAppCore() {
    if (system.isIOS && ref.read(currentProfileProvider) == null) {
      dialogs.showBanner(
        currentAppLocalizations.noProfileRestartCoreTip,
        level: BannerLevel.error,
      );
      return Future.value();
    }
    final task = _appCoreQueue.then((_) async {
      if (_appCoreActual) {
        await ref.read(setupActionProvider.notifier).setAppCoreRunning(false);
        _appCoreActual = false;
      }
      ref.read(appCoreRunningProvider.notifier).value = true;
      if (ref.read(suspendProvider)) {
        return;
      }
      try {
        await ref.read(setupActionProvider.notifier).setAppCoreRunning(true);
        _appCoreActual = true;
        unawaited(_afterAppCoreStarted());
      } catch (_) {
        ref.read(appCoreRunningProvider.notifier).value = false;
        rethrow;
      }
    });
    _appCoreQueue = task.then((_) {}, onError: (_) {});
    return task;
  }

  /// Re-applies the current profile to the in-app Core after a
  /// profile switch, serialized with its start/stop queue.
  Future<void> reapplyAppCore() {
    final task = _appCoreQueue.then((_) async {
      if (!_appCoreActual) {
        return;
      }
      await ref.read(setupActionProvider.notifier).setAppCoreRunning(true);
      ref.read(proxiesActionProvider.notifier).syncGroupsFeed();
      if (ref.read(coreStatusProvider) != CoreStatus.connected) {
        await ref.read(proxiesActionProvider.notifier).reloadGroups();
      }
    });
    _appCoreQueue = task.then((_) {}, onError: (_) {});
    return task;
  }

  void updateSpeedStatistics() {
    ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(showTrayTitle: !state.showTrayTitle));
  }

  void updateMonochromeTrayIcon() {
    ref
        .read(appSettingProvider.notifier)
        .update(
          (state) =>
              state.copyWith(monochromeTrayIcon: !state.monochromeTrayIcon),
        );
  }

  void updateMode() {
    ref.read(patchClashConfigProvider.notifier).update((state) {
      final index = Mode.values.indexWhere((item) => item == state.mode);
      if (index == -1) return state;
      final nextIndex = index + 1 > Mode.values.length - 1 ? 0 : index + 1;
      return state.copyWith(mode: Mode.values[nextIndex]);
    });
  }

  /// The subscription ends with [TrafficFeed.off], so a feed nobody shows
  /// costs the Core nothing.
  void setTrafficFeed(TrafficFeed feed) {
    if (_trafficFeed == feed) {
      return;
    }
    _trafficFeed = feed;
    _syncTrafficFeed();
  }

  void _syncTrafficFeed() {
    unawaited(_trafficSubscription?.cancel());
    _trafficSubscription = null;
    if (_trafficFeed == TrafficFeed.off ||
        ref.read(coreStatusProvider) != CoreStatus.connected) {
      return;
    }
    final onlyProxy = ref.read(
      appSettingProvider.select((state) => state.onlyStatisticsProxy),
    );
    _trafficSubscription = _core.api
        .watchTraffic(
          intervalMs: 1000,
          onlyProxy: onlyProxy,
          changesOnly: _trafficFeed == TrafficFeed.changesOnly,
        )
        .listen(
          (sample) {
            ref
                .read(trafficsProvider.notifier)
                .addTraffic(trafficOf(sample.up, sample.down));
            ref.read(totalTrafficProvider.notifier).value = trafficOf(
              sample.totalUp,
              sample.totalDown,
            );
          },
          onError: (Object error) => commonPrint.log(
            'traffic feed error: ${compactError(error)}',
            logLevel: coreFailureLogLevel(error),
          ),
        );
  }
}
