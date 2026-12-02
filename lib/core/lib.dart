import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/plugins/service.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/state.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;

import 'desktop/model.dart';
import 'interface.dart';
import 'method.dart';
import 'spill.dart';
import 'xpc_queue.dart';

class CoreLib extends CoreHandlerInterface {
  static CoreLib? _instance;

  final Service? _service;
  final bool _listenerManagedByService;

  /// iOS only: serializes the XPC calls to the extension core, so a burst
  /// of config pushes only ever delivers the newest one.
  final XpcRequestQueue _xpcQueue;

  /// Whether [_xpcQueue] gates [invokeMethod] (true on iOS).
  final bool _useXpcQueue;

  Completer<bool> _connectedCompleter = Completer<bool>();
  Future<CoreLifecycleResult>? _closeOperation;
  Future<void> _lastOperation = Future<void>.value();
  int _lifecycleRevision = 0;
  int _methodCallId = 0;
  bool _wantsSession = false;
  bool _closed = false;

  CoreLib._internal()
    : _service = service,
      _listenerManagedByService = system.isIOS,
      _xpcQueue = XpcRequestQueue(),
      _useXpcQueue = system.isIOS;

  @visibleForTesting
  CoreLib.scoped(
    Service this._service, {
    bool listenerManagedByService = false,
    XpcRequestQueue? xpcQueue,
  }) : _listenerManagedByService = listenerManagedByService,
       _xpcQueue = xpcQueue ?? XpcRequestQueue(),
       _useXpcQueue = xpcQueue != null;

  @visibleForTesting
  static void resetInstance() {
    _instance = null;
  }

  factory CoreLib() {
    _instance ??= CoreLib._internal();
    return _instance!;
  }

  /// Runs one transition at a time, so a stop or close waits for a start in
  /// flight to give back what it had already opened.
  Future<CoreLifecycleResult> _enqueue(
    Future<CoreLifecycleResult> Function(int revision) transition,
  ) {
    final revision = ++_lifecycleRevision;
    final result = _lastOperation.then((_) => transition(revision));
    _lastOperation = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }

  @override
  Future<CoreLifecycleResult> start() {
    if (_closed) {
      return Future.error(StateError('Core lifecycle is closed'));
    }
    _wantsSession = true;
    return _enqueue(_start);
  }

  Future<CoreLifecycleResult> _start(int revision) async {
    if (_connectedCompleter.isCompleted) {
      return CoreLifecycleResult(
        revision: revision,
        outcome: CoreLifecycleOutcome.coalesced,
      );
    }
    if (!_wantsSession) {
      return _superseded(revision);
    }
    final initializationError = await _service?.init() ?? '';
    if (initializationError.isNotEmpty) {
      throw StateError(initializationError);
    }
    await globalState.container.read(vpnOptionsProvider.future);
    if (!_wantsSession) {
      await _service?.shutdown();
      return _superseded(revision);
    }
    _connectedCompleter.complete(true);
    final String syncError;
    try {
      syncError =
          await _service?.syncState(
            globalState.container.read(sharedStateProvider),
          ) ??
          '';
    } catch (_) {
      await _disconnect();
      rethrow;
    }
    if (syncError.isNotEmpty) {
      await _disconnect();
      throw StateError(syncError);
    }
    if (!_wantsSession) {
      return _superseded(revision);
    }
    return CoreLifecycleResult(
      revision: revision,
      outcome: CoreLifecycleOutcome.applied,
    );
  }

  Future<void> _disconnect() async {
    _connectedCompleter = Completer<bool>();
    await _service?.shutdown();
  }

  CoreLifecycleResult _superseded(int revision) => CoreLifecycleResult(
    revision: revision,
    outcome: CoreLifecycleOutcome.superseded,
  );

  @override
  Future<CoreLifecycleResult> restart() async {
    await stop();
    return start();
  }

  @override
  Future<CoreLifecycleResult> stop() {
    if (_closed) {
      return Future.error(StateError('Core lifecycle is closed'));
    }
    _wantsSession = false;
    return _enqueue(_stop);
  }

  Future<CoreLifecycleResult> _stop(int revision) async {
    if (!_connectedCompleter.isCompleted) {
      return CoreLifecycleResult(
        revision: revision,
        outcome: CoreLifecycleOutcome.coalesced,
      );
    }
    _connectedCompleter = Completer<bool>();
    final stopped = await _service?.shutdown() ?? true;
    if (!stopped) {
      throw StateError('Mobile Core service shutdown failed');
    }
    return CoreLifecycleResult(
      revision: revision,
      outcome: CoreLifecycleOutcome.applied,
    );
  }

  @override
  Future<CoreLifecycleResult> close() {
    return _closeOperation ??= _close();
  }

  Future<CoreLifecycleResult> _close() async {
    _closed = true;
    _wantsSession = false;
    return _enqueue(_stop);
  }

  @override
  Future<void> startListener() async {
    if (_listenerManagedByService) {
      await _startIOSListener();
      return;
    }
    await _ignoreUnanswered(super.startListener);
    if (!await _service!.start()) {
      throw const CoreMethodException(
        code: 'service_refused',
        message: 'The Android service did not start',
      );
    }
  }

  /// iOS only: the extension core owns the listeners. With the VPN off
  /// there is no core at all, so this only starts the tunnel; the
  /// dashboard, probes and delay tests report no core until it is up.
  Future<void> _startIOSListener() async {
    if (!await _service!.start()) {
      throw const CoreMethodException(
        code: 'service_refused',
        message: 'The iOS service did not start',
      );
    }
  }

  @override
  Future<void> stopListener() async {
    if (_listenerManagedByService) {
      // iOS only: stopping the tunnel leaves no core behind.
      final serviceStopped = await _service!.stop();
      if (!serviceStopped) {
        throw const CoreMethodException(
          code: 'service_refused',
          message: 'The mobile service did not stop',
        );
      }
      return;
    }
    final serviceStopped = await _service!.stop();
    await _ignoreUnanswered(super.stopListener);
    if (!serviceStopped) {
      throw const CoreMethodException(
        code: 'service_refused',
        message: 'The mobile service did not stop',
      );
    }
  }

  Future<void> _ignoreUnanswered(Future<void> Function() command) async {
    try {
      await command();
    } catch (error) {
      if (!isUnansweredCoreError(error)) {
        rethrow;
      }
    }
  }

  @override
  Future<Object?> invokeMethod({
    required CoreMethod method,
    Object? arguments,
    Duration? timeout,
    CoreRoute? route,
    CoreResultModel? model,
  }) {
    final call = _send(
      method: method,
      arguments: arguments,
      route: route,
      model: model,
    );
    return call.withTimeout(
      timeout: timeout,
      onTimeout: () {
        unawaited(call.then(discardSpilledFile, onError: (_) {}));
        throw TimeoutException('Core method ${method.wireName} timed out');
      },
    );
  }

  Future<Object?> _send({
    required CoreMethod method,
    Object? arguments,
    CoreRoute? route,
    CoreResultModel? model,
  }) async {
    try {
      await _connectedCompleter.future.timeout(coreConnectionWaitDuration);
    } on TimeoutException {
      throw CoreMethodException(
        code: 'core_unavailable',
        message: 'Core is not connected for ${method.wireName}',
      );
    }
    final id = '${++_methodCallId}';
    Future<Object?> send() async {
      final response = await _service!.invokeMethod(
        CoreMethodCall(
          id: id,
          method: method,
          arguments: arguments,
          route: route,
        ),
        model: model,
      );
      return response.unwrap<Object?>();
    }

    try {
      // iOS only: XPC to the extension is one call at a time, and a burst
      // of config pushes keeps only the newest.
      return _useXpcQueue
          ? await _xpcQueue.enqueue(
              key: method.wireName,
              coalesce: method == CoreMethod.configUpdate,
              run: send,
            )
          : await send();
    } on CoreMethodException catch (error) {
      if (error.code == 'empty_response') {
        // Name the unanswered call so the log shows which piece failed.
        commonPrint.log(
          'xpc empty_response: ${method.wireName} (${error.message})',
          logLevel: LogLevel.warning,
        );
      }
      rethrow;
    }
  }
}

// iOS uses CoreLib too (fork parity): isAndroid alone leaves coreLib null
// on iOS and crashes startup in CoreController (null check at
// controller.dart:22).
CoreLib? get coreLib => system.isMobile ? CoreLib() : null;
