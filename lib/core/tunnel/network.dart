import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';

/// The rules are those of the host's topic `on_demand`, null while it is off. The
/// mode is the user's, for the Core of a paused run is in the direct one.
typedef TunnelOnDemand = ({List<Object?>? rules, Mode mode});

/// The iOS system tunnel options (NEVPNProtocol) the app reads back.
typedef TunnelSystemOptions = ({
  bool includeAllNetworks,
  bool excludeLocalNetworks,
  bool excludeCellularServices,
  bool excludeApns,
  bool enforceRoutes,
});

const noTunnelSystemOptions = (
  includeAllNetworks: false,
  excludeLocalNetworks: false,
  excludeCellularServices: false,
  excludeApns: false,
  enforceRoutes: false,
);

/// What the extension reads at every start, whoever asked for it. The app is
/// its only writer.
final class TunnelStanding {
  /// Null for one the system refuses, which leaves the network kept last.
  final TunnelNetwork? network;

  /// Null for no system proxy. The port is the extension's to name, for the
  /// Core alone knows which one it listens on.
  final List<String>? httpProxyBypass;

  final bool statistics;

  final TunnelOnDemand onDemand;

  /// Whether the host says the rules pause the run in this network, for a
  /// system that judges it. Null where the extension judges.
  final bool? paused;

  /// Another one each time the host left something new for MCP, which has the
  /// extension told. Null while MCP is off.
  final String? mcp;

  final TunnelSystemOptions systemTunnel;

  TunnelStanding({
    required this.network,
    required this.httpProxyBypass,
    required this.statistics,
    required this.onDemand,
    this.paused,
    this.mcp,
    this.systemTunnel = noTunnelSystemOptions,
  });

  late final Map<String, Object?>? _network = switch (network) {
    null => null,
    final network => {
      ...network.toJson()..remove('refused'),
      'httpProxy': switch (httpProxyBypass) {
        null => null,
        final bypass => {'bypass': bypass},
      },
    },
  };

  // Hashed in while any switch is on, so a change is offered a restart.
  late final String? revision = switch (_network) {
    null => null,
    final network =>
      sha256
          .convert(
            utf8.encode(
              json.encode(network) +
                  (systemTunnel == noTunnelSystemOptions
                      ? ''
                      : json.encode(_systemTunnel)),
            ),
          )
          .toString(),
  };

  Map<String, Object?> get _systemTunnel => {
    'includeAllNetworks': systemTunnel.includeAllNetworks,
    'excludeLocalNetworks': systemTunnel.excludeLocalNetworks,
    'excludeCellularServices': systemTunnel.excludeCellularServices,
    'excludeApns': systemTunnel.excludeApns,
    'enforceRoutes': systemTunnel.enforceRoutes,
  };

  Map<String, Object?> toJson() => {
    'network': ?_network,
    'revision': ?revision,
    'statistics': statistics,
    'onDemand': {'rules': onDemand.rules, 'mode': onDemand.mode.name},
    'paused': ?paused,
    'mcp': ?mcp,
    'systemTunnel': _systemTunnel,
  };
}
