import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  func didInitializeImplicitFlutterEngine(
    _ engineBridge: FlutterImplicitEngineBridge
  ) {
    // Resident in-app Core up before Dart asks, so a cold start
    // opens its FFI session at once instead of waiting on the start.
    ToolCore.shared.startInBackground()
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    ServiceChannel.register(with: engineBridge.applicationRegistrar.messenger())
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "NativeTabBar") {
      registrar.register(
        NativeTabBarFactory(messenger: registrar.messenger()),
        withId: NativeTabBarFactory.viewType
      )
    }
    LinkChannel.register(with: engineBridge.applicationRegistrar.messenger())
  }

  // Both delegate paths feed one queue, which drops repeats.
  override func application(
    _ app: UIApplication,
    open url: URL,
    options: [UIApplication.OpenURLOptionsKey: Any] = [:]
  ) -> Bool {
    _ = super.application(app, open: url, options: options)
    LinkChannel.receive(url)
    return true
  }

  override func application(
    _ application: UIApplication,
    performActionFor shortcutItem: UIApplicationShortcutItem,
    completionHandler: @escaping (Bool) -> Void
  ) {
    if shortcutItem.type == LinkChannel.toggleTunnelShortcutType {
      ServiceChannel.requestShortcutToggle()
      completionHandler(true)
    } else {
      super.application(
        application,
        performActionFor: shortcutItem,
        completionHandler: completionHandler
      )
    }
  }
}

/// Dart's link stream contract, as Android's LinkPlugin answers it:
/// held until `takeLinks`, pushed as `link`, held again if untaken.
final class LinkChannel {
  static let toggleTunnelShortcutType = "flclash.toggleTunnel"

  private static let shared = LinkChannel()
  private static let schemes: Set<String> = ["clash", "clashmeta", "flclash"]

  private var channel: FlutterMethodChannel?
  private var pending: [String] = []
  private var taken = false
  private var lastLink: String?
  private var lastLinkAt: Date?

  static func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(
      name: "com.follow.clash/link",
      binaryMessenger: messenger
    )
    shared.channel = channel
    channel.setMethodCallHandler { call, result in
      guard call.method == "takeLinks" else {
        result(FlutterMethodNotImplemented)
        return
      }
      shared.taken = true
      result(shared.pending)
      shared.pending.removeAll()
    }
  }

  static func receive(_ url: URL) {
    guard let scheme = url.scheme?.lowercased(),
      schemes.contains(scheme)
    else {
      return
    }
    let link = url.absoluteString
    DispatchQueue.main.async {
      shared.deliver(link)
    }
  }

  private func deliver(_ link: String) {
    let now = Date()
    if link == lastLink,
      let lastLinkAt,
      now.timeIntervalSince(lastLinkAt) < 2
    {
      return
    }
    lastLink = link
    lastLinkAt = now
    guard taken, let channel else {
      pending.append(link)
      return
    }
    channel.invokeMethod("link", arguments: link) { [weak self] response in
      // An error or missing handler answers with an object; requeue.
      guard let response, !(response is NSNull) else {
        return
      }
      self?.pending.append(link)
    }
  }
}
