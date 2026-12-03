import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/models/models.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app.dart';
import 'core.dart';
import 'route_state.dart';
import 'routed_probe.dart';

part 'generated/outbound_ip.g.dart';

/// Keyed by the outbound a lookup pins: a node name, `DIRECT`, or
/// [routedOutbound] for whatever the rules pick right now.
@Riverpod(keepAlive: true)
class OutboundIpProbe extends _$OutboundIpProbe
    with RoutedProbe<String, IpInfo> {
  @override
  RoutedProbeState<String, IpInfo> build() => buildProbe();

  // A displayed failure must not stick: the direct lookup right after
  // the tunnel goes away can fail while the network settles, and a
  // stuck "detection failed" is worse than a late retry.
  @override
  bool get recheckFailures => true;

  @override
  Future<Map<String, ProbeAnswer<IpInfo>>> probe(
    String target,
    RouteState route,
  ) async {
    final proxyName = target == routedOutbound && !route.proxied
        ? directOutbound
        : target;
    // 9090 first; the Core runs the lookup when 9090 is gone, except
    // on iOS, where the extension never answers XPC.
    final tunnelUp = ref.read(runningVpnOptionsProvider)?.enable == true;
    final via9090 = externalControllerUp(tunnelUp: tunnelUp)
        ? await ref
              .read(externalControllerClientProvider)
              .fetchOutboundIp(
                OutboundIpParams(
                  proxyName: proxyName,
                  urls: ipInfoSources.keys.toList(),
                  timeout: outboundIpTimeoutDuration.inMilliseconds,
                ),
              )
        : null;
    // iOS only: the extension never answers XPC. A dead controller
    // fails the probe only while the tunnel is up; re-read it here,
    // it may have gone away while 9090 was in flight.
    final tunnelUpNow =
        ref.read(runningVpnOptionsProvider)?.enable == true;
    if (via9090 == null && system.isIOS && route.live && tunnelUpNow) {
      throw const CoreMethodException(
        code: 'core_unavailable',
        message: 'Core is not connected for probe.outboundIp',
      );
    }
    final result =
        via9090 ??
        (system.isIOS && (!route.live || !tunnelUpNow)
            ? await lookupOutboundIpDirect()
            : await lookupOutboundIp(
                ref.read(coreHandlerProvider),
                proxyName,
              ));
    // The lookup went direct when 9090 gave nothing and the tunnel
    // was off or the route was not live at launch.
    final direct =
        via9090 == null &&
        system.isIOS &&
        (!route.live || !tunnelUpNow);
    if (result.error != null) {
      commonPrint.log(
        'outbound-ip direct failed: ${result.error} url=${result.url}',
        logLevel: LogLevel.warning,
      );
    }
    final value = parseOutboundIp(result);
    final exit = result.chains.firstOrNull;
    return {
      target: ProbeAnswer(
        value: value,
        coreEpoch: result.coreEpoch,
        routeVersion: result.routeVersion,
        hits: result.hits,
        timedOut: result.error == probeErrorTimeout,
        direct: direct,
      ),
      // A node leaves through the same address whatever it is asked for.
      if (value != null && exit != null && exit != target)
        exit: ProbeAnswer(
          value: value,
          coreEpoch: result.coreEpoch,
          routeVersion: result.routeVersion,
          hits: result.nodeHits,
          direct: direct,
        ),
    };
  }
}
