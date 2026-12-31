import Flutter
import UIKit

/// The native half of `shareUpdatePackage` in `lib/common/ios_update.dart`:
/// the system share sheet for a downloaded update package, which SideKite
/// or Files installs from there. The app cannot replace itself.
@MainActor
final class UpdateSharePlugin: NSObject, FlutterPlugin {
  static func register(with registrar: FlutterPluginRegistrar) {
    let plugin = UpdateSharePlugin()
    registrar.addMethodCallDelegate(
      plugin,
      channel: FlutterMethodChannel(
        name: channelName("update"), binaryMessenger: registrar.messenger()))
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    switch call.method {
    case "shareFile":
      let path = (call.arguments as? [String: Any])?["path"] as? String
      shareFile(path: path, result: result)
    default:
      result(FlutterMethodNotImplemented)
    }
  }

  private func shareFile(path: String?, result: @escaping FlutterResult) {
    guard let path, FileManager.default.fileExists(atPath: path) else {
      result(
        FlutterError(code: "share_failed", message: "file not found", details: nil))
      return
    }
    guard let presenter = Self.topViewController() else {
      result(
        FlutterError(
          code: "share_failed", message: "no view controller", details: nil))
      return
    }
    let sheet = UIActivityViewController(
      activityItems: [URL(fileURLWithPath: path)], applicationActivities: nil)
    // iPad presents the sheet as a popover and needs an anchor.
    sheet.popoverPresentationController?.sourceView = presenter.view
    sheet.popoverPresentationController?.sourceRect = CGRect(
      x: presenter.view.bounds.midX, y: presenter.view.bounds.midY, width: 0,
      height: 0)
    presenter.present(sheet, animated: true) {
      result(true)
    }
  }

  private static func topViewController() -> UIViewController? {
    let root =
      UIApplication.shared.connectedScenes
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
}
