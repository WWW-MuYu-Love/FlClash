part of '../action.dart';

class _DelayTestTarget {
  const _DelayTestTarget({
    required this.proxyName,
    required this.testUrl,
    required this.key,
  });

  final String proxyName;
  final String testUrl;
  final String key;
}

typedef _DelayTestBatch = ({List<Proxy> proxies, String? testUrl});

/// The tests queued or running, shared by every request until all have settled.
class _DelayWindow {
  final TaskPool pool = TaskPool(maxConcurrentDelayTests);
  final Map<String, Future<void>> probes = {};
  final Completer<void> cancelled = Completer<void>();
}

@Riverpod(keepAlive: true)
class ProxiesAction extends _$ProxiesAction {
  CoreController get _core => ref.read(coreHandlerProvider);

  _DelayWindow? _delayWindow;

  final Map<String, String> _pendingSelectedRollback = {};

  Future<void>? _groupBuild;

  Future<void>? _nextGroupBuild;

  /// Outlives a failed watch, so that the next reload reopens it.
  StreamSubscription<ProxyUpdate>? _groupsFeed;

  Future<void>? _groupsFeedOpening;

  Completer<void> _groupsSnapshot = Completer<void>()..complete();

  @override
  void build() {
    ref.onDispose(() => _delayWindow?.cancelled.complete());
    ref.onDispose(closeGroupsFeed);
    ref.listen(coreStatusProvider, (_, next) {
      if (next != CoreStatus.connected && !_useAppCore) {
        cancelDelayTests();
      }
      syncGroupsFeed();
      unawaited(syncExternalProviders());
    });
    ref.listen(appCoreRunningProvider, (_, _) {
      syncGroupsFeed();
      unawaited(syncExternalProviders());
    });
  }

  void cancelDelayTests() {
    final window = _delayWindow;
    _delayWindow = null;
    window?.cancelled.complete();
    ref.read(pendingDelayTestsProvider.notifier).clear();
  }

  var _feedFromAppCore = false;

  /// Tunnel Core when connected, else the in-app Core while the play
  /// button has it running, else no feed and an empty page.
  bool get _useAppCore =>
      system.isIOS &&
      ref.read(coreStatusProvider) != CoreStatus.connected &&
      ref.read(appCoreRunningProvider);

  void openGroupsFeed() {
    ref.read(proxyWorkerProvider).onFailed = _recoverGroupsFeed;
    _feedFromAppCore = false;
    _watchGroups();
  }

  void syncGroupsFeed() {
    if (!system.isIOS) {
      return;
    }
    if (_useAppCore) {
      if (_groupsFeed == null || !_feedFromAppCore) {
        ref.read(proxyWorkerProvider).onFailed = _recoverGroupsFeed;
        _feedFromAppCore = true;
        _watchGroups();
      }
    } else if (ref.read(coreStatusProvider) == CoreStatus.connected) {
      if (_groupsFeed == null || _feedFromAppCore) {
        openGroupsFeed();
      }
    } else {
      closeGroupsFeed();
      _feedFromAppCore = false;
      ref.read(groupsProvider.notifier).value = const [];
    }
  }

  void closeGroupsFeed() {
    unawaited(_groupsFeed?.cancel());
    _groupsFeed = null;
    // A cancelled watch reports nothing more.
    _releaseGroupsWaiters();
  }

  /// A new watch lists at once what the open one reports only after a debounce.
  Future<void> reloadGroups() async {
    if (_groupsFeedOpening == null && _groupsFeed != null) {
      _watchGroups();
    }
    await _groupsFeedOpening;
    return groupsListed();
  }

  Future<void> groupsListed() async {
    await _groupsSnapshot.future;
    if (ref.mounted) {
      await updateGroups();
    }
  }

  void _watchGroups() {
    if (_feedFromAppCore) {
      final opening = _watchAppCoreGroups();
      _groupsFeedOpening = opening;
      unawaited(
        opening.whenComplete(() {
          if (identical(_groupsFeedOpening, opening)) {
            _groupsFeedOpening = null;
          }
        }),
      );
      return;
    }
    _groupsFeedOpening = null;
    _listenGroups(_core.api.watchProxies());
  }

  Future<void> _watchAppCoreGroups() async {
    try {
      final api = await _core.appCoreApi;
      if (_feedFromAppCore) {
        _listenGroups(api.watchProxies());
      }
    } catch (error) {
      commonPrint.log(
        'app core proxies feed: ${compactError(error)}',
        logLevel: coreFailureLogLevel(error),
      );
      _releaseGroupsWaiters();
    }
  }

  void _listenGroups(Stream<ProxyUpdate> updates) {
    unawaited(_groupsFeed?.cancel());
    if (_groupsSnapshot.isCompleted) {
      _groupsSnapshot = Completer<void>();
    }
    final worker = ref.read(proxyWorkerProvider);
    _groupsFeed = updates.listen(
      (update) {
        worker.apply(update);
        if (update is ProxiesReset) {
          _releaseGroupsWaiters();
        }
        unawaited(updateGroups());
      },
      onError: (Object error) {
        commonPrint.log(
          'proxies feed: ${compactError(error)}',
          logLevel: coreFailureLogLevel(error),
        );
        _releaseGroupsWaiters();
      },
      onDone: _releaseGroupsWaiters,
    );
  }

  void _releaseGroupsWaiters() {
    if (!_groupsSnapshot.isCompleted) {
      _groupsSnapshot.complete();
    }
  }

  void _recoverGroupsFeed(Object error) {
    if (_groupsFeed == null) {
      return;
    }
    commonPrint.log(
      'proxy worker failed, reopening proxies feed: ${compactError(error)}',
      logLevel: coreFailureLogLevel(error),
    );
    final worker = ref.read(proxyWorkerProvider);
    // Rearmed only by a good build: a snapshot that always fails would loop.
    worker
      ..onFailed = null
      ..onBuilt = () {
        worker
          ..onBuilt = null
          ..onFailed = _recoverGroupsFeed;
      };
    try {
      _watchGroups();
    } catch (reopenError) {
      commonPrint.log(
        'proxies feed reopen failed: ${compactError(reopenError)}',
        logLevel: coreFailureLogLevel(reopenError),
      );
    }
  }

  void updateGroupsDebounce([Duration? duration]) {
    debouncer.call(FunctionTag.updateGroups, updateGroups, duration: duration);
  }

  void changeProxyDebounce(String groupName, String proxyName) {
    _pendingSelectedRollback.putIfAbsent(
      groupName,
      () => _currentSelectedName(groupName),
    );
    ref
        .read(profilesActionProvider.notifier)
        .updateCurrentSelectedMap(groupName, proxyName);
    debouncer.call((FunctionTag.changeProxy, groupName), (
      String groupName,
      String proxyName,
    ) async {
      await changeProxy(groupName: groupName, proxyName: proxyName);
      updateGroupsDebounce();
    }, args: [groupName, proxyName]);
  }

  String _currentSelectedName(String groupName) {
    return ref.read(currentProfileProvider)?.selectedMap[groupName] ?? '';
  }

  /// One build at a time; a call ends with the first build begun after it.
  Future<void> updateGroups() {
    if (_nextGroupBuild case final next?) {
      return next;
    }
    final running = _groupBuild;
    if (running == null) {
      return _startGroupBuild();
    }
    return _nextGroupBuild = running.then((_) {
      _nextGroupBuild = null;
      return _startGroupBuild();
    });
  }

  Future<void> _startGroupBuild() =>
      _groupBuild = _buildGroups().whenComplete(() => _groupBuild = null);

  Future<void> _buildGroups() async {
    // Neither Core running: the worker still holds the last snapshot,
    // and rebuilding from it would resurrect groups after core-off.
    if (system.isIOS &&
        ref.read(coreStatusProvider) != CoreStatus.connected &&
        !_useAppCore &&
        !ref.read(isStartProvider)) {
      ref.read(groupsProvider.notifier).value = const [];
      return;
    }
    try {
      final sortType = ref.read(
        proxiesStyleSettingProvider.select((state) => state.sortType),
      );
      final DelayMap delayMap = sortType == ProxiesSortType.delay
          ? ref.read(delayDataSourceProvider)
          : const {};
      final groups = await ref
          .read(proxyWorkerProvider)
          .build(
            sortType: sortType,
            delayMap: delayMap,
            defaultTestUrl: ref.read(
              patchClashConfigProvider.select((state) => state.testUrl),
            ),
            selectedMap: ref.read(
              currentProfileProvider.select(
                (state) => state?.selectedMap ?? {},
              ),
            ),
          );
      if (groups == null || !ref.mounted) {
        return;
      }
      ref.read(groupsProvider.notifier).value = groups;
    } catch (e) {
      commonPrint.log(
        'updateGroups failed: $e',
        logLevel: coreFailureLogLevel(e),
      );
    }
  }

  void updateCurrentGroupName(String groupName) {
    final profile = ref.read(currentProfileProvider);
    if (profile == null || profile.currentGroupName == groupName) return;
    ref
        .read(profilesProvider.notifier)
        .put(profile.copyWith(currentGroupName: groupName));
  }

  void updateCurrentUnfoldSet(Set<String> value) {
    final currentProfile = ref.read(currentProfileProvider);
    if (currentProfile == null) return;
    ref
        .read(profilesProvider.notifier)
        .put(currentProfile.copyWith(unfoldSet: value));
  }

  void setDelays(Iterable<Delay> delays) {
    ref.read(delayDataSourceProvider.notifier).setDelays(delays);
  }

  /// Stored picks reach the Core with the apply when the tunnel starts.
  bool get _tunnelOff =>
      system.isIOS &&
      ref.read(coreStatusProvider) != CoreStatus.connected &&
      !_useAppCore;

  Future<void> changeProxy({
    required String groupName,
    required String proxyName,
  }) async {
    final profilesAction = ref.read(profilesActionProvider.notifier);
    final rollbackName =
        _pendingSelectedRollback.remove(groupName) ??
        _currentSelectedName(groupName);
    profilesAction.updateCurrentSelectedMap(groupName, proxyName);
    if (_tunnelOff) {
      return;
    }
    if (_useAppCore) {
      try {
        await (await _core.appCoreApi).selectProxy(groupName, proxyName);
      } catch (error) {
        commonPrint.log(
          'changeProxy($groupName -> $proxyName) app core failed: $error',
          logLevel: coreFailureLogLevel(error),
        );
        profilesAction.updateCurrentSelectedMap(groupName, rollbackName);
        dialogs.showBanner(
          currentAppLocalizations.changeProxyFailedTip,
          level: BannerLevel.error,
        );
      }
      return;
    }
    final sync = ref.read(coreStateSyncProvider);
    final bool changed;
    sync.selectStarted(groupName);
    try {
      final result = await _core.api.selectProxy(groupName, proxyName);
      sync.selectEnded(groupName, result.seq);
      changed = result.changed;
    } on CoreNotRunningException {
      sync.selectEnded(groupName, null);
      return;
    } catch (error) {
      commonPrint.log(
        'changeProxy($groupName -> $proxyName) failed: $error',
        logLevel: coreFailureLogLevel(error),
      );
      profilesAction.updateCurrentSelectedMap(groupName, rollbackName);
      sync.selectEnded(groupName, null);
      dialogs.showBanner(
        currentAppLocalizations.changeProxyFailedTip,
        level: BannerLevel.error,
      );
      return;
    }
    if (!changed) {
      return;
    }
    try {
      if (ref.read(appSettingProvider).closeConnections) {
        await _core.api.closeConnections();
      } else {
        await _core.api.resetNetwork();
      }
    } catch (error) {
      commonPrint.log(
        'changeProxy($groupName -> $proxyName) connection reset failed: $error',
        logLevel: coreFailureLogLevel(error),
      );
    }
    // After the reset, which closes the probes out through the tunnel too.
    ref.read(routeTrackerProvider.notifier).markPicked();
  }

  Future<void>? _syncProvidersFlight;
  var _syncProvidersAgain = false;

  /// External providers follow the resident Core: the tunnel Core
  /// while connected, else the in-app Core while it runs, else none.
  /// One pull at a time; a switch mid-pull queues the final source's.
  Future<void> syncExternalProviders() {
    if (!system.isIOS) {
      return Future.value();
    }
    final flight = _syncProvidersFlight;
    if (flight != null) {
      _syncProvidersAgain = true;
      return flight;
    }
    return _syncProvidersFlight = () async {
      try {
        do {
          _syncProvidersAgain = false;
          await _syncExternalProvidersOnce();
        } while (_syncProvidersAgain);
      } finally {
        _syncProvidersFlight = null;
        _syncProvidersAgain = false;
      }
    }();
  }

  Future<void> _syncExternalProvidersOnce() async {
    try {
      if (_useAppCore) {
        ref.read(providersProvider.notifier).value = await (await _core
                .appCoreApi)
            .getExternalProviders();
      } else if (ref.read(coreStatusProvider) == CoreStatus.connected) {
        await ref.read(providersProvider.notifier).syncProviders();
      } else if (!ref.read(appCoreRunningProvider)) {
        ref.read(providersProvider.notifier).value = const [];
      }
    } catch (error) {
      commonPrint.log(
        'sync external providers failed: ${compactError(error)}',
        logLevel: coreFailureLogLevel(error),
      );
    }
  }

  Future<String> dumpProviderRules(String path) async {
    final api = _useAppCore ? await _core.appCoreApi : _core.api;
    return api.dumpRules(path);
  }

  /// A provider the in-app Core just refreshed lives under tool-home;
  /// mirror it back so the tunnel Core reads the same file on start.
  Future<void> _mirrorProviderToExtension(ExternalProvider? provider) async {
    final path = provider?.path;
    if (path == null || !path.contains('/tool-home/')) {
      return;
    }
    try {
      final source = File(path);
      if (!await source.exists()) {
        return;
      }
      final destination = File(path.replaceFirst('/tool-home/', '/'));
      await destination.parent.create(recursive: true);
      await source.copy(destination.path);
    } catch (error) {
      commonPrint.log(
        'mirror provider ${provider?.name} failed: ${compactError(error)}',
        logLevel: coreFailureLogLevel(error),
      );
    }
  }

  Future<void> updateProvider(
    ExternalProvider provider, {
    bool showLoading = false,
  }) async {
    final operation = showLoading
        ? ref
              .read(updatingKeysProvider.notifier)
              .start(provider.updatingKey, scope: UpdatingScope.core)
        : null;
    try {
      final clashProvidersAction = ref.read(
        clashProvidersActionProvider.notifier,
      );
      final ruleSet = await clashProvidersAction.remoteProviderOf(provider);
      if (ruleSet != null) {
        await clashProvidersAction.syncRemote(ruleSet);
      }
      final useAppCore = _useAppCore;
      final api = useAppCore ? await _core.appCoreApi : _core.api;
      try {
        await api.updateProvider(provider.name);
      } catch (error) {
        if (!'$error'.contains('session closed')) {
          rethrow;
        }
        await Future<void>.delayed(const Duration(milliseconds: 500));
        await api.updateProvider(provider.name);
      }
      final updated = await api.getExternalProvider(provider.name);
      if (useAppCore) {
        await _mirrorProviderToExtension(updated ?? provider);
      }
      ref.read(providersProvider.notifier).setProvider(updated);
    } finally {
      if (operation != null) {
        ref
            .read(updatingKeysProvider.notifier)
            .stop(provider.updatingKey, operation);
      }
    }
  }

  Future<void> sideLoadExternalProvider(
    ExternalProvider provider,
    String data, {
    bool showLoading = false,
  }) async {
    final operation = showLoading
        ? ref
              .read(updatingKeysProvider.notifier)
              .start(provider.updatingKey, scope: UpdatingScope.core)
        : null;
    try {
      final useAppCore = _useAppCore;
      final api = useAppCore ? await _core.appCoreApi : _core.api;
      await api.sideLoadProvider(provider.name, data);
      final updated = await api.getExternalProvider(provider.name);
      if (useAppCore) {
        await _mirrorProviderToExtension(updated ?? provider);
      }
      ref.read(providersProvider.notifier).setProvider(updated);
    } finally {
      if (operation != null) {
        ref
            .read(updatingKeysProvider.notifier)
            .stop(provider.updatingKey, operation);
      }
    }
  }

  Future<void> addToLocalProxies(String proxyName) async {
    final appLocalizations = currentAppLocalizations;
    final definition = await _core.api.proxyDefinition(proxyName);
    if (definition == null) {
      throw MessageException(
        appLocalizations.customIssueMissingProxies(proxyName),
      );
    }
    final (proxies, groupNames) = await (
      database.customProxiesDao.query().get(),
      database.proxyGroupsDao.names().get(),
    ).wait;
    final (:name, :added) = importProxy(
      definition,
      existing: [for (final proxy in proxies) proxy.definition],
      groupNames: groupNames.toSet(),
    );
    if (added == null) {
      dialogs.showBanner(appLocalizations.alreadyInLocalProxies(name));
      return;
    }
    final order = indexing.generateKeyBetween(
      proxies.map((proxy) => proxy.order).nonNulls.lastOrNull,
      null,
    );
    await database.customProxies.put(
      CustomProxy.fromDefinition(added).copyWith(order: order).toCompanion(),
    );
    dialogs.showBanner(appLocalizations.addedToLocalProxies(name));
  }

  /// A tap on one node does not wait behind the tests already queued.
  Future<void> proxyDelayTest(Proxy proxy, [String? testUrl]) {
    return _runDelayTests([
      (proxies: [proxy], testUrl: testUrl),
    ], queued: false);
  }

  Future<void> delayTest(List<Proxy> proxies, [String? testUrl]) async {
    await _runDelayTests([(proxies: proxies, testUrl: testUrl)]);
    ref.read(sortNumProvider.notifier).add();
  }

  Future<void> delayTestGroups(List<Group> groups) async {
    await _runDelayTests([
      for (final group in groups) (proxies: group.all, testUrl: group.testUrl),
    ]);
    ref.read(sortNumProvider.notifier).add();
  }

  Future<void> delayTestPageGroup(
    String groupName, {
    bool matchSearch = true,
  }) async {
    final group = ref.read(groupsProvider).getGroup(groupName);
    if (group == null) {
      return;
    }
    final testing = ref.read(delayTestingGroupsProvider.notifier);
    if (!testing.start(groupName)) {
      return;
    }
    try {
      final query = SearchQuery(
        matchSearch ? ref.read(queryProvider(QueryTag.proxies)) : '',
      );
      await delayTest(
        group.all.whereMatches(query, (proxy) => proxy.searchFields).toList(),
        group.testUrl,
      );
    } finally {
      testing.stop(groupName);
    }
  }

  List<_DelayTestTarget> _resolveDelayTestTargets(
    List<_DelayTestBatch> batches,
  ) {
    final groups = ref.read(groupsProvider);
    final selectedMap = ref.read(
      currentProfileProvider.select((state) => state?.selectedMap ?? {}),
    );
    final seen = <String>{};
    final targets = <_DelayTestTarget>[];
    for (final batch in batches) {
      final fallbackTestUrl = ref.read(realTestUrlProvider(batch.testUrl));
      for (final proxy in batch.proxies) {
        final state = computeRealSelectedProxyState(
          proxy.name,
          groups: groups,
          selectedMap: selectedMap,
        );
        if (state.proxyName.isEmpty) {
          continue;
        }
        final currentTestUrl = state.testUrl.takeFirstValid([fallbackTestUrl]);
        final key = delayTestKey(currentTestUrl, state.proxyName);
        if (!seen.add(key)) {
          continue;
        }
        targets.add(
          _DelayTestTarget(
            proxyName: state.proxyName,
            testUrl: currentTestUrl,
            key: key,
          ),
        );
      }
    }
    return targets;
  }

  Future<void> _runDelayTests(
    List<_DelayTestBatch> batches, {
    bool queued = true,
  }) async {
    if (_tunnelOff) {
      ref.read(delayDataSourceProvider.notifier).value = {};
      dialogs.showBanner(
        currentAppLocalizations.tunnelOffTip,
        level: BannerLevel.error,
      );
      return;
    }
    final targets = _resolveDelayTestTargets(batches);
    if (targets.isEmpty) {
      return;
    }
    final window = _delayWindow ??= _DelayWindow();
    final pending = ref.read(pendingDelayTestsProvider.notifier);
    final timeout = ref.read(appSettingProvider).delayTestTimeout;
    final added = [
      for (final target in targets)
        if (!window.probes.containsKey(target.key)) target,
    ];
    pending.queue(added.map((target) => target.key));
    for (final target in added) {
      Future<void> probe() => _probeDelay(window, target, timeout);
      final settled = queued ? window.pool.run(probe) : probe();
      window.probes[target.key] = settled.whenComplete(() {
        window.probes.remove(target.key);
        if (window.cancelled.isCompleted) {
          return;
        }
        pending.finish(target.key);
        if (window.probes.isEmpty) {
          _delayWindow = null;
        }
      });
    }
    await Future.wait([
      for (final target in targets) window.probes[target.key]!,
    ]);
  }

  Future<void> _probeDelay(
    _DelayWindow window,
    _DelayTestTarget target,
    int timeout,
  ) async {
    if (window.cancelled.isCompleted) {
      return;
    }
    ref.read(pendingDelayTestsProvider.notifier).start(target.key);
    try {
      final api = _useAppCore ? await _core.appCoreApi : _core.api;
      final result = await api.testDelay(
        target.proxyName,
        url: target.testUrl,
        timeout: timeout,
        abort: window.cancelled.future,
      );
      if (!window.cancelled.isCompleted) {
        ref.read(delayDataSourceProvider.notifier).setDelay(delayOf(result));
      }
    } catch (error) {
      if (window.cancelled.isCompleted) {
        return;
      }
      commonPrint.log(
        'Delay test failed for ${target.proxyName}: $error',
        logLevel: coreFailureLogLevel(error),
      );
      if (error is CoreNotRunningException ||
          (error is CoreMethodException && error.isCoreUnavailable)) {
        cancelDelayTests();
      }
    }
  }
}
