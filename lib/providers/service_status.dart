import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/service_probe.dart';
import 'package:fl_clash/core/method.dart';
import 'package:fl_clash/models/models.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import 'app.dart';
import 'config.dart';
import 'core.dart';
import 'route_state.dart';
import 'routed_probe.dart';

part 'generated/service_status.g.dart';

@Riverpod(keepAlive: true)
class ServiceStatus extends _$ServiceStatus
    with RoutedProbe<ServiceTarget, ServiceCheck> {
  @override
  RoutedProbeState<ServiceTarget, ServiceCheck> build() => buildProbe();

  @override
  bool get recheckFailures => true;

  @override
  bool isFailure(ServiceCheck value) =>
      value.status == ServiceProbeStatus.timeout ||
      value.status == ServiceProbeStatus.failed;

  @override
  Future<Map<ServiceTarget, ProbeAnswer<ServiceCheck>>> probe(
    ServiceTarget target,
    RouteState route,
  ) async {
    // 9090 first; the Core runs the check when 9090 is gone, except
    // on iOS, where the extension never answers XPC.
    final tunnelUp = ref.read(runningVpnOptionsProvider)?.enable == true;
    final via9090 = externalControllerUp(tunnelUp: tunnelUp)
        ? await ref
              .read(externalControllerClientProvider)
              .fetchServiceCheck(
                ServiceCheckParams(
                  proxyName: route.proxied ? '' : directOutbound,
                  names: [target.id],
                  timeout: probeTimeoutDuration.inMilliseconds,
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
        message: 'Core is not connected for probe.services',
      );
    }
    final checks = via9090 != null
        ? serviceChecksOf(via9090)
        : system.isIOS && (!route.live || !tunnelUpNow)
        ? {target: await checkServiceDirect(target)}
        : await checkServices(
            ref.read(coreHandlerProvider),
            proxyName: route.proxied ? '' : directOutbound,
            targets: [target],
          );
    // The check went direct when 9090 gave nothing and the tunnel
    // was off or the route was not live at launch.
    final direct =
        via9090 == null &&
        system.isIOS &&
        (!route.live || !tunnelUpNow);
    final check = checks[target];
    return {
      if (check != null)
        target: ProbeAnswer(
          value: check,
          coreEpoch: check.coreEpoch,
          routeVersion: check.routeVersion,
          hits: check.hits,
          timedOut: check.status == ServiceProbeStatus.timeout,
          direct: direct,
        ),
    };
  }
}

/// How many of [enabledServiceTargets] the dashboard card has room for, which
/// its sheet marks as shown there.
@Riverpod(keepAlive: true)
class ShownServiceCount extends _$ShownServiceCount
    with AutoDisposeNotifierMixin {
  @override
  int build() => 2;
}

@riverpod
List<ServiceTarget> serviceTargets(Ref ref) {
  final order = ref.watch(
    appSettingProvider.select((state) => SelectValue(state.serviceOrder)),
  );
  return orderServiceTargets(order.value);
}

@riverpod
List<ServiceTarget> enabledServiceTargets(Ref ref) {
  final targets = ref.watch(serviceTargetsProvider);
  final disabled = ref.watch(
    appSettingProvider.select((state) => SelectValue(state.disabledServices)),
  );
  final enabled = [
    for (final target in targets)
      if (!disabled.value.contains(target.id)) target,
  ];
  return enabled.isEmpty ? targets : enabled;
}
