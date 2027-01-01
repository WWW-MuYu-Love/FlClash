part of '../action.dart';

@Riverpod(keepAlive: true)
class RunClock extends _$RunClock {
  late final _ticker = RunTicker(
    onFeedChanged: (feed) =>
        ref.read(commonActionProvider.notifier).setTrafficFeed(feed),
    readRunTime: () => ref.read(runTimeProvider),
    writeRunTime: (value) => ref.read(runTimeProvider.notifier).value = value,
  );

  @override
  void build() {
    ref.onDispose(_ticker.stop);
    ref.listen(
      runStateProvider.select((run) => (runs: run.running, at: run.startedAt)),
      (last, now) {
        final (:runs, :at) = last ?? (runs: false, at: null);
        if (runs && !now.runs && at != null) {
          lastRunElapsed.value = clock
              .now()
              .difference(at)
              .inMilliseconds
              .clamp(0, 1 << 62);
        }
        follow();
        final isAnother = at != null && now.at != null && at != now.at;
        if (runs && !now.runs || isAnother) {
          _clearTraffic();
        }
      },
    );
    ref.listen(trafficsProvider, (_, _) => _ticker.tickWithTraffic());
    ref.listen(
      appVisibleProvider,
      (_, visible) => _ticker.sync(visible: visible),
    );
  }

  /// The host may have run before this was built.
  void follow() => _ticker.follow(
    ref.read(runStateProvider).startedAt,
    visible: ref.read(appVisibleProvider),
  );

  void _clearTraffic() {
    ref.read(trafficsProvider.notifier).clear();
    ref.read(totalTrafficProvider.notifier).value = const Traffic();
  }
}
