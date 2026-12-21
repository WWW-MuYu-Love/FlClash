import ActivityKit
import Foundation

/// The Live Activity the app starts while the tunnel is connected and
/// the widget extension renders on the lock screen and Dynamic
/// Island. The runtime is a system timer over `startedAt`; the
/// traffic numbers are a snapshot the app writes while in the
/// foreground and do not refresh in the background.
@available(iOS 16.1, *)
struct TunnelActivityAttributes: ActivityAttributes {
  struct ContentState: Codable, Hashable {
    var isConnected: Bool
    var startedAt: Date
    var uploadBytes: Int64
    var downloadBytes: Int64
    var trafficUpdatedAt: Date?
  }

  var profileName: String
}
