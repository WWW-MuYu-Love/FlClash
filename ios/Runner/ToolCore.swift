import Foundation
import Security
import os

/// In-app tool Core: same Concord library as the extension, for
/// validation/conversion with the VPN off. Own socket, never applies
/// a config; listener stays up (concord_listen is once per process).
final class ToolCore {
  static let shared = ToolCore()

  private let logger = Logger(
    subsystem: Bundle.main.bundleIdentifier ?? "love.muyu.flclash",
    category: "ToolCore"
  )
  private let queue = DispatchQueue(label: "love.muyu.flclash.tool-core")
  private var token: String?
  private var socketPath: String?
  private var listening = false
  private var started = false

  private init() {}

  func socket(completion: @escaping ([String: Any]?) -> Void) {
    queue.async { [self] in
      let reply = startIfNeeded()
      DispatchQueue.main.async {
        completion(reply)
      }
    }
  }

  private func startIfNeeded() -> [String: Any]? {
    if listening, let token, let socketPath {
      return reply(path: socketPath, token: token)
    }
    if !started {
      let startResult = concord_start(nil)
      guard startResult == 0 else {
        logger.error(
          "tool concord_start failed: \(startResult, privacy: .public)"
        )
        return nil
      }
      started = true
    }
    let path = TunnelControl.containerFile("tool.sock").path
    let token = Self.makeToken()
    // Stale socket file from a previous run.
    try? FileManager.default.removeItem(atPath: path)
    let listenResult = path.withCString { pathPointer in
      token.withCString { tokenPointer in
        concord_listen(pathPointer, tokenPointer)
      }
    }
    guard listenResult == 0 || listenResult == -4 else {
      logger.error(
        "tool concord_listen failed: \(listenResult, privacy: .public)"
      )
      return nil
    }
    self.token = token
    socketPath = path
    listening = true
    logger.info("tool core listening")
    return reply(path: path, token: token)
  }

  private func reply(path: String, token: String) -> [String: Any] {
    [
      "path": path,
      "token": token,
      "running": true,
      "wanted": true,
      "manualStop": false,
      "starting": false,
    ]
  }

  private static func makeToken() -> String {
    var bytes = [UInt8](repeating: 0, count: 16)
    if SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
      == errSecSuccess
    {
      return bytes.map { String(format: "%02x", $0) }.joined()
    }
    return UUID().uuidString
      .replacingOccurrences(of: "-", with: "")
      .lowercased()
  }
}
