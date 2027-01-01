part of '../action.dart';

const usageLastTimeout = Duration(seconds: 1);

/// The host takes from the Core by its own clock. One in an extension is taken
/// from there, and what that kept is given to the host.
@Riverpod(keepAlive: true)
class UsageAction extends _$UsageAction {
  Future<void> _queue = Future.value();
  bool _closed = false;

  @override
  void build() {
    // A profile switch restamps at once: what is still pending is taken
    // under the old name first, then the new name is stamped, so traffic
    // is not filed under whichever profile is current when it is read.
    ref.listen(currentProfileProvider.select((profile) => profile?.realLabel), (
      before,
      after,
    ) {
      if (before != null && before != after) {
        unawaited(collect());
      }
    });
  }

  UsageSpool? get _spool => switch (ref.read(coreHostingProvider)) {
    TunnelHosting(:final host) => host.usage,
    AndroidServiceHosting() || ChildProcessHosting() => null,
  };

  Future<void> collect() => _enqueue(() async {
    // Drain first, under the stamp the pending traffic moved under; only
    // then stamp the current profile on what is stored next. Stamping
    // first would file the pending batches under the new profile.
    final spool = _spool;
    if (spool == null) {
      await host.client.send(HostApi.usageCollect());
    } else {
      try {
        await spool.collectUsage();
      } finally {
        await _store(spool);
      }
    }
    await host.client.usageSetProfile(
      ref.read(currentProfileProvider)?.realLabel ?? '',
    );
  });

  Future<void> storeKept() {
    final spool = _spool;
    return spool == null
        ? Future.value()
        : _enqueue(() => _store(spool), needsCore: false);
  }

  Future<void> storeLast() =>
      storeKept().timeout(usageLastTimeout, onTimeout: () {});

  Future<void> close() => _queue = _queue.then((_) => _closed = true);

  Future<void> _enqueue(Future<void> Function() step, {bool needsCore = true}) {
    return _queue = _queue.then((_) async {
      if (_closed ||
          !ref.mounted ||
          needsCore && ref.read(coreStatusProvider) != CoreStatus.connected) {
        return;
      }
      try {
        await step();
      } catch (error) {
        commonPrint.log(
          'usage collection failed: ${compactError(error)}',
          logLevel: coreFailureLogLevel(error),
        );
      }
    });
  }

  Future<void> _store(UsageSpool spool) async {
    final files = await spool.listUsage();
    if (files.isNotEmpty) {
      await host.client.send(HostApi.usageImport(files: files));
    }
  }
}
