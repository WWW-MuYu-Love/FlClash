import AppIntents
import SwiftUI
import WidgetKit

/// Reads the live tunnel state for the Control Center toggle. The NE
/// configuration is the truth when this process may read it; the App
/// Group cache the app and intents maintain covers the rest.
@available(iOS 18.0, *)
struct TunnelControlValueProvider: ControlValueProvider {
  var previewValue: Bool {
    false
  }

  func currentValue() async throws -> Bool {
    if let status = await TunnelControl.currentStatus() {
      return TunnelControl.isOn(status)
    }
    return TunnelControl.cachedIsOn
  }
}

/// The Control Center switch: tapping it runs SetTunnelIntent, the
/// same manual switch as in the app — a manual off disarms and
/// suspends the on-demand rules, a manual on re-arms them.
@available(iOS 18.0, *)
struct TunnelControlWidget: ControlWidget {
  var body: some ControlWidgetConfiguration {
    DynamicControlConfiguration(
      kind: TunnelControl.controlKind,
      provider: TunnelControlValueProvider()
    ) { isOn in
      ControlWidgetToggle(
        "FlClash 隧道",
        isOn: isOn,
        action: SetTunnelIntent()
      ) { isOn in
        Label(
          isOn ? "隧道已开启" : "隧道已关闭",
          systemImage: "power"
        )
      }
    }
    .displayName("FlClash 隧道")
    .description("开启或关闭 FlClash VPN 隧道")
  }
}
