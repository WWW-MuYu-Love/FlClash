import 'dart:async';

import 'package:fl_clash/core/xpc_queue.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('XpcRequestQueue', () {
    test('runs one request at a time, in arrival order', () async {
      final queue = XpcRequestQueue();
      final order = <String>[];
      final firstStarted = Completer<void>();
      final releaseFirst = Completer<void>();
      final first = queue.enqueue<String>(
        key: 'a',
        run: () async {
          order.add('first-start');
          firstStarted.complete();
          await releaseFirst.future;
          order.add('first-end');
          return 'first';
        },
      );
      final secondStarted = Completer<void>();
      final second = queue.enqueue<String>(
        key: 'b',
        run: () async {
          order.add('second-start');
          secondStarted.complete();
          return 'second';
        },
      );
      await firstStarted.future;
      expect(secondStarted.isCompleted, isFalse);
      releaseFirst.complete();
      expect(await first, 'first');
      expect(await second, 'second');
      expect(order, ['first-start', 'first-end', 'second-start']);
    });

    test('a failing request does not block the next one', () async {
      final queue = XpcRequestQueue();
      final failing = queue.enqueue<String>(
        key: 'a',
        run: () => throw StateError('boom'),
      );
      final next = queue.enqueue<String>(key: 'b', run: () async => 'ok');
      await expectLater(failing, throwsStateError);
      expect(await next, 'ok');
    });

    test('a timed-out request fails and the queue keeps going', () async {
      final queue = XpcRequestQueue(
        defaultTimeout: const Duration(milliseconds: 50),
      );
      var slowFinished = false;
      final slow = queue.enqueue<String>(
        key: 'slow',
        run: () async {
          await Future.delayed(const Duration(seconds: 5));
          slowFinished = true;
          return 'slow';
        },
      );
      final next = queue.enqueue<String>(key: 'fast', run: () async => 'fast');
      await expectLater(slow, throwsA(isA<TimeoutException>()));
      expect(await next, 'fast');
      expect(slowFinished, isFalse);
      expect(queue.isBusy, isFalse);
    });

    test('a coalesced request drops the older waiting one', () async {
      final queue = XpcRequestQueue();
      final blockerStarted = Completer<void>();
      final releaseBlocker = Completer<void>();
      final blocker = queue.enqueue<String>(
        key: 'blocker',
        run: () async {
          blockerStarted.complete();
          await releaseBlocker.future;
          return 'blocker';
        },
      );
      final dropped = queue.enqueue<String>(
        key: 'config.setup',
        coalesce: true,
        run: () async => 'old',
      );
      final kept = queue.enqueue<String>(
        key: 'config.setup',
        coalesce: true,
        run: () async => 'new',
      );
      await blockerStarted.future;
      await expectLater(dropped, throwsA(isA<XpcSupersededException>()));
      releaseBlocker.complete();
      expect(await blocker, 'blocker');
      expect(await kept, 'new');
    });

    test('a running request is never superseded', () async {
      final queue = XpcRequestQueue();
      final runningStarted = Completer<void>();
      final releaseRunning = Completer<void>();
      final running = queue.enqueue<String>(
        key: 'config.update',
        coalesce: true,
        run: () async {
          runningStarted.complete();
          await releaseRunning.future;
          return 'running';
        },
      );
      await runningStarted.future;
      final queued = queue.enqueue<String>(
        key: 'config.update',
        coalesce: true,
        run: () async => 'queued',
      );
      releaseRunning.complete();
      expect(await running, 'running');
      expect(await queued, 'queued');
    });

    test('different keys are not coalesced', () async {
      final queue = XpcRequestQueue();
      final blockerStarted = Completer<void>();
      final releaseBlocker = Completer<void>();
      final blocker = queue.enqueue<String>(
        key: 'blocker',
        run: () async {
          blockerStarted.complete();
          await releaseBlocker.future;
          return 'blocker';
        },
      );
      final first = queue.enqueue<String>(
        key: 'config.setup',
        coalesce: true,
        run: () async => 'first',
      );
      final second = queue.enqueue<String>(
        key: 'config.update',
        coalesce: true,
        run: () async => 'second',
      );
      await blockerStarted.future;
      releaseBlocker.complete();
      expect(await blocker, 'blocker');
      expect(await first, 'first');
      expect(await second, 'second');
    });
  });
}
