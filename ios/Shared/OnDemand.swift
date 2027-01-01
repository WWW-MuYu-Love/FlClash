import NetworkExtension

struct OnDemandRule: Decodable, Equatable, Sendable {
  let kind: String?
  let ssid: String?
  let action: String

  /// None for a kind of network a phone's system does not know.
  var system: NEOnDemandRule? {
    let rule: NEOnDemandRule =
      action == "pause" ? NEOnDemandRuleDisconnect() : NEOnDemandRuleConnect()
    switch kind {
    case nil: rule.interfaceTypeMatch = .any
    case "wifi": rule.interfaceTypeMatch = .wiFi
    case "cellular": rule.interfaceTypeMatch = .cellular
    default: return nil
    }
    rule.ssidMatch = ssid.map { [$0] }
    return rule
  }
}

/// The iOS system tunnel options (NEVPNProtocol), as the app last saved them.
struct SystemTunnelOptions: Decodable, Equatable, Sendable {
  var includeAllNetworks = false
  var excludeLocalNetworks = false
  var excludeCellularServices = false
  var excludeApns = false
  var enforceRoutes = false

  init() {}

  init(from decoder: Decoder) throws {
    let values = try decoder.container(keyedBy: CodingKeys.self)
    includeAllNetworks = try values.decodeIfPresent(Bool.self, forKey: .includeAllNetworks) ?? false
    excludeLocalNetworks =
      try values.decodeIfPresent(Bool.self, forKey: .excludeLocalNetworks) ?? false
    excludeCellularServices =
      try values.decodeIfPresent(Bool.self, forKey: .excludeCellularServices) ?? false
    excludeApns = try values.decodeIfPresent(Bool.self, forKey: .excludeApns) ?? false
    enforceRoutes = try values.decodeIfPresent(Bool.self, forKey: .enforceRoutes) ?? false
  }

  private enum CodingKeys: String, CodingKey {
    case includeAllNetworks, excludeLocalNetworks, excludeCellularServices, excludeApns
    case enforceRoutes
  }

  /// Whether the configuration held anything else.
  @discardableResult
  func apply(to proto: NETunnelProviderProtocol) -> Bool {
    var changed = proto.includeAllNetworks != includeAllNetworks
    proto.includeAllNetworks = includeAllNetworks
    if #available(iOS 14.2, *) {
      changed =
        changed || proto.excludeLocalNetworks != excludeLocalNetworks
        || proto.enforceRoutes != enforceRoutes
      proto.excludeLocalNetworks = excludeLocalNetworks
      proto.enforceRoutes = enforceRoutes
    }
    if #available(iOS 16.4, *) {
      changed =
        changed || proto.excludeCellularServices != excludeCellularServices
        || proto.excludeAPNs != excludeApns
      proto.excludeCellularServices = excludeCellularServices
      proto.excludeAPNs = excludeApns
    }
    return changed
  }
}

struct OnDemand: Equatable, Sendable {
  var rules: [OnDemandRule] = []
  /// Whether the host says they pause the run in this network.
  var paused = false
  var systemTunnel = SystemTunnelOptions()

  var system: [NEOnDemandRule] { rules.compactMap(\.system) }

  private struct Standing: Decodable {
    struct Rules: Decodable {
      let rules: [OnDemandRule]?
    }

    let onDemand: Rules?
    let paused: Bool?
    let systemTunnel: SystemTunnelOptions?
  }

  static func read(in directory: URL) -> OnDemand? {
    let file = directory.appendingPathComponent("tunnel/standing.json")
    guard let data = try? Data(contentsOf: file),
      let standing = try? JSONDecoder().decode(Standing.self, from: data)
    else {
      return nil
    }
    return OnDemand(
      rules: standing.onDemand?.rules ?? [], paused: standing.paused ?? false,
      systemTunnel: standing.systemTunnel ?? SystemTunnelOptions())
  }
}
