import AppIntents
import Foundation

/// Siri / Shortcuts / Control Center entry points for the tunnel
/// switch. Compiled into both the app (Siri and Shortcuts discover the
/// intents there, and a control toggle runs in the app process with
/// the NetworkExtension entitlement) and the widget extension (the
/// control references the set-value intent). All of them funnel into
/// TunnelControl, so a cold run with no Flutter engine behaves exactly
/// like the in-app switch, on-demand suspension included.
@available(iOS 16.0, *)
struct StartTunnelIntent: AppIntent {
  static var title: LocalizedStringResource = "开启 FlClash 隧道"
  static var description = IntentDescription("开启 FlClash VPN 隧道")
  static var openAppWhenRun = false

  func perform() async throws -> some IntentResult & ProvidesDialog {
    _ = try await TunnelControl.perform(.start)
    return .result(dialog: "正在开启 FlClash 隧道")
  }
}

@available(iOS 16.0, *)
struct StopTunnelIntent: AppIntent {
  static var title: LocalizedStringResource = "关闭 FlClash 隧道"
  static var description = IntentDescription(
    "关闭 FlClash VPN 隧道，并暂停按需规则直到下次手动开启"
  )
  static var openAppWhenRun = false

  func perform() async throws -> some IntentResult & ProvidesDialog {
    _ = try await TunnelControl.perform(.stop)
    return .result(dialog: "已关闭 FlClash 隧道")
  }
}

@available(iOS 16.0, *)
struct ToggleTunnelIntent: AppIntent {
  static var title: LocalizedStringResource = "开关 FlClash 隧道"
  static var description = IntentDescription("开启或关闭 FlClash VPN 隧道")
  static var openAppWhenRun = false

  func perform() async throws -> some IntentResult & ProvidesDialog {
    let isOn = try await TunnelControl.perform(.toggle)
    return .result(
      dialog: isOn ? "正在开启 FlClash 隧道" : "已关闭 FlClash 隧道"
    )
  }
}

/// The Control Center toggle's action (iOS 18 controls take a
/// set-value intent); also usable from Shortcuts as an explicit
/// on/off switch.
@available(iOS 18.0, *)
struct SetTunnelIntent: SetValueIntent {
  static var title: LocalizedStringResource = "设置 FlClash 隧道"
  static var description = IntentDescription("开启或关闭 FlClash VPN 隧道")
  static var openAppWhenRun = false

  @Parameter(title: "开启隧道")
  var value: Bool

  func perform() async throws -> some IntentResult {
    _ = try await TunnelControl.perform(.set(value))
    return .result()
  }
}

#if !FLCLASH_WIDGET
  /// The phrases Siri answers to without the user building a shortcut
  /// first; every phrase carries the app name, as App Shortcuts
  /// requires. Only the app target registers them.
  @available(iOS 16.0, *)
  struct FlClashShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
      AppShortcut(
        intent: ToggleTunnelIntent(),
        phrases: [
          "用 \(.applicationName) 开关隧道",
          "开关 \(.applicationName) 隧道",
          "切换 \(.applicationName) 隧道",
        ],
        shortTitle: "开关隧道",
        systemImageName: "power"
      )
      AppShortcut(
        intent: StartTunnelIntent(),
        phrases: [
          "用 \(.applicationName) 开启隧道",
          "开启 \(.applicationName) 隧道",
          "打开 \(.applicationName) 隧道",
        ],
        shortTitle: "开启隧道",
        systemImageName: "power"
      )
      AppShortcut(
        intent: StopTunnelIntent(),
        phrases: [
          "用 \(.applicationName) 关闭隧道",
          "关闭 \(.applicationName) 隧道",
          "停止 \(.applicationName) 隧道",
        ],
        shortTitle: "关闭隧道",
        systemImageName: "power"
      )
    }
  }
#endif
