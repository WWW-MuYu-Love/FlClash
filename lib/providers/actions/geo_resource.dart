part of '../action.dart';

@Riverpod(keepAlive: true)
class GeoResourceAction extends _$GeoResourceAction {
  /// Whether each manual update announces a success; a failure always shows.
  final _manualUpdates = <GeoResource, bool>{};
  final _operations = <GeoResource, int>{};

  /// Updates the in-app Core is fetching, so a tunnel stop does not
  /// forget them and an app Core stop does.
  final _fromAppCore = <GeoResource>{};

  StreamSubscription<List<CoreEventDto>>? _appCoreEvents;
  var _appCoreFeedWanted = false;

  CoreController get _core => ref.read(coreHandlerProvider);

  /// Tunnel off but the resident in-app Core is running:
  /// geo updates go to it, as MITM management already does.
  bool get _useAppCore => mitmUsesAppCore(ref);

  @override
  void build() {
    ref.listen(coreStatusProvider, (_, next) {
      if (next != CoreStatus.connected) {
        _forgetWhere((geoResource) => !_fromAppCore.contains(geoResource));
      }
      _syncAppCoreFeed();
    });
    ref.listen(appCoreRunningProvider, (_, _) => _syncAppCoreFeed());
    ref.listen(suspendProvider, (_, _) => _syncAppCoreFeed());
    ref.onDispose(() => unawaited(_appCoreEvents?.cancel()));
    _syncAppCoreFeed();
  }

  void _forgetWhere(bool Function(GeoResource geoResource) test) {
    for (final geoResource in List.of(_operations.keys)) {
      if (test(geoResource)) {
        _stopUpdating(geoResource);
        _manualUpdates.remove(geoResource);
        _fromAppCore.remove(geoResource);
      }
    }
  }

  void _syncAppCoreFeed() {
    _appCoreFeedWanted = _useAppCore;
    if (!_appCoreFeedWanted) {
      unawaited(_appCoreEvents?.cancel());
      _appCoreEvents = null;
      _forgetWhere(_fromAppCore.contains);
      return;
    }
    unawaited(_openAppCoreFeed());
  }

  Future<void> _openAppCoreFeed() async {
    if (_appCoreEvents != null) {
      return;
    }
    final CoreApi api;
    try {
      api = await _core.appCoreApi;
    } catch (error) {
      commonPrint.log(
        'app core geo feed: ${compactError(error)}',
        logLevel: coreFailureLogLevel(error),
      );
      return;
    }
    if (!_appCoreFeedWanted || _appCoreEvents != null || !ref.mounted) {
      return;
    }
    unawaited(_core.syncAppCoreGeoHome().catchError((Object _) {}));
    StreamSubscription<List<CoreEventDto>>? subscription;
    subscription = api.watchEvents().listen(
      (events) {
        for (final event in events) {
          if (event case ResourceUpdateEvent(
            kind: ResourceKind.geo,
            :final name,
            :final phase,
            :final error,
          )) {
            handleCoreUpdate(name, phase, error, fromAppCore: true);
          }
        }
      },
      onError: (Object error) {
        commonPrint.log(
          'app core geo feed: ${compactError(error)}',
          logLevel: coreFailureLogLevel(error),
        );
        if (_appCoreEvents == subscription) {
          _appCoreEvents = null;
          _forgetWhere(_fromAppCore.contains);
        }
      },
      onDone: () {
        if (_appCoreEvents == subscription) {
          _appCoreEvents = null;
          _forgetWhere(_fromAppCore.contains);
        }
      },
    );
    _appCoreEvents = subscription;
  }

  int _startUpdating(GeoResource geoResource) {
    return _operations.putIfAbsent(
      geoResource,
      () => ref
          .read(updatingKeysProvider.notifier)
          .start(geoResource.updatingKey, scope: UpdatingScope.core),
    );
  }

  void _stopUpdating(GeoResource geoResource, [int? operation]) {
    final current = _operations[geoResource];
    if (current == null || (operation != null && current != operation)) {
      return;
    }
    _operations.remove(geoResource);
    ref
        .read(updatingKeysProvider.notifier)
        .stop(geoResource.updatingKey, current);
  }

  /// Completes once the Core has accepted the update, not once it finishes.
  /// Completion arrives as a resource update through [handleCoreUpdate];
  /// callers that need it watch [isUpdatingProvider] for the key to clear.
  /// A request the Core turns down leaves an update already running as it
  /// was.
  Future<void> updateGeoResource(
    GeoResource geoResource, {
    bool announceSuccess = true,
  }) async {
    final running = _operations.containsKey(geoResource);
    final previous = _manualUpdates[geoResource];
    _manualUpdates[geoResource] = announceSuccess;
    final operation = _startUpdating(geoResource);
    final useAppCore = _useAppCore;
    if (useAppCore) {
      _fromAppCore.add(geoResource);
      _appCoreFeedWanted = true;
      // The completion event must not be missed.
      await _openAppCoreFeed();
    }
    try {
      final api = useAppCore ? await _core.appCoreApi : _core.api;
      await api.updateGeo(geoResource.name);
    } catch (_) {
      if (previous != null) {
        _manualUpdates[geoResource] = previous;
      } else {
        _manualUpdates.remove(geoResource);
      }
      if (!running) {
        _fromAppCore.remove(geoResource);
        _stopUpdating(geoResource, operation);
      }
      rethrow;
    }
  }

  /// A fetch the Core cut short for a newer config or its shutdown ends
  /// without a banner: nothing failed that the user could act on.
  void handleCoreUpdate(
    String geoType,
    ResourcePhase phase,
    String error, {
    bool fromAppCore = false,
  }) {
    final geoResource = GeoResource.fromJson(geoType.toLowerCase());
    final updating = phase == ResourcePhase.updating;
    final announceSuccess = updating
        ? null
        : _manualUpdates.remove(geoResource);
    if (phase == ResourcePhase.failed) {
      if (announceSuccess != null && error != resourceSuperseded) {
        dialogs.showBanner(error, level: BannerLevel.error);
      }
    } else if (announceSuccess == true) {
      final l10n = currentAppLocalizations;
      final message = phase == ResourcePhase.unchanged
          ? l10n.geoSkipped(geoResource.name)
          : l10n.geoUpdated(geoResource.name);
      dialogs.showBanner(message);
    }
    if (updating) {
      if (fromAppCore) {
        _fromAppCore.add(geoResource);
      }
      _startUpdating(geoResource);
    } else if (fromAppCore && phase != ResourcePhase.failed) {
      // Mirror before the key clears, so the resources page re-reads
      // the file the tunnel Core will use, not the stale one.
      unawaited(
        _core
            .syncAppCoreGeoHome()
            .catchError(
              (Object error) => commonPrint.log(
                'mirror geo ${geoResource.name} failed: '
                '${compactError(error)}',
                logLevel: coreFailureLogLevel(error),
              ),
            )
            .whenComplete(() {
              _fromAppCore.remove(geoResource);
              if (ref.mounted) {
                _stopUpdating(geoResource);
              }
            }),
      );
    } else {
      _fromAppCore.remove(geoResource);
      _stopUpdating(geoResource);
    }
  }

  /// An update whose end was among the events lost can be asked about
  /// nowhere, so its key would never clear; it is let go and may run again.
  void forgetUpdates() {
    for (final geoResource in List.of(_operations.keys)) {
      _stopUpdating(geoResource);
    }
    _manualUpdates.clear();
    _fromAppCore.clear();
  }

  void updateGeoResourceUrl(GeoResource geoResource, String newUrl) {
    if (!newUrl.isUrl) {
      throw ArgumentError.value(newUrl, 'newUrl', 'Not a valid URL');
    }
    ref.read(patchClashConfigProvider.notifier).update((state) {
      return state.copyWith(geoXUrl: {...state.geoXUrl, geoResource: newUrl});
    });
  }
}
