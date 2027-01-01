import 'package:fl_clash/common/cidr.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a VPN subnet needs room for the interface and the next DNS host', () {
    for (final text in [
      '10.0.0.0/24',
      '10.0.0.2/30',
      '10.0.0.3/30',
      '10.0.0.0/31',
      '10.0.0.1/32',
      'fd11::3/126',
      'fd11::1/128',
    ]) {
      expect(
        vpnAddressError(text, ipv6: text.contains(':')),
        VpnAddressError.noRoom,
        reason: text,
      );
    }
    expect(vpnAddressError('fd11::2/127', ipv6: true), isNull);
  });

  test(
    'VPN inputs accept blank and reject wrong families and malformed CIDRs',
    () {
      VpnAddressError? error(String text, bool ipv6) =>
          vpnAddressError(text, ipv6: ipv6);
      expect(error('', false), isNull);
      expect(error('198.19.0.8/16', false), isNull);
      expect(error('fd12::ffff/96', true), isNull);
      for (final text in [
        'localhost/24',
        '10.0.0.1/33',
        '127.0.0.1/8',
        'fd11::1/24',
      ]) {
        expect(error(text, false), VpnAddressError.invalid, reason: text);
      }
      for (final text in [
        'fd11::1/129',
        '::/126',
        '::ffff:10.0.0.1/120',
        '10.0.0.1/24',
      ]) {
        expect(error(text, true), VpnAddressError.invalid, reason: text);
      }
    },
  );

  test('a loopback peer is a private IPv4 host, bare or with a prefix', () {
    for (final value in [
      '10.7.0.1',
      '10.7.0.2',
      '172.16.0.1',
      '172.31.255.254',
      '192.168.1.254',
      '10.7.0.1/32',
      '10.7.0.1/24',
      '10.7.0.5/29',
      '10.7.0.0/31',
      '10.7.0.1/31',
      '10.7.0.0/32',
      '172.16.0.1/12',
      '192.168.1.1/16',
    ]) {
      expect(isLoopbackPeerAddress(value), isTrue, reason: value);
    }
    for (final value in [
      '',
      '10.7.0',
      '10.7.0.1/33',
      '10.7.0.1/024',
      '10.7.0.1/',
      '10.7.0.0/24',
      '10.7.0.255/24',
      '10.7.0.7/29',
      '10.7.0.1/7',
      '172.31.0.1/11',
      '192.168.1.1/15',
      '8.8.8.8/32',
      '10.7.0.0',
      '10.7.0.255',
      '010.7.0.1',
      '127.0.0.1',
      // Public, benchmark, CGNAT and link-local space would hijack
      // that address's traffic into this device.
      '8.8.8.8',
      '198.18.0.1',
      '198.18.0.2',
      '100.64.0.1',
      '169.254.1.1',
      '172.32.0.1',
      '192.167.1.1',
      '224.0.0.1',
      '0.0.0.1',
      '10.7.0.256',
      'localhost',
    ]) {
      expect(isLoopbackPeerAddress(value), isFalse, reason: value);
    }
  });

  test('a CIDR is read as strictly as the core reads a prefix', () {
    for (final value in [
      '192.168.1.5/24',
      '0.0.0.0/0',
      'fd00::/8',
      '::ffff:1.2.3.4/96',
    ]) {
      expect(isCidr(value), isTrue, reason: value);
    }
    for (final value in [
      '192.168.1.5',
      '192.168.1.0/33',
      '192.168.01.0/24',
      '192.168.1.0/024',
      ' 10.0.0.0/8',
      '10.0.0.0/8 ',
      '10.0.0/8',
      'fe80::1%eth0/64',
      'fd00::/129',
    ]) {
      expect(isCidr(value), isFalse, reason: value);
    }
  });
}
