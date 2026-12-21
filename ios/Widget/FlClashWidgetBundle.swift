import SwiftUI
import WidgetKit

/// One extension carries both system surfaces: the tunnel Live
/// Activity (lock screen and Dynamic Island, iOS 16.1+) and the
/// Control Center toggle (iOS 18+). The deployment target stays at
/// the app's 15.0, so each surface is availability-guarded and older
/// systems simply see an empty bundle.
@main
struct FlClashWidgetBundle: WidgetBundle {
  var body: some Widget {
    if #available(iOS 18.0, *) {
      TunnelControlWidget()
    }
    if #available(iOS 16.1, *) {
      TunnelLiveActivityWidget()
    }
  }
}
