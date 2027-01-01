import 'package:fl_clash/common/common.dart';
import 'package:fl_clash/common/release_version.dart';
import 'package:fl_clash/enum/enum.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'models.dart';
import 'package:prism_ui/prism_ui.dart';

part 'generated/config.freezed.dart';
part 'generated/config.g.dart';

const defaultBypassDomain = [
  '*zhihu.com',
  '*zhimg.com',
  '*jd.com',
  '100ime-iat-api.xfyun.cn',
  '*360buyimg.com',
  'localhost',
  '*.local',
  '127.*',
  '10.*',
  '172.16.*',
  '172.17.*',
  '172.18.*',
  '172.19.*',
  '172.20.*',
  '172.21.*',
  '172.22.*',
  '172.23.*',
  '172.24.*',
  '172.25.*',
  '172.26.*',
  '172.27.*',
  '172.28.*',
  '172.29.*',
  '172.30.*',
  '172.31.*',
  '192.168.*',
];

/// WinINet's entry for every host without a dot; the other platforms leave it
/// out when they write the list.
const windowsLocalBypass = '<local>';

/// `%mixed-port%` is replaced with the mixed port when the script is served.
const defaultPacScript = '''function FindProxyForURL(url, host) {
  if (isPlainHostName(host)) {
    return "DIRECT";
  }
  return "PROXY 127.0.0.1:%mixed-port%; SOCKS5 127.0.0.1:%mixed-port%; DIRECT";
}
''';

const defaultUserAgents = ['clash-verge/v2.4.2', 'ClashforWindows/0.19.23'];

const defaultFilters = [
  Filter(
    label: 'Hong Kong',
    regex: r'(?i)🇭🇰|港|(?<![a-z])hk(?![a-z])|hong\s*kong',
  ),
  Filter(
    label: 'Taiwan',
    regex: r'(?i)🇹🇼|台湾|台灣|台北|新北|彰化|(?<![a-z])tw(?![a-z])|taiwan',
  ),
  Filter(
    label: 'Japan',
    regex: r'(?i)🇯🇵|日本|东京|東京|大阪|埼玉|(?<![a-z])jp(?![a-z])|japan|tokyo|osaka',
  ),
  Filter(
    label: 'Singapore',
    regex: r'(?i)🇸🇬|新加坡|狮城|獅城|(?<![a-z])sg(?![a-z])|singapore',
  ),
  Filter(
    label: 'United States',
    regex:
        r'(?i)🇺🇸|美国|美國|美西|美东|美東|洛杉矶|圣何塞|西雅图|硅谷|纽约'
        r'|(?<![a-z])usa?(?![a-z])|united\s*states',
  ),
  Filter(
    label: 'South Korea',
    regex: r'(?i)🇰🇷|韩国|韓國|首尔|首爾|(?<![a-z])kr(?![a-z])|korea|seoul',
  ),
  Filter(
    label: 'United Kingdom',
    regex:
        r'(?i)🇬🇧|英国|英國|伦敦|倫敦|(?<![a-z])(uk|gb)(?![a-z])'
        r'|united\s*kingdom|britain|london',
  ),
  Filter(
    label: 'Remaining Traffic',
    regex: r'(?i)剩余|剩餘|已用|流量\s*[:：]|traffic|remaining',
  ),
  Filter(label: 'Expiry Date', regex: r'(?i)到期|过期|過期|有效期|expir'),
  Filter(label: 'Traffic Reset', regex: r'(?i)重置|reset'),
  Filter(
    label: 'Website & Notices',
    regex:
        r'(?i)官网|官網|网址|網址|域名|公告|套餐|客服|群组|群組|频道|頻道'
        r'|website|telegram|(?<![a-z])tg(?![a-z])',
  ),
];

const defaultAuthenticationProps = AuthenticationProps();
const defaultAccessControlProps = AccessControlProps();

HotKeyAction _defaultHotKeyAction(HotAction action, PhysicalKeyboardKey key) {
  return HotKeyAction(
    action: action,
    key: key.usbHidUsage,
    modifiers: const {KeyboardModifier.control, KeyboardModifier.alt},
  );
}

// Windows reports AltGr as Ctrl+Alt, and every letter is an AltGr character
// on some layout (@ on German Q, ś on Polish S), so a default there would fire
// while the user types.
final List<HotKeyAction> defaultHotKeyActions = system.isWindows
    ? const []
    : [
        _defaultHotKeyAction(HotAction.view, PhysicalKeyboardKey.keyV),
        _defaultHotKeyAction(HotAction.start, PhysicalKeyboardKey.keyS),
        _defaultHotKeyAction(HotAction.mode, PhysicalKeyboardKey.keyM),
        _defaultHotKeyAction(HotAction.proxy, PhysicalKeyboardKey.keyP),
        _defaultHotKeyAction(HotAction.delayTest, PhysicalKeyboardKey.keyD),
      ];

const List<DashboardWidget> defaultDashboardWidgets = [
  DashboardWidget.currentOutbound,
  DashboardWidget.vpnButton,
  DashboardWidget.networkSpeed,
  DashboardWidget.outboundMode,
  DashboardWidget.networkTakeover,
  DashboardWidget.intranetIp,
  DashboardWidget.serviceStatus,
  DashboardWidget.profiles,
  DashboardWidget.proxyGroups,
  DashboardWidget.connectionStats,
];

/// iOS starts with every card it can show, in this order.
const List<DashboardWidget> iosDefaultDashboardWidgets = [
  DashboardWidget.currentOutbound,
  DashboardWidget.vpnButton,
  DashboardWidget.networkSpeed,
  DashboardWidget.outboundMode,
  DashboardWidget.serviceStatus,
  DashboardWidget.profiles,
  DashboardWidget.proxyGroups,
  DashboardWidget.connectionStats,
  DashboardWidget.usageToday,
  DashboardWidget.memoryInfo,
  DashboardWidget.intranetIp,
];

/// The field default keeps the shared list because it must be const.
final List<DashboardWidget> platformDefaultDashboardWidgets = system.isIOS
    ? iosDefaultDashboardWidgets
    : defaultDashboardWidgets;

/// A saved list is the user's own order and stays; only a fresh one, with
/// nothing saved, starts from the platform default.
List<DashboardWidget> dashboardWidgetsFromJson(
  List<dynamic>? dashboardWidgets,
) {
  if (dashboardWidgets == null) {
    return platformDefaultDashboardWidgets;
  }
  final byName = DashboardWidget.values.asNameMap();
  return dashboardWidgets.map((name) => byName[name]).nonNulls.toSet().toList();
}

const List<DashboardWidget> dashboardSlotWidgets = [
  DashboardWidget.intranetIp,
  DashboardWidget.profiles,
  DashboardWidget.serviceStatus,
  DashboardWidget.memoryInfo,
  DashboardWidget.usageToday,
];

const dashboardSlotCount = 4;

const List<DashboardWidget> defaultDashboardSlots = [
  DashboardWidget.intranetIp,
  DashboardWidget.profiles,
  DashboardWidget.serviceStatus,
  DashboardWidget.memoryInfo,
];

/// A stored list is the user's own order, the two pinks included: nothing
/// is put back or moved to the front, only repeats are dropped.
List<int> primaryColorsFromJson(List<dynamic>? primaryColors) => {
  for (final color in primaryColors ?? const []) (color as num).toInt(),
}.toList();

/// The four column grid has no hole to leave, so [dashboardSlotWidgets] fill it.
List<DashboardWidget> dashboardSlotsFromJson(List<dynamic>? dashboardSlots) {
  final byName = DashboardWidget.values.asNameMap();
  final slots = <DashboardWidget>{
    for (final name in dashboardSlots ?? const [])
      if (dashboardSlotWidgets.contains(byName[name])) byName[name]!,
    ...dashboardSlotWidgets,
  };
  return slots.take(dashboardSlotCount).toList();
}

const List<DashboardSwitchKind> defaultDashboardSwitches = [
  DashboardSwitchKind.systemProxy,
  DashboardSwitchKind.tun,
];

List<DashboardSwitchKind> dashboardSwitchesFromJson(
  List<dynamic>? dashboardSwitches,
) {
  final byName = DashboardSwitchKind.cells.asNameMap();
  final switches = <DashboardSwitchKind>{
    ...?dashboardSwitches?.map((name) => byName[name]).nonNulls,
    ...defaultDashboardSwitches,
  };
  return switches.take(defaultDashboardSwitches.length).toList();
}

/// The channel an iOS build starts on follows the build itself: the
/// release tag tool/package.dart stamps in names a prerelease build even
/// where APP_ENV was not passed, and a plain tag a stable one. Without a
/// tag, APP_ENV decides, defaulting to pre as the author's builds do.
UpdateChannel iosDefaultUpdateChannel({
  required String appEnv,
  required String releaseTag,
}) {
  final tag = ReleaseVersion.tryParse(releaseTag);
  if (tag != null) {
    return tag.isPrerelease ? UpdateChannel.pre : UpdateChannel.stable;
  }
  return appEnv == 'stable' ? UpdateChannel.stable : UpdateChannel.pre;
}

final UpdateChannel platformDefaultUpdateChannel = system.isIOS
    ? iosDefaultUpdateChannel(
        appEnv: const String.fromEnvironment('APP_ENV', defaultValue: 'pre'),
        releaseTag: const String.fromEnvironment('RELEASE_TAG'),
      )
    : UpdateChannel.stable;

UpdateChannel updateChannelFromJson(String? channel) {
  return UpdateChannel.values.asNameMap()[channel] ??
      platformDefaultUpdateChannel;
}

/// Preview builds capture logs by default; stable builds do not. A stored
/// choice always wins over this default.
final platformDefaultOpenLogs =
    iosDefaultUpdateChannel(
      appEnv: const String.fromEnvironment('APP_ENV', defaultValue: 'pre'),
      releaseTag: const String.fromEnvironment('RELEASE_TAG'),
    ) ==
    UpdateChannel.pre;

final platformDefaultServiceStatusStyle = system.isIOS
    ? ServiceStatusStyle.cardThree
    : ServiceStatusStyle.classic;

/// Only iOS starts with the system proxy off; every other platform keeps
/// the author's default.
final platformDefaultSystemProxy = !system.isIOS;

/// The environment watermark is an iOS preview marker, not a desktop or
/// Android default.
final platformDefaultEnvWatermark = system.isIOS;

/// The generated reader substitutes const field defaults for absent keys
/// before fromJson callbacks can run, so platform defaults are filled in
/// as JSON values first. Stored values always win.
Map<String, Object?> _platformJson(
  Map<String, Object?> json,
  Map<String, Object?> defaults,
) => {
  ...defaults,
  for (final entry in json.entries)
    if (entry.value != null) entry.key: entry.value,
};

ServiceStatusStyle serviceStatusStyleFromJson(String? style) {
  return ServiceStatusStyle.values.asNameMap()[style] ??
      platformDefaultServiceStatusStyle;
}

@freezed
abstract class Filter with _$Filter {
  const factory Filter({required String label, required String regex}) =
      _Filter;

  factory Filter.fromJson(Map<String, Object?> json) => _$FilterFromJson(json);
}

@freezed
abstract class AppSettingProps with _$AppSettingProps {
  const factory AppSettingProps({
    String? locale,
    @Default(defaultDashboardWidgets)
    @JsonKey(fromJson: dashboardWidgetsFromJson)
    List<DashboardWidget> dashboardWidgets,
    @Default(defaultDashboardSlots)
    @JsonKey(fromJson: dashboardSlotsFromJson)
    List<DashboardWidget> dashboardSlots,
    @Default(defaultDashboardSwitches)
    @JsonKey(fromJson: dashboardSwitchesFromJson)
    List<DashboardSwitchKind> dashboardSwitches,
    @Default(StatusCardStyle.formal) StatusCardStyle statusCardStyle,
    @Default(true) bool statusCardExitAddress,
    @Default(false) bool memoryTrend,
    @Default(false) bool usageRing,
    @Default(ServiceStatusStyle.classic)
    @JsonKey(fromJson: serviceStatusStyleFromJson)
    ServiceStatusStyle serviceStatusStyle,
    @Default(false) bool onlyStatisticsProxy,
    @Default(true) bool trafficStatistics,
    @Default(true) bool showNotificationStopAction,
    @Default(false) bool autoLaunch,
    @Default(false) bool silentLaunch,
    @Default(false) bool autoRun,
    @Default(false) bool openLogs,
    @Default(true) bool closeConnections,
    @Default(defaultDelayTestTimeout) int delayTestTimeout,
    @Default(TabAnimation.fade) TabAnimation tabAnimation,
    @Default(true) bool floatingNavigationBar,
    @Default(true) bool autoCheckUpdate,
    @Default(UpdateChannel.stable)
    @JsonKey(fromJson: updateChannelFromJson)
    UpdateChannel updateChannel,
    @Default(true) bool sidebarExpanded,
    @Default(0) int acceptedDisclaimerVersion,
    @Default(true) bool minimizeOnExit,
    @Default(false) bool hidden,
    @Default(false) bool developerMode,
    @Default(true) bool showTrayTitle,
    @Default(true) bool monochromeTrayIcon,
    @Default(true) bool checkCertificate,
    @Default(defaultUserAgents) List<String> userAgents,
    @Default(defaultFilters) List<Filter> filters,
    @Default(false) bool hideIp,
    @Default(false) bool editorLineWrap,
    @Default(EditorFontSize.standard) EditorFontSize editorFontSize,
    @Default([]) List<String> serviceOrder,
    @Default([]) List<String> disabledServices,
    @Default({}) Map<String, Map<String, double>> tableColumnWidths,
    @Default(UsagePeriod.day) UsagePeriod usagePeriod,
    @Default(RequestsViewProps()) RequestsViewProps requestsView,
  }) = _AppSettingProps;

  factory AppSettingProps.fromJson(Map<String, Object?> json) =>
      _$AppSettingPropsFromJson(
        _platformJson(json, {
          'dashboardWidgets': [
            for (final widget in platformDefaultDashboardWidgets) widget.name,
          ],
          'serviceStatusStyle': platformDefaultServiceStatusStyle.name,
          'updateChannel': platformDefaultUpdateChannel.name,
          'openLogs': platformDefaultOpenLogs,
        }),
      );
}

/// What stands in where the host could not open: the same defaults a
/// fresh install starts with, not the const field defaults.
final platformDefaultAppSettingProps = const AppSettingProps().copyWith(
  dashboardWidgets: platformDefaultDashboardWidgets,
  serviceStatusStyle: platformDefaultServiceStatusStyle,
  updateChannel: platformDefaultUpdateChannel,
  openLogs: platformDefaultOpenLogs,
);

@freezed
abstract class RequestsViewProps with _$RequestsViewProps {
  const factory RequestsViewProps({
    @Default(RequestsSegment.connections) RequestsSegment segment,
    @Default({}) Map<RequestsSegment, RecordFilterProps> filters,
  }) = _RequestsViewProps;

  factory RequestsViewProps.fromJson(Map<String, Object?> json) =>
      _$RequestsViewPropsFromJson(json);
}

extension RequestsViewPropsExt on RequestsViewProps {
  RecordFilterProps filtersOf(RequestsSegment segment) =>
      filters[segment] ?? const RecordFilterProps();
}

@freezed
abstract class RecordFilterProps with _$RecordFilterProps {
  const factory RecordFilterProps({
    /// The name in the list's own status enum; null keeps all.
    String? status,
    @Default(ConnectionOrder.time) ConnectionOrder order,
    @Default([]) List<ConditionProps> conditions,
    @Default([]) List<FacetProps> facets,
  }) = _RecordFilterProps;

  factory RecordFilterProps.fromJson(Map<String, Object?> json) =>
      _$RecordFilterPropsFromJson(json);
}

@freezed
abstract class ConditionProps with _$ConditionProps {
  const factory ConditionProps({
    /// The name in the list's own field enum.
    required String field,
    required String value,
    @Default(false) bool excludes,
    @Default(ConditionMatch.contains) ConditionMatch match,
    @JsonKey(unknownEnumValue: JsonKey.nullForUndefinedEnumValue)
    DecryptionOutcome? outcome,
  }) = _ConditionProps;

  factory ConditionProps.fromJson(Map<String, Object?> json) =>
      _$ConditionPropsFromJson(json);
}

@freezed
abstract class FacetProps with _$FacetProps {
  const factory FacetProps({
    required RecordFacetKind kind,
    required String value,
  }) = _FacetProps;

  factory FacetProps.fromJson(Map<String, Object?> json) =>
      _$FacetPropsFromJson(json);
}

@freezed
abstract class AccessControlProps with _$AccessControlProps {
  const factory AccessControlProps({
    @Default(false) bool enable,
    @Default(AccessControlMode.rejectSelected) AccessControlMode mode,
    @Default([]) List<String> acceptList,
    @Default([]) List<String> rejectList,
    @Default(AccessSortType.none) AccessSortType sort,
    @Default(true) bool isFilterSystemApp,
    @Default(true) bool isFilterNonInternetApp,
  }) = _AccessControlProps;

  factory AccessControlProps.fromJson(Map<String, Object?> json) =>
      _$AccessControlPropsFromJson(json);
}

extension AccessControlPropsExt on AccessControlProps {
  List<String> get currentList => switch (mode) {
    AccessControlMode.acceptSelected => acceptList,
    AccessControlMode.rejectSelected => rejectList,
  };

  AccessControlProps copyWithNewList(List<String> value) => switch (mode) {
    AccessControlMode.acceptSelected => copyWith(acceptList: value),
    AccessControlMode.rejectSelected => copyWith(rejectList: value),
  };
}

@freezed
abstract class WindowProps with _$WindowProps {
  const factory WindowProps({
    @Default(0) double width,
    @Default(0) double height,
    double? top,
    double? left,
    double? scale,
    @Default(false) bool maximized,
  }) = _WindowProps;

  factory WindowProps.fromJson(Map<String, Object?> json) =>
      _$WindowPropsFromJson(json);
}

/// Four dashboard columns at full density beside the expanded sidebar, with
/// room for the Windows and Linux title bar.
const defaultWindowSize = Size(1280, 880);

extension WindowPropsExt on WindowProps {
  Size? get savedSize {
    final size = Size(width, height);
    return size.isEmpty ? null : size;
  }

  Size get size => savedSize ?? defaultWindowSize;
}

const defaultLoopbackAddress = '10.7.0.1';

@freezed
abstract class VpnProps with _$VpnProps {
  const factory VpnProps({
    @Default(true) bool enable,
    @Default(true) bool systemProxy,
    @Default(false) bool ipv6,
    @Default(true) bool allowBypass,
    @Default(false) bool dnsHijacking,
    @Default('') String inet4Address,
    @Default('') String inet6Address,
    // iOS system tunnel options (NEVPNProtocol); unused elsewhere.
    @Default(false) bool iosIncludeAllNetworks,
    @Default(false) bool iosExcludeLocalNetworks,
    @Default(false) bool iosExcludeCellularServices,
    @Default(false) bool iosExcludeApns,
    @Default(false) bool iosEnforceRoutes,
    // iOS only: reflect this address to the device for local installers.
    @Default(false) bool iosLoopbackDevice,
    @Default(defaultLoopbackAddress) String iosLoopbackAddress,
    @Default(defaultAccessControlProps) AccessControlProps accessControlProps,
  }) = _VpnProps;

  factory VpnProps.fromJson(Map<String, Object?> json) => _$VpnPropsFromJson(
    _platformJson(json, {'systemProxy': platformDefaultSystemProxy}),
  );
}

final platformDefaultVpnProps = const VpnProps().copyWith(
  systemProxy: platformDefaultSystemProxy,
);

@freezed
abstract class AuthenticationProps with _$AuthenticationProps {
  const factory AuthenticationProps({
    @Default(false) bool enable,
    @Default('') String username,
    @Default('') String password,
  }) = _AuthenticationProps;

  factory AuthenticationProps.fromJson(Map<String, Object?> json) =>
      _$AuthenticationPropsFromJson(json);
}

@freezed
abstract class NetworkProps with _$NetworkProps {
  const factory NetworkProps({
    @Default(true) bool systemProxy,
    @Default(defaultBypassDomain) List<String> bypassDomain,
    @Default(false) bool pacMode,
    @Default(defaultPacScript) String pacScript,
    @Default(true) bool bypassPrivateRoute,
    @Default(false) bool appendSystemDns,
    @Default(defaultAuthenticationProps) AuthenticationProps authentication,
  }) = _NetworkProps;

  factory NetworkProps.fromJson(Map<String, Object?> json) =>
      _$NetworkPropsFromJson(
        _platformJson(json, {'systemProxy': platformDefaultSystemProxy}),
      );
}

final platformDefaultNetworkProps = const NetworkProps().copyWith(
  systemProxy: platformDefaultSystemProxy,
);

const defaultProxiesStyleProps = ProxiesStyleProps();

final platformDefaultProxiesStyleProps = system.isIOS
    ? defaultProxiesStyleProps.copyWith(
        type: ProxiesType.icons,
        layout: ProxiesLayout.tight,
        iconStyle: ProxiesIconStyle.plain,
        cardType: ProxyCardType.compact,
      )
    : defaultProxiesStyleProps;

ProxiesIconStyle proxiesIconStyleSafeFromJson(Object? iconStyle) {
  return switch (iconStyle) {
    'filled' || 'standard' => ProxiesIconStyle.filled,
    'plain' || 'icon' => ProxiesIconStyle.plain,
    'hidden' || 'none' => ProxiesIconStyle.hidden,
    _ => platformDefaultProxiesStyleProps.iconStyle,
  };
}

ProxyCardType proxyCardTypeSafeFromJson(Object? cardType) {
  return switch (cardType) {
    'loose' || 'expand' => ProxyCardType.loose,
    'standard' || 'shrink' => ProxyCardType.standard,
    'compact' || 'min' => ProxyCardType.compact,
    _ => platformDefaultProxiesStyleProps.cardType,
  };
}

@freezed
abstract class ProxiesStyleProps with _$ProxiesStyleProps {
  const factory ProxiesStyleProps({
    @Default(ProxiesType.list) ProxiesType type,
    @Default(ProxiesSortType.none) ProxiesSortType sortType,
    @Default(ProxiesLayout.standard) ProxiesLayout layout,
    @Default(ProxiesIconStyle.filled)
    @JsonKey(fromJson: proxiesIconStyleSafeFromJson)
    ProxiesIconStyle iconStyle,
    @Default(ProxyCardType.standard)
    @JsonKey(fromJson: proxyCardTypeSafeFromJson)
    ProxyCardType cardType,
    @Default(false) bool hideTimeoutProxies,
  }) = _ProxiesStyleProps;

  factory ProxiesStyleProps.fromJson(Map<String, Object?>? json) => json == null
      ? platformDefaultProxiesStyleProps
      : _$ProxiesStylePropsFromJson(
          _platformJson(json, {
            'type': platformDefaultProxiesStyleProps.type.name,
            'layout': platformDefaultProxiesStyleProps.layout.name,
            'iconStyle': platformDefaultProxiesStyleProps.iconStyle.name,
            'cardType': platformDefaultProxiesStyleProps.cardType.name,
          }),
        );
}

@freezed
abstract class TextScale with _$TextScale {
  const factory TextScale({
    @Default(false) bool enable,
    @Default(1.0) double scale,
  }) = _TextScale;

  factory TextScale.fromJson(Map<String, Object?> json) =>
      _$TextScaleFromJson(json);
}

@freezed
abstract class ThemeProps with _$ThemeProps {
  const factory ThemeProps({
    int? primaryColor,
    @Default(defaultPrimaryColors)
    @JsonKey(fromJson: primaryColorsFromJson)
    List<int> primaryColors,
    @Default(ThemeMode.system) ThemeMode themeMode,
    @Default(ColorStyle.vivid) ColorStyle colorStyle,
    @Default(false) bool pureBlack,
    @Default(false) bool sidebarBlur,
    @Default(false) bool filledPrefixIcons,
    @Default(ListStyle.divided) ListStyle listStyle,
    @Default(LiquidGlassMode.none) LiquidGlassMode liquidGlass,
    @Default(TextScale()) TextScale textScale,
    // `fontFamily` held the names of a removed enum, which old configs may
    // still carry.
    @JsonKey(name: 'systemFontFamily') String? fontFamily,
    @Default(false) bool envWatermark,
    @Default(true) bool envWatermarkFollowTheme,
    int? envWatermarkColor,
    @Default(false) bool appIconFollowAppearance,
    // Worked out of the rest, for a window that opens before Dart runs.
    int? pageLight,
    int? pageDark,
  }) = _ThemeProps;

  // A fresh install starts on the default pink, selected: an absent
  // primaryColor takes it, while a stored null is the choice to follow
  // the system accent and stays null.
  factory ThemeProps.fromJson(Map<String, Object?> json) =>
      _$ThemePropsFromJson(
        _platformJson(json, {
          'envWatermark': platformDefaultEnvWatermark,
          if (!json.containsKey('primaryColor'))
            'primaryColor': defaultPrimaryColor,
        }),
      );
}

final platformDefaultThemeProps = const ThemeProps().copyWith(
  primaryColor: defaultPrimaryColor,
  envWatermark: platformDefaultEnvWatermark,
);

@freezed
abstract class TailscaleInbound with _$TailscaleInbound {
  const factory TailscaleInbound({
    @Default([]) List<int> tcp,
    @Default([]) List<int> udp,
  }) = _TailscaleInbound;

  factory TailscaleInbound.fromJson(Map<String, Object?> json) =>
      _$TailscaleInboundFromJson(json);
}

@freezed
abstract class Tailscale with _$Tailscale {
  const factory Tailscale({
    @Default(false) bool enable,
    @Default('') String hostname,
    @Default('') String authKey,
    @Default('') String controlUrl,
    @Default(false) bool ephemeral,
    @Default(false) bool acceptRoutes,
    @Default('') String exitNode,
    @Default(TailscaleInbound()) TailscaleInbound inbound,
  }) = _Tailscale;

  factory Tailscale.fromJson(Map<String, Object?> json) =>
      _$TailscaleFromJson(json);
}

@freezed
abstract class Mcp with _$Mcp {
  const factory Mcp({
    @Default(false) bool enable,
    @Default(defaultMcpPort) @JsonKey(fromJson: _mcpPortFromJson) int port,
    @Default(false) bool allowLan,
    @Default(false) bool allowTailscale,
    @Default('') String token,
    @Default(false) bool allowEditing,
  }) = _Mcp;

  factory Mcp.fromJson(Map<String, Object?> json) => _$McpFromJson(json);
}

const defaultMcpPort = 9191;
const minMcpPort = 1024;
const maxMcpPort = 65535;

int _mcpPortFromJson(Object? json) {
  final port = (json! as num).toInt();
  return port >= minMcpPort && port <= maxMcpPort ? port : defaultMcpPort;
}

enum OnDemandAction { run, pause }

@freezed
abstract class OnDemandNetwork with _$OnDemandNetwork {
  const factory OnDemandNetwork({
    required String ssid,
    required OnDemandAction action,
  }) = _OnDemandNetwork;

  factory OnDemandNetwork.fromJson(Map<String, Object?> json) =>
      _$OnDemandNetworkFromJson(json);
}

@freezed
abstract class OnDemand with _$OnDemand {
  const factory OnDemand({
    @Default(false) bool enable,
    @Default([]) List<OnDemandNetwork> networks,
    @Default(OnDemandAction.run) OnDemandAction wifi,
    @Default(OnDemandAction.run) OnDemandAction cellular,
    @Default(OnDemandAction.run) OnDemandAction ethernet,
  }) = _OnDemand;

  factory OnDemand.fromJson(Map<String, Object?> json) =>
      _$OnDemandFromJson(json);
}

extension OnDemandExt on OnDemand {
  OnDemandNetwork? named(String? ssid) =>
      networks.where((network) => network.ssid == ssid).firstOrNull;

  OnDemand setNamed(String ssid, OnDemandAction action) => copyWith(
    networks: named(ssid) == null
        ? [...networks, OnDemandNetwork(ssid: ssid, action: action)]
        : [
            for (final network in networks)
              network.ssid == ssid
                  ? OnDemandNetwork(ssid: ssid, action: action)
                  : network,
          ],
  );

  OnDemand removeNamed(String ssid) => copyWith(
    networks: [
      for (final network in networks)
        if (network.ssid != ssid) network,
    ],
  );
}

const tailscaleOutbound = 'TAILSCALE';

List<String> meshOutboundsOf(bool tailscale) => [
  if (tailscale) tailscaleOutbound,
];
