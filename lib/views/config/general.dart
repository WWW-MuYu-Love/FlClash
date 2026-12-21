import 'dart:async';

import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:fl_clash/features/form/form.dart';
import 'package:fl_clash/l10n/l10n.dart';
import 'package:fl_clash/manager/app_lock_manager.dart';
import 'package:fl_clash/models/models.dart';
import 'package:fl_clash/plugins/ios_service.dart';
import 'package:fl_clash/providers/mitm.dart';
import 'package:fl_clash/providers/providers.dart';
import 'package:fl_clash/views/config/on_demand.dart';
import 'package:fl_clash/views/config/override.dart';
import 'package:fl_clash/views/config/user_agents.dart';
import 'package:fl_clash/widgets/widgets.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

part 'general/overrides.dart';
part 'general/port_form.dart';

class UaItem extends ConsumerWidget {
  const UaItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final appLocalizations = context.appLocalizations;
    final globalUa = ref.watch(
      patchClashConfigProvider.select((state) => state.globalUa),
    );
    return ListItem.open(
      title: Text(appLocalizations.userAgent),
      subtitle: Text(globalUa ?? appLocalizations.defaultText),
      widget: const UserAgentsView(),
    );
  }
}

class DelayTestTimeoutItem extends ConsumerWidget {
  const DelayTestTimeoutItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return ConfigOptionsItem<int>(
      title: (l) => l.delayTestTimeout,
      options: delayTestTimeoutOptions,
      textBuilder: (value) => '$value ms',
      selector: appSettingProvider.select((state) => state.delayTestTimeout),
      onChanged: (ref, value) => ref
          .read(appSettingProvider.notifier)
          .update((state) => state.copyWith(delayTestTimeout: value)),
    );
  }
}

class FindProcessItem extends ConsumerWidget {
  const FindProcessItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final forced = ref.watch(
      appSettingProvider.select((state) => state.trafficStatistics),
    );
    return ConfigToggleItem(
      title: (l) => l.alwaysFindProcess,
      enabled: !forced,
      selector: patchClashConfigProvider.select(
        (state) => forced || state.findProcessMode == FindProcessMode.always,
      ),
      onChanged: (ref, value) => ref
          .read(patchClashConfigProvider.notifier)
          .update(
            (state) => state.copyWith(
              findProcessMode: value
                  ? FindProcessMode.always
                  : FindProcessMode.strict,
            ),
          ),
    );
  }
}

class PortItem extends ConsumerWidget {
  const PortItem({super.key});

  Future<void> handleShowPortForm(BuildContext context) async {
    await showFormSheet<void>(
      context: context,
      builder: (_) => const _PortForm(),
    );
  }

  @override
  Widget build(BuildContext context, ref) {
    final appLocalizations = context.appLocalizations;
    final mixedPort = ref.watch(
      patchClashConfigProvider.select((state) => state.mixedPort),
    );
    return ListItem(
      title: Text(appLocalizations.port),
      subtitle: Text('$mixedPort'),
      onTap: () {
        handleShowPortForm(context);
      },
    );
  }
}

class HostsItem extends ConsumerWidget {
  const HostsItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    final appLocalizations = context.appLocalizations;
    final hosts = ref.watch(
      patchClashConfigProvider.select((state) => state.hosts),
    );
    final taken =
        ref.watch(mitmTakeoverProvider).value?.hosts ??
        const <String, String>{};
    return ListItem.open(
      title: const Text('Hosts'),
      subtitle: Text(
        hosts.isEmpty
            ? appLocalizations.none
            : appLocalizations.itemsCount(hosts.length),
      ),
      widget: MapEditView(
        title: 'Hosts',
        entries: hosts,
        keyMaxLength: TextInputLimits.domain,
        valueMaxLength: TextInputLimits.hostValue,
        titleBuilder: (item) => Text(item.key),
        subtitleBuilder: (item) => Text(
          [
            item.value,
            if (taken[item.key] case final module?)
              appLocalizations.mitmChangeReplacedBy(module),
          ].join('\n'),
        ),
      ),
      onChanged: (value) {
        if (value is! Map<String, String>) {
          return;
        }
        ref
            .read(patchClashConfigProvider.notifier)
            .update((state) => state.copyWith(hosts: value));
      },
    );
  }
}

class AuthenticationItem extends ConsumerWidget {
  const AuthenticationItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return ConfigToggleItem(
      title: (l) => l.authentication,
      selector: networkSettingProvider.select(
        (state) => state.authentication.enable,
      ),
      onChanged: (ref, value) =>
          ref.read(networkSettingProvider.notifier).update((state) {
            var authentication = state.authentication.copyWith(enable: value);
            if (value && authentication.username.isEmpty) {
              authentication = authentication.copyWith(
                username: generateRandomSecret(8),
                password: generateRandomSecret(16),
              );
            }
            return state.copyWith(authentication: authentication);
          }),
    );
  }
}

class AuthenticationAccountItem extends ConsumerWidget {
  const AuthenticationAccountItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return ConfigTextItem(
      title: (l) => l.account,
      maxLength: TextInputLimits.userName,
      keyboardType: TextInputType.url,
      selector: networkSettingProvider.select(
        (state) => state.authentication.username,
      ),
      // mihomo and the Dart proxy string both split user:pass on the first
      // colon, so a colon in the username breaks authentication.
      normalize: (value) => value.trim().replaceAll(':', ''),
      onChanged: (ref, value) => ref
          .read(networkSettingProvider.notifier)
          .update((state) => state.copyWith.authentication(username: value)),
    );
  }
}

class AuthenticationPasswordItem extends ConsumerWidget {
  const AuthenticationPasswordItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return ConfigTextItem(
      title: (l) => l.password,
      maxLength: TextInputLimits.password,
      keyboardType: TextInputType.url,
      selector: networkSettingProvider.select(
        (state) => state.authentication.password,
      ),
      normalize: (value) => value.trim(),
      onChanged: (ref, value) => ref
          .read(networkSettingProvider.notifier)
          .update((state) => state.copyWith.authentication(password: value)),
    );
  }
}

class ExternalControllerSecretItem extends ConsumerWidget {
  const ExternalControllerSecretItem({super.key});

  @override
  Widget build(BuildContext context, ref) {
    return ConfigTextItem(
      title: (l) => l.externalControllerSecret,
      maxLength: TextInputLimits.password,
      keyboardType: TextInputType.url,
      selector: patchClashConfigProvider.select((state) => state.secret),
      normalize: (value) => value.trim(),
      onChanged: (ref, value) => ref
          .read(patchClashConfigProvider.notifier)
          .update((state) => state.copyWith(secret: value)),
    );
  }
}

ConfigToggleItem _clashToggle({
  required ConfigLabel title,
  required bool Function(PatchClashConfig state) select,
  required PatchClashConfig Function(PatchClashConfig state, bool value) update,
}) {
  return ConfigToggleItem(
    title: title,
    selector: patchClashConfigProvider.select(select),
    onChanged: (ref, value) => ref
        .read(patchClashConfigProvider.notifier)
        .update((state) => update(state, value)),
  );
}

ConfigToggleItem _appSettingToggle({
  required ConfigLabel title,
  required bool Function(AppSettingProps state) select,
  required AppSettingProps Function(AppSettingProps state, bool value) update,
}) {
  return ConfigToggleItem(
    title: title,
    selector: appSettingProvider.select(select),
    onChanged: (ref, value) => ref
        .read(appSettingProvider.notifier)
        .update((state) => update(state, value)),
  );
}

class TunnelDisconnectNotificationItem extends ConsumerWidget {
  const TunnelDisconnectNotificationItem({super.key});

  Future<void> _enable(BuildContext context, WidgetRef ref) async {
    final granted = await iosServiceChannel.requestNotificationPermission();
    if (!context.mounted) {
      return;
    }
    if (!granted) {
      final appLocalizations = context.appLocalizations;
      final needGo = await dialogs.showMessage(
        message: TextSpan(
          text: appLocalizations.notificationPermissionDenied,
        ),
        confirmText: appLocalizations.go,
      );
      if (needGo == true) {
        unawaited(iosServiceChannel.openAppSettings());
      }
      return;
    }
    ref
        .read(appSettingProvider.notifier)
        .update(
          (state) => state.copyWith(iosTunnelDisconnectNotification: true),
        );
  }

  @override
  Widget build(BuildContext context, ref) {
    return ConfigToggleItem(
      title: (l) => l.tunnelDisconnectNotification,
      selector: appSettingProvider.select(
        (state) => state.iosTunnelDisconnectNotification,
      ),
      onChanged: (ref, value) {
        if (value) {
          unawaited(_enable(context, ref));
        } else {
          ref
              .read(appSettingProvider.notifier)
              .update(
                (state) =>
                    state.copyWith(iosTunnelDisconnectNotification: false),
              );
        }
      },
    );
  }
}

/// The Face ID lock switch: flipping it either way first asks the
/// system to authenticate, and only a success changes the setting.
class FaceIdLockItem extends ConsumerWidget {
  const FaceIdLockItem({super.key});

  Future<void> _toggle(WidgetRef ref, bool value) async {
    final appLocalizations = currentAppLocalizations;
    AppLockManager.beginToggleAuthentication();
    final ok = await iosServiceChannel.authenticate(
      value
          ? appLocalizations.faceIdEnableReason
          : appLocalizations.faceIdDisableReason,
    );
    AppLockManager.endToggleAuthentication();
    if (!ok) {
      dialogs.showBanner(
        appLocalizations.faceIdAuthFailed,
        level: BannerLevel.warning,
      );
      return;
    }
    Haptics.toggle();
    ref
        .read(appSettingProvider.notifier)
        .update((state) => state.copyWith(faceIdLock: value));
  }

  @override
  Widget build(BuildContext context, ref) {
    final appLocalizations = context.appLocalizations;
    final enabled = ref.watch(
      appSettingProvider.select((state) => state.faceIdLock),
    );
    return ListItem.toggle(
      title: Text(appLocalizations.faceIdLock),
      value: enabled,
      onChanged: (value) => unawaited(_toggle(ref, value)),
    );
  }
}

class GeneralView extends ConsumerWidget {
  const GeneralView({super.key});

  List<Widget> _startupItems(AppLocalizations appLocalizations) {
    return [
      if (system.isDesktop || system.isAndroid)
        _appSettingToggle(
          title: (l) => l.autoLaunch,
          select: (state) => state.autoLaunch,
          update: (state, value) => state.copyWith(autoLaunch: value),
        ),
      if (system.isDesktop)
        _appSettingToggle(
          title: (l) => l.silentLaunch,
          select: (state) => state.silentLaunch,
          update: (state, value) => state.copyWith(silentLaunch: value),
        ),
      _appSettingToggle(
        title: (l) => l.autoRun,
        select: (state) => state.autoRun,
        update: (state, value) => state.copyWith(autoRun: value),
      ),
      ListItem.open(
        title: Text(appLocalizations.onDemand),
        widget: const OnDemandView(),
      ),
      if (system.isIOS) ...[
        const _LiveActivityItem(),
        ListItem(
          title: Text(appLocalizations.siriShortcuts),
          subtitle: Text(appLocalizations.siriShortcutsDesc),
        ),
      ],
      if (!system.isIOS)
        _appSettingToggle(
          title: (l) => l.minimizeOnExit,
          select: (state) => state.minimizeOnExit,
          update: (state, value) => state.copyWith(minimizeOnExit: value),
        ),
      if (system.isAndroid) ...[
        _appSettingToggle(
          title: (l) => l.exclude,
          select: (state) => state.hidden,
          update: (state, value) => state.copyWith(hidden: value),
        ),
        _appSettingToggle(
          title: (l) => l.showNotificationStopAction,
          select: (state) => state.showNotificationStopAction,
          update: (state, value) =>
              state.copyWith(showNotificationStopAction: value),
        ),
      ],
    ];
  }

  List<Widget> _inboundItems({
    required bool authentication,
    required bool externalController,
  }) {
    return [
      const PortItem(),
      _clashToggle(
        title: (l) => l.allowLan,
        select: (state) => state.allowLan,
        update: (state, value) => state.copyWith(allowLan: value),
      ),
      _clashToggle(
        title: (l) => l.externalController,
        select: (state) =>
            state.externalController == ExternalControllerStatus.open,
        update: (state, value) => state
            .copyWith(
              externalController: value
                  ? ExternalControllerStatus.open
                  : ExternalControllerStatus.close,
            )
            .ensureControllerSecret(),
      ),
      if (externalController) ...[
        const ExternalControllerSecretItem(),
        _clashToggle(
          title: (l) => l.externalControllerCors,
          select: (state) => state.externalControllerCors,
          update: (state, value) =>
              state.copyWith(externalControllerCors: value),
        ),
      ],
      const AuthenticationItem(),
      if (authentication) ...const [
        AuthenticationAccountItem(),
        AuthenticationPasswordItem(),
      ],
    ];
  }

  List<Widget> _connectionItems() {
    return [
      const DelayTestTimeoutItem(),
      _appSettingToggle(
        title: (l) => l.trafficUsage,
        select: (state) => state.trafficStatistics,
        update: (state, value) => state.copyWith(trafficStatistics: value),
      ),
      if (!system.isIOS) const FindProcessItem(),
      _appSettingToggle(
        title: (l) => l.autoCloseConnections,
        select: (state) => state.closeConnections,
        update: (state, value) => state.copyWith(closeConnections: value),
      ),
      _appSettingToggle(
        title: (l) => l.onlyStatisticsProxy,
        select: (state) => state.onlyStatisticsProxy,
        update: (state, value) => state.copyWith(onlyStatisticsProxy: value),
      ),
    ];
  }

  List<Widget> _requestItems() {
    return [
      const UaItem(),
      _appSettingToggle(
        title: (l) => l.checkCertificate,
        select: (state) => state.checkCertificate,
        update: (state, value) => state.copyWith(checkCertificate: value),
      ),
    ];
  }

  List<Widget> _coreItems() {
    return [
      const HostsItem(key: ValueKey(#hosts)),
      ConfigToggleItem(
        key: const ValueKey(#appendSystemDns),
        title: (l) => l.appendSystemDns,
        selector: networkSettingProvider.select(
          (state) => state.appendSystemDns,
        ),
        onChanged: (ref, value) => ref
            .read(networkSettingProvider.notifier)
            .update((state) => state.copyWith(appendSystemDns: value)),
      ),
    ];
  }

  List<Widget> _logItems() {
    return [
      _appSettingToggle(
        title: (l) => l.logcat,
        select: (state) => state.openLogs,
        update: (state, value) => state.copyWith(openLogs: value),
      ),
    ];
  }

  @override
  Widget build(BuildContext context, ref) {
    final appLocalizations = context.appLocalizations;
    final authentication = ref.watch(
      networkSettingProvider.select((state) => state.authentication.enable),
    );
    final externalController = ref.watch(
      patchClashConfigProvider.select(
        (state) => state.externalController == ExternalControllerStatus.open,
      ),
    );
    return BaseScaffold(
      title: appLocalizations.general,
      body: SectionsView(
        children: [
          generateSection(
            title: appLocalizations.startupAndBackground,
            items: _startupItems(appLocalizations),
            footer: appLocalizations.autoRunDesc,
          ),
          if (system.isIOS) ...[
            generateSection(
              title: appLocalizations.security,
              items: const [FaceIdLockItem()],
              footer: appLocalizations.faceIdLockDesc,
            ),
            generateSection(
              title: appLocalizations.interaction,
              items: [
                ConfigToggleItem(
                  title: (l) => l.hapticFeedback,
                  selector: appSettingProvider.select(
                    (state) => state.hapticFeedback,
                  ),
                  onChanged: (ref, value) {
                    // Mirror synchronously so the switch row's own
                    // feedback already follows the new value.
                    Haptics.enabled = value;
                    ref
                        .read(appSettingProvider.notifier)
                        .update(
                          (state) => state.copyWith(hapticFeedback: value),
                        );
                  },
                ),
              ],
              footer: appLocalizations.hapticFeedbackDesc,
            ),
          ],
          generateSection(
            title: appLocalizations.requests,
            items: _requestItems(),
            footer: appLocalizations.checkCertificateDesc,
          ),
          generateSection(
            title: appLocalizations.inbound,
            items: _inboundItems(
              authentication: authentication,
              externalController: externalController,
            ),
            footer: [
              appLocalizations.externalControllerDesc,
              if (externalController)
                appLocalizations.externalControllerCorsDesc,
            ].join('\n'),
          ),
          generateSection(
            title: appLocalizations.connection,
            items: _connectionItems(),
          ),
          OverrideSection(
            title: appLocalizations.core,
            spec: _generalOverrideSpec,
            items: _coreItems(),
          ),
          if (system.isIOS)
            generateSection(
              title: appLocalizations.notifications,
              items: const [TunnelDisconnectNotificationItem()],
              footer: appLocalizations.tunnelDisconnectNotificationDesc,
            ),
          generateSection(
            title: appLocalizations.logsAndDiagnostics,
            items: _logItems(),
            footer: appLocalizations.logcatDesc,
            last: true,
          ),
        ],
      ),
    );
  }
}

/// The iOS Live Activity switch; its state lives natively, so the row
/// loads it once and writes every change straight back.
class _LiveActivityItem extends StatefulWidget {
  const _LiveActivityItem();

  @override
  State<_LiveActivityItem> createState() => _LiveActivityItemState();
}

class _LiveActivityItemState extends State<_LiveActivityItem> {
  bool? _enabled;

  @override
  void initState() {
    super.initState();
    iosServiceChannel.getLiveActivityEnabled().then((enabled) {
      if (mounted) {
        setState(() {
          _enabled = enabled;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final appLocalizations = context.appLocalizations;
    return ListItem.toggle(
      title: Text(appLocalizations.liveActivity),
      subtitle: Text(appLocalizations.liveActivityDesc),
      value: _enabled ?? false,
      onChanged: _enabled == null
          ? null
          : (value) {
              setState(() {
                _enabled = value;
              });
              unawaited(iosServiceChannel.setLiveActivityEnabled(value));
            },
    );
  }
}
