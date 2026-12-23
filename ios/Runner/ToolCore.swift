import Foundation
import os

/// In-app Core: same Concord library as the extension, linked into
/// the Runner. Dart opens sessions in-process over FFI
/// (`concord_open`), so there is no socket to listen on and no token
/// handshake; this only starts the Core, once per process, as early
/// as launch so a cold start finds it already up.
final class ToolCore {
  static let shared = ToolCore()

  private let logger = Logger(
    subsystem: Bundle.main.bundleIdentifier ?? "love.muyu.flclash",
    category: "ToolCore"
  )
  private let queue = DispatchQueue(label: "love.muyu.flclash.tool-core")
  private var started = false

  private init() {}

  func startInBackground() {
    queue.async { [self] in
      _ = startIfNeeded()
    }
  }

  func start(completion: @escaping (Bool) -> Void) {
    queue.async { [self] in
      let running = startIfNeeded()
      DispatchQueue.main.async {
        completion(running)
      }
    }
  }

  private func startIfNeeded() -> Bool {
    if started {
      return true
    }
    let result = concord_start(nil)
    guard result == 0 else {
      logger.error("tool concord_start failed: \(result, privacy: .public)")
      return false
    }
    started = true
    logger.info("tool core started")
    return true
  }
}
