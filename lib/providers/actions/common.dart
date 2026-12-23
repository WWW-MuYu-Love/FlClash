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

  @override
  void build() {
    ref.onDispose(() => _trafficSubscription?.cancel());
    ref.listen(coreStatusProvider, (_, _) => _syncTrafficFeed());
    // iOS linkage: a tunnel coming up (VPN switch, external switch, or
    // on-demand, seen on return to foreground) brings the in-app Core
    // up with it; the tunnel going down leaves the Core alone.
    ref.listen(isStartProvider, (_, next) {
      if (system.isIOS && next && !ref.read(appCoreRunningProvider)) {
        _setAppCore(true);
      }
    });
    // Like Android: joining an excluded Wi-Fi suspends the in-app
    // Core, leaving it resumes; the intent stays either way.
    ref.listen(suspendProvider, (_, _) {
      if (system.isIOS) {
        _syncAppCore();
      }
    });
    ref.listen(
      appSettingProvider.select((state) => state.onlyStatisticsProxy),
      (_, _) => _syncTrafficFeed(),
    );
    if (system.isIOS) {
      ref.listen(appCoreRunningProvider, (_, next) {
        unawaited(preferences.setAppCoreIntent(next));
      });
      unawaited(_restoreAppCore());
    }
  }

  // The in-app Core dies with the process; on relaunch it comes back
  // when it was left on, or when the tunnel is already up.
  Future<void> _restoreAppCore() async {
    final intent = await preferences.getAppCoreIntent();
    if (ref.read(appCoreRunningProvider)) {
      return;
    }
    if (intent || ref.read(isStartProvider)) {
      _setAppCore(true);
    }
  }

  void toggleRunning() {
    final running = !ref.read(isStartProvider);
    if (running && system.isIOS && ref.read(currentProfileProvider) == null) {
      dialogs.showBanner(
        currentAppLocalizations.noProfileVpnTip,
        level: BannerLevel.error,
      );
      return;
    }
    if (!ref.read(isDeveloperBuildProvider) && _core.androidService != null) {
      final view = ref.read(androidServiceViewProvider);
      if (running && (!view.known || view.animation == true)) return;
      ref.read(androidServiceViewProvider.notifier).animate(running);
    }
    if (running &&
        !system.isIOS &&
        ref.read(coreStatusProvider) == CoreStatus.disconnected) {
      ref.read(setupActionProvider.notifier).resumeOnRestart();
      unawaited(
        globalState.safeRun(ref.read(coreActionProvider.notifier).restartCore),
      );
      return;
    }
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

  /// iOS status-card play button: toggles the in-app Core. Turning it
  /// on never starts the tunnel; turning it off takes the tunnel down
  /// with it, as the Core is the master switch.
  void toggleAppCore() {
    final running = !ref.read(appCoreRunningProvider);
    if (!running && ref.read(isStartProvider)) {
      toggleRunning();
    }
    _setAppCore(running);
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
          }
          ref.read(proxiesActionProvider.notifier).syncGroupsFeed();
          unawaited(ref.read(proxiesActionProvider.notifier).reloadGroups());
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
    await proxies.reloadGroups();
    if (!_appCoreActual ||
        !ref.read(appCoreRunningProvider) ||
        ref.read(suspendProvider)) {
      return;
    }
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
      await ref.read(proxiesActionProvider.notifier).reloadGroups();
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
