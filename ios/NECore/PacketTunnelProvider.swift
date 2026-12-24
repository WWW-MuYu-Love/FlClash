import Darwin
import Foundation
import Network
import NetworkExtension
import UserNotifications
import os

final class PacketTunnelProvider: NEPacketTunnelProvider {
  private let logger = Logger(
    subsystem: Bundle.main.bundleIdentifier ?? "love.muyu.flclash.NECore",
    category: "PacketTunnelProvider"
  )
  private var memoryPressureSource: DispatchSourceMemoryPressure?
  private var pathMonitor: NWPathMonitor?
  private var pathSignature: String?
  private var pendingPathSignature: String?
  private var pendingSettingsSync: DispatchWorkItem?
  private var pendingNetworkNotify: DispatchWorkItem?
  private var lastPathSatisfied = true
  private var lastSettingsSync: Date?
  private var activeSynced: SyncedVpnOptions?

  // The extension's own Core session, the one `tun.start`/`tun.stop` go
  // over; the app reaches the core through the listened socket instead.
  // `rpcLock` guards all four: calls register on the provider's queue,
  // answers arrive on a core thread through the deliver callback.
  private let rpcLock = NSLock()
  private var rpcSession: UInt64 = 0
  private var rpcMaxMessage = 0
  private var rpcNextId = 0
  private var rpcPending: [Int: CoreCall] = [:]

  private final class CoreCall {
    let answered = DispatchSemaphore(value: 0)
    var response: [String: Any]?
  }

  private var bundleIdentifier: String {
    Bundle.main.bundleIdentifier ?? "love.muyu.flclash.NECore"
  }

  /// The FlClash folder inside the App Group container, the extension
  /// Core's home in the formal release layout.
  private var appGroupDirectory: URL? {
    guard
      let group = AppGroupResolver.resolveAppGroupDirectory(
        bundleIdentifier: bundleIdentifier
      )
    else {
      return nil
    }
    let url = group.appendingPathComponent("FlClash", isDirectory: true)
    try? FileManager.default.createDirectory(
      at: url,
      withIntermediateDirectories: true
    )
    return url
  }

  override func startTunnel(
    options: [String: NSObject]?,
    completionHandler: @escaping (Error?) -> Void
  ) {
    logger.info("startTunnel begin")
    let startedAt = Date()
    guard let appGroup = appGroupDirectory else {
      logger.error("startTunnel failed: App Group container not found")
      completionHandler(PacketTunnelError.appGroupUnavailable)
      Self.exitProcess()
    }
    guard let token = resolveToken(options: options, appGroup: appGroup) else {
      logger.error("startTunnel failed: missing or invalid core token")
      completionHandler(PacketTunnelError.missingToken)
      Self.exitProcess()
    }
    let socketName = resolveSocketName(options: options)
    let socketPath = appGroup.appendingPathComponent(socketName).path

    // The handle file names a descriptor of a previous run until the
    // new one is adopted below; never let the app read a stale handle.
    try? FileManager.default.removeItem(
      at: appGroup.appendingPathComponent("tun_handle.txt")
    )
    try? FileManager.default.removeItem(
      at: appGroup.appendingPathComponent(socketName)
    )
    // A fresh run may drop again; do not suppress its alert.
    try? FileManager.default.removeItem(
      at: appGroup.appendingPathComponent("last_disconnect_notification.txt")
    )
    try? token.write(
      to: appGroup.appendingPathComponent("core_token.txt"),
      atomically: true,
      encoding: .utf8
    )

    let startResult = concord_start(nil)
    guard startResult == 0 else {
      logger.error("concord_start failed: \(startResult, privacy: .public)")
      completionHandler(PacketTunnelError.coreStartFailed(startResult))
      Self.exitProcess()
    }
    startMemoryPressureSource()

    let synced = syncedVpnOptions(appGroup: appGroup)
    activeSynced = synced
    setTunnelNetworkSettings(makeSettings(synced: synced)) { [weak self] error in
      guard let self else {
        completionHandler(PacketTunnelError.providerReleased)
        Self.exitProcess()
      }
      if let error {
        self.logger.error(
          "setTunnelNetworkSettings failed: \(error.localizedDescription, privacy: .public)"
        )
        completionHandler(error)
        Self.exitProcess()
      }
      guard let fileDescriptor = self.tunnelFileDescriptor() else {
        self.logger.error("startTunnel failed: tunnel file descriptor missing")
        completionHandler(PacketTunnelError.missingFileDescriptor)
        Self.exitProcess()
      }
      // The core closes the descriptor it adopts; hand it a dup so the
      // packet flow keeps its own.
      let duplicated = dup(fileDescriptor)
      guard duplicated >= 0 else {
        self.logger.error("startTunnel failed: dup of tunnel descriptor failed")
        completionHandler(PacketTunnelError.missingFileDescriptor)
        Self.exitProcess()
      }
      let handle = concord_adopt_fd(duplicated)
      guard handle != 0 else {
        self.logger.error("concord_adopt_fd failed")
        completionHandler(PacketTunnelError.adoptFailed)
        Self.exitProcess()
      }
      // Adopting only parks the descriptor in the core; nothing forwards
      // until this session says `tun.start` over it.
      var tunStarted = false
      do {
        try self.openCoreSession()
        // `tun.start` refuses a core `core.init` has not run on
        // ("core.init has not run"), and the app cannot init first:
        // it reaches the core through the socket this start opens,
        // and its apply follows the tunnel coming up. Init here, on
        // the same home the app would name; the app sees the engine
        // initialized and skips its own init.
        try self.coreCall(
          "core.init",
          params: ["home": appGroup.path],
          timeout: 15
        )
        try self.startCoreTun(handle: handle, synced: synced)
        tunStarted = true
        // Routes are already installed here; applying before
        // `tun.start` left the core dialing into a tunnel nothing
        // forwarded, and an external start stayed a black hole.
        self.applySavedConfig(appGroup: appGroup)
        let listenResult = socketPath.withCString { path in
          token.withCString { token in
            concord_listen(path, token)
          }
        }
        guard listenResult == 0 else {
          throw PacketTunnelError.coreListenFailed(listenResult)
        }
        try "\(handle)".write(
          to: appGroup.appendingPathComponent("tun_handle.txt"),
          atomically: true,
          encoding: .utf8
        )
      } catch {
        self.logger.error(
          "startTunnel failed: \(error.localizedDescription, privacy: .public)"
        )
        if tunStarted {
          try? self.coreCall("tun.stop", timeout: 5)
        }
        self.closeCoreSession()
        concord_listen_stop()
        try? FileManager.default.removeItem(
          at: appGroup.appendingPathComponent("tun_handle.txt")
        )
        completionHandler(error)
        Self.exitProcess()
      }
      self.logger.info("startTunnel completed handle=\(handle, privacy: .public)")
      self.startPathMonitor()
      completionHandler(nil)
      if options?["token"] == nil {
        self.keepAliveAfterSystemStart(
          appGroup: appGroup, startedAt: startedAt
        )
      }
    }
  }

  /// An evaluate pull is transient once its connection fails; the
  /// appended connect rule keeps it up until a manual stop strips it.
  private func keepAliveAfterSystemStart(
    appGroup: URL,
    startedAt: Date
  ) {
    NETunnelProviderManager.loadAllFromPreferences { managers, error in
      if let error {
        self.logger.error(
          "keep-alive loadAllFromPreferences failed: \(error.localizedDescription, privacy: .public)"
        )
        return
      }
      let manager = (managers ?? []).first { manager in
        (manager.protocolConfiguration as? NETunnelProviderProtocol)?
          .providerBundleIdentifier == self.bundleIdentifier
      }
      guard let manager, manager.isOnDemandEnabled,
        manager.connection.status == .connected
          || manager.connection.status == .connecting,
        manager.onDemandRules?.contains(where: {
          $0 is NEOnDemandRuleEvaluateConnection
        }) == true,
        manager.onDemandRules?.contains(where: {
          $0 is NEOnDemandRuleConnect
        }) != true
      else {
        return
      }
      if let text = try? String(
        contentsOf: appGroup.appendingPathComponent("manual_stop.txt"),
        encoding: .utf8
      ) {
        let parts = text.split(separator: " ")
        if parts.first == "1", parts.count > 1,
          let stamp = Double(parts[1]),
          stamp >= startedAt.timeIntervalSince1970
        {
          return
        }
      }
      // Clear the marker first, or the app kills this as a leftover.
      try? "0".write(
        to: appGroup.appendingPathComponent("manual_stop.txt"),
        atomically: true,
        encoding: .utf8
      )
      manager.onDemandRules = (manager.onDemandRules ?? [])
        + [NEOnDemandRuleConnect()]
      manager.saveToPreferences { error in
        if let error {
          self.logger.error(
            "keep-alive save failed: \(error.localizedDescription, privacy: .public)"
          )
        }
      }
    }
  }

  override func stopTunnel(
    with reason: NEProviderStopReason,
    completionHandler: @escaping () -> Void
  ) {
    logger.info("stopTunnel reason=\(reason.rawValue, privacy: .public)")
    // The app reads this to tell a network-change drop (restart it)
    // from a user stop in system Settings (leave it off).
    if let appGroup = appGroupDirectory {
      try? "\(reason.rawValue) \(Date().timeIntervalSince1970)".write(
        to: appGroup.appendingPathComponent("last_stop_reason.txt"),
        atomically: true,
        encoding: .utf8
      )
    }
    notifyUnexpectedStop(reason: reason)
    pendingSettingsSync?.cancel()
    pendingSettingsSync = nil
    pendingNetworkNotify?.cancel()
    pendingNetworkNotify = nil
    pathMonitor?.cancel()
    pathMonitor = nil
    memoryPressureSource?.cancel()
    memoryPressureSource = nil
    // `tun.stop` first, while the session that started it is still up;
    // a short timeout, because the system does not wait long here and
    // closing the session cancels whatever is left anyway.
    rpcLock.lock()
    let sessionOpen = rpcSession != 0
    rpcLock.unlock()
    if sessionOpen {
      do {
        try coreCall("tun.stop", timeout: 5)
      } catch {
        logger.error(
          "tun.stop failed: \(error.localizedDescription, privacy: .public)"
        )
      }
    }
    closeCoreSession()
    concord_listen_stop()
    if let appGroup = appGroupDirectory {
      try? FileManager.default.removeItem(
        at: appGroup.appendingPathComponent("tun_handle.txt")
      )
      try? FileManager.default.removeItem(
        at: appGroup.appendingPathComponent("core.sock")
      )
    }
    // Strip connects or they restart a user stop; keep evaluation.
    guard reason == .userInitiated else {
      completionHandler()
      Self.exitProcess()
    }
    if let appGroup = appGroupDirectory {
      try? "1 \(Date().timeIntervalSince1970)".write(
        to: appGroup.appendingPathComponent("manual_stop.txt"),
        atomically: true,
        encoding: .utf8
      )
    }
    NETunnelProviderManager.loadAllFromPreferences { managers, error in
      if let error {
        self.logger.error(
          "stopTunnel loadAllFromPreferences failed: \(error.localizedDescription, privacy: .public)"
        )
        completionHandler()
        Self.exitProcess()
      }
      let manager = (managers ?? []).first { manager in
        (manager.protocolConfiguration as? NETunnelProviderProtocol)?
          .providerBundleIdentifier == self.bundleIdentifier
      }
      guard let manager,
        manager.onDemandRules?.contains(where: {
          $0 is NEOnDemandRuleConnect
        }) == true
      else {
        completionHandler()
        Self.exitProcess()
      }
      let kept = (manager.onDemandRules ?? []).filter {
        !($0 is NEOnDemandRuleConnect)
      }
      manager.onDemandRules = kept.isEmpty ? nil : kept
      manager.isOnDemandEnabled = !kept.isEmpty
      manager.saveToPreferences { error in
        if let error {
          self.logger.error(
            "stopTunnel suspending on-demand failed: \(error.localizedDescription, privacy: .public)"
          )
        }
        completionHandler()
        Self.exitProcess()
      }
    }
  }

  /// Alerts on a stop the user did not ask for, when the synced
  /// switch is on; the marker and identifier dedupe with the app.
  private func notifyUnexpectedStop(reason: NEProviderStopReason) {
    switch reason {
    case .userInitiated, .none, .authenticationCanceled, .sleep:
      return
    default:
      break
    }
    guard let appGroup = appGroupDirectory,
      let data = try? Data(
        contentsOf: appGroup.appendingPathComponent(
          "disconnect_notification.json"
        )
      ),
      let config = try? JSONSerialization.jsonObject(with: data)
        as? [String: Any],
      config["enabled"] as? Bool == true
    else {
      return
    }
    let marker = appGroup.appendingPathComponent(
      "last_disconnect_notification.txt"
    )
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
    let request = UNNotificationRequest(
      identifier: "flclash.tunnelDisconnected",
      content: content,
      trigger: nil
    )
    let scheduled = DispatchSemaphore(value: 0)
    UNUserNotificationCenter.current().add(request) { [weak self] error in
      if let error {
        self?.logger.error(
          "disconnect notification failed: \(error.localizedDescription, privacy: .public)"
        )
      }
      scheduled.signal()
    }
    _ = scheduled.wait(timeout: .now() + 1.5)
  }

  /// The core listens once per process: after a stop or a failed
  /// start this process can never serve a tunnel again
  /// (`concord_listen` answers -7), and the system may reuse it for
  /// the next start. Exit so the next start gets a fresh process.
  private static func exitProcess() -> Never {
    exit(0)
  }

  // MARK: - Core token and socket

  private func resolveToken(
    options: [String: NSObject]?,
    appGroup: URL
  ) -> String? {
    var candidates: [String] = []
    if let token = options?["token"] as? String {
      candidates.append(token)
    }
    if let proto = protocolConfiguration as? NETunnelProviderProtocol,
      let token = proto.providerConfiguration?["token"] as? String
    {
      candidates.append(token)
    }
    if let token = try? String(
      contentsOf: appGroup.appendingPathComponent("core_token.txt"),
      encoding: .utf8
    ) {
      candidates.append(token.trimmingCharacters(in: .whitespacesAndNewlines))
    }
    return candidates.first(where: Self.isValidToken)
  }

  /// `concord_listen` takes exactly 32 lowercase hex digits.
  private static func isValidToken(_ token: String) -> Bool {
    token.count == 32
      && token.allSatisfy { character in
        character.isNumber || ("a"..."f").contains(character)
      }
  }

  private func resolveSocketName(options: [String: NSObject]?) -> String {
    let raw =
      (options?["socket"] as? String)
      ?? ((protocolConfiguration as? NETunnelProviderProtocol)?
        .providerConfiguration?["socket"] as? String)
      ?? "core.sock"
    let name = (raw as NSString).lastPathComponent
    return name.isEmpty ? "core.sock" : name
  }

  // MARK: - Network settings

  private struct SyncedVpnOptions {
    var ipv6 = false
    var mtu = 0
    var congestionController = ""
    // Dart's `routes` already has exclusions subtracted.
    var routes: [String] = []
    var excludedRoutes: [String] = []
    var bypassPrivateRoute = false
    var dnsMatchDomains: [String] = []
    var loopbackDevice = false

    /// What the settings and `tun.start` both use, so they cannot drift.
    var effectiveMtu: Int {
      mtu > 0 ? mtu : 9000
    }
  }

  /// Only what the tunnel settings need from the SharedState JSON the
  /// app syncs into the App Group before starting the tunnel.
  private func syncedVpnOptions(appGroup: URL) -> SyncedVpnOptions {
    var synced = SyncedVpnOptions()
    guard
      let data = try? Data(
        contentsOf: appGroup.appendingPathComponent("shared_state.json")
      ),
      let object = try? JSONSerialization.jsonObject(with: data)
        as? [String: Any],
      let vpnOptions = object["vpnOptions"] as? [String: Any]
    else {
      return synced
    }
    synced.ipv6 = vpnOptions["ipv6"] as? Bool ?? false
    synced.mtu = (vpnOptions["mtu"] as? NSNumber)?.intValue ?? 0
    synced.congestionController =
      vpnOptions["congestionController"] as? String ?? ""
    synced.routes = Self.stringList(vpnOptions["routes"])
    synced.excludedRoutes =
      Self.stringList(vpnOptions["routeExcludeAddress"])
      + Self.stringList(vpnOptions["excludeRouteAddress"])
      + Self.stringList(vpnOptions["excludedRoutes"])
    synced.bypassPrivateRoute =
      vpnOptions["bypassPrivateRoute"] as? Bool ?? false
    synced.loopbackDevice = vpnOptions["loopbackDevice"] as? Bool ?? false
    synced.dnsMatchDomains = Self.matchDomains(
      Self.stringList(vpnOptions["dnsMatchDomains"])
    )
    return synced
  }

  private static func matchDomains(_ domains: [String]) -> [String] {
    var result: [String] = []
    for raw in domains {
      var domain = raw.trimmingCharacters(in: .whitespacesAndNewlines)
        .lowercased()
      if domain.hasPrefix("*.") {
        domain = String(domain.dropFirst(2))
      }
      if domain.hasSuffix(".") {
        domain = String(domain.dropLast())
      }
      if !domain.isEmpty, !result.contains(domain) {
        result.append(domain)
      }
    }
    return result
  }

  private static func stringList(_ value: Any?) -> [String] {
    (value as? [Any])?.compactMap { $0 as? String } ?? []
  }

  // Dart's private ranges, minus ones NE may refuse as excluded.
  private static let privateRoutesV4 = [
    "10.0.0.0/8", "169.254.0.0/16", "172.16.0.0/12",
    "192.168.0.0/16", "224.0.0.0/4",
  ]
  // fc00::/7 stays out: the tunnel's own ULA DNS lives inside it.
  private static let privateRoutesV6 = [
    "fe80::/10", "ff00::/8",
  ]

  private func ipv4Route(_ cidr: String) -> NEIPv4Route? {
    let parts = cidr.split(separator: "/")
    guard parts.count == 2,
      let prefix = Int(parts[1]), (0...32).contains(prefix)
    else {
      logger.error("ignoring invalid IPv4 route \(cidr, privacy: .public)")
      return nil
    }
    var address = in_addr()
    guard inet_pton(AF_INET, String(parts[0]), &address) == 1 else {
      logger.error("ignoring invalid IPv4 route \(cidr, privacy: .public)")
      return nil
    }
    let host = UInt32(bigEndian: address.s_addr)
    let mask: UInt32 = prefix == 0 ? 0 : UInt32.max << (32 - prefix)
    let network = host & mask
    func dotted(_ value: UInt32) -> String {
      "\(value >> 24).\((value >> 16) & 0xff)."
        + "\((value >> 8) & 0xff).\(value & 0xff)"
    }
    return NEIPv4Route(
      destinationAddress: dotted(network),
      subnetMask: dotted(mask)
    )
  }

  private func ipv6Route(_ cidr: String) -> NEIPv6Route? {
    let parts = cidr.split(separator: "/")
    guard parts.count == 2,
      let prefix = Int(parts[1]), (0...128).contains(prefix)
    else {
      logger.error("ignoring invalid IPv6 route \(cidr, privacy: .public)")
      return nil
    }
    var address = in6_addr()
    guard inet_pton(AF_INET6, String(parts[0]), &address) == 1 else {
      logger.error("ignoring invalid IPv6 route \(cidr, privacy: .public)")
      return nil
    }
    return NEIPv6Route(
      destinationAddress: String(parts[0]),
      networkPrefixLength: NSNumber(value: prefix)
    )
  }

  /// The CIDR with 10.7.0.1/32 removed, as the ranges around it.
  private static func excludingLoopbackPeer(_ cidr: String) -> [String] {
    let parts = cidr.split(separator: "/")
    guard parts.count == 2, let prefix = Int(parts[1]),
      (0...32).contains(prefix)
    else {
      return [cidr]
    }
    var address = in_addr()
    guard inet_pton(AF_INET, String(parts[0]), &address) == 1 else {
      return [cidr]
    }
    let network = UInt32(bigEndian: address.s_addr)
      & (prefix == 0 ? 0 : UInt32.max << (32 - prefix))
    let peer: UInt32 = 0x0a07_0001
    let mask: UInt32 = prefix == 0 ? 0 : UInt32.max << (32 - prefix)
    guard peer & mask == network, prefix < 32 else {
      return prefix == 32 && network == peer ? [] : [cidr]
    }
    func dotted(_ value: UInt32) -> String {
      "\(value >> 24).\((value >> 16) & 0xff)."
        + "\((value >> 8) & 0xff).\(value & 0xff)"
    }
    var result: [String] = []
    var current = network
    var currentPrefix = prefix
    while currentPrefix < 32 {
      currentPrefix += 1
      let half = UInt32(1) << (32 - currentPrefix)
      if peer & (UInt32.max << (32 - currentPrefix)) == current {
        result.append("\(dotted(current + half))/\(currentPrefix)")
      } else {
        result.append("\(dotted(current))/\(currentPrefix)")
        current += half
      }
    }
    return result
  }

  /// Re-assert only after the physical network actually changes.
  /// Reapplying settings itself produces path updates; treating those
  /// as network changes reset the tunnel in a loop and dropped flows.
  /// Nobody else on iOS sends `network.update`; without it the core
  /// binds outbound sockets to the interface the device has left.
  private func startPathMonitor() {
    lastSettingsSync = Date()
    let queue = DispatchQueue(label: "flclash.path-monitor")
    let monitor = NWPathMonitor()
    monitor.pathUpdateHandler = { [weak self] path in
      guard let self, let synced = self.activeSynced else {
        return
      }
      let satisfied = path.status == .satisfied
      let signature = Self.physicalPathSignature(path)
      guard let previous = self.pathSignature else {
        self.pathSignature = signature
        self.lastPathSatisfied = satisfied
        return
      }
      if signature == previous {
        if satisfied && !self.lastPathSatisfied {
          self.scheduleNetworkNotify(on: queue)
        }
        self.lastPathSatisfied = satisfied
        pendingSettingsSync?.cancel()
        pendingSettingsSync = nil
        pendingPathSignature = nil
        return
      }
      guard satisfied else {
        self.lastPathSatisfied = false
        return
      }
      self.lastPathSatisfied = true
      self.scheduleNetworkNotify(on: queue)
      guard synced.loopbackDevice,
        signature != self.pendingPathSignature
      else {
        self.pathSignature = signature
        return
      }
      // Reapplying settings resets the packet flow and drops live
      // connections on every Wi-Fi/cellular switch. Only re-assert
      // when the system actually reclaimed the loopback address.
      if Self.loopbackAddressPresent() {
        self.pathSignature = signature
        pendingSettingsSync?.cancel()
        pendingSettingsSync = nil
        pendingPathSignature = nil
        return
      }
      self.pendingPathSignature = signature
      self.pendingSettingsSync?.cancel()
      let work = DispatchWorkItem { [weak self] in
        guard let self else {
          return
        }
        self.pendingSettingsSync = nil
        self.pendingPathSignature = nil
        self.lastSettingsSync = Date()
        self.setTunnelNetworkSettings(self.makeSettings(synced: synced)) {
          [weak self] error in
          queue.async {
            if let error {
              self?.logger.error(
                "re-asserting tunnel settings failed: \(error.localizedDescription, privacy: .public)"
              )
            } else {
              self?.pathSignature = signature
            }
          }
        }
      }
      self.pendingSettingsSync = work
      let cooldown = lastSettingsSync.map {
        max(2, 30 - Date().timeIntervalSince($0))
      } ?? 2
      queue.asyncAfter(deadline: .now() + cooldown, execute: work)
    }
    monitor.start(queue: queue)
    pathMonitor = monitor
  }

  private func scheduleNetworkNotify(on queue: DispatchQueue) {
    pendingNetworkNotify?.cancel()
    let work = DispatchWorkItem { [weak self] in
      guard let self else {
        return
      }
      self.pendingNetworkNotify = nil
      do {
        try self.coreCall(
          "network.update",
          params: ["interfaceChanged": false],
          timeout: 5
        )
      } catch {
        self.logger.error(
          "network.update failed: \(error.localizedDescription, privacy: .public)"
        )
      }
    }
    pendingNetworkNotify = work
    queue.asyncAfter(deadline: .now() + 1, execute: work)
  }

  private static func physicalPathSignature(_ path: Network.NWPath) -> String {
    let interfaces = path.availableInterfaces
      .filter { interface in
        interface.name.hasPrefix("en")
          || interface.name.hasPrefix("pdp_ip")
          || interface.name.hasPrefix("bridge")
      }
      .map { "\($0.name):\($0.type):\($0.index)" }
      .sorted()
    var addresses: [String] = []
    var head: UnsafeMutablePointer<ifaddrs>?
    if getifaddrs(&head) == 0, let head {
      defer { freeifaddrs(head) }
      var cursor: UnsafeMutablePointer<ifaddrs>? = head
      while let current = cursor {
        let entry = current.pointee
        cursor = entry.ifa_next
        guard let rawAddress = entry.ifa_addr else {
          continue
        }
        let name = String(cString: entry.ifa_name)
        guard name.hasPrefix("en") || name.hasPrefix("pdp_ip")
          || name.hasPrefix("bridge")
        else {
          continue
        }
        let family = rawAddress.pointee.sa_family
        guard family == sa_family_t(AF_INET)
          || family == sa_family_t(AF_INET6)
        else {
          continue
        }
        var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
        let length = socklen_t(
          family == sa_family_t(AF_INET)
            ? MemoryLayout<sockaddr_in>.size
            : MemoryLayout<sockaddr_in6>.size
        )
        if getnameinfo(
          rawAddress, length, &host, socklen_t(host.count), nil, 0,
          NI_NUMERICHOST
        ) == 0 {
          addresses.append("\(name)=\(String(cString: host))")
        }
      }
    }
    return (interfaces + addresses.sorted()).joined(separator: "|")
  }

  /// Whether a tunnel interface still carries the loopback address.
  private static func loopbackAddressPresent() -> Bool {
    var head: UnsafeMutablePointer<ifaddrs>?
    guard getifaddrs(&head) == 0, let head else {
      return false
    }
    defer { freeifaddrs(head) }
    var cursor: UnsafeMutablePointer<ifaddrs>? = head
    while let current = cursor {
      let entry = current.pointee
      cursor = entry.ifa_next
      guard let rawAddress = entry.ifa_addr,
        rawAddress.pointee.sa_family == sa_family_t(AF_INET)
      else {
        continue
      }
      let name = String(cString: entry.ifa_name)
      guard name.hasPrefix("utun") else {
        continue
      }
      var host = [CChar](repeating: 0, count: Int(NI_MAXHOST))
      if getnameinfo(
        rawAddress, socklen_t(MemoryLayout<sockaddr_in>.size),
        &host, socklen_t(host.count), nil, 0, NI_NUMERICHOST
      ) == 0, String(cString: host) == "10.7.0.2" {
        return true
      }
    }
    return false
  }

  private func makeSettings(synced: SyncedVpnOptions)
    -> NEPacketTunnelNetworkSettings
  {
    let settings = NEPacketTunnelNetworkSettings(
      tunnelRemoteAddress: "127.0.0.1"
    )
    settings.mtu = NSNumber(value: synced.effectiveMtu)

    // The loopback peer gets its own tunnel address and host route, as
    // in the formal release, so installers see a loopback interface
    // instead of a full-tunnel VPN.
    let ipv4Settings = NEIPv4Settings(
      addresses: synced.loopbackDevice
        ? ["198.18.0.1", "10.7.0.2"] : ["198.18.0.1"],
      subnetMasks: synced.loopbackDevice
        ? ["255.255.255.252", "255.255.255.0"] : ["255.255.255.252"]
    )
    // The DNS host route survives a narrower included list.
    if synced.routes.isEmpty {
      ipv4Settings.includedRoutes = synced.loopbackDevice
        ? [.default(), NEIPv4Route(
            destinationAddress: "10.7.0.1", subnetMask: "255.255.255.255"
          )]
        : [.default()]
    } else {
      var included = synced.routes
        .filter { !$0.contains(":") }
        .compactMap(ipv4Route)
      if let dnsRoute = ipv4Route("198.18.0.2/32") {
        included.append(dnsRoute)
      }
      if synced.loopbackDevice,
        let loopbackRoute = ipv4Route("10.7.0.1/32")
      {
        included.append(loopbackRoute)
      }
      ipv4Settings.includedRoutes = included
    }
    var excludedV4 = synced.excludedRoutes.filter { !$0.contains(":") }
    if synced.bypassPrivateRoute {
      excludedV4 += Self.privateRoutesV4
    }
    if synced.loopbackDevice {
      // An excluded range covering 10.7.0.1 (the private bypass takes
      // 10.0.0.0/8) would hand the peer back to the physical network
      // and the installer would stop seeing it; carve the host out.
      excludedV4 = excludedV4.flatMap {
        Self.excludingLoopbackPeer($0)
      }
    }
    if !excludedV4.isEmpty {
      ipv4Settings.excludedRoutes = excludedV4.compactMap(ipv4Route)
    }
    settings.ipv4Settings = ipv4Settings

    var dnsServers = ["198.18.0.2"]
    if synced.ipv6 {
      let ipv6Settings = NEIPv6Settings(
        addresses: ["fdfe:dcba:9876::1"],
        networkPrefixLengths: [NSNumber(value: 126)]
      )
      if synced.routes.isEmpty {
        ipv6Settings.includedRoutes = [.default()]
      } else {
        var included = synced.routes
          .filter { $0.contains(":") }
          .compactMap(ipv6Route)
        if let dnsRoute = ipv6Route("fdfe:dcba:9876::2/128") {
          included.append(dnsRoute)
        }
        ipv6Settings.includedRoutes = included
      }
      var excludedV6 = synced.excludedRoutes.filter { $0.contains(":") }
      if synced.bypassPrivateRoute {
        excludedV6 += Self.privateRoutesV6
      }
      if !excludedV6.isEmpty {
        ipv6Settings.excludedRoutes = excludedV6.compactMap(ipv6Route)
      }
      settings.ipv6Settings = ipv6Settings
      dnsServers.append("fdfe:dcba:9876::2")
    }

    let dnsSettings = NEDNSSettings(servers: dnsServers)
    // "" matches every domain; a listed set leaves the rest out.
    dnsSettings.matchDomains =
      synced.dnsMatchDomains.isEmpty ? [""] : synced.dnsMatchDomains
    settings.dnsSettings = dnsSettings
    return settings
  }

  // MARK: - Core session

  /// Opens the callback session and greets the core on it, as the
  /// Android service's CoreClient opens its own: `core.hello` first,
  /// and no other call until the greeting names the message limit.
  private func openCoreSession() throws {
    // The core holds this retain until its release callback runs, after
    // the last deliver; that keeps `self` alive for the callbacks.
    let session = concord_open_callback(
      { context, data, length in
        guard let context, let data, length > 0 else {
          return true
        }
        Unmanaged<PacketTunnelProvider>.fromOpaque(context)
          .takeUnretainedValue()
          .receiveCoreMessage(Data(bytes: data, count: length))
        return true
      },
      Unmanaged.passRetained(self).toOpaque(),
      { context in
        guard let context else {
          return
        }
        Unmanaged<PacketTunnelProvider>.fromOpaque(context).release()
      }
    )
    guard session != 0 else {
      // The core already ran the release callback on this path, so the
      // retain above is balanced; releasing again would over-release.
      throw PacketTunnelError.coreSessionFailed
    }
    rpcLock.lock()
    rpcSession = session
    rpcLock.unlock()
    do {
      let version =
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String
        ?? ""
      let greeting: [String: Any] = [
        "protocol": ["min": 1, "max": 1],
        "client": ["name": "flclash-necore", "version": version],
      ]
      let response = try coreCall("core.hello", params: greeting, timeout: 15)
      let result = response["result"] as? [String: Any]
      let limits = result?["limits"] as? [String: Any]
      guard let maxMessage = (limits?["maxMessage"] as? NSNumber)?.intValue,
        maxMessage > 0
      else {
        throw PacketTunnelError.coreSessionFailed
      }
      rpcLock.lock()
      rpcMaxMessage = maxMessage
      rpcLock.unlock()
    } catch {
      closeCoreSession()
      throw error
    }
  }

  private func closeCoreSession() {
    rpcLock.lock()
    let session = rpcSession
    rpcSession = 0
    rpcMaxMessage = 0
    let pending = Array(rpcPending.values)
    rpcPending.removeAll()
    rpcLock.unlock()
    if session != 0 {
      concord_close(session)
    }
    // Wake anyone still waiting: a nil response reads as the session
    // having ended. The core's retain is released by its release
    // callback once it drops the session, which may be after this.
    for call in pending {
      call.answered.signal()
    }
  }

  /// What the app last applied, saved beside the core home; the
  /// accepted-state replay is the fallback for a home without it.
  private func applySavedConfig(appGroup: URL) {
    if let data = try? Data(
      contentsOf: appGroup.appendingPathComponent("apply_payload.json")
    ),
      let payload = try? JSONSerialization.jsonObject(with: data)
        as? [String: Any],
      payload["source"] is [String: Any]
    {
      do {
        try coreCall("config.apply", params: payload, timeout: 20)
        logger.info("applied the saved payload")
        notifyNetworkReset()
        return
      } catch {
        logger.error(
          "saved payload apply failed: \(error.localizedDescription, privacy: .public)"
        )
      }
    }
    replayAcceptedConfig(appGroup: appGroup)
    notifyNetworkReset()
  }

  private func notifyNetworkReset() {
    do {
      try coreCall(
        "network.update",
        params: ["interfaceChanged": true],
        timeout: 5
      )
    } catch {
      logger.error(
        "network.update failed: \(error.localizedDescription, privacy: .public)"
      )
    }
  }

  /// Replay the saved apply; an on-demand start has no app to apply it.
  private func replayAcceptedConfig(appGroup: URL) {
    var platform: [String: Any] = [:]
    if let data = try? Data(
      contentsOf: appGroup.appendingPathComponent("shared_state.json")
    ),
      let object = try? JSONSerialization.jsonObject(with: data)
        as? [String: Any]
    {
      platform["externalController"] =
        object["externalController"] as? String ?? ""
      let cors = object["externalControllerCors"] as? Bool ?? false
      platform["externalControllerCors"] = [
        "allowOrigins": cors ? ["*"] : [],
        "allowPrivateNetwork": cors,
      ]
    }
    do {
      try coreCall(
        "config.apply",
        params: ["source": ["replay": ["platform": platform]]],
        timeout: 20
      )
      logger.info("replayed the saved config")
    } catch {
      logger.error(
        "config replay failed: \(error.localizedDescription, privacy: .public)"
      )
    }
  }

  /// The addresses and DNS are the ones `makeSettings` installed.
  private func startCoreTun(handle: UInt64, synced: SyncedVpnOptions) throws {
    var address = ["198.18.0.1/30"]
    var dns = ["198.18.0.2"]
    if synced.ipv6 {
      address.append("fdfe:dcba:9876::1/126")
      dns.append("fdfe:dcba:9876::2")
    }
    var params: [String: Any] = [
      "source": ["kind": "inherited", "handle": NSNumber(value: handle)],
      "mtu": synced.effectiveMtu,
      "address": address,
      "dns": dns,
    ]
    if !synced.congestionController.isEmpty {
      params["congestionController"] = synced.congestionController
    }
    if synced.loopbackDevice {
      params["loopbackAddress"] = "10.7.0.1"
      address.append("10.7.0.2/24")
      params["address"] = address
    }
    try coreCall("tun.start", params: params, timeout: 15)
  }

  /// One JSON-RPC call, waited on synchronously. Never call this from
  /// the deliver callback: answers arrive there, one at a time, so a
  /// call made inside it could never be answered.
  @discardableResult
  private func coreCall(
    _ method: String,
    params: [String: Any]? = nil,
    timeout: TimeInterval
  ) throws -> [String: Any] {
    rpcLock.lock()
    let session = rpcSession
    let maxMessage = rpcMaxMessage
    rpcNextId += 1
    let id = rpcNextId
    let call = CoreCall()
    if session != 0 {
      rpcPending[id] = call
    }
    rpcLock.unlock()
    guard session != 0 else {
      throw PacketTunnelError.coreSessionFailed
    }
    var envelope: [String: Any] = [
      "jsonrpc": "2.0",
      "id": id,
      "method": method,
    ]
    if let params {
      envelope["params"] = params
    }
    let frame: Data
    do {
      frame = try JSONSerialization.data(withJSONObject: envelope)
    } catch {
      removePending(id)
      throw error
    }
    if maxMessage > 0 && frame.count > maxMessage {
      removePending(id)
      throw PacketTunnelError.coreCallFailed(
        method: method,
        message: "\(frame.count) bytes, more than the \(maxMessage) the core takes"
      )
    }
    let sent = frame.withUnsafeBytes { bytes in
      concord_send(
        session,
        bytes.baseAddress?.assumingMemoryBound(to: UInt8.self),
        frame.count
      )
    }
    guard sent != 0 else {
      removePending(id)
      throw PacketTunnelError.coreSessionFailed
    }
    if call.answered.wait(timeout: .now() + timeout) == .timedOut {
      rpcLock.lock()
      let response = call.response
      rpcPending.removeValue(forKey: id)
      rpcLock.unlock()
      guard let response else {
        sendCoreNotification("$/cancel", params: ["id": id])
        throw PacketTunnelError.coreCallTimedOut(method: method)
      }
      return try checkedResponse(response, method: method)
    }
    rpcLock.lock()
    let response = call.response
    rpcLock.unlock()
    guard let response else {
      throw PacketTunnelError.coreSessionFailed
    }
    return try checkedResponse(response, method: method)
  }

  private func sendCoreNotification(_ method: String, params: [String: Any]) {
    rpcLock.lock()
    let session = rpcSession
    rpcLock.unlock()
    guard session != 0,
      let frame = try? JSONSerialization.data(withJSONObject: [
        "jsonrpc": "2.0",
        "method": method,
        "params": params,
      ])
    else {
      return
    }
    _ = frame.withUnsafeBytes { bytes in
      concord_send(
        session,
        bytes.baseAddress?.assumingMemoryBound(to: UInt8.self),
        frame.count
      )
    }
  }

  private func removePending(_ id: Int) {
    rpcLock.lock()
    rpcPending.removeValue(forKey: id)
    rpcLock.unlock()
  }

  private func checkedResponse(
    _ response: [String: Any],
    method: String
  ) throws -> [String: Any] {
    guard let error = response["error"] as? [String: Any] else {
      return response
    }
    // A validation issue says more than the envelope message, as in
    // the Android client's failure().
    let data = error["data"] as? [String: Any]
    let issues = data?["issues"] as? [[String: Any]]
    let message =
      (issues?.first)?["message"] as? String
      ?? error["message"] as? String
      ?? "unknown error"
    throw PacketTunnelError.coreCallFailed(method: method, message: message)
  }

  /// Runs on a core thread and must not block. Anything without a
  /// numeric id — a `$/event`, or an error the core could not tie to a
  /// call — has nothing waiting on it here.
  private func receiveCoreMessage(_ data: Data) {
    guard
      let message = try? JSONSerialization.jsonObject(with: data)
        as? [String: Any],
      let id = (message["id"] as? NSNumber)?.intValue
    else {
      return
    }
    rpcLock.lock()
    let call = rpcPending.removeValue(forKey: id)
    call?.response = message
    rpcLock.unlock()
    call?.answered.signal()
  }

  // MARK: - Tunnel descriptor

  private func tunnelFileDescriptor() -> Int32? {
    if let number = packetFlow.value(forKeyPath: "socket.fileDescriptor")
      as? NSNumber,
      number.int32Value > 0
    {
      return number.int32Value
    }
    return scanForTunnelFileDescriptor()
  }

  /// Finds the utun control socket among this process's descriptors,
  /// the way the previous NECore did when the KVO path is unavailable.
  private func scanForTunnelFileDescriptor() -> Int32? {
    var controlInfo = ctl_info()
    withUnsafeMutablePointer(to: &controlInfo.ctl_name) {
      $0.withMemoryRebound(
        to: CChar.self,
        capacity: MemoryLayout.size(ofValue: $0.pointee)
      ) {
        _ = strcpy($0, "com.apple.net.utun_control")
      }
    }
    for fileDescriptor: Int32 in 0...1024 {
      var address = sockaddr_ctl()
      var result: Int32 = -1
      var length = socklen_t(MemoryLayout.size(ofValue: address))
      withUnsafeMutablePointer(to: &address) {
        $0.withMemoryRebound(to: sockaddr.self, capacity: 1) {
          result = getpeername(fileDescriptor, $0, &length)
        }
      }
      if result != 0 || address.sc_family != AF_SYSTEM {
        continue
      }
      if controlInfo.ctl_id == 0 {
        result = ioctl(fileDescriptor, CTLIOCGINFO, &controlInfo)
        if result != 0 {
          continue
        }
      }
      if address.sc_id == controlInfo.ctl_id {
        return fileDescriptor
      }
    }
    return nil
  }

  // MARK: - Memory pressure

  private func startMemoryPressureSource() {
    memoryPressureSource?.cancel()
    let source = DispatchSource.makeMemoryPressureSource(
      eventMask: [.normal, .warning, .critical],
      queue: .global(qos: .utility)
    )
    source.setEventHandler { [weak self] in
      guard let data = self?.memoryPressureSource?.data else {
        return
      }
      let level: Int32
      if data.contains(.critical) {
        level = 3
      } else if data.contains(.warning) {
        level = 2
      } else {
        level = 0
      }
      concord_memory_pressure(level)
    }
    memoryPressureSource = source
    source.resume()
  }
}

private enum PacketTunnelError: LocalizedError {
  case appGroupUnavailable
  case missingToken
  case coreStartFailed(Int32)
  case coreListenFailed(Int32)
  case missingFileDescriptor
  case adoptFailed
  case providerReleased
  case coreSessionFailed
  case coreCallFailed(method: String, message: String)
  case coreCallTimedOut(method: String)

  var errorDescription: String? {
    switch self {
    case .appGroupUnavailable:
      return "App Group container not found"
    case .missingToken:
      return "Missing or invalid core token"
    case .coreStartFailed(let code):
      return "Concord core failed to start (\(code))"
    case .coreListenFailed(let code):
      return "Concord core failed to listen (\(code))"
    case .missingFileDescriptor:
      return "Could not determine tunnel file descriptor"
    case .adoptFailed:
      return "Concord core refused the tunnel descriptor"
    case .providerReleased:
      return "Packet tunnel provider was released during start"
    case .coreSessionFailed:
      return "Concord core session could not be opened or was lost"
    case .coreCallFailed(let method, let message):
      return "\(method) failed: \(message)"
    case .coreCallTimedOut(let method):
      return "\(method) did not answer in time"
    }
  }
}
