import 'package:fl_clash/enum/enum.dart';
import 'package:flutter/widgets.dart';
import 'package:prism_ui/color.dart';

import 'app_localizations.dart';

extension PageLabelL10n on PageLabel {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      PageLabel.dashboard => appLocalizations.dashboard,
      PageLabel.proxies => appLocalizations.proxies,
      PageLabel.profiles => appLocalizations.profiles,
      PageLabel.tools => appLocalizations.tools,
      PageLabel.logs => appLocalizations.logs,
      PageLabel.requests => appLocalizations.requests,
      PageLabel.resources => appLocalizations.resources,
      PageLabel.dns => appLocalizations.dnsQueries,
      PageLabel.usage => appLocalizations.trafficUsage,
    };
  }
}

extension UpdateChannelL10n on UpdateChannel {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      UpdateChannel.stable => appLocalizations.updateChannelStable,
      UpdateChannel.pre => appLocalizations.updateChannelPre,
    };
  }
}

/// Date-stamped build numbers (`2026122129`) read as their tail (`2129`).
String shortBuildNumber(int build) =>
    build > 9999 ? '${build % 10000}'.padLeft(4, '0') : '$build';

/// A release named for people (`预览版 0.9.7 · 构建 2129`), not by its tag.
String updateReleaseLabel({
  required UpdateChannel channel,
  required String version,
  int build = 0,
}) {
  final appLocalizations = currentAppLocalizations;
  return switch ((channel, build > 0)) {
    (UpdateChannel.pre, true) => appLocalizations.updateReleasePreview(
      version,
      shortBuildNumber(build),
    ),
    (UpdateChannel.pre, false) => appLocalizations.updateReleasePreviewNoBuild(
      version,
    ),
    (UpdateChannel.stable, true) => appLocalizations.updateReleaseStable(
      version,
      shortBuildNumber(build),
    ),
    (UpdateChannel.stable, false) =>
      appLocalizations.updateReleaseStableNoBuild(version),
  };
}

String updateCurrentVersionLabel({required String version, int build = 0}) {
  final appLocalizations = currentAppLocalizations;
  return build > 0
      ? appLocalizations.updateCurrentVersion(version, shortBuildNumber(build))
      : appLocalizations.updateCurrentVersionNoBuild(version);
}

extension DnsQueryInitiatorL10n on DnsQueryInitiator {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      DnsQueryInitiator.app => appLocalizations.app,
      DnsQueryInitiator.rule => appLocalizations.rule,
      DnsQueryInitiator.direct => appLocalizations.direct,
      DnsQueryInitiator.proxy => appLocalizations.proxies,
      DnsQueryInitiator.other => appLocalizations.other,
    };
  }
}

extension ModeL10n on Mode {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      Mode.rule => appLocalizations.rule,
      Mode.global => appLocalizations.global,
      Mode.direct => appLocalizations.direct,
    };
  }
}

extension ProxiesTypeL10n on ProxiesType {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      ProxiesType.tab => appLocalizations.tab,
      ProxiesType.list => appLocalizations.list,
      ProxiesType.icons => appLocalizations.icons,
    };
  }
}

extension ProxyCardTypeL10n on ProxyCardType {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      ProxyCardType.loose => appLocalizations.loose,
      ProxyCardType.standard => appLocalizations.standard,
      ProxyCardType.compact => appLocalizations.compact,
    };
  }
}

extension HotActionL10n on HotAction {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      HotAction.start => appLocalizations.actionStart,
      HotAction.view => appLocalizations.actionView,
      HotAction.mode => appLocalizations.actionMode,
      HotAction.proxy => appLocalizations.actionProxy,
      HotAction.tun => appLocalizations.actionTun,
      HotAction.ruleMode => appLocalizations.actionRuleMode,
      HotAction.globalMode => appLocalizations.actionGlobalMode,
      HotAction.directMode => appLocalizations.actionDirectMode,
      HotAction.delayTest => appLocalizations.actionDelayTest,
      HotAction.updateProfiles => appLocalizations.actionUpdateProfiles,
      HotAction.copyEnv => appLocalizations.copyEnvVar,
      HotAction.exit => appLocalizations.exit,
    };
  }
}

extension MitmListL10n on MitmList {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      MitmList.hostname => appLocalizations.hostname,
      MitmList.urlRewrite => appLocalizations.urlRewrite,
      MitmList.headerRewrite => appLocalizations.headerRewrite,
      MitmList.bodyRewrite => appLocalizations.bodyRewrite,
      MitmList.mapLocal => appLocalizations.mapLocal,
      MitmList.requestBodyMock => appLocalizations.requestBodyMock,
      MitmList.clientSourceAddress => appLocalizations.clientSourceAddress,
      MitmList.skipVerifyHostname => appLocalizations.skipVerifyHostname,
      MitmList.script => appLocalizations.script,
    };
  }
}

extension RestoreStrategyL10n on RestoreStrategy {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      RestoreStrategy.compatible => appLocalizations.restoreStrategyCompatible,
      RestoreStrategy.override => appLocalizations.restoreStrategyOverride,
    };
  }
}

extension ColorStyleL10n on ColorStyle {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      ColorStyle.vivid => appLocalizations.vividStyle,
      ColorStyle.tinted => appLocalizations.tintedStyle,
      ColorStyle.soft => appLocalizations.softStyle,
      ColorStyle.monochrome => appLocalizations.monochromeScheme,
    };
  }
}

extension LocaleL10n on Locale {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (toString()) {
      'en' => appLocalizations.en,
      'es' => appLocalizations.es,
      'fr' => appLocalizations.fr,
      'ja' => appLocalizations.ja,
      'ko' => appLocalizations.ko,
      'ru' => appLocalizations.ru,
      'zh' => appLocalizations.zhCN,
      final code => code,
    };
  }
}

extension ConnectionFailureKindL10n on ConnectionFailureKind {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      ConnectionFailureKind.timeout => appLocalizations.timeout,
      ConnectionFailureKind.refused => appLocalizations.failureRefused,
      ConnectionFailureKind.unreachable => appLocalizations.failureUnreachable,
      ConnectionFailureKind.dns => appLocalizations.failureDns,
      ConnectionFailureKind.handshake => appLocalizations.failureHandshake,
      ConnectionFailureKind.other => appLocalizations.failureOther,
    };
  }
}

extension ConnectionEndReasonL10n on ConnectionEndReason {
  /// Null for [ConnectionEndReason.failed], which the failure itself names.
  String? get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      ConnectionEndReason.local => appLocalizations.connectionEndLocal,
      ConnectionEndReason.remote => appLocalizations.connectionEndRemote,
      ConnectionEndReason.finished => appLocalizations.connectionEndFinished,
      ConnectionEndReason.timeout => appLocalizations.timeout,
      ConnectionEndReason.reset => appLocalizations.connectionEndReset,
      ConnectionEndReason.core => appLocalizations.connectionEndCore,
      ConnectionEndReason.error => appLocalizations.error,
      ConnectionEndReason.failed => null,
    };
  }
}

extension RecordFacetKindL10n on RecordFacetKind {
  String? get title {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      RecordFacetKind.network => appLocalizations.protocol,
      RecordFacetKind.rule => appLocalizations.rule,
      RecordFacetKind.level => appLocalizations.filter,
      RecordFacetKind.mitm ||
      RecordFacetKind.app ||
      RecordFacetKind.proxy ||
      RecordFacetKind.type ||
      RecordFacetKind.initiator ||
      RecordFacetKind.cache ||
      RecordFacetKind.rcode => null,
    };
  }
}

extension ServiceFailureL10n on ServiceFailure {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      ServiceFailure.vpnPermission => appLocalizations.vpnPermissionNotGranted,
      ServiceFailure.service => appLocalizations.vpnServiceStartFailed,
      ServiceFailure.tun => appLocalizations.disconnected,
    };
  }
}

extension TailnetPhaseL10n on TailnetPhase {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      TailnetPhase.off => appLocalizations.tailnetOff,
      TailnetPhase.idle => appLocalizations.tailnetIdle,
      TailnetPhase.connecting => appLocalizations.connecting,
      TailnetPhase.suspended => appLocalizations.suspended,
      TailnetPhase.needsLogin => appLocalizations.needsSignIn,
      TailnetPhase.needsApproval => appLocalizations.needsApproval,
      TailnetPhase.connected => appLocalizations.connected,
      TailnetPhase.failed => appLocalizations.tailnetFailed,
    };
  }
}

extension OnDemandInterfaceActionL10n on OnDemandInterfaceAction {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      OnDemandInterfaceAction.off => appLocalizations.onDemandActionOff,
      OnDemandInterfaceAction.connect => appLocalizations.onDemandActionConnect,
      OnDemandInterfaceAction.disconnect =>
        appLocalizations.onDemandActionDisconnect,
    };
  }
}

extension OnDemandDomainActionL10n on OnDemandDomainAction {
  String get label {
    final appLocalizations = currentAppLocalizations;
    return switch (this) {
      OnDemandDomainAction.connectIfNeeded =>
        appLocalizations.onDemandConnectIfNeeded,
      OnDemandDomainAction.neverConnect =>
        appLocalizations.onDemandNeverConnect,
    };
  }
}
