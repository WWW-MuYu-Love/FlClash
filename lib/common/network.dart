import 'dart:io';

import 'package:flutter/foundation.dart';

typedef NetworkInterfaceLister =
    Future<List<NetworkInterface>> Function({bool includeLoopback});

@visibleForTesting
NetworkInterfaceLister listNetworkInterfaces =
    ({bool includeLoopback = false}) =>
        NetworkInterface.list(includeLoopback: includeLoopback);

Uri? httpUri(String text) {
  final uri = Uri.tryParse(text);
  return uri != null &&
          (uri.isScheme('http') || uri.isScheme('https')) &&
          uri.host.isNotEmpty
      ? uri
      : null;
}

extension NetworkInterfaceExt on NetworkInterface {
  bool get isWifi {
    final nameLowCase = name.toLowerCase();
    if (nameLowCase.contains('wlan') ||
        nameLowCase.contains('wi-fi') ||
        nameLowCase == 'en0' ||
        nameLowCase == 'eth0') {
      return true;
    }

    return false;
  }

  bool get includesIPv4 {
    return addresses.any((addr) => addr.isIPv4);
  }
}

extension InternetAddressExt on InternetAddress {
  bool get isIPv4 {
    return type == InternetAddressType.IPv4;
  }
}

bool _isTunnelInterface(String name) {
  final lower = name.toLowerCase();
  return lower.startsWith('utun') ||
      lower.startsWith('ipsec') ||
      lower.startsWith('ppp') ||
      lower.startsWith('tun') ||
      lower.startsWith('tap') ||
      lower.startsWith('awdl') ||
      lower.startsWith('llw');
}

bool _isUsableLocalAddress(InternetAddress address) {
  final text = address.address;
  if (text.startsWith('127.') ||
      text.startsWith('169.254.') ||
      text.toLowerCase().startsWith('fe80:') ||
      text == '::1') {
    return false;
  }
  // The tunnel and fake-ip ranges are not the intranet address.
  if (text.startsWith('198.18.') || text.startsWith('198.19.')) {
    return false;
  }
  return true;
}

Future<String?> getLocalIpAddress() async {
  final interfaces = await listNetworkInterfaces(includeLoopback: false);
  final candidates = <({int rank, String address})>[];
  for (final interface in interfaces) {
    if (_isTunnelInterface(interface.name)) {
      continue;
    }
    for (final address in interface.addresses) {
      if (!_isUsableLocalAddress(address)) {
        continue;
      }
      // IPv4 first (the card appends a port), then wifi, then the rest;
      // cellular stays as the last resort.
      final rank = (address.isIPv4 ? 0 : 100) +
          (interface.isWifi
              ? 0
              : interface.name.toLowerCase().startsWith('pdp_ip')
              ? 20
              : 10);
      candidates.add((rank: rank, address: address.address));
    }
  }
  candidates.sort((a, b) {
    final byRank = a.rank.compareTo(b.rank);
    return byRank != 0 ? byRank : a.address.compareTo(b.address);
  });
  return candidates.isEmpty ? '' : candidates.first.address;
}
