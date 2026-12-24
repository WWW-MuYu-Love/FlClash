import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/core.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app.dart';
import 'config.dart';
import 'core.dart';
import 'state.dart';

part 'generated/route_state.g.dart';

/// Probes follow the tunnel Core, else the in-app Core on iOS.
/// Widget callers hold a WidgetRef, not a Ref, so they pass values.
bool usesAppCoreValues({
  required bool tunnelConnected,
  required bool appCoreRunning,
  required bool suspended,
}) => system.isIOS && !tunnelConnected && appCoreRunning && !suspended;

bool usesAppCore(Ref ref) => usesAppCoreValues(
  tunnelConnected: ref.read(coreStatusProvider) == CoreStatus.connected,
  appCoreRunning: ref.read(appCoreRunningProvider),
  suspended: ref.read(suspendProvider),
);

/// Where a status/service probe answer comes from.
enum ProbeSource { tunnel, appCore, direct }

ProbeSource probeSourceValues({
  required bool isIOS,
  required CoreStatus coreStatus,
  required bool runIntent,
  required bool vpnMode,
  required bool appCoreRunning,
  required bool suspended,
}) {
  if (coreStatus == CoreStatus.connected) {
    return ProbeSource.tunnel;
  }
  if (isIOS && runIntent && !vpnMode && appCoreRunning && !suspended) {
    return ProbeSource.appCore;
  }
  return ProbeSource.direct;
}

ProbeSource probeSourceOf(Ref ref) => probeSourceValues(
  isIOS: system.isIOS,
  coreStatus: ref.read(coreStatusProvider),
  runIntent: ref.read(iosRunIntentProvider),
  vpnMode: ref.read(vpnSettingProvider).enable,
  appCoreRunning: ref.read(appCoreRunningProvider),
  suspended: ref.read(suspendProvider),
);

bool probeTunnelEstablishing(Ref ref) =>
    system.isIOS &&
    ref.read(coreStatusProvider) == CoreStatus.connecting &&
    ref.read(iosRunIntentProvider) &&
    ref.read(vpnSettingProvider).enable &&
    !ref.read(suspendProvider);

/// What a probe answer is judged against. Nothing is fresh until the Core's
/// counters have been read, otherwise every answer would fail the epoch
/// check and be asked again forever.
@immutable
class RouteState {
  const RouteState({
    this.coreEpoch = 0,
    this.routeVersion = 0,
    this.hostEpoch = 0,
    this.proxied = false,
    this.synced = false,
    this.live = false,
    this.resumes = 0,
    this.picks = 0,
  });

  final int coreEpoch;
  final int routeVersion;
  final int hostEpoch;
  final bool proxied;
  final bool synced;
  final bool live;
  final int resumes;
  final int picks;

  RouteState copyWith({
    int? coreEpoch,
    int? routeVersion,
    int? hostEpoch,
    bool? proxied,
    bool? synced,
    bool? live,
    int? resumes,
    int? picks,
  }) {
    return RouteState(
      coreEpoch: coreEpoch ?? this.coreEpoch,
      routeVersion: routeVersion ?? this.routeVersion,
      hostEpoch: hostEpoch ?? this.hostEpoch,
      proxied: proxied ?? this.proxied,
      synced: synced ?? this.synced,
      live: live ?? this.live,
      resumes: resumes ?? this.resumes,
      picks: picks ?? this.picks,
    );
  }

  bool isFresh(RouteStamp stamp) =>
      synced && !hasMovedSince(stamp) && stamp.routeVersion == routeVersion;

  bool hasMovedSince(RouteStamp stamp) =>
      stamp.coreEpoch != coreEpoch ||
      stamp.hostEpoch != hostEpoch ||
      stamp.proxied != proxied;

  bool isBehind(RouteStamp stamp) =>
      stamp.coreEpoch > coreEpoch || stamp.routeVersion > routeVersion;

  @override
  bool operator ==(Object other) =>
      other is RouteState &&
      other.coreEpoch == coreEpoch &&
      other.routeVersion == routeVersion &&
      other.hostEpoch == hostEpoch &&
      other.proxied == proxied &&
      other.synced == synced &&
      other.live == live &&
      other.resumes == resumes &&
      other.picks == picks;

  @override
  int get hashCode => Object.hash(
    coreEpoch,
    routeVersion,
    hostEpoch,
    proxied,
    synced,
    live,
    resumes,
    picks,
  );
}

/// The route a probe answer was produced under: the Core's counters when it
/// started and the host's when it was sent.
@immutable
class RouteStamp {
  const RouteStamp({
    required this.coreEpoch,
    required this.routeVersion,
    required this.hostEpoch,
    required this.proxied,
  });

  final int coreEpoch;
  final int routeVersion;
  final int hostEpoch;
  final bool proxied;

  @override
  bool operator ==(Object other) =>
      other is RouteStamp &&
      other.coreEpoch == coreEpoch &&
      other.routeVersion == routeVersion &&
      other.hostEpoch == hostEpoch &&
      other.proxied == proxied;

  @override
  int get hashCode => Object.hash(coreEpoch, routeVersion, hostEpoch, proxied);
}

@Riverpod(keepAlive: true)
class RouteTracker extends _$RouteTracker {
  static const _retryDelays = [
    Duration(seconds: 1),
    Duration(seconds: 2),
    Duration(seconds: 5),
    Duration(seconds: 10),
    Duration(seconds: 30),
  ];

  int _watchers = 0;
  int _generation = 0;
  StreamSubscription<RouteStampDto>? _feed;
  Timer? _retry;
  int _failures = 0;
  bool? _fromAppCore;

  @override
  RouteState build() {
    ref.onDispose(() {
      _cancelRetry();
      unawaited(_feed?.cancel());
    });
    final developerBuild = ref.read(isDeveloperBuildProvider);
    if (developerBuild) {
      ref.listen(isStartProvider, (_, _) => _scheduleSyncProxied());
      ref.listen(suspendProvider, (_, _) => _scheduleSyncProxied());
    }
    ref.listen(initProvider, (_, _) => _subscribe());
    ref.listen(appVisibleProvider, (_, visible) {
      if (visible) {
        _subscribe();
      } else if (_watchers > 0) {
        _unsubscribe();
      }
    });
    ref.listen(coreStatusProvider, (_, status) {
      if (status == CoreStatus.connected || usesAppCore(ref)) {
        _subscribe();
      } else {
        _dropSync();
      }
    });
    if (system.isIOS) {
      ref.listen(appCoreRunningProvider, (_, _) => _syncSource());
      ref.listen(suspendProvider, (_, _) => _syncSource());
    }
    return RouteState(proxied: developerBuild && _hostProxied);
  }

  /// Followed only in a Developer build, where the Core never starts its listeners.
  bool get _hostProxied =>
      ref.read(isStartProvider) && !ref.read(suspendProvider);

  bool get _ready =>
      _watchers > 0 &&
      ref.read(appVisibleProvider) &&
      ref.read(initProvider) &&
      (ref.read(coreStatusProvider) == CoreStatus.connected ||
          usesAppCore(ref));

  void _syncSource() {
    if (usesAppCore(ref)) {
      _subscribe();
    } else if (ref.read(coreStatusProvider) != CoreStatus.connected) {
      _dropSync();
    }
  }

  void attach() {
    if (++_watchers == 1) {
      _subscribe();
    }
  }

  void detach() {
    if (_watchers == 0) {
      return;
    }
    if (--_watchers == 0) {
      _unsubscribe();
    }
  }

  /// Reads the Core's counters again; a cache asks for this when an answer
  /// carries a newer epoch than the state, which means an event was missed.
  void resync() => _subscribe();

  void applySnapshot(RouteSnapshot snapshot) {
    state = state.copyWith(
      coreEpoch: snapshot.coreEpoch,
      routeVersion: snapshot.routeVersion,
      proxied: ref.read(isDeveloperBuildProvider) ? null : snapshot.running,
      hostEpoch: state.synced ? state.hostEpoch : state.hostEpoch + 1,
      synced: true,
      live: true,
    );
  }

  void bumpHostEpoch() {
    state = state.copyWith(hostEpoch: state.hostEpoch + 1);
  }

  void markResumed() {
    state = state.copyWith(resumes: state.resumes + 1);
  }

  void markPicked() {
    state = state.copyWith(picks: state.picks + 1);
  }

  /// Deferred because both are computed: unwatched, they go stale, and the
  /// widget that next reads one recomputes it from initState or build.
  void _scheduleSyncProxied() {
    scheduleMicrotask(() {
      if (ref.mounted) {
        _syncProxied();
      }
    });
  }

  void _syncProxied() {
    final proxied = _hostProxied;
    if (proxied != state.proxied) {
      state = state.copyWith(proxied: proxied);
    }
  }

  /// The first item is the Core's current counters, the rest are its moves.
  void _subscribe() {
    _retry?.cancel();
    _retry = null;
    if (!_ready) {
      return;
    }
    final fromAppCore = usesAppCore(ref);
    if (_fromAppCore != null && _fromAppCore != fromAppCore) {
      state = state.copyWith(synced: false, live: false);
    }
    _fromAppCore = fromAppCore;
    final generation = ++_generation;
    unawaited(_feed?.cancel());
    _feed = null;
    unawaited(_openFeed(generation, fromAppCore));
  }

  Future<void> _openFeed(int generation, bool fromAppCore) async {
    final core = ref.read(coreHandlerProvider);
    final api = fromAppCore ? await core.appCoreApi : core.api;
    if (!ref.mounted || generation != _generation) {
      return;
    }
    _feed = api
        .watchRoute()
        .listen(
          (stamp) {
            if (!ref.mounted || generation != _generation) {
              return;
            }
            _failures = 0;
            applySnapshot(routeSnapshotOf(stamp));
          },
          onError: (Object error) {
            if (!ref.mounted || generation != _generation) {
              return;
            }
            commonPrint.log(
              'watchRoute failed: $error',
              logLevel: coreFailureLogLevel(error),
            );
            _retryLater();
          },
          onDone: () {
            if (ref.mounted && generation == _generation && _retry == null) {
              _retryLater();
            }
          },
        );
  }

  void _retryLater() {
    _retry?.cancel();
    final delay = _retryDelays[_failures.clamp(0, _retryDelays.length - 1)];
    _failures++;
    _retry = Timer(delay, _subscribe);
  }

  void _cancelRetry() {
    _retry?.cancel();
    _retry = null;
    _failures = 0;
  }

  /// Deferred because a widget releases its target from dispose.
  void _unsubscribe() {
    _cancelRetry();
    final generation = ++_generation;
    scheduleMicrotask(() {
      if (ref.mounted && generation == _generation && state.live) {
        state = state.copyWith(live: false);
      }
    });
    unawaited(_feed?.cancel());
    _feed = null;
  }

  void _dropSync() {
    _cancelRetry();
    _fromAppCore = null;
    _generation++;
    unawaited(_feed?.cancel());
    _feed = null;
    if (state.synced || state.live) {
      state = state.copyWith(synced: false, live: false);
    }
  }
}
