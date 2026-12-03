import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app.dart';
import 'config.dart';
import 'core.dart';
import 'state.dart';

part 'generated/route_state.g.dart';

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
/// started, the host's when it was sent, and the connections it made.
@immutable
class RouteStamp {
  const RouteStamp({
    required this.coreEpoch,
    required this.routeVersion,
    required this.hostEpoch,
    required this.proxied,
    this.hits = const [],
  });

  final int coreEpoch;
  final int routeVersion;
  final int hostEpoch;
  final bool proxied;
  final List<RouteHit> hits;

  RouteStamp verifiedAt(int routeVersion) => RouteStamp(
    coreEpoch: coreEpoch,
    routeVersion: routeVersion,
    hostEpoch: hostEpoch,
    proxied: proxied,
    hits: hits,
  );

  @override
  bool operator ==(Object other) =>
      other is RouteStamp &&
      other.coreEpoch == coreEpoch &&
      other.routeVersion == routeVersion &&
      other.hostEpoch == hostEpoch &&
      other.proxied == proxied &&
      listEquals(other.hits, hits);

  @override
  int get hashCode => Object.hash(
    coreEpoch,
    routeVersion,
    hostEpoch,
    proxied,
    Object.hashAll(hits),
  );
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
  bool _syncing = false;
  bool _resubscribe = false;
  Timer? _retry;
  int _failures = 0;

  @override
  RouteState build() {
    ref.onDispose(_cancelRetry);
    ref.listen(isStartProvider, (_, _) => _scheduleSyncProxied());
    ref.listen(suspendProvider, (_, _) => _scheduleSyncProxied());
    // A mode switch reroutes the core, so the probes' answers no longer
    // describe the route they were made under.
    ref.listen(patchClashConfigProvider.select((state) => state.mode), (
      previous,
      next,
    ) {
      if (previous != next) {
        bumpHostEpoch();
      }
    });
    ref.listen(initProvider, (_, _) => _subscribe());
    ref.listen(appVisibleProvider, (_, visible) {
      if (visible) {
        _subscribe();
      } else if (_watchers > 0) {
        _unsubscribe();
      }
    });
    ref.listen(coreStatusProvider, (_, status) {
      if (status == CoreStatus.connected) {
        _subscribe();
      } else {
        _dropSync();
      }
    });
    // On iOS the controller lives in the VPN extension while
    // runningVpnOptionsProvider is still null after a cold start, so a
    // watch started in that window answers nothing; re-subscribe once
    // the listener state is restored and 9090 is reachable.
    ref.listen(runningVpnOptionsProvider, (previous, next) {
      if (next?.enable == true && previous?.enable != true) {
        _subscribe();
      }
    });
    return RouteState(proxied: _hostProxied);
  }

  bool get _hostProxied =>
      ref.read(isStartProvider) && !ref.read(suspendProvider);

  bool get _ready =>
      _watchers > 0 &&
      ref.read(appVisibleProvider) &&
      ref.read(initProvider) &&
      ref.read(coreStatusProvider) == CoreStatus.connected;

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
      proxied: _hostProxied,
      hostEpoch: state.synced ? state.hostEpoch : state.hostEpoch + 1,
      synced: true,
      live: true,
    );
  }

  void markControllerLive() {
    if (state.live) {
      return;
    }
    state = state.copyWith(
      live: true,
      synced: true,
      hostEpoch: state.hostEpoch + 1,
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

  Future<void> _subscribe() async {
    _retry?.cancel();
    if (!_ready) {
      return;
    }
    if (_syncing) {
      _resubscribe = true;
      return;
    }
    _syncing = true;
    _resubscribe = false;
    final generation = ++_generation;
    RouteSnapshot? snapshot;
    try {
      snapshot = await _watchViaExternalController(true);
      // iOS only: the extension never answers XPC, so a dead controller
      // leaves the snapshot empty and the retry below runs instead.
      snapshot ??= system.isIOS
          ? null
          : await ref.read(coreHandlerProvider).watchRoute(true);
    } catch (error) {
      commonPrint.log(
        'watchRoute failed: $error',
        logLevel: coreFailureLogLevel(error),
      );
    } finally {
      _syncing = false;
    }
    if (!ref.mounted) {
      return;
    }
    if (generation == _generation) {
      if (snapshot != null) {
        _failures = 0;
        applySnapshot(snapshot);
      } else if (!_resubscribe) {
        // iOS only: the extension never answers XPC, so a null snapshot
        // after an attempted 9090 watch means the core is gone. Clear
        // the live flag so probes fall back to direct instead of
        // throwing core_unavailable on a stale live flag.
        if (system.isIOS &&
            externalControllerUp(
              tunnelUp:
                  ref.read(runningVpnOptionsProvider)?.enable == true,
            ) &&
            state.live) {
          state = state.copyWith(live: false, synced: false);
        }
        _retryLater();
      }
    }
    if (_resubscribe) {
      unawaited(_subscribe());
    }
  }

  void _retryLater() {
    final delay = _retryDelays[_failures.clamp(0, _retryDelays.length - 1)];
    _failures++;
    _retry = Timer(delay, () => unawaited(_subscribe()));
  }

  void _cancelRetry() {
    _retry?.cancel();
    _retry = null;
    _failures = 0;
  }

  /// The watch over 9090, or null when the controller is not expected to
  /// answer. A null answer falls back to the Core, except on iOS, where
  /// the extension never answers XPC; a thrown one never happens, the
  /// client answers null instead.
  Future<RouteSnapshot?> _watchViaExternalController(bool watch) {
    if (!externalControllerUp(
      tunnelUp: ref.read(runningVpnOptionsProvider)?.enable == true,
    )) {
      return Future.value();
    }
    return ref.read(externalControllerClientProvider).fetchRouteWatch(watch);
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
    if (ref.read(coreStatusProvider) != CoreStatus.connected) {
      return;
    }
    unawaited(_releaseWatch());
  }

  Future<void> _releaseWatch() async {
    try {
      if (await _watchViaExternalController(false) != null) {
        return;
      }
    } catch (error) {
      commonPrint.log(
        'watchRoute release via 9090 failed: $error',
        logLevel: coreFailureLogLevel(error),
      );
    }
    // iOS only: the extension never answers XPC, so there is no
    // release to send when 9090 is gone.
    if (system.isIOS) {
      return;
    }
    try {
      await ref.read(coreHandlerProvider).watchRoute(false);
    } catch (error) {
      commonPrint.log(
        'watchRoute release failed: $error',
        logLevel: coreFailureLogLevel(error),
      );
    }
  }

  void _dropSync() {
    _cancelRetry();
    _generation++;
    if (state.synced || state.live) {
      state = state.copyWith(synced: false, live: false);
    }
  }
}
