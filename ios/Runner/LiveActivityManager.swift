import ActivityKit
import Foundation
import os

/// Starts, updates and ends the tunnel Live Activity from the app.
/// The activity exists only while the 通用 › 启动与后台 switch is on
/// and the tunnel is connected; the runtime is rendered by the system
/// from the connect date, and the traffic numbers are the snapshot
/// Dart last handed over while the app was in the foreground — they
/// do not refresh in the background, and the widget says so.
enum LiveActivityManager {
  private static let logger = Logger(
    subsystem: Bundle.main.bundleIdentifier ?? "love.muyu.flclash",
    category: "LiveActivityManager"
  )

  @available(iOS 16.1, *)
  private final class Box {
    var activity: Activity<TunnelActivityAttributes>?
    var lastTrafficPushAt: Date?
  }

  private static var boxStorage: AnyObject?

  @available(iOS 16.1, *)
  private static var box: Box {
    if let box = boxStorage as? Box {
      return box
    }
    let box = Box()
    boxStorage = box
    return box
  }

  /// Folds the switch and the tunnel state into the activity: start
  /// or refresh it while both are on, end it otherwise. Safe to call
  /// on every status change; an unchanged state pushes nothing.
  static func sync(connected: Bool, startedAt: Date?) {
    guard #available(iOS 16.1, *) else {
      return
    }
    guard TunnelControl.liveActivityEnabled, connected else {
      end()
      return
    }
    guard ActivityAuthorizationInfo().areActivitiesEnabled else {
      logger.error("Live Activities are not authorized for this app")
      return
    }
    let state = contentState(startedAt: startedAt ?? Date())
    if let activity = currentActivity() {
      guard currentState(of: activity) != state else {
        return
      }
      push(state, to: activity)
      return
    }
    // The system only lets a foreground app start an activity; a
    // tunnel raised by Siri or on-demand picks one up on the next
    // foreground sync instead of failing here.
    let attributes = TunnelActivityAttributes(
      profileName: currentProfileName()
    )
    do {
      if #available(iOS 16.2, *) {
        box.activity = try Activity.request(
          attributes: attributes,
          content: ActivityContent(state: state, staleDate: nil),
          pushType: nil
        )
      } else {
        box.activity = try Activity.request(
          attributes: attributes,
          contentState: state,
          pushType: nil
        )
      }
    } catch {
      logger.error(
        "Live Activity request failed: \(error.localizedDescription, privacy: .public)"
      )
    }
  }

  /// Records the foreground traffic snapshot and pushes it to a
  /// running activity, throttled so the per-second Dart samples do
  /// not churn the system budget.
  static func updateTraffic(up: Int64, down: Int64) {
    TunnelControl.trafficSnapshot = (up: up, down: down, at: Date())
    guard #available(iOS 16.1, *),
      TunnelControl.liveActivityEnabled,
      let activity = currentActivity()
    else {
      return
    }
    let now = Date()
    if let last = box.lastTrafficPushAt, now.timeIntervalSince(last) < 15 {
      return
    }
    box.lastTrafficPushAt = now
    var state = currentState(of: activity)
    state.uploadBytes = up
    state.downloadBytes = down
    state.trafficUpdatedAt = now
    push(state, to: activity)
  }

  static func end() {
    guard #available(iOS 16.1, *) else {
      return
    }
    let activities = Activity<TunnelActivityAttributes>.activities
    box.activity = nil
    box.lastTrafficPushAt = nil
    guard !activities.isEmpty else {
      return
    }
    Task {
      for activity in activities {
        if #available(iOS 16.2, *) {
          await activity.end(nil, dismissalPolicy: .immediate)
        } else {
          await activity.end(dismissalPolicy: .immediate)
        }
      }
    }
  }

  @available(iOS 16.1, *)
  private static func currentActivity()
    -> Activity<TunnelActivityAttributes>?
  {
    if let activity = box.activity {
      return activity
    }
    // Adopt one a previous app process started.
    let adopted = Activity<TunnelActivityAttributes>.activities.first
    box.activity = adopted
    return adopted
  }

  @available(iOS 16.1, *)
  private static func currentState(
    of activity: Activity<TunnelActivityAttributes>
  ) -> TunnelActivityAttributes.ContentState {
    if #available(iOS 16.2, *) {
      return activity.content.state
    }
    return activity.contentState
  }

  @available(iOS 16.1, *)
  private static func contentState(
    startedAt: Date
  ) -> TunnelActivityAttributes.ContentState {
    let snapshot = TunnelControl.trafficSnapshot
    return TunnelActivityAttributes.ContentState(
      isConnected: true,
      startedAt: startedAt,
      uploadBytes: snapshot.up,
      downloadBytes: snapshot.down,
      trafficUpdatedAt: snapshot.at
    )
  }

  @available(iOS 16.1, *)
  private static func push(
    _ state: TunnelActivityAttributes.ContentState,
    to activity: Activity<TunnelActivityAttributes>
  ) {
    Task {
      if #available(iOS 16.2, *) {
        await activity.update(
          ActivityContent(state: state, staleDate: nil)
        )
      } else {
        await activity.update(using: state)
      }
    }
  }

  private static func currentProfileName() -> String {
    guard
      let data = try? Data(
        contentsOf: TunnelControl.containerFile("shared_state.json")
      ),
      let object = try? JSONSerialization.jsonObject(with: data)
        as? [String: Any],
      let name = object["currentProfileName"] as? String,
      !name.isEmpty
    else {
      return "FlClash"
    }
    return name
  }
}
