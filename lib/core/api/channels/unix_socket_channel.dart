import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/api/errors.dart';
import 'package:fl_clash/core/api/frame_channel.dart';
import 'package:fl_clash/core/desktop/ipc_auth.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter/services.dart';

/// The host's write limit and read limit in `concord_ipc::FramedChannel::host`.
const _maxMessage = 64 * 1024 * 1024;
const _maxReply = 1024 * 1024 * 1024;

final _tokenPattern = RegExp(r'^[0-9a-f]{32}$');

/// Frames to a Core listening in another process of the app, such as the iOS
/// packet-tunnel extension: the platform hands over the App Group socket path
/// and the session token, this side dials and proves it holds the token as
/// the handshake initiator, then frames are a `u32` little-endian length and
/// that many bytes of JSON, as on the desktop IPC.
final class UnixSocketFrameChannel implements SessionFrameChannel {
  final MethodChannel _channel;
  final String _socketMethod;
  final Future<Socket> Function(String path) _dial;
  final Duration _handshakeTimeout;
  final Duration _dialTimeout;
  final StreamController<Uint8List> _frames =
      StreamController<Uint8List>.broadcast();
  final StreamController<ChannelEvent> _events =
      StreamController<ChannelEvent>.broadcast();
  final List<Completer<int>> _waiters = [];

  Socket? _socket;
  StreamSubscription<Uint8List>? _subscription;
  _FrameDecoder? _decoder;
  IpcInitiatorHandshake? _handshake;
  Timer? _handshakeTimer;
  int _attempt = 0;
  int _generation = 0;
  int? _activeGeneration;
  int? _connectedGeneration;
  bool _connecting = false;
  bool _closed = false;
  // Authorization prompt pending: deadlines wait for the user.
  bool _starting = false;

  UnixSocketFrameChannel({
    MethodChannel? channel,
    String socketMethod = 'coreSocket',
    @visibleForTesting Future<Socket> Function(String path)? dial,
    Duration handshakeTimeout = const Duration(seconds: 5),
    Duration dialTimeout = const Duration(seconds: 30),
  }) : _channel = channel ?? const MethodChannel('$packageName/service'),
       _socketMethod = socketMethod,
       _dial = dial ?? _dialUnixSocket,
       _handshakeTimeout = handshakeTimeout,
       _dialTimeout = dialTimeout;

  static Future<Socket> _dialUnixSocket(String path) => Socket.connect(
    InternetAddress(path, type: InternetAddressType.unix),
    0,
  );

  @override
  Stream<Uint8List> get frames => _frames.stream;

  @override
  Stream<ChannelEvent> get events => _events.stream;

  @override
  int? get generation => _connectedGeneration;

  @override
  void connect() {
    if (_closed) {
      throw StateError('The Core session is closed');
    }
    if (_connecting || _connectedGeneration != null) {
      return;
    }
    _connecting = true;
    final generation = ++_generation;
    _activeGeneration = generation;
    unawaited(_connect(++_attempt, generation));
  }

  Future<void> _connect(int attempt, int generation) async {
    try {
      final startedAt = DateTime.now();
      var deadline = startedAt.add(_dialTimeout);
      while (true) {
        final reply = await _channel.invokeMapMethod<String, Object?>(
          _socketMethod,
        );
        if (attempt != _attempt) {
          return;
        }
        final path = reply?['path'];
        final token = reply?['token'];
        if (path is! String ||
            path.isEmpty ||
            token is! String ||
            !_tokenPattern.hasMatch(token)) {
          throw StateError('The platform gave no Core socket to dial');
        }
        // The tunnel Core only exists while the tunnel runs. Nobody
        // wants it running: fail at once instead of dialling a missing
        // socket. The tool Core answers running instead, so profile
        // validation works with the VPN off.
        if (reply?['running'] != true && reply?['wanted'] != true) {
          throw const CoreNotRunningException();
        }
        _starting = reply?['starting'] == true;
        if (_starting &&
            DateTime.now().difference(startedAt) <
                const Duration(minutes: 5)) {
          deadline = DateTime.now().add(_dialTimeout);
        }
        final Socket socket;
        try {
          socket = await _dial(path);
        } on SocketException {
          if (attempt != _attempt) {
            return;
          }
          if (DateTime.now().isAfter(deadline)) {
            rethrow;
          }
          await Future<void>.delayed(const Duration(milliseconds: 250));
          if (attempt != _attempt) {
            return;
          }
          continue;
        }
        if (attempt != _attempt) {
          socket.destroy();
          return;
        }
        _socket = socket;
        _decoder = _FrameDecoder();
        final handshake = _handshake = IpcInitiatorHandshake(token);
        _subscription = socket.listen(
          (chunk) => _onData(attempt, generation, chunk),
          onError: (Object error) => _fail(attempt, error),
          onDone: () => _fail(
            attempt,
            StateError('The Core closed the session socket'),
          ),
        );
        socket.done.ignore();
        _handshakeTimer = Timer(
          _handshakeTimeout,
          () => _fail(
            attempt,
            const IpcAuthException('the peer did not answer in time'),
          ),
        );
        _writeFrame(socket, handshake.start());
        return;
      }
    } catch (error) {
      _fail(attempt, error);
    }
  }

  void _onData(int attempt, int generation, Uint8List chunk) {
    if (attempt != _attempt) {
      return;
    }
    final List<Uint8List> frames;
    try {
      frames = _decoder!.add(chunk);
    } catch (error) {
      _fail(attempt, error);
      return;
    }
    for (final frame in frames) {
      if (attempt != _attempt) {
        return;
      }
      final handshake = _handshake!;
      if (!handshake.isComplete) {
        try {
          _writeFrame(_socket!, handshake.receive(frame));
        } catch (error) {
          _fail(attempt, error);
          return;
        }
        _handshakeTimer?.cancel();
        _handshakeTimer = null;
        _connecting = false;
        _starting = false;
        _connectedGeneration = generation;
        _events.add(ChannelConnected(generation));
        final waiters = List.of(_waiters);
        _waiters.clear();
        for (final waiter in waiters) {
          waiter.complete(generation);
        }
      } else {
        _frames.add(frame);
      }
    }
  }

  void _fail(int attempt, Object error) {
    if (attempt != _attempt) {
      return;
    }
    final generation = _activeGeneration;
    _teardown();
    if (error is! CoreNotRunningException) {
      commonPrint.log(
        'Core session socket failed: $error',
        logLevel: LogLevel.warning,
      );
    }
    _settleWaiters(error);
    if (generation != null) {
      _events.add(ChannelDisconnected(generation, error: error));
    }
  }

  void _teardown() {
    _attempt++;
    _connecting = false;
    _starting = false;
    _activeGeneration = null;
    _connectedGeneration = null;
    _handshakeTimer?.cancel();
    _handshakeTimer = null;
    _handshake = null;
    _decoder = null;
    final subscription = _subscription;
    _subscription = null;
    unawaited(subscription?.cancel());
    final socket = _socket;
    _socket = null;
    socket?.destroy();
  }

  void _settleWaiters(Object error) {
    final waiters = List.of(_waiters);
    _waiters.clear();
    for (final waiter in waiters) {
      waiter.completeError(error);
    }
  }

  @override
  void disconnect([Object? error]) {
    final generation = _activeGeneration;
    if (generation == null) {
      return;
    }
    _teardown();
    _settleWaiters(error ?? StateError('The Core session is closed'));
    _events.add(ChannelDisconnected(generation, error: error));
  }

  @override
  Future<int> waitUntilConnected(Duration timeout) async {
    final connected = _connectedGeneration;
    if (connected != null) {
      return connected;
    }
    final waiter = Completer<int>();
    _waiters.add(waiter);
    if (!_connecting && !_closed) {
      connect();
    }
    final startedAt = DateTime.now();
    var deadline = startedAt.add(timeout);
    while (true) {
      final remaining = deadline.difference(DateTime.now());
      try {
        return await waiter.future.timeout(
          remaining.isNegative ? Duration.zero : remaining,
        );
      } on TimeoutException {
        if (_starting &&
            _connecting &&
            DateTime.now().difference(startedAt) <
                const Duration(minutes: 5)) {
          deadline = DateTime.now().add(timeout);
          continue;
        }
        _waiters.remove(waiter);
        throw TimeoutException('No Core connected in time', timeout);
      }
    }
  }

  @override
  void send(List<int> frame) {
    final socket = _socket;
    if (socket == null || _connectedGeneration == null) {
      throw StateError('The Core session is closed');
    }
    if (frame.length > _maxMessage) {
      throw StateError('message exceeds $_maxMessage bytes');
    }
    try {
      _writeFrame(socket, frame);
    } catch (error) {
      disconnect(
        CoreMethodException(
          code: 'transport_disconnected',
          message: 'Core transport disconnected',
          details: error,
        ),
      );
    }
  }

  void _writeFrame(Socket socket, List<int> body) {
    final header = ByteData(4)..setUint32(0, body.length, Endian.little);
    socket.add(header.buffer.asUint8List());
    socket.add(body);
  }

  @override
  Future<void> close() async {
    if (_closed) {
      return;
    }
    _closed = true;
    disconnect();
    await _frames.close();
    await _events.close();
  }
}

/// Reassembles length-prefixed frames from socket chunks, which may split a
/// header or a body at any byte and may carry several frames at once.
final class _FrameDecoder {
  final List<Uint8List> _chunks = [];
  int _offset = 0;
  int _buffered = 0;
  int? _length;

  List<Uint8List> add(Uint8List chunk) {
    if (chunk.isEmpty) {
      return const [];
    }
    _chunks.add(chunk);
    _buffered += chunk.length;
    final frames = <Uint8List>[];
    while (true) {
      var length = _length;
      if (length == null) {
        if (_buffered < 4) {
          break;
        }
        length = ByteData.sublistView(_take(4)).getUint32(0, Endian.little);
        if (length > _maxReply) {
          throw StateError('message exceeds $_maxReply bytes');
        }
        _length = length;
      }
      if (_buffered < length) {
        break;
      }
      frames.add(_take(length));
      _length = null;
    }
    return frames;
  }

  Uint8List _take(int count) {
    _buffered -= count;
    final first = _chunks.first;
    if (first.length - _offset >= count) {
      final frame = Uint8List.fromList(
        Uint8List.sublistView(first, _offset, _offset + count),
      );
      _offset += count;
      if (_offset == first.length) {
        _chunks.removeAt(0);
        _offset = 0;
      }
      return frame;
    }
    final builder = BytesBuilder(copy: false);
    var remaining = count;
    while (remaining > 0) {
      final chunk = _chunks.first;
      final available = chunk.length - _offset;
      final taken = available < remaining ? available : remaining;
      builder.add(
        Uint8List.sublistView(chunk, _offset, _offset + taken),
      );
      remaining -= taken;
      _offset += taken;
      if (_offset == chunk.length) {
        _chunks.removeAt(0);
        _offset = 0;
      }
    }
    return builder.takeBytes();
  }
}
