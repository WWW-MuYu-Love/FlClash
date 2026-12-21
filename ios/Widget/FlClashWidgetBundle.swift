import SwiftUI
import WidgetKit

/// The extension carries the Control Center toggle (iOS 18+). The
/// deployment target stays at the app's 15.0, so the surface is
/// availability-guarded and older systems see an empty bundle.
@main
struct FlClashWidgetBundle: WidgetBundle {
  var body: some Widget {
    if #available(iOS 18.0, *) {
      TunnelControlWidget()
    }
  }
}
