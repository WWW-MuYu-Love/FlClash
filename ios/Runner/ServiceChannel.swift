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
  UNUserNotificationCenterDelegate
{
  private static var instance: ServiceChannel?

  private let logger = Logger(
    subsystem: Bundle.main.bundleIdentifier ?? "love.muyu.flclash",
    category: "ServiceChannel"
  )
  private let methodChannel: FlutterMethodChannel
  private let eventChannel: FlutterEventChannel
  private let appChannel: FlutterMethodChannel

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
  private var pendingStartFailure: (revision: Int?, message: String)?
  private var stopRequested = false
  private var pendingVpnOptions: [String: Any]?
  private var profileListener: NWListener?
  private var profileShutdown: DispatchWorkItem?
  private var profileBackgroundTask: UIBackgroundTaskIdentifier = .invalid
  // Nil until Dart asks; starts then leave saved rules alone.
  // Interface actions are "off", "connect" or "disconnect"; domain
  // actions are "connectIfNeeded" or "neverConnect".
  private var desiredOnDemand: (
    enabled: Bool, excludedSsids: [String], wifiAction: String,
    cellularAction: String,
    domainRules: [(domain: String, action: String)]
  )?
  // Same for the system tunnel options (NEVPNProtocol).
  private var desiredTunnelOptions: (
    includeAllNetworks: Bool, excludeLocalNetworks: Bool,
    excludeCellularServices: Bool, excludeApns: Bool, enforceRoutes: Bool
  )?
  // A manual stop pauses on-demand until the next manual start or
  // list edit; persisted so a relaunch does not re-arm the rules.
  private var onDemandSuspended: Bool {
    get { UserDefaults.standard.bool(forKey: "onDemandSuspended") }
    set { UserDefaults.standard.set(newValue, forKey: "onDemandSuspended") }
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
  private var sessionId: Int?
  private var token: String?
  private var cachedContainerURL: URL?

  private var bundleIdentifier: String {
    Bundle.main.bundleIdentifier ?? "love.muyu.flclash"
  }

  private var extensionBundleIdentifier: String {
    "\(AppGroupResolver.appBundleIdentifier(bundleIdentifier)).NECore"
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
    UNUserNotificationCenter.current().delegate = self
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

  // MARK: - App Group container

  private func containerURL() -> URL {
    if let cachedContainerURL {
      return cachedContainerURL
    }
    let url: URL
    if let group = AppGroupResolver.resolveAppGroupDirectory(
      bundleIdentifier: bundleIdentifier
    ) {
      // The formal release layout: everything shared with the extension
      // lives in the FlClash folder inside the App Group container.
      url = group.appendingPathComponent("FlClash", isDirectory: true)
      try? FileManager.default.createDirectory(
        at: url,
        withIntermediateDirectories: true
      )
    } else {
      // No resolvable group (unsigned or mis-signed install): keep the
      // contract working against a private container. The extension
      // cannot see these files, so the tunnel cannot really start.
      logger.error("App Group container not found, using private fallback")
      let support = FileManager.default.urls(
        for: .applicationSupportDirectory,
        in: .userDomainMask
      ).first ?? FileManager.default.temporaryDirectory
      url = support.appendingPathComponent("FlClash", isDirectory: true)
      try? FileManager.default.createDirectory(
        at: url,
        withIntermediateDirectories: true
      )
    }
    cachedContainerURL = url
    return url
  }

  private func containerFile(_ name: String) -> URL {
    containerURL().appendingPathComponent(name)
  }

  // MARK: - Core token

  /// The token the extension's `concord_listen` accepts: 32 lowercase
  /// hex digits. A fresh one is generated for every tunnel start; the
  /// file copy lets a relaunched app reach a tunnel that outlived it.
  private func ensureToken() -> String {
    if let token {
      return token
    }
    if let saved = try? String(
      contentsOf: containerFile("core_token.txt"),
      encoding: .utf8
    ) {
      let trimmed = saved.trimmingCharacters(in: .whitespacesAndNewlines)
      if Self.isValidToken(trimmed) {
        token = trimmed
        return trimmed
      }
    }
    return regenerateToken()
  }

  @discardableResult
  private func regenerateToken() -> String {
    var bytes = [UInt8](repeating: 0, count: 16)
    let status = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
    let generated: String
    if status == errSecSuccess {
      generated = bytes.map { String(format: "%02x", $0) }.joined()
    } else {
      generated = UUID().uuidString
        .replacingOccurrences(of: "-", with: "")
        .lowercased()
    }
    token = generated
    try? generated.write(
      to: containerFile("core_token.txt"),
      atomically: true,
      encoding: .utf8
    )
    return generated
  }

  private static func isValidToken(_ token: String) -> Bool {
    token.count == 32
      && token.allSatisfy { character in
        character.isNumber || ("a"..."f").contains(character)
      }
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
        } else if autoRun {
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
        // First save waits on the authorization prompt; Dart
        // must not time the dial out on the user reading it.
        "starting": startInFlight || (startPending && !startIssued),
      ])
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
    desiredOnDemand = (
      enabled, excludedSsids, wifiAction, cellularAction, domainRules
    )
    withManagerLoaded { [weak self] in
      guard let self else {
        result(false)
        return
      }
      if manager == nil, !onDemandHasRules {
        result(true)
        return
      }
      ensureManager(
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
    guard let desiredOnDemand else {
      return
    }
    guard onDemandHasRules, !onDemandSuspended else {
      manager.isOnDemandEnabled = false
      manager.onDemandRules = nil
      return
    }
    var rules: [NEOnDemandRule] = []
    if !desiredOnDemand.excludedSsids.isEmpty {
      let disconnect = NEOnDemandRuleDisconnect()
      disconnect.interfaceTypeMatch = .wiFi
      disconnect.ssidMatch = desiredOnDemand.excludedSsids
      rules.append(disconnect)
    }
    if let rule = interfaceRule(
      action: desiredOnDemand.wifiAction, interfaceType: .wiFi
    ) {
      rules.append(rule)
    }
    if let rule = interfaceRule(
      action: desiredOnDemand.cellularAction, interfaceType: .cellular
    ) {
      rules.append(rule)
    }
    if !desiredOnDemand.domainRules.isEmpty {
      let evaluate = NEOnDemandRuleEvaluateConnection()
      // Never-connect first, so a narrower exception wins over a
      // broader connect-if-needed suffix.
      evaluate.connectionRules = ["neverConnect", "connectIfNeeded"]
        .compactMap { action -> NEEvaluateConnectionRule? in
          let domains = desiredOnDemand.domainRules
            .filter { $0.action == action }
            .map { $0.domain }
          guard !domains.isEmpty else {
            return nil
          }
          return NEEvaluateConnectionRule(
            matchDomains: domains,
            andAction: action == "neverConnect"
              ? .neverConnect : .connectIfNeeded
          )
        }
      rules.append(evaluate)
    }
    if !desiredOnDemand.excludedSsids.isEmpty {
      rules.append(NEOnDemandRuleConnect())
    }
    manager.onDemandRules = rules
    manager.isOnDemandEnabled = true
  }

  private func interfaceRule(
    action: String,
    interfaceType: NEOnDemandRuleInterfaceType
  ) -> NEOnDemandRule? {
    let rule: NEOnDemandRule
    switch action {
    case "connect":
      rule = NEOnDemandRuleConnect()
    case "disconnect":
      rule = NEOnDemandRuleDisconnect()
    default:
      return nil
    }
    rule.interfaceTypeMatch = interfaceType
    return rule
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
    desiredTunnelOptions = (
      includeAllNetworks, excludeLocalNetworks, excludeCellularServices,
      excludeApns, enforceRoutes
    )
    withManagerLoaded { [weak self] in
      guard let self else {
        result(false)
        return
      }
      let anyOn = includeAllNetworks || excludeLocalNetworks
        || excludeCellularServices || excludeApns || enforceRoutes
      if manager == nil, !anyOn {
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

  private func applyDesiredTunnelOptions(to proto: NETunnelProviderProtocol) {
    guard let options = desiredTunnelOptions else {
      return
    }
    proto.includeAllNetworks = options.includeAllNetworks
    if #available(iOS 14.2, *) {
      proto.excludeLocalNetworks = options.excludeLocalNetworks
      proto.enforceRoutes = options.enforceRoutes
    }
    if #available(iOS 16.4, *) {
      proto.excludeCellularServices = options.excludeCellularServices
      proto.excludeAPNs = options.excludeApns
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
        "profiles", "scripts", "mitm", "providers", "temp", "usage",
        "GEOIP.metadb", "ASN.mmdb", "GEOSITE.dat",
        "shared_state.json", "usage_recording.txt",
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
    let displayName = name?.isEmpty == false ? name! : "FlClash CA"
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
        }
        self.managerLoaded = true
        self.refreshFromManager()
        completion?(self.manager)
      }
    }
  }

  private func adopt(manager: NETunnelProviderManager) {
    if self.manager === manager {
      return
    }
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

  private static func isRetryablePreferenceError(_ error: Error) -> Bool {
    let error = error as NSError
    guard error.domain == NEVPNErrorDomain,
      let code = NEVPNError.Code(rawValue: error.code)
    else {
      return false
    }
    return code == .configurationStale || code == .configurationInvalid
  }

  /// On a stale configuration the caller re-runs via `retry`
  /// and this completion never fires.
  private func ensureManager(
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
      let proto =
        (manager.protocolConfiguration as? NETunnelProviderProtocol)
        ?? NETunnelProviderProtocol()
      proto.providerBundleIdentifier = extensionBundleIdentifier
      proto.serverAddress = "127.0.0.1"
      proto.providerConfiguration = [
        "token": ensureToken(),
        "socket": "core.sock",
      ]
      applyDesiredTunnelOptions(to: proto)
      manager.protocolConfiguration = proto
      manager.localizedDescription = "FlClash"
      manager.isEnabled = true
      applyDesiredOnDemand(to: manager)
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
    loadManager { _ in
      retry(staleRetry + 1)
    }
  }

  private func startTunnel(
    revision: Int?,
    retry: Int = 0,
    staleRetry: Int = 0
  ) {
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
          revision: revision, retry: retry + 1, staleRetry: staleRetry
        )
      }
      return
    }
    startInFlight = true
    let token = regenerateToken()
    ensureManager(
      staleRetry: staleRetry,
      retry: { [weak self] next in
        self?.startTunnel(revision: revision, staleRetry: next)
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
            self?.startTunnel(revision: revision, staleRetry: next)
          }
        ) { [weak self] error in
          self?.failStart(revision: revision, error: error)
        }
      }
    }
  }

  private func stopTunnel() {
    stopRequested = true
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
    disableOnDemandThenStop()
  }

  /// A manual stop wins over on-demand: the connect rule would
  /// otherwise restart the tunnel the moment it drops, so the rules
  /// are disarmed and saved before stopping. The next manual start
  /// re-arms them in `ensureManager`.
  private func disableOnDemandThenStop(staleRetry: Int = 0) {
    onDemandSuspended = true
    guard let manager else {
      return
    }
    guard manager.isOnDemandEnabled || manager.onDemandRules != nil else {
      manager.connection.stopVPNTunnel()
      return
    }
    manager.isOnDemandEnabled = false
    manager.onDemandRules = nil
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
            "disarming on-demand failed: \(error.localizedDescription, privacy: .public)"
          )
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
    let onDemandArmed = onDemandHasRules && !onDemandSuspended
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
      stopRequested = false
      droppedEstablishedRun = false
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
      settled = false
      if wanted, startPending {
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
      if wanted, !stopRequested, wasRunning, onDemandHasRules,
        !onDemandSuspended
      {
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
    let id = (arguments as? NSNumber)?.intValue ?? 0
    listeners[id] = events
    publish()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    if let id = (arguments as? NSNumber)?.intValue {
      listeners.removeValue(forKey: id)
    } else {
      listeners.removeAll()
    }
    return nil
  }

  private func snapshot() -> [String: Any] {
    var settled = settled
    var paused = paused
    if paused, !wanted {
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
