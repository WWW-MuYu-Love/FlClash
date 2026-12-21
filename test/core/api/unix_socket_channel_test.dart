import 'dart:io';

import 'package:fl_clash/core/api/channels/unix_socket_channel.dart';
import 'package:fl_clash/core/api/errors.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('test/service');
  var running = false;
  var wanted = false;
  var dials = 0;

  setUp(() {
    running = false;
    wanted = false;
    dials = 0;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          return {
            'path': '/tmp/core.sock',
            'token': '0123456789abcdef0123456789abcdef',
            'running': running,
            'wanted': wanted,
          };
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  UnixSocketFrameChannel makeChannel() => UnixSocketFrameChannel(
    channel: channel,
    dial: (path) async {
      dials++;
      throw const SocketException('refused');
    },
    dialTimeout: const Duration(milliseconds: 600),
  );

  test('tunnel off and unwanted fails fast without dialling', () async {
    final frames = makeChannel();
    await expectLater(
      frames.waitUntilConnected(const Duration(seconds: 5)),
      throwsA(isA<CoreNotRunningException>()),
    );
    expect(dials, 0);
    await frames.close();
  });

  test('wanted tunnel keeps dialling until the deadline', () async {
    wanted = true;
    final frames = makeChannel();
    await expectLater(
      frames.waitUntilConnected(const Duration(seconds: 5)),
      throwsA(isA<SocketException>()),
    );
    expect(dials, greaterThan(1));
    await frames.close();
  });
}
