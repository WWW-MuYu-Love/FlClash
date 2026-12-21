import ActivityKit
import SwiftUI
import WidgetKit

/// The tunnel Live Activity: connection state, a system-rendered
/// runtime timer, and the traffic snapshot the app last wrote while
/// in the foreground. The snapshot note is part of the UI — the
/// numbers are not live and do not refresh in the background.
@available(iOS 16.1, *)
struct TunnelLiveActivityWidget: Widget {
  var body: some WidgetConfiguration {
    ActivityConfiguration(for: TunnelActivityAttributes.self) { context in
      TunnelActivityLockScreenView(context: context)
        .activityBackgroundTint(Color.black.opacity(0.85))
        .activitySystemActionForegroundColor(.white)
    } dynamicIsland: { context in
      DynamicIsland {
        DynamicIslandExpandedRegion(.leading) {
          HStack(spacing: 6) {
            TunnelStatusDot(isConnected: context.state.isConnected)
            Text("FlClash")
              .font(.headline)
          }
        }
        DynamicIslandExpandedRegion(.trailing) {
          TunnelRuntimeText(startedAt: context.state.startedAt)
            .font(.headline)
            .monospacedDigit()
        }
        DynamicIslandExpandedRegion(.bottom) {
          TunnelTrafficSnapshotView(state: context.state)
        }
      } compactLeading: {
        Image(systemName: "power")
          .foregroundStyle(
            context.state.isConnected ? Color.green : Color.secondary
          )
      } compactTrailing: {
        TunnelRuntimeText(startedAt: context.state.startedAt)
          .monospacedDigit()
          .frame(maxWidth: 56)
      } minimal: {
        Image(systemName: "power")
          .foregroundStyle(
            context.state.isConnected ? Color.green : Color.secondary
          )
      }
    }
  }
}

@available(iOS 16.1, *)
private struct TunnelActivityLockScreenView: View {
  let context: ActivityViewContext<TunnelActivityAttributes>

  var body: some View {
    VStack(alignment: .leading, spacing: 8) {
      HStack(spacing: 8) {
        TunnelStatusDot(isConnected: context.state.isConnected)
        Text(context.attributes.profileName)
          .font(.headline)
          .lineLimit(1)
        Spacer()
        TunnelRuntimeText(startedAt: context.state.startedAt)
          .font(.headline)
          .monospacedDigit()
      }
      Text(context.state.isConnected ? "隧道已连接" : "隧道已断开")
        .font(.subheadline)
        .foregroundStyle(.secondary)
      TunnelTrafficSnapshotView(state: context.state)
    }
    .padding(16)
    .foregroundStyle(.white)
  }
}

private struct TunnelStatusDot: View {
  let isConnected: Bool

  var body: some View {
    Circle()
      .fill(isConnected ? Color.green : Color.secondary)
      .frame(width: 10, height: 10)
  }
}

/// The system counts up from the connect date on its own; the app
/// does not have to wake to keep the runtime current.
@available(iOS 16.1, *)
private struct TunnelRuntimeText: View {
  let startedAt: Date

  var body: some View {
    Text(
      timerInterval: startedAt...Date.distantFuture,
      countsDown: false
    )
  }
}

@available(iOS 16.1, *)
private struct TunnelTrafficSnapshotView: View {
  let state: TunnelActivityAttributes.ContentState

  var body: some View {
    VStack(alignment: .leading, spacing: 2) {
      HStack(spacing: 16) {
        Label(
          TunnelTrafficFormat.bytes(state.uploadBytes),
          systemImage: "arrow.up"
        )
        Label(
          TunnelTrafficFormat.bytes(state.downloadBytes),
          systemImage: "arrow.down"
        )
      }
      .font(.subheadline)
      .monospacedDigit()
      Text("流量为上次打开 App 时的快照，后台不刷新")
        .font(.caption2)
        .foregroundStyle(.secondary)
    }
  }
}

private enum TunnelTrafficFormat {
  static func bytes(_ value: Int64) -> String {
    ByteCountFormatter.string(
      fromByteCount: value,
      countStyle: .binary
    )
  }
}
