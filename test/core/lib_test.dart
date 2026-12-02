import 'dart:async';

import 'package:fl_clash/common/app_localizations.dart';
import 'package:fl_clash/core/desktop/model.dart';
import 'package:fl_clash/core/lib.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/core/spill.dart';
import 'package:fl_clash/core/xpc_queue.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/service.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/test_profiles.dart';

class _FakeService implements Service {
  _FakeService();

  final calls = <String>[];

  String initError = '';
  String syncError = '';
  Exception? syncException;
  bool shutdownResult = true;
  bool startResult = true;
  bool stopResult = true;
  CoreMethodResponse? Function(CoreMethodCall call)? onInvokeMethod;

  final invokedCalls = <CoreMethodCall>[];

  Completer<void>? initGate;

  /// Holds every service call until completed; unset by default.
  Completer<void>? invokeGate;

  @override
  Future<String> init() async {
    calls.add('init');
    await initGate?.future;
    return initError;
  }

  @override
  Future<String> syncState(SharedState state) async {
    calls.add('syncState');
    if (syncException case final exception?) {
      throw exception;
    }
    return syncError;
  }

  @override
  Future<bool> shutdown() async {
    calls.add('shutdown');
    return shutdownResult;
  }

  @override
  Future<bool> start() async {
    calls.add('start');
    return startResult;
  }

  @override
  Future<bool> stop() async {
    calls.add('stop');
    return stopResult;
  }

  @override
  Future<CoreMethodResponse> invokeMethod(
    CoreMethodCall call, {
    CoreResultModel? model,
  }) async {
    calls.add('invokeMethod:${call.method.wireName}');
    invokedCalls.add(call);
    await invokeGate?.future;
    final response = onInvokeMethod?.call(call);
    if (response == null) {
      throw const CoreMethodException(code: 'no_response', message: '');
    }
    return response;
  }

  @override
  Future<DateTime?> getRunTime() async => null;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late ProviderContainer container;
  late _FakeService service;
  late CoreLib lib;

  setUpAll(() async {
    loadAppLocalizations(const Locale('en'));
  });

  setUp(() {
    container = ProviderContainer(
      overrides: [profilesProvider.overrideWith(TestProfiles.new)],
    );
    globalState.container = container;
    service = _FakeService();
    lib = CoreLib.scoped(service);
  });

  tearDown(() {
    container.dispose();
    CoreLib.resetInstance();
  });

  group('start', () {
    test('initializes, connects and syncs shared state', () async {
      final result = await lib.start();

      expect(result.outcome, CoreLifecycleOutcome.applied);
      expect(result.revision, 1);
      expect(service.calls, ['init', 'syncState']);
    });

    test('coalesces a second start while already connected', () async {
      await lib.start();
      service.calls.clear();

      final result = await lib.start();

      expect(result.outcome, CoreLifecycleOutcome.coalesced);
      expect(result.revision, 2);
      expect(service.calls, isEmpty);
    });

    test('an initialization error leaves the handler unconnected', () async {
      service.initError = 'init boom';

      await expectLater(
        lib.start(),
        throwsA(
          isA<StateError>().having((e) => e.message, 'message', 'init boom'),
        ),
      );
      expect(service.calls, ['init']);

      service.initError = '';
      final retry = await lib.start();
      expect(retry.outcome, CoreLifecycleOutcome.applied);
    });

    test('a sync error shuts the service down and reopens the gate', () async {
      service.syncError = 'sync boom';

      await expectLater(
        lib.start(),
        throwsA(
          isA<StateError>().having((e) => e.message, 'message', 'sync boom'),
        ),
      );
      expect(service.calls, ['init', 'syncState', 'shutdown']);

      service.syncError = '';
      service.calls.clear();
      final retry = await lib.start();

      expect(retry.outcome, CoreLifecycleOutcome.applied);
      expect(service.calls, ['init', 'syncState']);
    });

    test('a sync the channel fails disconnects as a sync error does', () async {
      service.syncException = PlatformException(code: 'sync');

      await expectLater(lib.start(), throwsA(isA<PlatformException>()));
      expect(service.calls, ['init', 'syncState', 'shutdown']);

      service.syncException = null;
      service.calls.clear();
      final retry = await lib.start();

      expect(retry.outcome, CoreLifecycleOutcome.applied);
      expect(service.calls, ['init', 'syncState']);
    });
  });

  group('a start still opening', () {
    setUp(() => service.initGate = Completer<void>());

    test('gives way to a close and leaves no session open', () async {
      final start = lib.start();
      await Future<void>.delayed(Duration.zero);
      final close = lib.close();
      service.initGate!.complete();

      expect((await start).outcome, CoreLifecycleOutcome.superseded);
      expect((await close).outcome, CoreLifecycleOutcome.coalesced);
      expect(service.calls, ['init', 'shutdown']);
    });

    test('gives way to a stop and leaves no session open', () async {
      final start = lib.start();
      await Future<void>.delayed(Duration.zero);
      final stop = lib.stop();
      service.initGate!.complete();

      expect((await start).outcome, CoreLifecycleOutcome.superseded);
      expect((await stop).outcome, CoreLifecycleOutcome.coalesced);
      expect(service.calls, ['init', 'shutdown']);
    });

    test('takes a second start as the same one', () async {
      final first = lib.start();
      await Future<void>.delayed(Duration.zero);
      final second = lib.start();
      service.initGate!.complete();

      expect((await first).outcome, CoreLifecycleOutcome.applied);
      expect((await second).outcome, CoreLifecycleOutcome.coalesced);
      expect(service.calls, ['init', 'syncState']);
    });
  });

  group('stop', () {
    test('coalesces when there is nothing connected', () async {
      final result = await lib.stop();

      expect(result.outcome, CoreLifecycleOutcome.coalesced);
      expect(service.calls, isEmpty);
    });

    test('shuts the service down once connected', () async {
      await lib.start();
      service.calls.clear();

      final result = await lib.stop();

      expect(result.outcome, CoreLifecycleOutcome.applied);
      expect(service.calls, ['shutdown']);
    });

    test('a failed shutdown throws but still closes the gate', () async {
      await lib.start();
      service.shutdownResult = false;

      await expectLater(lib.stop(), throwsA(isA<StateError>()));

      service.shutdownResult = true;
      final again = await lib.stop();
      expect(again.outcome, CoreLifecycleOutcome.coalesced);
    });
  });

  test('restart stops before starting again', () async {
    await lib.start();
    service.calls.clear();

    final result = await lib.restart();

    expect(result.outcome, CoreLifecycleOutcome.applied);
    expect(service.calls, ['shutdown', 'init', 'syncState']);
  });

  group('close', () {
    test('is terminal and rejects later lifecycle intents', () async {
      await lib.start();

      final result = await lib.close();
      expect(result.outcome, CoreLifecycleOutcome.applied);

      await expectLater(lib.start(), throwsA(isA<StateError>()));
      await expectLater(lib.stop(), throwsA(isA<StateError>()));
    });

    test('runs the shutdown once no matter how often it is called', () async {
      await lib.start();
      service.calls.clear();

      final first = lib.close();
      final second = lib.close();

      expect(identical(first, second), isTrue);
      await first;
      await second;

      expect(service.calls, ['shutdown']);
    });
  });

  group('listeners', () {
    test('a listener start is answered by the service', () async {
      await lib.start();
      service.onInvokeMethod = (_) => const CoreMethodResponse(id: '1');

      await lib.startListener();

      service.startResult = false;
      await expectLater(
        lib.startListener(),
        throwsA(
          isA<CoreMethodException>().having(
            (error) => error.code,
            'code',
            'service_refused',
          ),
        ),
      );

      service.startResult = true;
      service.onInvokeMethod = (_) => null;
      await lib.startListener();
      expect(service.calls.last, 'start');
    });

    test('a listener stop is answered by the service', () async {
      await lib.start();
      service.onInvokeMethod = (_) => null;

      await lib.stopListener();

      service.stopResult = false;
      await expectLater(
        lib.stopListener(),
        throwsA(isA<CoreMethodException>()),
      );
    });

    test('a listener command the Core refuses still fails', () async {
      await lib.start();
      service.onInvokeMethod = (call) => CoreMethodResponse(
        id: call.id,
        error: const CoreMethodError(code: 'core_error', message: 'busy'),
      );

      await expectLater(
        lib.startListener(),
        throwsA(isA<CoreMethodException>()),
      );
      expect(service.calls, isNot(contains('start')));
    });

    test('stopListener stops the service before the core listener', () async {
      await lib.start();
      service.onInvokeMethod = (_) => const CoreMethodResponse(id: '1');
      service.calls.clear();

      await lib.stopListener();
      expect(service.calls, ['stop', 'invokeMethod:listener.stop']);
    });
  });

  group('iOS extension-only listeners', () {
    test('a listener start starts the service and nothing else', () async {
      final iosLib = CoreLib.scoped(service, listenerManagedByService: true);
      await iosLib.start();
      service.onInvokeMethod = (_) => const CoreMethodResponse(id: '1');

      await iosLib.startListener();

      expect(service.calls, contains('start'));
      expect(service.invokedCalls, isEmpty);
    });

    test('a listener start fails when the service refuses', () async {
      final iosLib = CoreLib.scoped(service, listenerManagedByService: true);
      await iosLib.start();
      service.startResult = false;

      await expectLater(
        iosLib.startListener(),
        throwsA(
          isA<CoreMethodException>().having(
            (error) => error.code,
            'code',
            'service_refused',
          ),
        ),
      );
      expect(service.invokedCalls, isEmpty);
    });

    test(
      'a listener stop stops the service and starts no App core listener',
      () async {
        final iosLib = CoreLib.scoped(service, listenerManagedByService: true);
        await iosLib.start();
        service.onInvokeMethod = (_) => const CoreMethodResponse(id: '1');
        await iosLib.startListener();
        service.calls.clear();
        service.invokedCalls.clear();

        await iosLib.stopListener();

        expect(service.calls, ['stop']);
        expect(service.invokedCalls, isEmpty);
      },
    );

    test('a listener stop fails when the service refuses', () async {
      final iosLib = CoreLib.scoped(service, listenerManagedByService: true);
      await iosLib.start();
      service.onInvokeMethod = (_) => const CoreMethodResponse(id: '1');
      await iosLib.startListener();
      service.stopResult = false;

      await expectLater(
        iosLib.stopListener(),
        throwsA(isA<CoreMethodException>()),
      );
    });
  });

  group('iOS XPC queue', () {
    test('runs XPC calls one at a time, in order', () async {
      final iosLib = CoreLib.scoped(service, xpcQueue: XpcRequestQueue());
      await iosLib.start();
      service.onInvokeMethod = (call) =>
          CoreMethodResponse(id: call.id, result: 'ok');
      final gate = service.invokeGate = Completer<void>();

      final first = iosLib.invokeMethod(method: CoreMethod.proxyList);
      final second = iosLib.invokeMethod(method: CoreMethod.proxyList);
      await Future<void>.delayed(Duration.zero);
      expect(service.invokedCalls.map((call) => call.id), ['1']);

      gate.complete();
      await Future.wait([first, second]);
      expect(service.invokedCalls.map((call) => call.id), ['1', '2']);
    });

    test('a newer config push supersedes a waiting one', () async {
      final iosLib = CoreLib.scoped(service, xpcQueue: XpcRequestQueue());
      await iosLib.start();
      service.onInvokeMethod = (call) =>
          CoreMethodResponse(id: call.id, result: 'ok');
      final gate = service.invokeGate = Completer<void>();

      final first = iosLib.invokeMethod(method: CoreMethod.configUpdate);
      final superseded = iosLib.invokeMethod(method: CoreMethod.configUpdate);
      final newest = iosLib.invokeMethod(method: CoreMethod.configUpdate);

      // Attach before the third call supersedes the second, or the error
      // lands on a future nobody is listening to yet.
      await expectLater(
        superseded,
        throwsA(isA<XpcSupersededException>()),
      );
      gate.complete();
      await Future.wait([first, newest]);
      expect(
        service.invokedCalls
            .map((call) => call.method)
            .where((method) => method == CoreMethod.configUpdate)
            .length,
        2,
      );
    });

    test('other methods are not coalesced', () async {
      final iosLib = CoreLib.scoped(service, xpcQueue: XpcRequestQueue());
      await iosLib.start();
      service.onInvokeMethod = (call) =>
          CoreMethodResponse(id: call.id, result: 'ok');

      final results = await Future.wait([
        iosLib.invokeMethod(method: CoreMethod.proxyList),
        iosLib.invokeMethod(method: CoreMethod.proxyList),
      ]);

      expect(results, ['ok', 'ok']);
      expect(service.invokedCalls.length, 2);
    });
  });

  group('invokeMethod', () {
    test('assigns an increasing call id per request', () async {
      await lib.start();
      service.onInvokeMethod = (call) =>
          CoreMethodResponse(id: call.id, result: 'ok');

      await lib.invokeMethod(method: CoreMethod.proxyList);
      await lib.invokeMethod(method: CoreMethod.proxyList);

      expect(service.invokedCalls.map((call) => call.id), ['1', '2']);
    });

    test('unwraps the response payload', () async {
      await lib.start();
      service.onInvokeMethod = (call) =>
          CoreMethodResponse(id: call.id, result: 'payload');

      expect(await lib.invokeMethod(method: CoreMethod.proxyList), 'payload');
    });

    test('fails when the service answers nothing', () async {
      await lib.start();
      service.onInvokeMethod = (_) => null;

      await expectLater(
        lib.invokeMethod(method: CoreMethod.proxyList),
        throwsA(
          isA<CoreMethodException>().having(
            (error) => error.code,
            'code',
            'no_response',
          ),
        ),
      );
    });

    test('logs the method name on an empty response', () async {
      await lib.start();
      globalState.isAttach = true;
      addTearDown(() => globalState.isAttach = false);
      service.onInvokeMethod = (call) => CoreMethodResponse(
        id: call.id,
        error: const CoreMethodError(
          code: 'empty_response',
          message: 'empty network extension response',
        ),
      );

      await expectLater(
        lib.invokeMethod(method: CoreMethod.trafficCurrent),
        throwsA(
          isA<CoreMethodException>().having(
            (error) => error.code,
            'code',
            'empty_response',
          ),
        ),
      );

      final payloads = container
          .read(logsProvider)
          .list
          .map((log) => log.payload);
      expect(
        payloads,
        contains(contains('xpc empty_response: traffic.current')),
      );
    });

    test('does not log the diagnostic for other errors', () async {
      await lib.start();
      globalState.isAttach = true;
      addTearDown(() => globalState.isAttach = false);
      service.onInvokeMethod = (call) => CoreMethodResponse(
        id: call.id,
        error: const CoreMethodError(
          code: 'transport_error',
          message: 'transport error',
        ),
      );

      await expectLater(
        lib.invokeMethod(method: CoreMethod.trafficCurrent),
        throwsA(
          isA<CoreMethodException>().having(
            (error) => error.code,
            'code',
            'transport_error',
          ),
        ),
      );

      final payloads = container
          .read(logsProvider)
          .list
          .map((log) => log.payload);
      expect(payloads, everyElement(isNot(contains('xpc empty_response'))));
    });

    testWidgets('gives up instead of hanging when no connection arrives', (
      tester,
    ) async {
      Object? failure;
      final pending = lib
          .invokeMethod(method: CoreMethod.proxyList)
          .catchError((Object error) => failure = error);

      await tester.pump(const Duration(seconds: 11));
      await pending;

      expect(
        failure,
        isA<CoreMethodException>().having(
          (error) => error.code,
          'code',
          'core_unavailable',
        ),
      );
      expect(service.calls, isEmpty);
    });
  });
}
