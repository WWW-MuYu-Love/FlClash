import CoreLocation
import Flutter
import Foundation
import LocalAuthentication
import Network
import NetworkExtension
import Security
import UIKit
import UserNotifications
import os

/// The iOS side of Dart's `Service` contract
/// (lib/plugins/service.dart): the same method and event channels the
/// Android service answers, backed by NETunnelProviderManager and the
/// App Group container the NECore extension shares. Semantics are
/// simplified where iOS has no equivalent (pause is a flag, usage is a
/// file spool), but every method answers with the type Dart expects.
///
/// All state is touched on the main queue only: platform channels call
/// in there, and NetworkExtension completions are dispatched back.
final class ServiceChannel: NSObject, FlutterStreamHandler,
  UNUserNotificationCenterDelegate, CLLocationManagerDelegate
{
  private static var instance: ServiceChannel?

  private let logger = Logger(
    subsystem: Bundle.main.bundleIdentifier ?? "love.muyu.flclash",
    category: "ServiceChannel"
  )
  private let methodChannel: FlutterMethodChannel
  private let eventChannel: FlutterEventChannel
  private let networkEventChannel: FlutterEventChannel
  private let appChannel: FlutterMethodChannel
  private var networkSink: FlutterEventSink?
  private var pathMonitor: NWPathMonitor?
  private var lastPathSignature: String?
  private let locationManager = CLLocationManager()
  private var locationResult: FlutterResult?

  private var listeners: [Int: FlutterEventSink] = [:]
  private var manager: NETunnelProviderManager?
  private var managerLoaded = false
  private var statusObserver: NSObjectProtocol?

  // Observation state, mirroring ServiceObservation.fromSnapshot.
  private var seq = 0
  private var intent = 0
  private var wanted = false
  private var paused = false
  private var settled = true
  private var owner: Int?
  private var failure: String?
  private var failureMessage: String?
  private var failedOperation: Int?
  private var runGeneration: Int?
  private var runSerial: Int?
  private var runStartedAtMs: Int?
  private var actualOptions: [String: Any]?
  private var runCounter = 0

  private var startPending = false
  private var startIssued = false
  private var startInFlight = false
  // A start only fails once this window ends without `connected`:
  // NE reports intermediate `disconnected`, on-demand can retry.
  private var startGraceDeadline: Date?
  private var startGraceSerial = 0
  // First start after a fresh install can drop pre-connect.
  private var startSawConnecting = false
  private var startAutoRetries = 0
  private var startRetrySerial = 0
  private var pendingStartFailure: (revision: Int?, message: String)?
  private var stopRequested = false
  private var pendingVpnOptions: [String: Any]?
  private var profileListener: NWListener?
  private var profileShutdown: DispatchWorkItem?
  private var profileBackgroundTask: UIBackgroundTaskIdentifier = .invalid
  // Nil until Dart asks; starts then leave saved rules alone. Each
  // sync also persists into the App Group (TunnelControl), so a cold
  // Siri / Shortcuts / Control Center start re-arms the same rules.
  // Interface actions are "off", "connect" or "disconnect"; domain
  // actions are "connectIfNeeded" or "neverConnect".
  private var desiredOnDemand: TunnelOnDemandSetting?
  // Same for the system tunnel options (NEVPNProtocol).
  private var desiredTunnelOptions: TunnelSystemOptions?
  // A manual stop pauses on-demand until the next manual start or
  // list edit; persisted in the App Group so every process agrees.
  private var onDemandSuspended: Bool {
    get { TunnelControl.onDemandSuspended }
    set { TunnelControl.onDemandSuspended = newValue }
  }
  // Any one rule kind arms on-demand on its own; the excluded SSIDs
  // are no longer the only trigger.
  private var onDemandHasRules: Bool {
    guard let desiredOnDemand, desiredOnDemand.enabled else {
      return false
    }
    return !desiredOnDemand.excludedSsids.isEmpty
      || desiredOnDemand.wifiAction != "off"
      || desiredOnDemand.cellularAction != "off"
      || !desiredOnDemand.domainRules.isEmpty
  }
  // `disconnecting` clears the run before `disconnected` sees it ran.
  private var droppedEstablishedRun = false
  private var suspendedFreshCheckAt: Date??
  private var disconnectedFreshChecked = false
  private var unexpectedRestarts = 0
  private var lastStatusForControls: NEVPNStatus?
  private var sessionId: Int?
  private var cachedContainerURL: URL?


  private var extensionBundleIdentifier: String {
    TunnelControl.extensionBundleIdentifier
  }

  static func register(with messenger: FlutterBinaryMessenger) {
    instance = ServiceChannel(messenger: messenger)
  }

  private init(messenger: FlutterBinaryMessenger) {
    methodChannel = FlutterMethodChannel(
      name: "com.follow.clash/service",
      binaryMessenger: messenger
    )
    eventChannel = FlutterEventChannel(
      name: "com.follow.clash/service/observation",
      binaryMessenger: messenger
    )
    networkEventChannel = FlutterEventChannel(
      name: "com.follow.clash/service/network",
      binaryMessenger: messenger
    )
    appChannel = FlutterMethodChannel(
      name: "com.follow.clash/app",
      binaryMessenger: messenger
    )
    super.init()
    let handler: FlutterMethodCallHandler = { [weak self] call, result in
      guard let self else {
        result(FlutterMethodNotImplemented)
        return
      }
      self.handle(call, result: result)
    }
    methodChannel.setMethodCallHandler(handler)
    appChannel.setMethodCallHandler(handler)
    eventChannel.setStreamHandler(self)
    networkEventChannel.setStreamHandler(self)
    locationManager.delegate = self
    UNUserNotificationCenter.current().delegate = self
    // Siri / Shortcuts / Control Center intents in this process run
    // through this state machine; a cold process with no channel yet
    // takes TunnelControl's direct NE path instead.
    TunnelControl.inAppHandler = { [weak self] action, completion in
      guard let self else {
        return false
      }
      self.handleIntentAction(action, completion: completion)
      return true
    }
    NotificationCenter.default.addObserver(
      forName: UIApplication.didBecomeActiveNotification,
      object: nil,
      queue: .main
    ) { [weak self] _ in
      TunnelControl.reloadControls()
      self?.loadManager()
    }
    // An external stop (Control Center / Siri in another process)
    // flips the suspended flag before stopping; publish it at once so
    // Dart sees manualStop before the core session socket drops.
    CFNotificationCenterAddObserver(
      CFNotificationCenterGetDarwinNotifyCenter(),
      nil,
      { _, _, _, _, _ in
        DispatchQueue.main.async {
          ServiceChannel.instance?.loadManager()
        }
      },
      TunnelControl.suspendedChangedNotification as CFString,
      nil,
      .deliverImmediately
    )
    loadManager()
    if Self.pendingShortcutToggle {
      Self.pendingShortcutToggle = false
      toggleTunnelForShortcut()
    }
  }

  // MARK: - Home-screen shortcut

  private static var pendingShortcutToggle = false
  private static var lastShortcutToggleAt: Date?

  /// Both delegates can get one tap; repeats count once.
  static func requestShortcutToggle() {
    let now = Date()
    if let last = lastShortcutToggleAt,
      now.timeIntervalSince(last) < 2
    {
      return
    }
    lastShortcutToggleAt = now
    if let instance {
      instance.toggleTunnelForShortcut()
    } else {
      pendingShortcutToggle = true
    }
  }

  private func toggleTunnelForShortcut() {
    withManagerLoaded { [weak self] in
      guard let self else {
        return
      }
      switch manager?.connection.status {
      case .connected, .connecting, .reasserting:
        stopTunnel()
      default:
        startTunnel(revision: nil)
      }
    }
  }

  /// The warm intent path: same manual switch as the shortcut, so
  /// Dart's observation, the start grace and the on-demand suspension
  /// all stay consistent. Completes with the requested state once the
  /// switch is issued, not once the tunnel connects.
  private func handleIntentAction(
    _ action: TunnelControl.Action,
    completion: @escaping (Result<Bool, Error>) -> Void
  ) {
    withManagerLoaded { [weak self] in
      guard let self else {
        completion(.failure(TunnelControlError.message(
          TunnelControl.localized(
            zh: "FlClash 尚未准备好",
            en: "FlClash is not ready yet"
          )
        )))
        return
      }
      let isOn: Bool
      switch action {
      case .start:
        isOn = true
      case .stop:
        isOn = false
      case .toggle:
        switch manager?.connection.status {
        case .connected, .connecting, .reasserting:
          isOn = false
        default:
          isOn = true
        }
      case .set(let value):
        isOn = value
      }
      if isOn {
        startTunnel(revision: nil)
      } else {
        stopTunnel()
      }
      completion(.success(isOn))
    }
  }

  // MARK: - App Group container

  private func containerURL() -> URL {
    if let cachedContainerURL {
      return cachedContainerURL
    }
    let url = TunnelControl.containerURL()
    cachedContainerURL = url
    return url
  }

  private func containerFile(_ name: String) -> URL {
    containerURL().appendingPathComponent(name)
  }

  // MARK: - Core token

  /// The token the extension's `concord_listen` accepts; see
  /// TunnelControl. Re-read from the shared file on every ask, so a
  /// token a cold intent rotated under this process is picked up
  /// instead of dialing the core with the stale one.
  private func ensureToken() -> String {
    TunnelControl.ensureToken()
  }

  @discardableResult
  private func regenerateToken() -> String {
    TunnelControl.regenerateToken()
  }

  // MARK: - Method channel

  private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let arguments = call.arguments as? [String: Any]
    let revision = (arguments?["revision"] as? NSNumber)?.intValue
    let expected = (arguments?["expected"] as? NSNumber)?.intValue
    if let revision {
      intent = max(intent, revision)
    }
    switch call.method {
    case "init":
      loadManager()
      publish()
      result("")
    case "session":
      sessionId = (call.arguments as? NSNumber)?.intValue
      result(nil)
    case "syncState":
      result(syncState(call.arguments))
    case "restore":
      let autoRun = arguments?["autoRun"] as? Bool ?? false
      withManagerLoaded { [weak self] in
        guard let self else {
          result(nil)
          return
        }
        self.refreshFromManager()
        if let runStartedAtMs {
          owner = revision ?? owner
          result(runStartedAtMs)
        } else if autoRun, !onDemandSuspended {
          owner = revision
          wanted = true
          paused = false
          settled = false
          startPending = true
          startIssued = false
          stopRequested = false
          publish()
          // The extension Core only exists while the tunnel runs, and
          // the first apply builds the profile over RPC before its
          // preload would start the tunnel: start it now, or that RPC
          // dials a socket nobody creates and the run rolls back.
          startTunnel(revision: revision)
          result(0)
        } else {
          result(nil)
        }
      }
    case "claim":
      owner = revision
      wanted = true
      paused = false
      settled = runGeneration != nil
      startPending = true
      startIssued = false
      stopRequested = false
      clearFailure()
      publish()
      // As in restore: claiming a run on iOS means the tunnel, and
      // with it the extension Core, has to come up before the apply
      // that follows can build or push a profile over RPC.
      startTunnel(revision: revision)
      result(0)
    case "take":
      withManagerLoaded { [weak self] in
        guard let self else {
          result(nil)
          return
        }
        self.refreshFromManager()
        if runGeneration != nil || wanted {
          owner = revision ?? owner
          publish()
          result(0)
        } else {
          result(nil)
        }
      }
    case "start":
      startTunnel(revision: revision)
      result(nil)
    case "cancel":
      if revision == nil || owner == revision {
        if runGeneration == nil {
          wanted = false
          paused = false
          settled = true
          owner = nil
          startPending = false
          startIssued = false
          clearStartGrace()
          if manager?.connection.status == .connecting {
            stopRequested = true
            disableOnDemandThenStop()
          }
        }
      }
      publish()
      result(nil)
    case "stop":
      stopTunnel()
      result(0)
    case "rollback":
      if wanted || runGeneration != nil || owner == expected {
        stopTunnel()
        result(0)
      } else {
        result(nil)
      }
    case "pause":
      if wanted, expected == nil || owner == nil || owner == expected {
        owner = revision ?? owner
        paused = true
        settled = true
        publish()
        result(0)
      } else {
        result(nil)
      }
    case "resume":
      if wanted {
        owner = revision ?? owner
        paused = false
        settled = runGeneration != nil
        publish()
        result(0)
      } else {
        result(nil)
      }
    case "restart":
      let generation = (arguments?["generation"] as? NSNumber)?.intValue
      let serial = (arguments?["serial"] as? NSNumber)?.intValue
      if runGeneration != nil,
        generation == runGeneration,
        serial == runSerial
      {
        owner = revision ?? owner
        wanted = true
        paused = false
        settled = false
        clearRun()
        startPending = true
        startIssued = false
        stopRequested = false
        clearFailure()
        publish()
        manager?.connection.stopVPNTunnel()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.6) { [weak self] in
          self?.startTunnel(revision: revision)
        }
        result(0)
      } else {
        result(nil)
      }
    case "setUsageRecording":
      let on = call.arguments as? Bool ?? false
      try? (on ? "1" : "0").write(
        to: containerFile("usage_recording.txt"),
        atomically: true,
        encoding: .utf8
      )
      result(nil)
    case "collectUsage":
      // The core lives in the extension; there is nothing for the app
      // to collect. Kept batches arrive as files in the usage spool.
      _ = usageDirectory()
      result(nil)
    case "listUsage":
      result(listUsage())
    case "readUsage":
      result(readUsage(call.arguments as? String))
    case "dropUsage":
      if let name = usageFileName(call.arguments as? String) {
        try? FileManager.default.removeItem(
          at: usageDirectory().appendingPathComponent(name)
        )
      }
      result(nil)
    case "clearUsage":
      for name in listUsage() {
        try? FileManager.default.removeItem(
          at: usageDirectory().appendingPathComponent(name)
        )
      }
      result(nil)
    case "coreSocket":
      result([
        "path": containerFile("core.sock").path,
        "token": ensureToken(),
        "running": manager?.connection.status == .connected
          || manager?.connection.status == .connecting,
        "wanted": wanted,
      "manualStop": onDemandSuspended,
        // First save waits on the authorization prompt; Dart
        // must not time the dial out on the user reading it.
        "starting": startInFlight || (startPending && !startIssued),
      ])
    case "toolCoreStart":
      ToolCore.shared.start { running in
        result(running)
      }
    case "mitmTrustCheck":
      let args = call.arguments as? [String: Any]
      result(mitmTrustCheck(
        leafPem: args?["leaf"] as? String,
        caPem: args?["ca"] as? String,
        host: args?["host"] as? String
      ))
    case "mitmInstallCertificate":
      let args = call.arguments as? [String: Any]
      installMitmCertificate(
        pem: args?["pem"] as? String,
        name: args?["name"] as? String,
        result: result
      )
    case "appGroupPath":
      result(containerURL().deletingLastPathComponent().path)
    case "setOnDemand":
      let enabled = arguments?["enabled"] as? Bool ?? false
      let excludedSsids =
        (arguments?["excludedSsids"] as? [Any])?
        .compactMap { $0 as? String }
        .filter { !$0.isEmpty } ?? []
      let domainRules: [(domain: String, action: String)] =
        (arguments?["domainRules"] as? [Any])?
        .compactMap { item -> (domain: String, action: String)? in
          guard let rule = item as? [String: Any],
            let domain = (rule["domain"] as? String)?
              .trimmingCharacters(in: .whitespacesAndNewlines)
              .lowercased(),
            !domain.isEmpty,
            let action = rule["action"] as? String,
            action == "connectIfNeeded" || action == "neverConnect"
          else {
            return nil
          }
          return (domain, action)
        } ?? []
      setOnDemand(
        enabled: enabled,
        excludedSsids: excludedSsids,
        wifiAction: arguments?["wifiAction"] as? String ?? "off",
        cellularAction: arguments?["cellularAction"] as? String ?? "off",
        domainRules: domainRules,
        userEdited: arguments?["userEdited"] as? Bool ?? false,
        result: result
      )
    case "setTunnelOptions":
      setTunnelOptions(
        includeAllNetworks: arguments?["includeAllNetworks"] as? Bool ?? false,
        excludeLocalNetworks:
          arguments?["excludeLocalNetworks"] as? Bool ?? false,
        excludeCellularServices:
          arguments?["excludeCellularServices"] as? Bool ?? false,
        excludeApns: arguments?["excludeApns"] as? Bool ?? false,
        enforceRoutes: arguments?["enforceRoutes"] as? Bool ?? false,
        result: result
      )
    case "requestNotificationPermission":
      UNUserNotificationCenter.current().requestAuthorization(
        options: [.alert, .sound]
      ) { granted, _ in
        DispatchQueue.main.async {
          result(granted)
        }
      }
    case "setDisconnectNotification":
      setDisconnectNotification(
        enabled: arguments?["enabled"] as? Bool ?? false,
        title: arguments?["title"] as? String ?? "",
        body: arguments?["body"] as? String ?? "",
        result: result
      )
    case "openAppSettings":
      guard let url = URL(string: UIApplication.openSettingsURLString) else {
        result(false)
        return
      }
      UIApplication.shared.open(url, options: [:]) { opened in
        result(opened)
      }
    case "shareFile":
      let args = call.arguments as? [String: Any]
      shareFile(path: args?["path"] as? String, result: result)
    case "wifiSsid":
      NEHotspotNetwork.fetchCurrent { network in
        DispatchQueue.main.async {
          result(network?.ssid)
        }
      }
    case "wifiSsidPermission":
      result(wifiSsidPermissionCode())
    case "requestWifiSsidPermission":
      if locationManager.authorizationStatus == .notDetermined {
        locationResult = result
        locationManager.requestWhenInUseAuthorization()
      } else {
        result(wifiSsidPermissionCode())
      }
    case "listFontFamilies":
      result(UIFont.familyNames.sorted())
    case "clearAppGroupData":
      clearAppGroupData(result: result)
    case "authenticate":
      authenticate(
        reason: arguments?["reason"] as? String,
        result: result
      )
    case "alternateIconName":
      result(UIApplication.shared.alternateIconName)
    case "setAlternateIcon":
      setAlternateIcon(
        name: arguments?["name"] as? String,
        result: result
      )
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  /// Writes the SharedState JSON where the extension reads it.
  /// Returns "" on success, or the refusal Dart surfaces as an error.
  private func syncState(_ arguments: Any?) -> String {
    guard let json = arguments as? String else {
      return "syncState expects a JSON string"
    }
    do {
      try json.write(
        to: containerFile("shared_state.json"),
        atomically: true,
        encoding: .utf8
      )
    } catch {
      logger.error(
        "syncState write failed: \(error.localizedDescription, privacy: .public)"
      )
      return "failed to sync shared state: \(error.localizedDescription)"
    }
    if let data = json.data(using: .utf8),
      let object = try? JSONSerialization.jsonObject(with: data)
        as? [String: Any],
      let vpnOptions = object["vpnOptions"] as? [String: Any]
    {
      pendingVpnOptions = vpnOptions
    }
    return ""
  }

  // MARK: - On demand and App Group data

  /// A missing manager is created, except when clearing.
  private func setOnDemand(
    enabled: Bool,
    excludedSsids: [String],
    wifiAction: String,
    cellularAction: String,
    domainRules: [(domain: String, action: String)],
    userEdited: Bool,
    staleRetry: Int = 0,
    result: @escaping FlutterResult
  ) {
    if userEdited {
      onDemandSuspended = false
    }
    desiredOnDemand = TunnelOnDemandSetting(
      enabled: enabled,
      excludedSsids: excludedSsids,
      wifiAction: wifiAction,
      cellularAction: cellularAction,
      domainRules: domainRules.map {
        TunnelOnDemandDomainRule(domain: $0.domain, action: $0.action)
      }
    )
    TunnelControl.desiredOnDemand = desiredOnDemand
    withManagerLoaded { [weak self] in
      guard let self else {
        result(false)
        return
      }
      if manager == nil, !onDemandHasRules || !userEdited {
        // Startup sync never creates the configuration, or a first
        // launch arms restored rules and the system connects.
        result(true)
        return
      }
      let savedEvaluateNeedsProbe =
        manager.map(savedEvaluateNeedsProbe) ?? false
      let suspendedNeedsRefresh =
        onDemandSuspended
        && (manager.map(TunnelControl.hasConnectRule) ?? false
          || (!domainRules.isEmpty
            && !(manager.map(TunnelControl.hasEvaluateRule) ?? false))
          || (!domainRules.isEmpty
            && manager?.isOnDemandEnabled != true))
      let alreadyArmed =
        manager?.isEnabled == true
        && onDemandHasRules
        && ((manager?.isOnDemandEnabled == true
          && savedEvaluateNeedsProbe)
          || suspendedNeedsRefresh)
      if !userEdited, !tunnelIsActive, !alreadyArmed {
        // Startup sync must not save (and thereby enable) the
        // configuration while another VPN is active; the desired
        // rules apply on the next manual start.
        result(true)
        return
      }
      ensureManager(
        enable: userEdited,
        staleRetry: staleRetry,
        retry: { [weak self] next in
          self?.setOnDemand(
            enabled: enabled,
            excludedSsids: excludedSsids,
            wifiAction: wifiAction,
            cellularAction: cellularAction,
            domainRules: domainRules,
            userEdited: userEdited,
            staleRetry: next,
            result: result
          )
        },
        abandon: { [weak self] error in
          self?.logger.error(
            "setOnDemand save failed: \(error.localizedDescription, privacy: .public)"
          )
        }
      ) { manager in
        result(manager != nil)
      }
    }
  }

  /// First match wins, so the chain runs most specific first: an
  /// excluded SSID disconnects, then the interface rules, then domain
  /// evaluation, and only then the unconditional connect that the
  /// excluded SSIDs have always implied elsewhere. An evaluate rule
  /// matches every network the earlier rules let through, so with
  /// domain rules set those networks are governed per domain instead
  /// of connecting unconditionally; the fallback stays last for the
  /// networks evaluation does not claim.
  private func applyDesiredOnDemand(to manager: NETunnelProviderManager) {
    // Nil until Dart first syncs: leave the saved rules alone.
    guard let desiredOnDemand else {
      return
    }
    TunnelControl.applyOnDemand(to: manager, setting: desiredOnDemand)
  }

  /// Saved into the VPN configuration like on-demand; a running
  /// tunnel picks the options up on its next restart. With every
  /// option off and no manager yet there is nothing to save, so the
  /// first launch does not create a configuration (and prompt for
  /// VPN permission) just to store defaults.
  private func setTunnelOptions(
    includeAllNetworks: Bool,
    excludeLocalNetworks: Bool,
    excludeCellularServices: Bool,
    excludeApns: Bool,
    enforceRoutes: Bool,
    staleRetry: Int = 0,
    result: @escaping FlutterResult
  ) {
    desiredTunnelOptions = TunnelSystemOptions(
      includeAllNetworks: includeAllNetworks,
      excludeLocalNetworks: excludeLocalNetworks,
      excludeCellularServices: excludeCellularServices,
      excludeApns: excludeApns,
      enforceRoutes: enforceRoutes
    )
    TunnelControl.desiredTunnelOptions = desiredTunnelOptions
    withManagerLoaded { [weak self] in
      guard let self else {
        result(false)
        return
      }
      if manager == nil || !tunnelIsActive {
        // No saving until the tunnel is up or manually started, or
        // launching the app would enable this configuration and
        // stop another app's VPN. Options apply on manual start.
        result(true)
        return
      }
      ensureManager(
        staleRetry: staleRetry,
        retry: { [weak self] next in
          self?.setTunnelOptions(
            includeAllNetworks: includeAllNetworks,
            excludeLocalNetworks: excludeLocalNetworks,
            excludeCellularServices: excludeCellularServices,
            excludeApns: excludeApns,
            enforceRoutes: enforceRoutes,
            staleRetry: next,
            result: result
          )
        },
        abandon: { [weak self] error in
          self?.logger.error(
            "setTunnelOptions save failed: \(error.localizedDescription, privacy: .public)"
          )
        }
      ) { manager in
        result(manager != nil)
      }
    }
  }

  // MARK: - Disconnect notification

  /// The switch and texts are files in the App Group: the extension
  /// reads them in `stopTunnel` when this app may not be running.
  private func setDisconnectNotification(
    enabled: Bool,
    title: String,
    body: String,
    result: @escaping FlutterResult
  ) {
    let config: [String: Any] = [
      "enabled": enabled, "title": title, "body": body,
    ]
    guard
      let data = try? JSONSerialization.data(withJSONObject: config)
    else {
      result(false)
      return
    }
    do {
      try data.write(
        to: containerFile("disconnect_notification.json"),
        options: .atomic
      )
      result(true)
    } catch {
      logger.error(
        "setDisconnectNotification failed: \(error.localizedDescription, privacy: .public)"
      )
      result(false)
    }
  }

  /// The app-side half of the alert; the marker and identifier
  /// dedupe with the extension's `stopTunnel` alert.
  private func notifyUnexpectedDisconnect() {
    guard
      let data = try? Data(
        contentsOf: containerFile("disconnect_notification.json")
      ),
      let config = try? JSONSerialization.jsonObject(with: data)
        as? [String: Any],
      config["enabled"] as? Bool == true
    else {
      return
    }
    let marker = containerFile("last_disconnect_notification.txt")
    let now = Date().timeIntervalSince1970
    if let text = try? String(contentsOf: marker, encoding: .utf8),
      let last = Double(text.trimmingCharacters(in: .whitespacesAndNewlines)),
      now - last < 60
    {
      return
    }
    try? "\(now)".write(to: marker, atomically: true, encoding: .utf8)
    let content = UNMutableNotificationContent()
    content.title = config["title"] as? String ?? "Tunnel disconnected"
    content.body = config["body"] as? String ?? ""
    content.sound = .default
    UNUserNotificationCenter.current().add(
      UNNotificationRequest(
        identifier: "flclash.tunnelDisconnected",
        content: content,
        trigger: nil
      )
    ) { [weak self] error in
      if let error {
        self?.logger.error(
          "disconnect notification failed: \(error.localizedDescription, privacy: .public)"
        )
      }
    }
  }

  func userNotificationCenter(
    _ center: UNUserNotificationCenter,
    willPresent notification: UNNotification,
    withCompletionHandler completionHandler:
      @escaping (UNNotificationPresentationOptions) -> Void
  ) {
    if notification.request.identifier == "flclash.tunnelDisconnected" {
      completionHandler([.banner, .sound])
    } else {
      completionHandler([])
    }
  }

  /// Reset-all-data: keeps the folder and the live RPC files.
  private func clearAppGroupData(result: @escaping FlutterResult) {
    let root = containerURL()
    DispatchQueue.global(qos: .utility).async { [weak self] in
      let fileManager = FileManager.default
      var cleared = true
      for name in [
        "profiles", "scripts", "mitm", "providers", "temp", "usage", "tool-home",
        "GEOIP.metadb", "ASN.mmdb", "GEOSITE.dat",
        "shared_state.json", "apply_payload.json", "usage_recording.txt",
        "disconnect_notification.json",
        "last_disconnect_notification.txt",
      ] {
        let url = root.appendingPathComponent(name)
        guard fileManager.fileExists(atPath: url.path) else {
          continue
        }
        do {
          try fileManager.removeItem(at: url)
        } catch {
          cleared = false
          self?.logger.error(
            "clearAppGroupData could not remove \(name, privacy: .public): \(error.localizedDescription, privacy: .public)"
          )
        }
      }
      DispatchQueue.main.async {
        result(cleared)
      }
    }
  }

  // MARK: - Face ID lock and alternate icon

  /// Face ID with the device passcode as fallback. A device with no
  /// passcode cannot evaluate the policy, so the lock can neither be
  /// turned on nor trap the user outside.
  private func authenticate(reason: String?, result: @escaping FlutterResult) {
    let context = LAContext()
    var error: NSError?
    guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error)
    else {
      logger.error(
        "authenticate unavailable: \(error?.localizedDescription ?? "unknown", privacy: .public)"
      )
      result(false)
      return
    }
    context.evaluatePolicy(
      .deviceOwnerAuthentication,
      localizedReason: reason ?? "Unlock FlClash"
    ) { success, _ in
      DispatchQueue.main.async {
        result(success)
      }
    }
  }

  /// A nil name restores the primary icon. The system shows its own
  /// confirmation alert after a successful switch.
  private func setAlternateIcon(name: String?, result: @escaping FlutterResult) {
    guard UIApplication.shared.supportsAlternateIcons else {
      result(
        FlutterError(
          code: "unsupported",
          message: "This device does not support alternate icons",
          details: nil
        )
      )
      return
    }
    UIApplication.shared.setAlternateIconName(name) { error in
      DispatchQueue.main.async {
        if let error {
          result(
            FlutterError(
              code: "setAlternateIconFailed",
              message: error.localizedDescription,
              details: nil
            )
          )
        } else {
          result(true)
        }
      }
    }
  }

  // MARK: - MITM trust

  /// Whether the system trusts a leaf the Core signed: true only
  /// after the CA profile is installed and full trust is enabled in
  /// Settings. The CA itself is not passed as an anchor, or the
  /// evaluation would pass without the user's trust.
  private func mitmTrustCheck(leafPem: String?, caPem: String?, host: String?) -> Bool {
    guard let leafPem, let host,
      let leaf = certificate(fromPem: leafPem)
    else {
      return false
    }
    var trust: SecTrust?
    let policy = SecPolicyCreateSSL(true, host as CFString)
    guard SecTrustCreateWithCertificates([leaf] as CFArray, policy, &trust) == errSecSuccess,
      let trust
    else {
      return false
    }
    var error: CFError?
    return SecTrustEvaluateWithError(trust, &error)
  }

  private func certificate(fromPem pem: String) -> SecCertificate? {
    let body = pem
      .components(separatedBy: .newlines)
      .filter { !$0.isEmpty && !$0.hasPrefix("-----") }
      .joined()
    guard let der = Data(base64Encoded: body) else {
      return nil
    }
    return SecCertificateCreateWithData(nil, der as CFData)
  }

  /// Serves the CA profile on loopback for Safari to download;
  /// iOS has no direct install API and QuickLook only shows text.
  private func installMitmCertificate(
    pem: String?,
    name: String?,
    result: @escaping FlutterResult
  ) {
    func fail(_ message: String) {
      logger.error("MITM certificate install failed: \(message, privacy: .public)")
      result(FlutterError(
        code: "mitm_install_failed",
        message: message,
        details: nil
      ))
    }
    guard let pem, let certificate = certificate(fromPem: pem) else {
      fail("invalid CA certificate")
      return
    }
    let displayName = "FlClash CA"
    // Fixed identifiers: reinstalling replaces the same profile.
    let profile: [String: Any] = [
      "PayloadContent": [
        [
          "PayloadCertificateFileName": "FlClash-CA.crt",
          "PayloadContent": SecCertificateCopyData(certificate) as Data,
          "PayloadDisplayName": displayName,
          "PayloadIdentifier": "love.muyu.flclash.mitm-ca.root",
          "PayloadType": "com.apple.security.root",
          "PayloadUUID": "5E8B1F2A-7C4D-4A9E-9B31-2D6F0A8C4E57",
          "PayloadVersion": 1,
        ] as [String: Any]
      ],
      "PayloadDescription": "FlClash MITM CA",
      "PayloadDisplayName": displayName,
      "PayloadIdentifier": "love.muyu.flclash.mitm-ca",
      "PayloadOrganization": "FlClash",
      "PayloadRemovalDisallowed": false,
      "PayloadType": "Configuration",
      "PayloadUUID": "9A41C7D3-2E6B-4F08-A5D9-7B3E1C6F8A02",
      "PayloadVersion": 1,
    ]
    let url = FileManager.default.temporaryDirectory
      .appendingPathComponent("FlClash-CA.mobileconfig")
    let data: Data
    do {
      data = try PropertyListSerialization.data(
        fromPropertyList: profile,
        format: .xml,
        options: 0
      )
      try data.write(to: url, options: .atomic)
    } catch {
      fail("could not write profile: \(error.localizedDescription)")
      return
    }
    serveProfile(data: data, fileURL: url, fail: fail, result: result)
  }

  private func serveProfile(
    data: Data,
    fileURL: URL,
    fail: @escaping (String) -> Void,
    result: @escaping FlutterResult
  ) {
    stopProfileServer()
    var answered = false
    func answer(_ value: Bool) {
      guard !answered else { return }
      answered = true
      result(value)
    }
    func fallback() {
      stopProfileServer()
      presentProfileShare(fileURL: fileURL, fail: fail) {
        answer(true)
      }
    }
    let token = UUID().uuidString.lowercased()
    let parameters = NWParameters.tcp
    parameters.requiredLocalEndpoint = .hostPort(
      host: NWEndpoint.Host("127.0.0.1"),
      port: .any
    )
    parameters.allowLocalEndpointReuse = true
    let listener: NWListener
    do {
      listener = try NWListener(using: parameters)
    } catch {
      logger.error(
        "Profile server failed: \(error.localizedDescription, privacy: .public)"
      )
      fallback()
      return
    }
    profileListener = listener
    profileBackgroundTask = UIApplication.shared.beginBackgroundTask(
      withName: "mitm-profile-download"
    ) { [weak self] in
      self?.stopProfileServer()
    }
    listener.newConnectionHandler = { [weak self] connection in
      self?.handleProfileConnection(
        connection,
        profile: data,
        token: token
      )
    }
    listener.stateUpdateHandler = { [weak self] state in
      guard let self, self.profileListener === listener else { return }
      switch state {
      case .ready:
        guard let port = listener.port,
          let url = URL(
            string:
              "http://127.0.0.1:\(port.rawValue)/\(token)/FlClash-CA.mobileconfig"
          )
        else {
          fallback()
          return
        }
        UIApplication.shared.open(url, options: [:]) { opened in
          if opened {
            answer(true)
          } else {
            fallback()
          }
        }
      case .failed(let error):
        logger.error(
          "Profile server failed: \(error.localizedDescription, privacy: .public)"
        )
        if !answered {
          fallback()
        }
      default:
        break
      }
    }
    listener.start(queue: .main)
    scheduleProfileShutdown(after: 180)
  }

  private func handleProfileConnection(
    _ connection: NWConnection,
    profile: Data,
    token: String
  ) {
    connection.start(queue: .main)
    readProfileRequest(connection, profile: profile, token: token)
  }

  private func readProfileRequest(
    _ connection: NWConnection,
    profile: Data,
    token: String,
    accumulated: Data = Data()
  ) {
    connection.receive(
      minimumIncompleteLength: 1,
      maximumLength: 16384
    ) { [weak self] chunk, _, isComplete, _ in
      guard let self else {
        connection.cancel()
        return
      }
      var request = accumulated
      if let chunk {
        request.append(chunk)
      }
      let text = String(decoding: request, as: UTF8.self)
      if !text.contains("\r\n\r\n"), !isComplete, request.count < 16384 {
        self.readProfileRequest(
          connection,
          profile: profile,
          token: token,
          accumulated: request
        )
        return
      }
      let path = text.split(separator: " ").dropFirst().first ?? ""
      guard path == "/\(token)/FlClash-CA.mobileconfig" else {
        let response = Data(
          "HTTP/1.1 404 Not Found\r\nContent-Length: 0\r\nConnection: close\r\n\r\n"
            .utf8
        )
        connection.send(
          content: response,
          completion: .contentProcessed { _ in connection.cancel() }
        )
        return
      }
      var response = Data(
        (
          "HTTP/1.1 200 OK\r\n"
            + "Content-Type: application/x-apple-aspen-config\r\n"
            + "Content-Disposition: attachment; "
            + "filename=\"FlClash-CA.mobileconfig\"\r\n"
            + "Content-Length: \(profile.count)\r\n"
            + "Cache-Control: no-store\r\n"
            + "Connection: close\r\n\r\n"
        ).utf8
      )
      response.append(profile)
      connection.send(
        content: response,
        completion: .contentProcessed { _ in connection.cancel() }
      )
      // Safari may fetch again; stay up briefly, then close.
      self.scheduleProfileShutdown(after: 10)
    }
  }

  private func scheduleProfileShutdown(after seconds: TimeInterval) {
    profileShutdown?.cancel()
    let work = DispatchWorkItem { [weak self] in
      self?.stopProfileServer()
    }
    profileShutdown = work
    DispatchQueue.main.asyncAfter(
      deadline: .now() + seconds,
      execute: work
    )
  }

  private func stopProfileServer() {
    profileShutdown?.cancel()
    profileShutdown = nil
    profileListener?.cancel()
    profileListener = nil
    if profileBackgroundTask != .invalid {
      UIApplication.shared.endBackgroundTask(profileBackgroundTask)
      profileBackgroundTask = .invalid
    }
  }

  private func presentProfileShare(
    fileURL: URL,
    fail: @escaping (String) -> Void,
    presented: @escaping () -> Void
  ) {
    guard let presenter = Self.topViewController() else {
      fail("no view controller to present from")
      return
    }
    let sheet = UIActivityViewController(
      activityItems: [fileURL],
      applicationActivities: nil
    )
    sheet.popoverPresentationController?.sourceView = presenter.view
    sheet.popoverPresentationController?.sourceRect = CGRect(
      x: presenter.view.bounds.midX,
      y: presenter.view.bounds.midY,
      width: 0,
      height: 0
    )
    presenter.present(sheet, animated: true) {
      presented()
    }
  }

  /// System share sheet for a downloaded update package: SideKite,
  /// Files or AirDrop installs it from there, the app cannot itself.
  private func shareFile(path: String?, result: @escaping FlutterResult) {
    guard let path, FileManager.default.fileExists(atPath: path) else {
      result(FlutterError(
        code: "share_failed", message: "file not found", details: nil
      ))
      return
    }
    guard let presenter = Self.topViewController() else {
      result(FlutterError(
        code: "share_failed", message: "no view controller", details: nil
      ))
      return
    }
    let sheet = UIActivityViewController(
      activityItems: [URL(fileURLWithPath: path)],
      applicationActivities: nil
    )
    // iPad presents the sheet as a popover and needs an anchor.
    sheet.popoverPresentationController?.sourceView = presenter.view
    sheet.popoverPresentationController?.sourceRect = CGRect(
      x: presenter.view.bounds.midX,
      y: presenter.view.bounds.midY,
      width: 0,
      height: 0
    )
    presenter.present(sheet, animated: true) {
      result(true)
    }
  }

  private static func topViewController() -> UIViewController? {
    let root = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first { $0.isKeyWindow }?
      .rootViewController
    var top = root
    while let presented = top?.presentedViewController {
      top = presented
    }
    return top
  }

  // MARK: - Usage spool

  private func usageDirectory() -> URL {
    let directory = containerURL()
      .appendingPathComponent("usage", isDirectory: true)
    try? FileManager.default.createDirectory(
      at: directory,
      withIntermediateDirectories: true
    )
    return directory
  }

  private func usageFileName(_ raw: String?) -> String? {
    guard let raw else {
      return nil
    }
    let name = (raw as NSString).lastPathComponent
    return name.isEmpty ? nil : name
  }

  private func listUsage() -> [String] {
    let names =
      (try? FileManager.default.contentsOfDirectory(
        atPath: usageDirectory().path
      )) ?? []
    return names.sorted()
  }

  private func readUsage(_ raw: String?) -> String {
    guard let name = usageFileName(raw) else {
      return ""
    }
    return
      (try? String(
        contentsOf: usageDirectory().appendingPathComponent(name),
        encoding: .utf8
      )) ?? ""
  }

  // MARK: - Tunnel manager

  private var tunnelIsActive: Bool {
    switch manager?.connection.status {
    case .connected, .connecting, .reasserting:
      return true
    default:
      return false
    }
  }

  private func withManagerLoaded(_ body: @escaping () -> Void) {
    if managerLoaded {
      body()
    } else {
      loadManager { _ in body() }
    }
  }

  private func loadManager(
    completion: ((NETunnelProviderManager?) -> Void)? = nil
  ) {
    NETunnelProviderManager.loadAllFromPreferences { [weak self] managers, error in
      DispatchQueue.main.async {
        guard let self else {
          completion?(nil)
          return
        }
        if let error {
          self.logger.error(
            "loadAllFromPreferences failed: \(error.localizedDescription, privacy: .public)"
          )
        }
        let found = (managers ?? []).first { manager in
          (manager.protocolConfiguration as? NETunnelProviderProtocol)?
            .providerBundleIdentifier == self.extensionBundleIdentifier
        }
        if let found {
          self.adopt(manager: found)
          self.disarmSuspendedOnDemandIfNeeded()
        }
        self.managerLoaded = true
        self.refreshFromManager()
        completion?(self.manager)
      }
    }
  }

  private func adopt(manager: NETunnelProviderManager) {
    // loadFromPreferences can swap the connection object.
    if let statusObserver {
      NotificationCenter.default.removeObserver(statusObserver)
    }
    self.manager = manager
    statusObserver = NotificationCenter.default.addObserver(
      forName: .NEVPNStatusDidChange,
      object: manager.connection,
      queue: .main
    ) { [weak self] _ in
      self?.refreshFromManager()
    }
  }


  private func disarmSuspendedOnDemandIfNeeded() {
    guard onDemandSuspended, let manager else {
      return
    }
    switch manager.connection.status {
    case .disconnected, .invalid, .disconnecting:
      break
    default:
      return
    }
    let desired = desiredOnDemand ?? TunnelControl.desiredOnDemand
    let domainWanted =
      desired?.hasRules == true
      && desired?.domainRules.isEmpty == false
    let needsRewrite =
      TunnelControl.hasConnectRule(manager)
      || savedEvaluateNeedsProbe(manager)
      || (domainWanted && !TunnelControl.hasEvaluateRule(manager))
      || (domainWanted && !manager.isOnDemandEnabled)
    guard needsRewrite else {
      return
    }
    if let desired {
      TunnelControl.applyOnDemand(to: manager, setting: desired)
    } else {
      let kept = (manager.onDemandRules ?? []).filter {
        !($0 is NEOnDemandRuleConnect)
      }
      manager.onDemandRules = kept.isEmpty ? nil : kept
      manager.isOnDemandEnabled = !kept.isEmpty
    }
    // Keep isEnabled as loaded: disabling deselects this VPN in
    // system Settings, so the Control Center switch then targets
    // another configuration and cannot start this tunnel again.
    manager.saveToPreferences { [weak self] error in
      DispatchQueue.main.async {
        guard let self else {
          return
        }
        if let error {
          self.logger.error(
            "suspending on-demand failed: \(error.localizedDescription, privacy: .public)"
          )
          return
        }
        if !self.onDemandSuspended, self.desiredOnDemand != nil {
          self.rearmOnDemand()
        }
      }
    }
  }

  private func savedEvaluateNeedsProbe(
    _ manager: NETunnelProviderManager
  ) -> Bool {
    guard let rules = manager.onDemandRules else {
      return false
    }
    for rule in rules {
      guard
        let evaluate = rule as? NEOnDemandRuleEvaluateConnection,
        let connectionRules = evaluate.connectionRules
      else {
        continue
      }
      for connectionRule in connectionRules {
        guard
          connectionRule.action == .connectIfNeeded,
          connectionRule.probeURL == nil
        else {
          continue
        }
        let domains: [String] = connectionRule.matchDomains
        for domain in domains where !domain.contains("*") {
          return true
        }
      }
    }
    return false
  }

  private static func isRetryablePreferenceError(_ error: Error) -> Bool {
    TunnelControl.isRetryablePreferenceError(error)
  }

  /// On a stale configuration the caller re-runs via `retry`
  /// and this completion never fires.
  private func ensureManager(
    enable: Bool = false,
    staleRetry: Int = 0,
    retry: @escaping (Int) -> Void,
    abandon: @escaping (Error) -> Void,
    completion: @escaping (NETunnelProviderManager?) -> Void
  ) {
    let configure: (NETunnelProviderManager) -> Void = { [weak self] manager in
      guard let self else {
        completion(nil)
        return
      }
      TunnelControl.configure(
        manager,
        token: ensureToken(),
        onDemandSetting: desiredOnDemand,
        applyOnDemandSetting: desiredOnDemand != nil || onDemandSuspended,
        tunnelOptions: desiredTunnelOptions,
        enable: enable
      )
      manager.saveToPreferences { [weak self] error in
        DispatchQueue.main.async {
          guard let self else {
            completion(nil)
            return
          }
          if let error {
            self.retryAfterStale(
              staleRetry: staleRetry, error: error, retry: retry
            ) { error in
              abandon(error)
              completion(nil)
            }
            return
          }
          manager.loadFromPreferences { [weak self] error in
            DispatchQueue.main.async {
              guard let self else {
                completion(nil)
                return
              }
              if let error {
                self.retryAfterStale(
                  staleRetry: staleRetry, error: error, retry: retry
                ) { error in
                  abandon(error)
                  completion(nil)
                }
                return
              }
              if manager.connection.status == .invalid {
                // A just-created configuration can reload invalid
                // on its saving instance; load a fresh one.
                self.manager = nil
                self.managerLoaded = false
                self.loadManager { [weak self] loaded in
                  if loaded == nil {
                    self?.adopt(manager: manager)
                  }
                  completion(loaded ?? manager)
                }
                return
              }
              self.adopt(manager: manager)
              completion(manager)
            }
          }
        }
      }
    }
    if let manager {
      configure(manager)
    } else {
      loadManager { [weak self] loaded in
        guard let self else {
          completion(nil)
          return
        }
        configure(loaded ?? NETunnelProviderManager())
      }
    }
  }

  private func retryAfterStale(
    staleRetry: Int,
    error: Error,
    retry: @escaping (Int) -> Void,
    abandon: (Error) -> Void
  ) {
    guard Self.isRetryablePreferenceError(error), staleRetry < 3 else {
      abandon(error)
      return
    }
    logger.error(
      "stale VPN configuration, reloading manager (retry \(staleRetry + 1))"
    )
    startInFlight = false
    manager = nil
    managerLoaded = false
    // Just-created configurations stay invalid briefly.
    let delay = 0.6 * Double(1 << staleRetry)
    DispatchQueue.main.asyncAfter(deadline: .now() + delay) { [weak self] in
      guard let self else {
        return
      }
      self.loadManager { _ in
        retry(staleRetry + 1)
      }
    }
  }

  private func startTunnel(
    revision: Int?,
    retry: Int = 0,
    staleRetry: Int = 0,
    autoRetry: Int = 0
  ) {
    if retry == 0, staleRetry == 0 {
      startAutoRetries = autoRetry
      startSawConnecting = false
      if autoRetry == 0 {
        startRetrySerial += 1
      }
    }
    owner = revision ?? owner
    wanted = true
    paused = false
    settled = runGeneration != nil
    startPending = true
    stopRequested = false
    onDemandSuspended = false
    clearFailure()
    publish()
    if startInFlight {
      // claim/restore/start can all ask for the tunnel in the same
      // run; concurrent saves invalidate each other's manager and
      // startVPNTunnel then throws "configuration is stale".
      return
    }
    if let status = manager?.connection.status,
      status == .connected || status == .connecting
    {
      // Already up (or on its way): the extension is listening with
      // the existing token, so do not rotate it under the core.
      startIssued = true
      if status == .connecting {
        armStartGrace()
      }
      _ = ensureToken()
      refreshFromManager()
      return
    }
    if manager?.connection.status == .disconnecting, retry < 10 {
      DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) { [weak self] in
        self?.startTunnel(
          revision: revision, retry: retry + 1, staleRetry: staleRetry,
          autoRetry: self?.startAutoRetries ?? 0
        )
      }
      return
    }
    startInFlight = true
    let token = regenerateToken()
    ensureManager(
      enable: true,
      staleRetry: staleRetry,
      retry: { [weak self] next in
        self?.startTunnel(
          revision: revision, staleRetry: next,
          autoRetry: self?.startAutoRetries ?? 0
        )
      },
      abandon: { [weak self] error in
        self?.startInFlight = false
        self?.failStart(revision: revision, error: error)
      }
    ) { [weak self] manager in
      guard let self, let manager else {
        return
      }
      guard
        let session = manager.connection as? NETunnelProviderSession
      else {
        self.startInFlight = false
        self.failStart(
          revision: revision,
          message: "VPN session is not a tunnel provider session"
        )
        return
      }
      do {
        try session.startVPNTunnel(options: [
          "token": token as NSObject,
          "socket": "core.sock" as NSObject,
        ])
        self.startInFlight = false
        self.startIssued = true
        self.armStartGrace()
        self.refreshFromManager()
      } catch {
        self.startInFlight = false
        self.retryAfterStale(
          staleRetry: staleRetry,
          error: error,
          retry: { [weak self] next in
            self?.startTunnel(
              revision: revision, staleRetry: next,
              autoRetry: self?.startAutoRetries ?? 0
            )
          }
        ) { [weak self] error in
          self?.failStart(revision: revision, error: error)
        }
      }
    }
  }

  private func scheduleStartAutoRetry() {
    startIssued = false
    startSawConnecting = false
    clearStartGrace()
    startRetrySerial += 1
    let serial = startRetrySerial
    let next = startAutoRetries + 1
    logger.error(
      "start dropped before connecting, auto-retry \(next)"
    )
    publish()
    DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
      guard let self, serial == self.startRetrySerial, self.wanted,
        !self.stopRequested, !self.onDemandSuspended,
        self.manager?.connection.status == .disconnected
          || self.manager?.connection.status == .invalid
      else {
        return
      }
      self.startTunnel(revision: self.owner, autoRetry: next)
    }
  }

  private func stopTunnel() {
    stopRequested = true
    startRetrySerial += 1
    startSawConnecting = false
    startPending = false
    startIssued = false
    startInFlight = false
    clearStartGrace()
    wanted = false
    paused = false
    owner = nil
    clearRun()
    let status = manager?.connection.status
    settled = status == nil || status == .disconnected || status == .invalid
    publish()
    TunnelControl.cachedIsOn = false
    TunnelControl.reloadControls()
    disableOnDemandThenStop()
  }

  /// A manual stop wins over on-demand: the connect rule would
  /// otherwise restart the tunnel the moment it drops, so the rules
  /// are disarmed and saved before stopping. The configuration stays
  /// enabled (selected), or the system Control Center switch would
  /// target another VPN. The next manual start re-arms the rules in
  /// `ensureManager`.
  private func disableOnDemandThenStop(staleRetry: Int = 0) {
    onDemandSuspended = true
    guard let manager else {
      return
    }
    let desired = desiredOnDemand ?? TunnelControl.desiredOnDemand
    guard TunnelControl.hasConnectRule(manager)
      || (desired?.hasRules == true
        && desired?.domainRules.isEmpty == false
        && !TunnelControl.hasEvaluateRule(manager))
    else {
      manager.connection.stopVPNTunnel()
      return
    }
    if let desired {
      TunnelControl.applyOnDemand(to: manager, setting: desired)
    } else {
      let kept = (manager.onDemandRules ?? []).filter {
        !($0 is NEOnDemandRuleConnect)
      }
      manager.onDemandRules = kept.isEmpty ? nil : kept
      manager.isOnDemandEnabled = !kept.isEmpty
    }
    manager.saveToPreferences { [weak self] error in
      DispatchQueue.main.async {
        guard let self else {
          return
        }
        if let error {
          if Self.isRetryablePreferenceError(error), staleRetry < 3 {
            self.manager = nil
            self.managerLoaded = false
            self.loadManager { _ in
              if self.stopRequested {
                self.disableOnDemandThenStop(staleRetry: staleRetry + 1)
              }
            }
            return
          }
          self.logger.error(
            "suspending on-demand failed: \(error.localizedDescription, privacy: .public)"
          )
          if self.stopRequested, let manager = self.manager,
            manager.isEnabled
          {
            manager.isEnabled = false
            manager.saveToPreferences { [weak self] _ in
              DispatchQueue.main.async {
                guard let self, self.stopRequested else {
                  return
                }
                self.manager?.connection.stopVPNTunnel()
              }
            }
            return
          }
        }
        guard self.stopRequested else {
          // Started again while saving: put the rules back.
          self.rearmOnDemand()
          return
        }
        self.manager?.connection.stopVPNTunnel()
      }
    }
  }

  private func rearmOnDemand() {
    guard let manager else {
      return
    }
    applyDesiredOnDemand(to: manager)
    manager.saveToPreferences { [weak self] error in
      if let error {
        self?.logger.error(
          "re-arming on-demand failed: \(error.localizedDescription, privacy: .public)"
        )
      }
    }
  }

  private func armStartGrace() {
    if let startGraceDeadline, startGraceDeadline > Date() {
      return
    }
    startGraceSerial += 1
    let serial = startGraceSerial
    startGraceDeadline = Date().addingTimeInterval(15)
    DispatchQueue.main.asyncAfter(deadline: .now() + 15) { [weak self] in
      self?.expireStartGrace(serial: serial)
    }
  }

  private func clearStartGrace() {
    startGraceSerial += 1
    startGraceDeadline = nil
    pendingStartFailure = nil
  }

  private var startGraceActive: Bool {
    guard let startGraceDeadline else {
      return false
    }
    return startGraceDeadline > Date()
  }

  private func expireStartGrace(serial: Int) {
    guard serial == startGraceSerial, wanted, !stopRequested, !paused,
      runGeneration == nil
    else {
      return
    }
    if startInFlight {
      DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
        self?.expireStartGrace(serial: serial)
      }
      return
    }
    switch manager?.connection.status {
    case .connected:
      refreshFromManager()
    case .connecting, .reasserting:
      DispatchQueue.main.asyncAfter(deadline: .now() + 5) { [weak self] in
        self?.expireStartGrace(serial: serial)
      }
    default:
      if onDemandHasRules, !onDemandSuspended,
        manager?.isOnDemandEnabled == false
      {
        onDemandSuspended = true
        clearStartGrace()
        clearFailure()
        wanted = false
        paused = false
        settled = true
        startPending = false
        startIssued = false
        startInFlight = false
        owner = nil
        publish()
        return
      }
      if onDemandHasRules, !onDemandSuspended {
        // On-demand rules keep the tunnel down here (e.g. excluded
        // Wi-Fi): paused, not a start failure.
        clearStartGrace()
        clearFailure()
        wanted = true
        paused = true
        settled = true
        startPending = false
        startIssued = false
        startInFlight = false
        publish()
        return
      }
      if pendingStartFailure == nil, startAutoRetries < 2,
        !onDemandSuspended
      {
        // No recorded error: retry, do not fail.
        scheduleStartAutoRetry()
        return
      }
      let pending = pendingStartFailure
      clearStartGrace()
      failure = "service"
      failureMessage = pending?.message ?? "VPN tunnel disconnected"
      failedOperation = pending?.revision ?? owner
      wanted = false
      paused = false
      settled = true
      startPending = false
      startIssued = false
      startInFlight = false
      owner = nil
      clearRun()
      publish()
    }
  }

  private func failStart(revision: Int?, error: Error) {
    failStart(revision: revision, message: error.localizedDescription)
  }

  private func failStart(revision: Int?, message: String) {
    if manager?.connection.status == .connected {
      clearStartGrace()
      clearFailure()
      refreshFromManager()
      return
    }
    let status = manager?.connection.status
    let onDemandArmed =
      onDemandHasRules && !onDemandSuspended
      && manager?.isOnDemandEnabled != false
    if status == .connecting || status == .reasserting || onDemandArmed {
      logger.error(
        "start attempt failed, waiting out grace: \(message, privacy: .public)"
      )
      pendingStartFailure = (revision, message)
      wanted = true
      paused = false
      settled = false
      startPending = true
      startIssued = true
      startInFlight = false
      armStartGrace()
      publish()
      return
    }
    logger.error("start failed: \(message, privacy: .public)")
    clearStartGrace()
    failure = "service"
    failureMessage = message
    failedOperation = revision ?? owner
    wanted = false
    paused = false
    settled = true
    startPending = false
    startIssued = false
    startInFlight = false
    clearRun()
    publish()
  }

  private func clearFailure() {
    failure = nil
    failureMessage = nil
    failedOperation = nil
  }

  private func clearRun() {
    runGeneration = nil
    runSerial = nil
    runStartedAtMs = nil
    actualOptions = nil
  }

  /// Folds the NE connection status into the observation state and
  /// publishes. The invariants Dart checks (run and actual together,
  /// paused implies wanted, settled+wanted implies a run) are kept by
  /// construction here and re-checked in `snapshot()`.
  private func refreshFromManager() {
    guard let manager else {
      publish()
      return
    }
    disarmSuspendedOnDemandIfNeeded()
    if manager.connection.status != lastStatusForControls {
      lastStatusForControls = manager.connection.status
      TunnelControl.cachedIsOn = TunnelControl.isOn(
        manager.connection.status
      ) && !stopRequested
      TunnelControl.reloadControls()
    }
    if onDemandSuspended, !stopRequested {
      switch manager.connection.status {
      case .connected, .connecting, .reasserting:
        let stopAt = TunnelControl.onDemandSuspendedAt
        if suspendedFreshCheckAt != stopAt {
          suspendedFreshCheckAt = stopAt
          loadManager()
          return
        }
        // Up while suspended: domain pull, unless a connect survived.
        if TunnelControl.hasConnectRule(manager) {
          wanted = false
          paused = false
          settled = false
          owner = nil
          clearRun()
          clearStartGrace()
          clearFailure()
          stopRequested = true
          publish()
          disableOnDemandThenStop()
          return
        }
        onDemandSuspended = false
        suspendedFreshCheckAt = nil
        if desiredOnDemand != nil {
          rearmOnDemand()
        }
      default:
        break
      }
    }
    switch manager.connection.status {
    case .connected:
      if stopRequested {
        // Still up only because the stop is in flight.
        wanted = false
        settled = false
        break
      }
      startPending = false
      startIssued = false
      startSawConnecting = false
      startAutoRetries = 0
      stopRequested = false
      paused = false
      disconnectedFreshChecked = false
      droppedEstablishedRun = false
      unexpectedRestarts = 0
      wanted = true
      settled = true
      try? FileManager.default.removeItem(
        at: containerFile("last_disconnect_notification.txt")
      )
      clearStartGrace()
      clearFailure()
      if runGeneration == nil {
        runCounter += 1
        runGeneration = runCounter
        runSerial = runCounter
        let startedAt = manager.connection.connectedDate ?? Date()
        runStartedAtMs = Int(startedAt.timeIntervalSince1970 * 1000)
        actualOptions =
          pendingVpnOptions ?? readSyncedVpnOptions() ?? Self.defaultVpnOptions
      }
    case .connecting, .reasserting:
      wanted = !stopRequested
      paused = false
      disconnectedFreshChecked = false
      settled = false
      if wanted, startPending {
        startSawConnecting = true
        armStartGrace()
      }
    case .disconnecting:
      settled = false
      if runGeneration != nil {
        droppedEstablishedRun = true
      }
      clearRun()
    case .disconnected, .invalid:
      let wasRunning = runGeneration != nil || droppedEstablishedRun
      droppedEstablishedRun = false
      clearRun()
      if onDemandSuspended {
        wanted = false
        paused = false
        settled = true
        startPending = false
        startIssued = false
        stopRequested = false
        owner = nil
        clearStartGrace()
        clearFailure()
        publish()
        return
      }
      if wanted, !stopRequested, wasRunning, !onDemandHasRules,
        unexpectedRestarts < 3, lastStopWasNetworkDrop()
      {
        // Wi-Fi/cellular switch dropped the tunnel and no on-demand
        // rule will bring it back: restart it ourselves.
        unexpectedRestarts += 1
        wanted = true
        paused = false
        settled = false
        startPending = true
        startIssued = false
        clearFailure()
        publish()
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) { [weak self] in
          guard let self, self.wanted, !self.stopRequested,
            !self.onDemandSuspended,
            self.manager?.connection.status == .disconnected
              || self.manager?.connection.status == .invalid
          else {
            return
          }
          self.startTunnel(revision: self.owner)
        }
        return
      }
      if !stopRequested, !startPending,
        manager.onDemandRules?.isEmpty == false,
        !onDemandSuspended, !manager.isOnDemandEnabled
      {
        // An external stop disarmed on-demand without the marker:
        // closed, not paused. Saved rules are the evidence on a
        // cold launch, before Dart syncs the desired ones.
        onDemandSuspended = true
        wanted = false
        paused = false
        settled = true
        startPending = false
        startIssued = false
        owner = nil
        clearStartGrace()
        clearFailure()
        publish()
        return
      }
      if wanted, !stopRequested, !startPending, onDemandHasRules,
        !onDemandSuspended, !disconnectedFreshChecked
      {
        disconnectedFreshChecked = true
        loadManager()
        return
      }
      if wanted, !stopRequested, !startPending, onDemandHasRules,
        !onDemandSuspended
      {
        // Also when the tunnel never came up on this network.
        // An on-demand rule disconnected the tunnel: paused until a
        // network the rules connect on, or a manual start.
        paused = true
        settled = true
        startPending = false
        startIssued = false
        clearStartGrace()
        publish()
        return
      }
      if wanted, !stopRequested, !paused, !wasRunning, startIssued,
        startSawConnecting, startAutoRetries < 2, !onDemandHasRules
      {
        scheduleStartAutoRetry()
        return
      }
      if wanted, !stopRequested, !paused, !wasRunning, startIssued,
        startGraceActive
      {
        // Intermediate `disconnected`; expiry reports a real failure.
        wanted = true
        settled = false
        startPending = true
        publish()
        return
      }
      paused = false
      if startPending, !startIssued, !stopRequested, owner != nil {
        // Claimed but start not issued yet: still wanted, unsettled.
        wanted = true
        settled = false
      } else {
        if wanted, !stopRequested, wasRunning || startIssued {
          failure = startIssued && !wasRunning ? "service" : "tun"
          failureMessage = "VPN tunnel disconnected"
          failedOperation = owner
          if wasRunning {
            notifyUnexpectedDisconnect()
          }
        }
        wanted = false
        settled = true
        owner = nil
        startPending = false
        startIssued = false
        clearStartGrace()
      }
      // The stop landed; a later system start is a new intent.
      stopRequested = false
    @unknown default:
      break
    }
    publish()
  }

  /// The extension records why it stopped; only a fresh network or
  /// provider failure counts as a drop worth restarting. A user stop
  /// in system Settings must stay off.
  private func lastStopWasNetworkDrop() -> Bool {
    guard
      let text = try? String(
        contentsOf: containerFile("last_stop_reason.txt"),
        encoding: .utf8
      )
    else {
      return false
    }
    let parts = text.split(separator: " ")
    guard parts.count == 2, let raw = Int(parts[0]),
      let at = Double(parts[1]),
      Date().timeIntervalSince1970 - at < 30,
      let reason = NEProviderStopReason(rawValue: raw)
    else {
      return false
    }
    switch reason {
    case .connectionFailed, .providerFailed, .unrecoverableNetworkChange,
      .noNetworkAvailable:
      return true
    default:
      return false
    }
  }

  private func readSyncedVpnOptions() -> [String: Any]? {
    guard
      let data = try? Data(contentsOf: containerFile("shared_state.json")),
      let object = try? JSONSerialization.jsonObject(with: data)
        as? [String: Any]
    else {
      return nil
    }
    return object["vpnOptions"] as? [String: Any]
  }

  /// A complete VpnOptions JSON, for a run whose synced options are
  /// unavailable; Dart decodes `actual.options` unconditionally.
  private static var defaultVpnOptions: [String: Any] {
    [
      "enable": true,
      "port": 0,
      "ipv6": false,
      "dnsHijacking": false,
      "accessControlProps": [
        "enable": false,
        "mode": "rejectSelected",
        "acceptList": [String](),
        "rejectList": [String](),
        "sort": "none",
        "isFilterSystemApp": true,
        "isFilterNonInternetApp": true,
      ],
      "allowBypass": false,
      "systemProxy": false,
      "bypassDomain": [String](),
      "dnsMatchDomains": [String](),
      "routes": [String](),
      "mtu": 0,
      "congestionController": "",
    ]
  }

  // MARK: - Observation events

  func onListen(
    withArguments arguments: Any?,
    eventSink events: @escaping FlutterEventSink
  ) -> FlutterError? {
    if arguments as? String == "network" {
      networkSink = events
      startPathMonitor()
      return nil
    }
    let id = (arguments as? NSNumber)?.intValue ?? 0
    listeners[id] = events
    publish()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    if arguments as? String == "network" {
      networkSink = nil
      pathMonitor?.cancel()
      pathMonitor = nil
      return nil
    }
    if let id = (arguments as? NSNumber)?.intValue {
      listeners.removeValue(forKey: id)
    } else {
      listeners.removeAll()
    }
    return nil
  }

  // MARK: - Wi-Fi SSID and path changes

  /// Android's permission codes: 0 granted, 1 denied but askable,
  /// 2 permanently denied. Reading the SSID needs the location grant
  /// plus the wifi-info entitlement the Runner already carries.
  private func wifiSsidPermissionCode() -> Int {
    switch locationManager.authorizationStatus {
    case .authorizedWhenInUse, .authorizedAlways:
      return 0
    case .notDetermined:
      return 1
    default:
      return 2
    }
  }

  func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
    guard manager.authorizationStatus != .notDetermined,
      let result = locationResult
    else {
      return
    }
    locationResult = nil
    result(wifiSsidPermissionCode())
  }

  private func startPathMonitor() {
    guard pathMonitor == nil else {
      return
    }
    let monitor = NWPathMonitor()
    monitor.pathUpdateHandler = { [weak self] path in
      DispatchQueue.main.async { [weak self] in
        guard let self, let sink = self.networkSink else {
          return
        }
        let wifi = path.status == .satisfied
          && path.usesInterfaceType(.wifi)
        let vpn = self.manager?.connection.status == .connected
        // NWPathMonitor refires for the same path; each repeat used to
        // invalidate every probe. Only a real move goes out.
        let signature = [
          "\(path.status)", "\(wifi)", "\(vpn)",
          path.availableInterfaces.map { "\($0.name)/\($0.type)" }
            .joined(separator: ","),
          path.gateways.map { "\($0)" }.joined(separator: ","),
        ].joined(separator: "|")
        guard signature != self.lastPathSignature else {
          return
        }
        self.lastPathSignature = signature
        sink(["wifi": wifi, "vpn": vpn])
      }
    }
    monitor.start(queue: DispatchQueue.global(qos: .utility))
    pathMonitor = monitor
  }

  private func snapshot() -> [String: Any] {
    var settled = settled
    var paused = paused
    if paused, !wanted || runGeneration != nil || startPending {
      paused = false
    }
    if settled, wanted, !paused, runGeneration == nil {
      settled = false
    }
    let run: Any
    let actual: Any
    if let runGeneration, let runSerial, let runStartedAtMs {
      run = ["generation": runGeneration, "serial": runSerial]
      actual = [
        "options": actualOptions ?? Self.defaultVpnOptions,
        "startedAt": runStartedAtMs,
      ]
    } else {
      run = NSNull()
      actual = NSNull()
    }
    return [
      "seq": seq,
      "intent": intent,
      "wanted": wanted,
      "manualStop": onDemandSuspended,
      "paused": paused,
      "settled": settled,
      "owner": owner ?? NSNull(),
      "failure": failure ?? NSNull(),
      "failureMessage": failureMessage ?? NSNull(),
      "failedControl": NSNull(),
      "failedOperation": failedOperation ?? NSNull(),
      "run": run,
      "actual": actual,
    ]
  }

  private func publish() {
    seq += 1
    guard
      let data = try? JSONSerialization.data(withJSONObject: snapshot()),
      let json = String(data: data, encoding: .utf8)
    else {
      logger.error("observation snapshot could not be encoded")
      return
    }
    for (id, sink) in listeners {
      sink(["listener": id, "seen": intent, "snapshot": json])
    }
  }
}
