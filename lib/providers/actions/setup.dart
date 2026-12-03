part of '../action.dart';

enum _SetupTaskResult { completed, handoffToCoreRestart, failed }

typedef _SetupInputs = (
  SetupState,
  PatchClashConfig,
  NetworkProps,
  SetupParams,
);

typedef BuiltProfile = ({
  String yaml,
  String md5,
  ConfigCounts counts,
  SetupBase? base,
});

class _RunRequest {
  final bool running;
  final bool initialize;

  /// Adopts a run the Android service has, config and groups alike.
  final bool resume;
  final DateTime? previousStartTime;

  const _RunRequest({
    required this.running,
    required this.initialize,
    required this.resume,
    required this.previousStartTime,
  });
}

/// Retries a 9090 push twice: a tunnel that just restarted answers a moment later.
Future<bool> _pushToExternalController(Future<bool> Function() attempt) async {
  const backoff = [Duration(milliseconds: 500), Duration(seconds: 1)];
  for (var attemptIndex = 0; ; attemptIndex++) {
    if (await attempt()) {
      return true;
    }
    if (attemptIndex >= backoff.length) {
      return false;
    }
    await Future.delayed(backoff[attemptIndex]);
  }
}

// The fields mihomo's PATCH /configs schema decodes, including the tun
// block: its coreJson carries enable, device, stack and auto-route, which
// is every tun field the schema takes that this config owns.
Map<String, Object?> _patchConfigsBody(UpdateParams params) {
  final json = params.toJson();
  final body = <String, Object?>{
    'mode': json['mode'],
    'log-level': json['log-level'],
    'mixed-port': json['mixed-port'],
    'allow-lan': json['allow-lan'],
    'find-process-mode': json['find-process-mode'],
    'tun': json['tun'],
  };
  if (params.ipv6 != null) {
    body['ipv6'] = params.ipv6;
  }
  if (params.tcpConcurrent != null) {
    body['tcp-concurrent'] = params.tcpConcurrent;
  }
  return body;
}

const _closestBeats = Duration(milliseconds: 500);

int _nextRunTime(int? shown, Duration elapsed) {
  final rounded = (elapsed.inMilliseconds / 1000).round() * 1000;
  if (shown == null) {
    return rounded;
  }
  final next = shown + 1000;
  return (next - elapsed.inMilliseconds).abs() > 1000 ? rounded : next;
}

@Riverpod(keepAlive: true)
class SetupAction extends _$SetupAction {
  CoreController get _core => ref.read(coreHandlerProvider);

  Timer? _runtimeTimer;
  final _setupScheduler = SerialTaskScheduler();
  final _listenerScheduler = SerialTaskScheduler();
  _RunRequest? _latestRunRequest;
  Future<void>? _initialRun;
  DateTime? _startTime;
  DateTime? _runTimeMovedAt;
  var _resumeOnRestart = false;
  ({String digest, Set<String> names})? _outboundNames;
  _SetupInputs? _appliedInputs;
  var _lastPushDuration = Duration.zero;
  var _pendingForceApply = false;
  // The last PATCH body, encoded: mapEquals is shallow and the tun block
  // is a nested map, so a fresh equal body would otherwise patch again.
  String? _lastPatchedConfigBody;

  @override
  void build() {
    ref.onDispose(_stopRuntimeTicker);
    ref.listen(appVisibleProvider, (_, _) => _syncRuntimeTicker());
    ref.listen(
      appSettingProvider.select((state) => state.showTrayTitle),
      (_, _) => _syncRuntimeTicker(),
    );
  }

  bool get _isTrafficShown =>
      ref.read(appVisibleProvider) ||
      (system.isMacOS &&
          !ref.read(safeModeProvider) &&
          ref.read(appSettingProvider).showTrayTitle);

  SetupParams get _setupParams => SetupParams(
    selectedMap: ref.read(selectedMapProvider),
    options: ref.read(coreOptionsProvider),
  );

  // The selection reaches the Core through changeProxy, not through an apply.
  SetupParams get _appliedParams =>
      _setupParams.copyWith(selectedMap: const {});

  Future<bool> fullSetup() async {
    if (!ref.read(initProvider)) return true;
    ref.read(proxiesActionProvider.notifier).cancelDelayTests();
    ref.read(delayDataSourceProvider.notifier).value = {};
    // FullSetup restarts the tunnel when it is up, and the extension reads
    // the new config from shared state at start, so a missed push needs no
    // report at all.
    final setupResult = applyProfile(force: true, restartFollows: true);
    ref.read(logsProvider.notifier).value = FixedList(maxLogsLength);
    ref.read(requestsProvider.notifier).value = ConnectionLog(
      maxRequestsLength,
    );
    ref.read(dnsQueriesProvider.notifier).value = FixedList(
      maxDnsQueriesLength,
    );
    ref.read(dnsQueryCountProvider.notifier).value = 0;
    ref.read(requestCountProvider.notifier).value = 0;
    try {
      final ok = await setupResult;
      // Only a restart moves the connections already open onto the new profile.
      if (ok && ref.read(runningVpnOptionsProvider)?.enable == true) {
        await restartVpn();
      }
      return ok;
    } catch (e, s) {
      commonPrint.log('fullSetup ===> ${compactError(e)}, $s');
      return false;
    }
  }

  void _setLocalRunning(bool running) {
    _stopRuntimeTicker();
    unawaited(
      ref
          .read(trafficStatisticsRecorderProvider.notifier)
          .noteTunnelRunning(running),
    );
    if (!running) {
      _startTime = null;
      debouncer.cancel(FunctionTag.applyProfile);
      _pendingForceApply = false;
      _updateRunTime();
      return;
    }

    _startTime ??= DateTime.now();
    _updateRunTime();
    _syncRuntimeTicker();
  }

  void _syncRuntimeTicker() {
    if (_startTime == null || !_isTrafficShown) {
      _stopRuntimeTicker();
      return;
    }
    if (_runtimeTimer != null) {
      return;
    }
    _refreshRunningState();
    _runtimeTimer = Timer.periodic(
      const Duration(seconds: 1),
      (_) => _refreshRunningState(),
    );
  }

  void _stopRuntimeTicker() {
    _runtimeTimer?.cancel();
    _runtimeTimer = null;
  }

  // The runtime waits for its tick's traffic, so both redraw in one frame.
  void _refreshRunningState() {
    unawaited(
      ref
          .read(commonActionProvider.notifier)
          .updateTraffic()
          .whenComplete(_updateRunTime),
    );
  }

  void _updateRunTime() {
    final startTime = _startTime;
    final runTime = ref.read(runTimeProvider.notifier);
    if (startTime == null) {
      _runTimeMovedAt = null;
      runTime.value = null;
      return;
    }
    final now = DateTime.now();
    final movedAt = _runTimeMovedAt;
    // Starting sets it just before the first tick's read returns.
    if (movedAt != null && now.difference(movedAt) < _closestBeats) {
      return;
    }
    _runTimeMovedAt = now;
    runTime.value = _nextRunTime(runTime.value, now.difference(startTime));
  }

  @protected
  Future<DateTime?> serviceStartTime() async => service?.getRunTime();

  Future<void> initStatus() async {
    if (_initialRun == null) {
      await _restoreStatus();
    }
    Future<void>? joined;
    while (!identical(joined, _initialRun)) {
      joined = _initialRun;
      await joined;
    }
  }

  Future<void> _restoreStatus() async {
    final startTime = await serviceStartTime();
    final running = startTime?.isBeforeNow ?? false;
    final digest = running ? await preferences.getAppliedConfigMd5() : null;
    if (_initialRun != null) {
      return;
    }
    _startTime = startTime;
    if (running) {
      globalState.lastConfigMd5 = digest;
      await _run(true, initialize: true, resume: true);
    } else if (ref.read(appSettingProvider).autoRun) {
      await setRunning(true, initialize: true);
    } else {
      await globalState.safeRun(() => applyProfile(force: true));
    }
  }

  bool get wantsRunning => ref.read(isStartProvider) || _resumeOnRestart;

  /// The lost session gets no stop; work begun for the old run stops counting.
  void onCoreLost() {
    if (_startTime == null) {
      return;
    }
    _resumeOnRestart = true;
    _latestRunRequest = null;
    _setLocalRunning(false);
    ref.read(runningVpnOptionsProvider.notifier).value = null;
  }

  void resumeOnRestart() {
    _resumeOnRestart = true;
  }

  Future<bool> setRunning(bool running, {bool initialize = false}) {
    if (running && !initialize && !ref.read(initProvider)) {
      return Future.value(true);
    }
    return _run(running, initialize: running && initialize);
  }

  Future<bool> _run(
    bool running, {
    required bool initialize,
    bool resume = false,
  }) {
    final request = _RunRequest(
      running: running,
      initialize: initialize,
      resume: resume,
      previousStartTime: _startTime,
    );
    _latestRunRequest = request;
    _resumeOnRestart = false;
    _setLocalRunning(running);
    commonPrint.log(
      'run running=$running initialize=$initialize resume=$resume',
    );
    final task = running ? _start(request) : _stop(request);
    if (initialize || _initialRun != null && !ref.read(initProvider)) {
      // The caller reports the outcome. Bootstrap waits for the transition to settle.
      _initialRun = task.then<void>((_) {}, onError: (Object _) {});
    }
    return task;
  }

  Future<bool> _start(_RunRequest request) async {
    if (request.initialize) {
      var applied = false;
      try {
        applied = await applyProfile(
          force: !request.resume,
          preloadInvoke: () => _startCoreRunning(request),
        );
      } catch (error) {
        if (_isCurrent(request)) {
          dialogs.showBanner(
            userFacingErrorMessage(error, currentAppLocalizations),
            level: BannerLevel.error,
          );
        }
      }
      if (!applied && _isCurrent(request)) {
        await globalState.safeRun(() => setRunning(false));
      }
      return applied;
    }

    try {
      await _syncSharedState();
      await _startCoreRunning(request);
    } catch (_) {
      _rollbackRunning(request);
      rethrow;
    }
    final applied = await inputsApplied();
    if (_isCurrent(request) && !applied) {
      applyProfileDebounce(force: true, silence: true);
    }
    return true;
  }

  Future<void> _startCoreRunning(_RunRequest request) async {
    try {
      await _setCoreRunning(request);
    } catch (error) {
      if (_isCurrent(request) || !_isUnanswered(error)) {
        rethrow;
      }
    }
  }

  Future<bool> _stop(_RunRequest request) async {
    (Object, StackTrace)? unanswered;
    try {
      await _setCoreRunning(request);
    } catch (error, stackTrace) {
      if (!_isUnanswered(error)) {
        _rollbackRunning(request);
        rethrow;
      }
      unanswered = (error, stackTrace);
    }
    if (!_isCurrent(request)) {
      return true;
    }
    resetCoreTraffic();
    ref.read(trafficsProvider.notifier).clear();
    ref.read(totalTrafficProvider.notifier).value = const Traffic();
    // A silent Core is gone or hung; running again would proxy traffic to it.
    if (unanswered case (final error, final stackTrace)) {
      Error.throwWithStackTrace(error, stackTrace);
    }
    ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
    return true;
  }

  Future<void> _setCoreRunning(_RunRequest request) {
    return _listenerScheduler.run(() async {
      if (!_isCurrent(request) ||
          request.running && ref.read(suspendProvider) ||
          ref.read(safeModeProvider)) {
        final reason = !_isCurrent(request)
            ? 'stale request'
            : request.running && ref.read(suspendProvider)
            ? 'suspended'
            : 'safe mode';
        commonPrint.log('flag skip: $reason', logLevel: LogLevel.warning);
        return;
      }
      await _setListening(request.running, adoptRunning: !request.initialize);
    });
  }

  Future<void> _setListening(bool running, {bool adoptRunning = false}) async {
    final vpnOptions = await ref.read(vpnOptionsProvider.future);
    // Adopting a live tunnel must not restart it via the service.
    final adopt =
        adoptRunning &&
        running &&
        ref.read(tunnelStateProvider) == TunnelState.connected;
    commonPrint.log(
      'flag set listening: ${adopt ? 'adopt running tunnel' : 'drive service'} '
      'tunnelState=${ref.read(tunnelStateProvider)}',
      logLevel: LogLevel.warning,
    );
    if (!adopt) {
      try {
        await setCoreRunning(running);
      } catch (error) {
        commonPrint.log(
          'flag set failed: ${compactError(error)}',
          logLevel: LogLevel.warning,
        );
        if (_isUnanswered(error)) {
          ref.read(runningVpnOptionsProvider.notifier).value = null;
        }
        rethrow;
      }
    }
    ref.read(runningVpnOptionsProvider.notifier).value = running
        ? vpnOptions
        : null;
    commonPrint.log('flag set: running=$running');
  }

  bool _isUnanswered(Object error) =>
      isUnansweredCoreError(error) ||
      error is CoreMethodException && error.code == 'service_refused';

  /// An excluded SSID parks the listener without ending the run.
  void syncSuspend() {
    debouncer.call(FunctionTag.suspend, () {
      return _listenerScheduler.run(() async {
        if (!ref.read(isStartProvider) || ref.read(safeModeProvider)) {
          return;
        }
        try {
          await _setListening(!ref.read(suspendProvider));
        } catch (error) {
          if (!_isUnanswered(error)) {
            rethrow;
          }
        }
      });
    });
  }

  /// Restarts the run and re-applies the profile, so a setting the banner
  /// was raised for reaches the extension. A plain stop/start only flips
  /// the listeners and leaves the extension on the old config.
  Future<void> restartVpn() async {
    if (!ref.read(isStartProvider)) {
      return;
    }
    await setRunning(false);
    if (await setRunning(true, initialize: true)) {
      // The stop above reports the core disconnected, and only the
      // cold-start path ever reports it connected again.
      ref.read(coreStatusProvider.notifier).value = CoreStatus.connected;
    }
  }

  @visibleForTesting
  bool get isIOSHandover => system.isIOS;

  @visibleForTesting
  Duration get tunnelSettleTimeout => const Duration(seconds: 3);

  @visibleForTesting
  Duration get tunnelSettlePollInterval => const Duration(milliseconds: 100);

  /// iOS only: move just the listeners across a VPN-switch flip, while the
  /// Core keeps running. False off iOS, where the switch still needs a
  /// service restart.
  Future<bool> setTunnelEnabled(bool enable) async {
    if (!isIOSHandover) {
      return false;
    }
    return _listenerScheduler.run(() async {
      if (!ref.read(isStartProvider)) {
        return true;
      }
      commonPrint.log('tunnel enabled=$enable');
      // The extension core owns the listeners, so a flip only starts or
      // stops the tunnel: turning it off leaves no core behind.
      if (enable) {
        // The extension reads the shared state when the tunnel starts.
        await _syncSharedState();
        await setCoreRunning(true);
      } else {
        await setCoreRunning(false);
        await _waitForTunnelStopped();
        // iOS: the core lives in the extension, so a stopped tunnel
        // means the core is gone; report it disconnected.
        if (system.isIOS) {
          ref.read(coreStatusProvider.notifier).value = CoreStatus.disconnected;
        }
      }
      return true;
    });
  }

  Future<void> _waitForTunnelStopped() async {
    if (ref.read(tunnelStateProvider) == TunnelState.disconnected) {
      return;
    }
    final deadline = DateTime.now().add(tunnelSettleTimeout);
    while (ref.read(tunnelStateProvider) != TunnelState.disconnected) {
      if (DateTime.now().isAfter(deadline)) {
        commonPrint.log(
          'tunnel settle timed out; stopping anyway',
          logLevel: LogLevel.warning,
        );
        return;
      }
      await Future.delayed(tunnelSettlePollInterval);
    }
  }

  void _rollbackRunning(_RunRequest request) {
    if (!_isCurrent(request)) {
      return;
    }
    _startTime = request.previousStartTime;
    _setLocalRunning(!request.running);
  }

  bool _isCurrent(_RunRequest request) => identical(_latestRunRequest, request);

  Future<void> updateConfigDebounce() async {
    debouncer.call(FunctionTag.updateConfig, updateConfig);
  }

  @protected
  Future<void> setCoreRunning(bool running) {
    return running ? _core.startListener() : _core.stopListener();
  }

  @protected
  void resetCoreTraffic() {
    // iOS only: traffic.reset is XPC-only and the extension never
    // answers it.
    if (!system.isIOS) {
      _core.resetTraffic();
    }
  }

  Future<bool> _patchExtensionConfig(
    UpdateParams params,
    PatchClashConfig effective,
  ) async {
    if (ref.read(runningVpnOptionsProvider)?.enable != true) {
      commonPrint.log(
        'updateConfig: 9090 PATCH skipped, the tunnel is not running',
        logLevel: LogLevel.warning,
      );
      return false;
    }
    if (effective.externalController.value.isEmpty) {
      commonPrint.log(
        'updateConfig: 9090 PATCH skipped, no external controller address',
        logLevel: LogLevel.warning,
      );
      return false;
    }
    final body = _patchConfigsBody(params);
    final encodedBody = jsonEncode(body);
    if (encodedBody == _lastPatchedConfigBody) {
      commonPrint.log(
        'updateConfig: 9090 PATCH skipped, the body is unchanged',
        logLevel: LogLevel.debug,
      );
      return false;
    }
    final patched = await _pushToExternalController(
      () => ref.read(externalControllerClientProvider).patchConfigs(body),
    );
    if (patched) {
      _lastPatchedConfigBody = encodedBody;
      commonPrint.log(
        'updateConfig: pushed UpdateParams to the extension via 9090',
      );
    } else {
      commonPrint.log(
        'updateConfig: 9090 PATCH /configs failed',
        logLevel: LogLevel.warning,
      );
    }
    return patched;
  }

  @visibleForTesting
  Future<void> updateConfig() async {
    await globalState.safeRun(() async {
      final patchConfig = ref.read(patchClashConfigProvider);
      final shouldContinueSetup = await requestAdmin(patchConfig.tun.enable);
      if (!shouldContinueSetup) {
        await _restartCoreAfterAuthorization();
        return;
      }
      final networkSetting = ref.read(networkSettingProvider);
      final effective = _effectivePatchConfig(patchConfig);
      final params = effective.toUpdateParams(
        authentication: networkSetting.authentication.credentials,
        options: ref.read(coreOptionsProvider),
      );
      final patched = await _patchExtensionConfig(params, effective);
      // iOS only: the extension never answers XPC, so the live push
      // ends at the 9090 PATCH above; the XPC-only fields wait for the
      // next start, when the extension reads the shared state.
      if (!isIOSHandover) {
        try {
          await _core.updateConfig(params);
        } on XpcSupersededException {
          // A newer push superseded this one in the XPC queue; it carries
          // the same fields, so there is nothing left to deliver.
          commonPrint.log(
            'updateConfig: superseded by a newer push; skipping',
            logLevel: LogLevel.warning,
          );
        } on CoreMethodException catch (error) {
          if (error.code == 'extension_config_failed') {
            if (patched) {
              commonPrint.log(
                'updateConfig: extension received the UpdateParams fields '
                'via 9090; XPC-only fields (external-controller, secret, '
                'unified-delay, authentication, geo-*, options) were not '
                'delivered: ${error.message}',
                logLevel: LogLevel.warning,
              );
            } else {
              commonPrint.log(
                'updateConfig: extension did not receive the config: '
                '${error.message}',
                logLevel: LogLevel.warning,
              );
            }
          } else if (patched && isUnansweredCoreError(error)) {
            // The PATCH already delivered every field it can, so a dead XPC
            // channel is a warning, not a failure to surface.
            commonPrint.log(
              'updateConfig: extension received the config via 9090; XPC '
              'did not answer (${error.code})',
              logLevel: LogLevel.warning,
            );
          } else if (error.code == 'core_error' &&
              error.message == 'config is not applied') {
            // A push that lands before the core applied any config is a
            // no-op: the core takes its config from setup, which uses the
            // effective config, so the mode still lands. Swallow it instead
            // of surfacing a banner on a cold start.
            commonPrint.log(
              'updateConfig: core has no config applied yet; the setup '
              'push carries the mode',
              logLevel: LogLevel.warning,
            );
          } else {
            rethrow;
          }
        } on TimeoutException catch (error) {
          if (patched) {
            commonPrint.log(
              'updateConfig: extension received the config via 9090; XPC '
              'timed out: $error',
              logLevel: LogLevel.warning,
            );
          } else {
            rethrow;
          }
        }
      }
      // A push may have changed the routing core's mode, so the mode
      // segment re-reads the live value instead of keeping the configured one.
      unawaited(ref.read(effectiveModeProvider.notifier).refresh());
    });
  }

  Future<void> _syncSharedState() async {
    if (!system.isIOS) {
      return;
    }
    final syncError =
        await service?.syncState(ref.read(sharedStateProvider)) ?? '';
    if (syncError.isNotEmpty) {
      commonPrint.log(
        'sync shared state failed: $syncError',
        logLevel: LogLevel.warning,
      );
    }
  }

  @protected
  Duration get minApplyDebounce => const Duration(seconds: 2);

  /// A push held up by a rule-set download or a Core timeout says little
  /// about the load, yet would hold back every apply after it.
  @protected
  Duration get maxApplyDebounce => const Duration(seconds: 10);

  void applyProfileDebounce({bool silence = false, bool force = false}) {
    _pendingForceApply |= force;
    debouncer.call(
      FunctionTag.applyProfile,
      (silence) {
        final force = _pendingForceApply;
        _pendingForceApply = false;
        applyProfile(silence: silence, force: force);
      },
      args: [silence],
      duration: Duration(
        microseconds: _lastPushDuration.inMicroseconds.clamp(
          minApplyDebounce.inMicroseconds,
          maxApplyDebounce.inMicroseconds,
        ),
      ),
    );
  }

  void changeMode(Mode mode) {
    ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => state.copyWith(mode: mode));
    if (mode == Mode.global) {
      ref
          .read(proxiesActionProvider.notifier)
          .updateCurrentGroupName(GroupName.GLOBAL.name);
    }
    // The probes re-run 300ms after the mode changes, and they answer for
    // whatever mode the Core runs then. The debounced push lands at 600ms,
    // after the re-probe, so the card keeps the old IP until the next
    // invalidation. Push now; the debounced call carries the same mode.
    debouncer.cancel(FunctionTag.updateConfig);
    unawaited(updateConfig());
  }

  /// Re-pushes the current config even when nothing changed. An SSID
  /// override can leave the routing core on another mode, and a same-value
  /// state update notifies no listener, so the debounced push never fires.
  Future<void> pushCurrentMode() async {
    _lastPatchedConfigBody = null;
    await updateConfig();
  }

  /// For leaving an editor: a profile whose inputs match the config the Core
  /// already runs is not rebuilt, which on a large profile takes a while.
  void autoApplyProfile() {
    runAfterFrame(() async {
      if (!await inputsApplied()) {
        await applyProfile();
      }
    });
  }

  void applyIfGlobalRulesUsed() {
    final profile = ref.read(currentProfileProvider);
    if (profile == null || profile.type == ProfileType.custom) {
      return;
    }
    applyProfileDebounce(silence: true);
  }

  /// Whether the Core runs what the current profile and settings make now.
  Future<bool> inputsApplied() async {
    final applied = _appliedInputs;
    if (applied == null) {
      return false;
    }
    final profileId = ref.read(currentProfileIdProvider);
    final SetupState setupState;
    try {
      setupState = await ref.read(setupStateProvider(profileId).future);
    } catch (_) {
      return false;
    }
    return applied ==
        (
          setupState,
          _effectivePatchConfig(ref.read(patchClashConfigProvider)),
          ref.read(networkSettingProvider),
          _appliedParams,
        );
  }

  // False means building the profile, the config write, or the Core setup
  // step failed; a profile that fails to build is still pushed to the Core
  // as the empty config so it never keeps serving the previous one.
  // authorizeCore failures still throw.
  Future<bool> applyProfile({
    bool silence = false,
    bool force = false,
    bool restartFollows = false,
    Future<void> Function()? preloadInvoke,
  }) async {
    final result = await _runSetup(
      force: force,
      silence: silence,
      restartFollows: restartFollows,
      preloadInvoke: preloadInvoke,
    );
    return result != _SetupTaskResult.failed;
  }

  Future<_SetupTaskResult> _runSetup({
    bool silence = false,
    bool force = false,
    bool restartFollows = false,
    Future<void> Function()? preloadInvoke,
  }) async {
    final result = await _setupScheduler.run(() {
      return _setupConfig(
        force: force,
        silence: silence,
        restartFollows: restartFollows,
        preloadInvoke: preloadInvoke,
        onUpdated: () async {
          await ref.read(proxiesActionProvider.notifier).updateGroups();
          await ref.read(providersProvider.notifier).syncProviders();
        },
      );
    });
    if (result != _SetupTaskResult.handoffToCoreRestart) {
      return result;
    }
    // Release the current serial task before restartCore reapplies the profile.
    final restarted = await _restartCoreAfterAuthorization();
    return restarted ? _SetupTaskResult.completed : _SetupTaskResult.failed;
  }

  Future<bool> _restartCoreAfterAuthorization() async {
    try {
      return await ref.read(coreActionProvider.notifier).restartCore();
    } catch (_) {
      _forgetTunAuthorization();
      rethrow;
    }
  }

  /// A restart asks first, as [_setupConfig] would before handing off to it:
  /// the apply inside the restart must not hand off to the restart it runs in.
  /// Returns whether it was granted now.
  Future<bool> _authorizeTunBeforeRestart() async {
    return !await requestAdmin(ref.read(patchClashConfigProvider).tun.enable);
  }

  void _forgetTunAuthorization() {
    ref.read(authorizedTunEnableProvider.notifier).value =
        TunAuthorizationState.none;
  }

  /// With a base, [BuiltProfile.yaml] is only the overlay the Core applies.
  Future<BuiltProfile> getProfile({
    required SetupState setupState,
    required PatchClashConfig patchConfig,
  }) async {
    final profileId = setupState.profileId;
    if (profileId == null) {
      final yaml = await encodeYamlTask(
        inboundConfigOf(
          patchConfig,
          authentication: ref
              .read(networkSettingProvider)
              .authentication
              .credentials,
        ),
      );
      return (
        yaml: yaml,
        md5: yaml.toMd5(),
        counts: configCountsOf(const {}),
        base: null,
      );
    }
    final defaultUA = globalState.packageInfo.ua;
    final networkSetting = ref.read(
      networkSettingProvider.select(
        (state) => (
          appendSystemDns: state.appendSystemDns,
          bypassPrivateRoute: state.bypassPrivateRoute,
          authentication: state.authentication,
        ),
      ),
    );
    final appendSystemDns = networkSetting.appendSystemDns;
    final isCustom = setupState.profileType == ProfileType.custom;
    final scriptContent = isCustom ? null : await setupState.script?.content;
    final hasScript = scriptContent?.isNotEmpty == true;
    final profileBase = !isCustom && !hasScript
        ? await _core.getProfileBase(profileId)
        : null;
    Map<String, dynamic> rawConfig = isCustom
        ? {
            'proxies': appProxiesPayload(
              setupState.appProxies,
              dialers: setupState.proxyDialers,
              groups: setupState.proxyGroups,
            ),
          }
        : profileBase?.base.config ?? await _core.readConfig(profileId);
    final proxyGroups = isCustom ? setupState.proxyGroups : <ProxyGroup>[];
    final rules = isCustom ? setupState.rules : <Rule>[];
    if (hasScript) {
      rawConfig = await handleEvaluate(scriptContent!, rawConfig);
    }
    final directory = await appPath.profilesPath;
    final hasCustomExit =
        setupState.addedRules.any((rule) => rule.customExit) ||
        setupState.mitmModules.isNotEmpty;
    final injected = await _resolveInjectedProviders(
      setupState,
      proxyGroups: proxyGroups,
      rules: rules,
    );
    final res = await makeRealProfileTask(
      MakeRealProfileState(
        rules: rules,
        proxyGroups: proxyGroups,
        injectedProxyProviders: injected.proxies,
        injectedRuleProviders: injected.rules,
        profilesPath: directory,
        profileId: profileId,
        rawConfig: rawConfig,
        realPatchConfig: patchConfig,
        overrides: setupState.overrides,
        bypassPrivateRoute: networkSetting.bypassPrivateRoute,
        appendSystemDns: appendSystemDns,
        // sing-tun points the system resolver at the TUN by default with
        // auto-route everywhere but macOS, where native does it through a
        // dynamic store entry that configd drops when the Core exits.
        defaultTunDnsMode: system.isMacOS ? 'native' : null,
        addedRules: setupState.addedRules,
        defaultUA: defaultUA,
        authentication: networkSetting.authentication.credentials,
        exitTargets: setupState.exitTargets,
        outboundNames: profileBase != null && hasCustomExit
            ? await _outboundNamesOf(profileId, profileBase.base.digest)
            : null,
        defaultExitTarget: profileBase == null
            ? null
            : lastMatchTarget(profileBase.base.matchRules),
        safeMode: ref.read(safeModeProvider),
        mitmModules: setupState.mitmModules,
        mitmCaUntrusted:
            ref.read(mitmTrustStateProvider).value?.trust ==
            MitmTrust.untrusted,
      ),
    );
    if (profileBase == null) {
      return (yaml: res.yaml, md5: res.md5, counts: res.counts, base: null);
    }
    final (:base, :path) = profileBase;
    return (
      yaml: res.yaml,
      md5: '${res.md5}${base.digest}'.toMd5(),
      counts: (
        groups: res.counts.groups + base.proxyGroups,
        proxies: res.counts.proxies + base.proxies,
        rules: res.counts.rules + base.rules,
      ),
      base: SetupBase(path: path, overlay: res.yaml),
    );
  }

  Future<Set<String>> _outboundNamesOf(int profileId, String digest) async {
    final cached = _outboundNames;
    if (cached != null && cached.digest == digest) {
      return cached.names;
    }
    final outbounds = await _core.getProfileOutbounds(profileId);
    final names = outboundNamesOf(outbounds);
    _outboundNames = (digest: digest, names: names);
    return names;
  }

  /// Only what the custom profile actually references is injected, so an
  /// app-level provider costs nothing in the profiles that never name it.
  Future<({Map<String, dynamic> proxies, Map<String, dynamic> rules})>
  _resolveInjectedProviders(
    SetupState setupState, {
    required List<ProxyGroup> proxyGroups,
    required List<Rule> rules,
  }) async {
    final usedProxyProviders = <String>{
      for (final proxyGroup in proxyGroups) ...?proxyGroup.use,
    };
    final usedRuleProviders = <String>{
      for (final rule in rules) ...rule.ruleSets,
      if (setupState.profileType == ProfileType.custom)
        ...setupState.overrides.ruleSets,
    };
    if (usedProxyProviders.isEmpty && usedRuleProviders.isEmpty) {
      return (
        proxies: const <String, dynamic>{},
        rules: const <String, dynamic>{},
      );
    }
    final options = setupState.overrides.proxyProviders;
    final proxies = <String, dynamic>{};
    for (final entry in setupState.profileProviders.entries) {
      if (!usedProxyProviders.contains(entry.key)) {
        continue;
      }
      proxies[entry.key] = {
        'type': 'file',
        'path': await appPath.getProfilePath(entry.value.toString()),
        ...?options[entry.key]?.definition,
      };
    }
    final clashProvidersAction = ref.read(
      clashProvidersActionProvider.notifier,
    );
    final ruleProviders = <String, dynamic>{};
    for (final provider in setupState.clashProviders) {
      if (!usedRuleProviders.contains(provider.label)) {
        continue;
      }
      final prepared = await clashProvidersAction.prepare(provider);
      ruleProviders[prepared.label] = prepared.definition(
        await prepared.corePath,
      );
    }
    return (proxies: proxies, rules: ruleProviders);
  }

  Future<String> getProfileWithId(int profileId) async {
    try {
      final setupState = await ref.read(setupStateProvider(profileId).future);
      final patchClashConfig = ref.read(patchClashConfigProvider);
      final res = await getProfile(
        setupState: setupState,
        patchConfig: patchClashConfig,
      );
      return switch (res.base) {
        final base? => await _core.buildProfile(base),
        null => res.yaml,
      };
    } catch (e, s) {
      commonPrint.log(
        'getProfileWithId ===> ${compactError(e)}, $s',
        logLevel: LogLevel.error,
      );
      dialogs.showBanner(
        userFacingErrorMessage(e, currentAppLocalizations),
        level: BannerLevel.error,
      );
    }
    return '';
  }

  PatchClashConfig _effectivePatchConfig(PatchClashConfig patchConfig) {
    if (ref.read(safeModeProvider)) {
      return patchConfig.copyWith(
        tun: patchConfig.tun.copyWith(enable: false),
        externalController: ExternalControllerStatus.close,
      );
    }
    final authorized =
        ref.read(authorizedTunEnableProvider) ==
        TunAuthorizationState.authorized;
    // An SSID direct override only switches the extension core; the
    // effective patch config still carries the stored mode, so the probes
    // keep showing the proxied records. Mirror it here, in memory only:
    // the stored config keeps the user's mode. The stored mode must still
    // equal the recorded restore mode, otherwise the user took the mode
    // over and their choice stands. Gated on the tunnel being up, so a
    // stale flag from a killed extension run cannot switch a core that is
    // not running.
    final override = ref.read(ssidDirectOverrideProvider);
    final mode =
        ref.read(runningVpnOptionsProvider)?.enable == true &&
            override.active &&
            override.restoreMode != null &&
            patchConfig.mode == override.restoreMode
        ? Mode.direct
        : patchConfig.mode;
    return patchConfig.copyWith(
      mode: mode,
      tun: patchConfig.tun.copyWith(
        enable: patchConfig.tun.enable && authorized,
      ),
      externalController: patchConfig.secret.isEmpty
          ? ExternalControllerStatus.close
          : patchConfig.externalController,
    );
  }

  @protected
  Future<AuthorizeCode> authorizeCore() {
    return system.authorizeCore();
  }

  @visibleForTesting
  Future<bool> requestAdmin(bool enableTun) async {
    if (!enableTun || ref.read(safeModeProvider)) {
      return true;
    }
    final authorizationState = ref.read(authorizedTunEnableProvider);
    if (authorizationState != TunAuthorizationState.none) {
      return true;
    }

    final authorizationNotifier = ref.read(
      authorizedTunEnableProvider.notifier,
    );
    authorizationNotifier.value = TunAuthorizationState.unauthorized;

    final code = await authorizeCore();

    switch (code) {
      case AuthorizeCode.success:
        authorizationNotifier.value = TunAuthorizationState.authorized;
        return false;
      case AuthorizeCode.none:
        authorizationNotifier.value = TunAuthorizationState.authorized;
        return true;
      case AuthorizeCode.error:
        authorizationNotifier.value = TunAuthorizationState.none;
        ref
            .read(patchClashConfigProvider.notifier)
            .update((state) => state.copyWith.tun(enable: false));
        dialogs.showBanner(
          currentAppLocalizations.tunAuthorizationFailed,
          level: BannerLevel.error,
        );
        return true;
    }
  }

  /// An empty profile list is left alone: it is the first-run state, and it is
  /// what the profile stream holds before its first emission.
  @visibleForTesting
  Profile? recoverMissingProfile() {
    final profileId = ref.read(currentProfileIdProvider);
    if (profileId == null) return null;
    final profiles = ref.read(profilesProvider);
    if (profiles.isEmpty) return null;
    final fallback = profiles.first;
    commonPrint.log(
      'profile $profileId is missing, falling back to ${fallback.id}',
      logLevel: LogLevel.warning,
    );
    ref.read(currentProfileIdProvider.notifier).value = fallback.id;
    return fallback;
  }

  Future<_SetupTaskResult> _setupConfig({
    bool force = false,
    bool silence = false,
    bool restartFollows = false,
    Future<void> Function()? preloadInvoke,
    FutureOr Function()? onUpdated,
  }) async {
    var profile = ref.read(currentProfileProvider) ?? recoverMissingProfile();
    // A refresh failure is surfaced by safeRun; setup keeps the old profile.
    final nextProfile = await globalState.safeRun(
      () => profile?.checkAndUpdateAndCopy(
        validate: (path, key) => _core.validateProfile(path, key),
      ),
    );
    if (nextProfile != null) {
      profile = nextProfile;
      ref.read(profilesProvider.notifier).put(nextProfile);
    }
    commonPrint.log('setup ===> ${profile?.realLabel}');
    final patchConfig = ref.read(patchClashConfigProvider);
    final shouldContinueSetup = await requestAdmin(patchConfig.tun.enable);
    if (!shouldContinueSetup) {
      return _SetupTaskResult.handoffToCoreRestart;
    }
    final pushWatch = Stopwatch()..start();
    final realPatchConfig = _effectivePatchConfig(patchConfig);
    final networkSetting = ref.read(networkSettingProvider);
    SetupState? setupState;
    final realProfile = await globalState.safeRun(() async {
      final state = await ref.read(setupStateProvider(profile?.id).future);
      setupState = state;
      return getProfile(setupState: state, patchConfig: realPatchConfig);
    }, title: 'build profile');
    final profileFailed = realProfile == null;
    final setupParams = _setupParams.copyWith(base: realProfile?.base);
    // A script or custom profile has no base, so the built config is written
    // to configFilePath instead. Forward that file as the base so the
    // extension can load it; the overlay stays empty because the file already
    // holds the whole config, and merging it with itself would duplicate rules.
    var appliedBase = realProfile?.base;
    if (appliedBase == null && realProfile != null) {
      appliedBase = SetupBase(path: await appPath.configFilePath, overlay: '');
    }
    ref.read(appliedProfileBaseProvider.notifier).value = appliedBase;
    final inputs = switch (setupState) {
      final state? when !profileFailed => (
        state,
        realPatchConfig,
        networkSetting,
        _appliedParams,
      ),
      _ => null,
    };
    final yamlString = realProfile?.yaml ?? '';
    final yamlMd5 = realProfile?.md5 ?? '';
    if (!profileFailed && yamlMd5 == globalState.lastConfigMd5 && !force) {
      _appliedInputs = inputs;
      globalState.lastConfigCounts = realProfile.counts;
      if (preloadInvoke != null) {
        await _syncSharedState();
      }
      await preloadInvoke?.call();
      return _SetupTaskResult.completed;
    }
    // Go answers a config it rejects by running its built-in default, which
    // has no proxies, so until this push succeeds no applied config is known.
    _appliedInputs = null;
    globalState.lastConfigMd5 = null;
    globalState.lastConfigCounts = null;
    if (system.isAndroid) {
      await ref.read(vpnOptionsProvider.future);
      await preferences.saveShareState(ref.read(sharedStateProvider));
      await preferences.saveAppliedConfigMd5(null);
    }
    // Recaptured so _start's catch can roll back after safeRun swallows it.
    (Object, StackTrace)? handoffFailure;
    var setupFailed = false;
    await globalState.loadingRun(
      () async {
        try {
          if (setupParams.base == null) {
            final configFilePath = await appPath.configFilePath;
            await File(configFilePath).writeAsStringAtomically(yamlString);
          }
          final profileId = profile?.id;
          if (profileId != null) {
            // A Core that ran elevated may have left these root-owned; it
            // reclaims them once it runs elevated again, so the config goes on.
            try {
              await appPath.ensureProviderDirs(profileId);
            } on FileSystemException catch (error) {
              commonPrint.log(
                'provider directories unavailable: ${compactError(error)}',
                logLevel: LogLevel.warning,
              );
            }
          }
          // The tunnel reads the shared state when it starts, so sync the new base before the preload starts it.
          if (preloadInvoke != null) {
            await _syncSharedState();
          }
          try {
            if (isIOSHandover) {
              // The extension reads the new config from shared state at
              // its next start; the XPC push never answers, so the shared
              // files are synced and the preload runs without it.
              await appPath.syncSharedIOSFiles();
              await preloadInvoke?.call();
            } else {
              await _core.setupConfig(
                params: setupParams.copyWith(
                  skipDnsListen: system.isIOS,
                  skipExternalController: system.isIOS,
                ),
                preloadInvoke: preloadInvoke,
              );
            }
          } on CoreMethodException catch (error) {
            if (error.code == 'extension_config_failed') {
              // The push to the extension failed (XPC empty_response while
              // the tunnel is up). The extension reads the new config from
              // shared state at its next start, so this must not fail the
              // setup or roll the running tunnel back. The missed push is
              // logged once, unless a restart follows and picks it up at
              // start.
              if (!restartFollows) {
                commonPrint.log(
                  'extension did not receive the config: ${error.message}',
                  logLevel: LogLevel.warning,
                );
              }
            } else if (error.code != 'config_rejected') {
              rethrow;
            } else {
              globalState.lastConfigCounts = configCountsOf(const {});
              await globalState.safeRun(() => onUpdated?.call());
              throw MessageException(error.message);
            }
          }
        } catch (e, s) {
          setupFailed = true;
          if (preloadInvoke != null) {
            handoffFailure = (e, s);
          }
          rethrow;
        }
        globalState.lastConfigMd5 = yamlMd5;
        ref.invalidate(activeRulesProvider);
        globalState.lastConfigCounts =
            realProfile?.counts ?? configCountsOf(const {});
        _appliedInputs = inputs;
        if (system.isAndroid) {
          await preferences.saveAppliedConfigMd5(yamlMd5);
        }
        await onUpdated?.call();
        if (preloadInvoke == null) {
          await _syncSharedState();
        }
      },
      silence: true,
      tag: !silence ? LoadingTag.proxies : null,
    );
    _lastPushDuration = pushWatch.elapsed;
    if (handoffFailure != null) {
      Error.throwWithStackTrace(handoffFailure!.$1, handoffFailure!.$2);
    }
    if (setupFailed || profileFailed) {
      return _SetupTaskResult.failed;
    }
    return _SetupTaskResult.completed;
  }
}
