import Foundation
import NetworkExtension
import Security
import WidgetKit
import os

/// The desired on-demand rules, as Dart last synced them. Persisted in
/// the App Group so a cold Siri / Shortcuts / Control Center start can
/// re-arm exactly what a manual start in the app would.
struct TunnelOnDemandDomainRule: Equatable {
  var domain: String
  var action: String
}

struct TunnelOnDemandSetting: Equatable {
  var enabled: Bool
  var excludedSsids: [String]
  // Interface actions are "off", "connect" or "disconnect"; domain
  // actions are "connectIfNeeded" or "neverConnect".
  var wifiAction: String = "off"
  var cellularAction: String = "off"
  var domainRules: [TunnelOnDemandDomainRule] = []

  /// Any one rule kind arms on-demand on its own; the excluded SSIDs
  /// are no longer the only trigger.
  var hasRules: Bool {
    enabled
      && (!excludedSsids.isEmpty
        || wifiAction != "off"
        || cellularAction != "off"
        || !domainRules.isEmpty)
  }
}

/// The iOS system tunnel options (NEVPNProtocol), as Dart last synced
/// them; persisted for the same cold-start reason.
struct TunnelSystemOptions: Equatable {
  var includeAllNetworks: Bool
  var excludeLocalNetworks: Bool
  var excludeCellularServices: Bool
  var excludeApns: Bool
  var enforceRoutes: Bool
}

enum TunnelControlError: LocalizedError {
  case message(String)

  var errorDescription: String? {
    switch self {
    case .message(let text):
      return text
    }
  }
}

/// The native tunnel switch shared by the app, the Siri / Shortcuts
/// intents and the widget extension. It does not depend on the Flutter
/// engine: a cold intent drives NETunnelProviderManager directly, with
/// the same semantics as the in-app switch — a manual stop disarms the
/// on-demand rules and suspends them until the next manual start, and
/// a manual start re-arms the persisted rules and tunnel options.
/// When the app process already hosts ServiceChannel, `perform` routes
/// through its state machine instead, so Dart's observation stays true.
enum TunnelControl {
  enum Action {
    case start
    case stop
    case toggle
    case set(Bool)
  }

  /// Set by ServiceChannel in the app process; returns false when it
  /// cannot take the action and the direct NE path should run.
  static var inAppHandler:
    ((Action, @escaping (Result<Bool, Error>) -> Void) -> Bool)?

  static let controlKind = "love.muyu.flclash.widget.tunnel-control"

  static let suspendedChangedNotification =
    "love.muyu.flclash.onDemandSuspendedChanged"

  private static let logger = Logger(
    subsystem: "love.muyu.flclash",
    category: "TunnelControl"
  )

  static var appBundleIdentifier: String {
    AppGroupResolver.appBundleIdentifier(
      Bundle.main.bundleIdentifier ?? "love.muyu.flclash"
    )
  }

  static var extensionBundleIdentifier: String {
    "\(appBundleIdentifier).NECore"
  }

  // MARK: - App Group storage

  private static var groupDefaults: UserDefaults? {
    UserDefaults(
      suiteName: AppGroupResolver.resolveAppGroupIdentifier(
        bundleIdentifier: Bundle.main.bundleIdentifier
          ?? "love.muyu.flclash"
      )
    )
  }

  /// The shared container's FlClash folder, where the extension and
  /// the app already keep shared_state.json and the core token.
  static func containerURL() -> URL {
    let url: URL
    if let group = AppGroupResolver.resolveAppGroupDirectory(
      bundleIdentifier: Bundle.main.bundleIdentifier ?? "love.muyu.flclash"
    ) {
      url = group.appendingPathComponent("FlClash", isDirectory: true)
    } else {
      logger.error("App Group container not found, using private fallback")
      let support = FileManager.default.urls(
        for: .applicationSupportDirectory,
        in: .userDomainMask
      ).first ?? FileManager.default.temporaryDirectory
      url = support.appendingPathComponent("FlClash", isDirectory: true)
    }
    try? FileManager.default.createDirectory(
      at: url,
      withIntermediateDirectories: true
    )
    return url
  }

  static func containerFile(_ name: String) -> URL {
    containerURL().appendingPathComponent(name)
  }

  /// File-backed: another process reads a defaults write back stale.
  static var onDemandSuspended: Bool {
    get { suspendedFlag().suspended }
    set {
      let previous = suspendedFlag()
      let stamp = newValue ? Date().timeIntervalSince1970 : 0
      try? "\(newValue ? 1 : 0) \(stamp)".write(
        to: containerFile("manual_stop.txt"),
        atomically: true,
        encoding: .utf8
      )
      groupDefaults?.set(newValue, forKey: "onDemandSuspended")
      UserDefaults.standard.set(newValue, forKey: "onDemandSuspended")
      if previous.suspended != newValue {
        CFNotificationCenterPostNotification(
          CFNotificationCenterGetDarwinNotifyCenter(),
          CFNotificationName(suspendedChangedNotification as CFString),
          nil,
          nil,
          true
        )
      }
    }
  }

  static var onDemandSuspendedAt: Date? {
    suspendedFlag().at
  }

  private static func suspendedFlag() -> (suspended: Bool, at: Date?) {
    if let text = try? String(
      contentsOf: containerFile("manual_stop.txt"),
      encoding: .utf8
    ) {
      let parts = text.split(separator: " ")
      if parts.first == "1" {
        let at = parts.count > 1 ? Double(parts[1]) : nil
        return (true, at.map { Date(timeIntervalSince1970: $0) })
      }
      if parts.first == "0" {
        return (false, nil)
      }
    }
    let migrated =
      (groupDefaults?.bool(forKey: "onDemandSuspended") ?? false)
      || UserDefaults.standard.bool(forKey: "onDemandSuspended")
    return (migrated, nil)
  }

  static var desiredOnDemand: TunnelOnDemandSetting? {
    get {
      guard let defaults = groupDefaults,
        defaults.object(forKey: "desiredOnDemandEnabled") != nil
      else {
        return nil
      }
      let domainRules = (
        defaults.array(forKey: "desiredOnDemandDomainRules")
          as? [[String: String]] ?? []
      ).compactMap { rule -> TunnelOnDemandDomainRule? in
        guard let domain = rule["domain"], let action = rule["action"]
        else {
          return nil
        }
        return TunnelOnDemandDomainRule(domain: domain, action: action)
      }
      return TunnelOnDemandSetting(
        enabled: defaults.bool(forKey: "desiredOnDemandEnabled"),
        excludedSsids: defaults.stringArray(
          forKey: "desiredOnDemandExcludedSsids"
        ) ?? [],
        wifiAction: defaults.string(
          forKey: "desiredOnDemandWifiAction"
        ) ?? "off",
        cellularAction: defaults.string(
          forKey: "desiredOnDemandCellularAction"
        ) ?? "off",
        domainRules: domainRules
      )
    }
    set {
      guard let defaults = groupDefaults else {
        return
      }
      guard let newValue else {
        defaults.removeObject(forKey: "desiredOnDemandEnabled")
        defaults.removeObject(forKey: "desiredOnDemandExcludedSsids")
        defaults.removeObject(forKey: "desiredOnDemandWifiAction")
        defaults.removeObject(forKey: "desiredOnDemandCellularAction")
        defaults.removeObject(forKey: "desiredOnDemandDomainRules")
        return
      }
      defaults.set(newValue.enabled, forKey: "desiredOnDemandEnabled")
      defaults.set(
        newValue.excludedSsids,
        forKey: "desiredOnDemandExcludedSsids"
      )
      defaults.set(
        newValue.wifiAction,
        forKey: "desiredOnDemandWifiAction"
      )
      defaults.set(
        newValue.cellularAction,
        forKey: "desiredOnDemandCellularAction"
      )
      defaults.set(
        newValue.domainRules.map {
          ["domain": $0.domain, "action": $0.action]
        },
        forKey: "desiredOnDemandDomainRules"
      )
    }
  }

  static var desiredTunnelOptions: TunnelSystemOptions? {
    get {
      guard
        let stored = groupDefaults?.dictionary(
          forKey: "desiredTunnelOptions"
        )
      else {
        return nil
      }
      func flag(_ key: String) -> Bool {
        stored[key] as? Bool ?? false
      }
      return TunnelSystemOptions(
        includeAllNetworks: flag("includeAllNetworks"),
        excludeLocalNetworks: flag("excludeLocalNetworks"),
        excludeCellularServices: flag("excludeCellularServices"),
        excludeApns: flag("excludeApns"),
        enforceRoutes: flag("enforceRoutes")
      )
    }
    set {
      guard let defaults = groupDefaults else {
        return
      }
      guard let newValue else {
        defaults.removeObject(forKey: "desiredTunnelOptions")
        return
      }
      defaults.set(
        [
          "includeAllNetworks": newValue.includeAllNetworks,
          "excludeLocalNetworks": newValue.excludeLocalNetworks,
          "excludeCellularServices": newValue.excludeCellularServices,
          "excludeApns": newValue.excludeApns,
          "enforceRoutes": newValue.enforceRoutes,
        ],
        forKey: "desiredTunnelOptions"
      )
    }
  }

  /// Last known on/off, for the Control Center toggle when the NE
  /// configuration cannot be read from the extension process.
  static var cachedIsOn: Bool {
    get { groupDefaults?.bool(forKey: "tunnelCachedIsOn") ?? false }
    set { groupDefaults?.set(newValue, forKey: "tunnelCachedIsOn") }
  }

  // MARK: - Core token

  /// The token the extension's `concord_listen` accepts: 32 lowercase
  /// hex digits. A fresh one is generated for every tunnel start; the
  /// file copy lets a relaunched app reach a tunnel that outlived it,
  /// and lets the app notice a token an intent rotated under it.
  static func readToken() -> String? {
    guard
      let saved = try? String(
        contentsOf: containerFile("core_token.txt"),
        encoding: .utf8
      )
    else {
      return nil
    }
    let trimmed = saved.trimmingCharacters(in: .whitespacesAndNewlines)
    return isValidToken(trimmed) ? trimmed : nil
  }

  static func ensureToken() -> String {
    readToken() ?? regenerateToken()
  }

  @discardableResult
  static func regenerateToken() -> String {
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

  // MARK: - Configuration

  /// A manual stop suspends only the connects; domain evaluation
  /// stays armed, or a ruled domain could never pull the tunnel up.
  static func applyOnDemand(
    to manager: NETunnelProviderManager,
    setting: TunnelOnDemandSetting?
  ) {
    guard let setting, setting.hasRules else {
      manager.isOnDemandEnabled = false
      manager.onDemandRules = nil
      return
    }
    let suspended = onDemandSuspended
    var rules: [NEOnDemandRule] = []
    if !setting.excludedSsids.isEmpty {
      let disconnect = NEOnDemandRuleDisconnect()
      disconnect.interfaceTypeMatch = .wiFi
      disconnect.ssidMatch = setting.excludedSsids
      rules.append(disconnect)
    }
    if let rule = interfaceRule(
      action: setting.wifiAction, interfaceType: .wiFi
    ), !(suspended && rule is NEOnDemandRuleConnect) {
      rules.append(rule)
    }
    if let rule = interfaceRule(
      action: setting.cellularAction, interfaceType: .cellular
    ), !(suspended && rule is NEOnDemandRuleConnect) {
      rules.append(rule)
    }
    if !setting.domainRules.isEmpty {
      let evaluate = NEOnDemandRuleEvaluateConnection()
      var connectionRules: [NEEvaluateConnectionRule] = []
      // Never-connect first, so a narrower exception wins over a
      // broader connect-if-needed suffix.
      let neverDomains = setting.domainRules
        .filter { $0.action == "neverConnect" }
        .map { $0.domain }
      if !neverDomains.isEmpty {
        connectionRules.append(
          NEEvaluateConnectionRule(
            matchDomains: neverDomains, andAction: .neverConnect
          )
        )
      }
      for domainRule in setting.domainRules
      where domainRule.action == "connectIfNeeded" {
        let rule = NEEvaluateConnectionRule(
          matchDomains: [domainRule.domain],
          andAction: .connectIfNeeded
        )
        // Probe, not tunnel DNS: Safari kept the failed lookup.
        if let probeURL = probeURL(for: domainRule.domain) {
          rule.probeURL = probeURL
        } else {
          rule.useDNSServers = ["198.18.0.2"]
        }
        connectionRules.append(rule)
      }
      evaluate.connectionRules = connectionRules
      rules.append(evaluate)
    }
    if !suspended, !setting.excludedSsids.isEmpty {
      rules.append(NEOnDemandRuleConnect())
    }
    manager.onDemandRules = rules.isEmpty ? nil : rules
    manager.isOnDemandEnabled = !rules.isEmpty
  }

  private static func probeURL(for domain: String) -> URL? {
    var host = domain
    if host.hasPrefix("*.") {
      host = String(host.dropFirst(2))
    }
    guard !host.isEmpty, !host.contains("*") else {
      return nil
    }
    return URL(string: "https://\(host)/")
  }

  static func hasConnectRule(
    _ manager: NETunnelProviderManager
  ) -> Bool {
    manager.onDemandRules?.contains { $0 is NEOnDemandRuleConnect }
      ?? false
  }

  static func hasEvaluateRule(
    _ manager: NETunnelProviderManager
  ) -> Bool {
    manager.onDemandRules?.contains {
      $0 is NEOnDemandRuleEvaluateConnection
    } ?? false
  }

  private static func interfaceRule(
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

  static func applyTunnelOptions(
    to proto: NETunnelProviderProtocol,
    options: TunnelSystemOptions?
  ) {
    guard let options else {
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

  /// Fills a manager with the tunnel configuration. A nil on-demand
  /// setting with `applyOnDemandSetting` false leaves the saved rules
  /// alone (the app before Dart first syncs); the direct path passes
  /// the persisted setting so a manual start re-arms it.
  static func configure(
    _ manager: NETunnelProviderManager,
    token: String,
    onDemandSetting: TunnelOnDemandSetting?,
    applyOnDemandSetting: Bool,
    tunnelOptions: TunnelSystemOptions?,
    enable: Bool = false
  ) {
    let proto =
      (manager.protocolConfiguration as? NETunnelProviderProtocol)
      ?? NETunnelProviderProtocol()
    proto.providerBundleIdentifier = extensionBundleIdentifier
    proto.serverAddress = "127.0.0.1"
    proto.providerConfiguration = [
      "token": token,
      "socket": "core.sock",
    ]
    applyTunnelOptions(to: proto, options: tunnelOptions)
    manager.protocolConfiguration = proto
    manager.localizedDescription = "FlClash"
    // Saving an enabled configuration makes it the active VPN and
    // stops another app's tunnel, so only a manual start enables.
    if enable {
      manager.isEnabled = true
    }
    if applyOnDemandSetting {
      applyOnDemand(to: manager, setting: onDemandSetting)
    }
  }

  // MARK: - Manager loading and saving

  static func loadManager() async throws -> NETunnelProviderManager? {
    let managers: [NETunnelProviderManager] =
      try await withCheckedThrowingContinuation { continuation in
        NETunnelProviderManager.loadAllFromPreferences { managers, error in
          if let error {
            continuation.resume(throwing: error)
          } else {
            continuation.resume(returning: managers ?? [])
          }
        }
      }
    return managers.first { manager in
      (manager.protocolConfiguration as? NETunnelProviderProtocol)?
        .providerBundleIdentifier == extensionBundleIdentifier
    }
  }

  static func save(_ manager: NETunnelProviderManager) async throws {
    try await withCheckedThrowingContinuation {
      (continuation: CheckedContinuation<Void, Error>) in
      manager.saveToPreferences { error in
        if let error {
          continuation.resume(throwing: error)
          return
        }
        manager.loadFromPreferences { error in
          if let error {
            continuation.resume(throwing: error)
          } else {
            continuation.resume()
          }
        }
      }
    }
  }

  static func isRetryablePreferenceError(_ error: Error) -> Bool {
    let error = error as NSError
    guard error.domain == NEVPNErrorDomain,
      let code = NEVPNError.Code(rawValue: error.code)
    else {
      return false
    }
    return code == .configurationStale || code == .configurationInvalid
  }

  static func isOn(_ status: NEVPNStatus) -> Bool {
    status == .connected || status == .connecting || status == .reasserting
  }

  /// The live NE status, or nil when no configuration exists (or the
  /// extension process may not read it); callers fall back to
  /// `cachedIsOn` then.
  static func currentStatus() async -> NEVPNStatus? {
    let manager = try? await loadManager()
    guard let manager = manager ?? nil else {
      return nil
    }
    let status = manager.connection.status
    cachedIsOn = isOn(status)
    return status
  }

  static func reloadControls() {
    if #available(iOS 18.0, *) {
      ControlCenter.shared.reloadControls(ofKind: controlKind)
    }
  }

  // MARK: - Switching

  /// Runs a manual switch and returns the state it asked for (true =
  /// on). Throws with a user-readable message when the system refuses.
  @discardableResult
  static func perform(_ action: Action) async throws -> Bool {
    if let inAppHandler {
      let handled: Result<Bool, Error>? =
        await withCheckedContinuation { continuation in
          var resumed = false
          let accepted = inAppHandler(action) { result in
            if !resumed {
              resumed = true
              continuation.resume(returning: result)
            }
          }
          if !accepted, !resumed {
            resumed = true
            continuation.resume(returning: nil)
          }
        }
      if let handled {
        let isOn = try handled.get()
        cachedIsOn = isOn
        reloadControls()
        return isOn
      }
    }
    let isOn = try await performDirect(action)
    cachedIsOn = isOn
    reloadControls()
    return isOn
  }

  private static func performDirect(_ action: Action) async throws -> Bool {
    var lastError: Error?
    for attempt in 0..<3 {
      do {
        return try await performDirectOnce(action)
      } catch {
        lastError = error
        guard isRetryablePreferenceError(error), attempt < 2 else {
          throw error
        }
        logger.error(
          "stale VPN configuration, reloading manager (retry \(attempt + 1))"
        )
        // Just-created configurations stay invalid briefly.
        try? await Task.sleep(
          nanoseconds: UInt64(600_000_000) << attempt
        )
      }
    }
    throw lastError ?? TunnelControlError.message(localized(
      zh: "操作 VPN 配置失败",
      en: "Could not update the VPN configuration"
    ))
  }

  private static func performDirectOnce(_ action: Action) async throws
    -> Bool
  {
    let manager = try await loadManager()
    let status = manager?.connection.status
    let target: Bool
    switch action {
    case .start:
      target = true
    case .stop:
      target = false
    case .toggle:
      target = !(status.map(isOn) ?? cachedIsOn)
    case .set(let value):
      target = value
    }
    if target {
      try await startDirect(manager: manager, status: status)
    } else {
      try await stopDirect(manager: manager)
    }
    return target
  }

  private static func startDirect(
    manager: NETunnelProviderManager?,
    status: NEVPNStatus?
  ) async throws {
    // A manual start re-arms whatever a manual stop suspended.
    onDemandSuspended = false
    if let manager, let status, isOn(status) {
      // Already up: keep the running core's token, just make sure the
      // re-armed rules are saved back.
      configure(
        manager,
        token: ensureToken(),
        onDemandSetting: desiredOnDemand,
        applyOnDemandSetting: true,
        tunnelOptions: desiredTunnelOptions,
        enable: true
      )
      try await save(manager)
      return
    }
    let manager = manager ?? NETunnelProviderManager()
    let token = regenerateToken()
    configure(
      manager,
      token: token,
      onDemandSetting: desiredOnDemand,
      applyOnDemandSetting: true,
      tunnelOptions: desiredTunnelOptions,
      enable: true
    )
    try await save(manager)
    // A just-created configuration can reload invalid on its saving
    // instance; start through a fresh one then.
    var session = manager.connection as? NETunnelProviderSession
    if manager.connection.status == .invalid,
      let fresh = try await loadManager()
    {
      session = fresh.connection as? NETunnelProviderSession
    }
    guard let session else {
      throw TunnelControlError.message(localized(
        zh: "VPN 会话不是隧道提供者会话",
        en: "VPN session is not a tunnel provider session"
      ))
    }
    try session.startVPNTunnel(options: [
      "token": token as NSObject,
      "socket": "core.sock" as NSObject,
    ])
  }

  private static func stopDirect(
    manager: NETunnelProviderManager?
  ) async throws {
    // A manual stop wins over on-demand: disarm and save the rules
    // before stopping, or the connect rule restarts the tunnel the
    // moment it drops. The next manual start re-arms them.
    onDemandSuspended = true
    cachedIsOn = false
    guard var current = manager else {
      throw TunnelControlError.message(localized(
        zh: "找不到 VPN 配置，无法关闭隧道",
        en: "VPN configuration not found; cannot stop the tunnel"
      ))
    }
    // A disarm save that silently failed leaves the connect rule
    // armed; verify it landed, disabling the config as a last resort.
    for attempt in 0..<3 {
      if hasConnectRule(current)
        || (desiredOnDemand?.hasRules == true
          && desiredOnDemand?.domainRules.isEmpty == false
          && !hasEvaluateRule(current))
      {
        if attempt == 2, hasConnectRule(current) {
          current.isEnabled = false
        }
        if let desiredOnDemand {
          applyOnDemand(to: current, setting: desiredOnDemand)
        } else {
          let kept = (current.onDemandRules ?? []).filter {
            !($0 is NEOnDemandRuleConnect)
          }
          current.onDemandRules = kept.isEmpty ? nil : kept
          current.isOnDemandEnabled = !kept.isEmpty
        }
        do {
          try await save(current)
        } catch {
          logger.error(
            "suspending on-demand failed: \(error.localizedDescription, privacy: .public)"
          )
        }
      }
      guard let fresh = try? await loadManager()
      else {
        break
      }
      current = fresh
      if !hasConnectRule(fresh) {
        break
      }
    }
    current.connection.stopVPNTunnel()
  }

  static func localized(zh: String, en: String) -> String {
    Locale.current.languageCode == "zh" ? zh : en
  }
}
