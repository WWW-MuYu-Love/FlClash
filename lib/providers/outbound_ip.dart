import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/core/service_probe.dart';
import 'package:fl_clash/models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'core.dart';
import 'route_state.dart';
import 'routed_probe.dart';

part 'generated/outbound_ip.g.dart';

/// Keyed by the outbound a lookup pins: a node name, `DIRECT`, or
/// [routedOutbound] for the status card, whose source follows
/// [probeSourceOf]: direct in Dart at rest, by the rules through the
/// in-app Core for a proxy-only run, by the rules through the tunnel.
@Riverpod(keepAlive: true)
class OutboundIpProbe extends _$OutboundIpProbe
    with RoutedProbe<String, IpInfo> {
  @override
  RoutedProbeState<String, IpInfo> build() => buildProbe();

  @override
  Future<Map<String, ProbeAnswer<IpInfo>>> probe(
    String target,
    RouteState route,
  ) async {
    final source = probeSourceOf(ref);
    final fromAppCore = target != routedOutbound
        ? usesAppCore(ref)
        : source == ProbeSource.appCore;
    final proxyName = target != routedOutbound
        ? target
        : source == ProbeSource.appCore || route.proxied
        ? routedOutbound
        : directOutbound;
    final kept = state.entryOf(target).kept;
    final direct =
        system.isIOS &&
        target == routedOutbound &&
        source == ProbeSource.direct;
    final core = ref.read(coreHandlerProvider);
    final result = direct
        ? await lookupOutboundIpDirect()
        : await lookupOutboundIp(
            fromAppCore ? await core.appCoreApi : core.api,
            proxyName,
            reuse: kept?.route,
          );
    if (result.reused && kept != null) {
      return {
        target: ProbeAnswer(
          value: kept.value,
          route: kept.route,
          coreEpoch: result.coreEpoch,
          routeVersion: result.routeVersion,
        ),
      };
    }
    final value = parseOutboundIp(result);
    final exit = result.chains.firstOrNull;
    return {
      target: ProbeAnswer(
        value: value,
        route: result.route,
        coreEpoch: result.coreEpoch,
        routeVersion: result.routeVersion,
        timedOut: result.error == probeErrorTimeout,
        direct: direct,
      ),
      // A node leaves through the same address whatever it is asked for.
      if (value != null && exit != null && exit != target)
        exit: ProbeAnswer(
          value: value,
          coreEpoch: result.coreEpoch,
          routeVersion: result.routeVersion,
        ),
    };
  }
}
