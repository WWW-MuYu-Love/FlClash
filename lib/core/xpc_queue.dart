import 'dart:async';

/// Thrown when a queued request is dropped because a newer request with
/// the same coalescing key replaced it while it was still waiting.
class XpcSupersededException implements Exception {
  const XpcSupersededException(this.key);

  final String key;

  @override
  String toString() => 'XPC request superseded: $key';
}

class _XpcEntry {
  _XpcEntry({
    required this.key,
    required this.run,
    required this.timeout,
    required this.coalesce,
  });

  final String key;
  final Future<Object?> Function() run;
  final Duration timeout;
  final bool coalesce;
  final Completer<Object?> completer = Completer<Object?>();
  bool started = false;
  bool abandoned = false;
}

/// A serial queue for requests to the extension core over XPC.
///
/// One request runs at a time, in arrival order. Each request has its own
/// timeout: on timeout the waiter fails, the late answer is discarded, and
/// the next request runs anyway, so one stuck call cannot wedge the queue.
/// A request that fails any other way likewise releases the queue.
///
/// Entries enqueued with [coalesce] share their [key]: while one with the
/// same key is still waiting, a newer one drops it with
/// [XpcSupersededException] and takes its place. A request already running
/// is never dropped. Config pushes use this so a burst of them only ever
/// delivers the newest one.
class XpcRequestQueue {
  XpcRequestQueue({this.defaultTimeout = const Duration(seconds: 30)});

  final Duration defaultTimeout;

  final List<_XpcEntry> _pending = [];
  bool _busy = false;

  bool get isBusy => _busy;

  int get pendingLength => _pending.length;

  Future<T> enqueue<T>({
    required String key,
    required Future<T> Function() run,
    Duration? timeout,
    bool coalesce = false,
  }) {
    if (coalesce) {
      for (final entry
          in _pending
              .where((entry) => !entry.started && entry.key == key)
              .toList()) {
        _pending.remove(entry);
        if (!entry.completer.isCompleted) {
          entry.completer.completeError(XpcSupersededException(key));
        }
      }
    }
    final entry = _XpcEntry(
      key: key,
      run: () => run(),
      timeout: timeout ?? defaultTimeout,
      coalesce: coalesce,
    );
    _pending.add(entry);
    _pump();
    return entry.completer.future.then((value) => value as T);
  }

  void _pump() {
    if (_busy || _pending.isEmpty) {
      return;
    }
    _busy = true;
    final entry = _pending.removeAt(0);
    entry.started = true;
    final timer = Timer(entry.timeout, () {
      entry.abandoned = true;
      if (!entry.completer.isCompleted) {
        entry.completer.completeError(
          TimeoutException('XPC request ${entry.key} timed out'),
        );
      }
      _busy = false;
      _pump();
    });
    unawaited(
      Future.sync(entry.run)
          .then(
            (value) {
              if (!entry.abandoned && !entry.completer.isCompleted) {
                entry.completer.complete(value);
              }
            },
            onError: (Object error, StackTrace stackTrace) {
              if (!entry.abandoned && !entry.completer.isCompleted) {
                entry.completer.completeError(error, stackTrace);
              }
            },
          )
          .whenComplete(() {
            timer.cancel();
            if (!entry.abandoned) {
              _busy = false;
              _pump();
            }
          }),
    );
  }
}
