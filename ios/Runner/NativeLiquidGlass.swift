import Flutter
import UIKit

/// iOS's own Liquid Glass (UIGlassEffect, iOS 26+) as a platform view,
/// replacing prism_ui's shader panes on iOS: the shader capture path
/// (per-frame backdrop readback) is what made scrolling stutter.
/// Below iOS 26 it falls back to a system material blur, still native.
final class NativeLiquidGlassFactory: NSObject, FlutterPlatformViewFactory {
  func createArgsCodec() -> FlutterMessageCodec & NSObjectProtocol {
    FlutterStandardMessageCodec.sharedInstance()
  }

  func create(
    withFrame frame: CGRect,
    viewIdentifier viewId: Int64,
    arguments args: Any?
  ) -> FlutterPlatformView {
    NativeLiquidGlassView(frame: frame, arguments: args as? [String: Any])
  }
}

final class NativeLiquidGlassView: NSObject, FlutterPlatformView {
  private let container: UIView
  private let effectView: UIVisualEffectView
  private let capsule: Bool
  private let radii: [CGFloat]

  init(frame: CGRect, arguments: [String: Any]?) {
    let tintValue = (arguments?["tint"] as? NSNumber)?.intValue ?? 0
    let clear = (arguments?["clear"] as? NSNumber)?.boolValue ?? false
    let dark = (arguments?["dark"] as? NSNumber)?.boolValue ?? false
    capsule = (arguments?["capsule"] as? NSNumber)?.boolValue ?? true
    radii = (arguments?["radii"] as? [NSNumber])?.map { CGFloat($0.doubleValue) }
      ?? [0, 0, 0, 0]

    let tint = UIColor(
      red: CGFloat((tintValue >> 16) & 0xFF) / 255,
      green: CGFloat((tintValue >> 8) & 0xFF) / 255,
      blue: CGFloat(tintValue & 0xFF) / 255,
      alpha: CGFloat((tintValue >> 24) & 0xFF) / 255
    )

    let effect: UIVisualEffect
    if #available(iOS 26.0, *) {
      let glass = UIGlassEffect(style: clear ? .clear : .regular)
      glass.tintColor = tint
      glass.isInteractive = false
      effect = glass
    } else {
      effect = UIBlurEffect(style: .systemUltraThinMaterial)
    }

    effectView = UIVisualEffectView(effect: effect)
    effectView.isUserInteractionEnabled = false
    effectView.clipsToBounds = true
    if #unavailable(iOS 26.0) {
      // No glass tint below iOS 26; wash the material with it instead.
      effectView.contentView.backgroundColor = tint
    }

    container = UIView(frame: frame)
    container.isUserInteractionEnabled = false
    container.backgroundColor = .clear
    container.overrideUserInterfaceStyle = dark ? .dark : .light
    effectView.frame = container.bounds
    effectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    container.addSubview(effectView)
    super.init()
    applyCorners()
  }

  func view() -> UIView {
    // Flutter resizes the container; keep the corner shape in sync.
    applyCorners()
    return container
  }

  private func applyCorners() {
    let bounds = container.bounds
    let radius: CGFloat
    var masked: CACornerMask = []
    if capsule {
      radius = min(bounds.width, bounds.height) / 2
      masked = [
        .layerMinXMinYCorner, .layerMaxXMinYCorner,
        .layerMinXMaxYCorner, .layerMaxXMaxYCorner,
      ]
    } else {
      // radii: topLeft, topRight, bottomLeft, bottomRight. CALayer takes
      // one radius; use the largest and mask the corners that have one.
      radius = radii.max() ?? 0
      if radii.count == 4 {
        if radii[0] > 0 { masked.insert(.layerMinXMinYCorner) }
        if radii[1] > 0 { masked.insert(.layerMaxXMinYCorner) }
        if radii[2] > 0 { masked.insert(.layerMinXMaxYCorner) }
        if radii[3] > 0 { masked.insert(.layerMaxXMaxYCorner) }
      }
    }
    effectView.layer.cornerRadius = radius
    effectView.layer.maskedCorners = masked
    effectView.layer.cornerCurve = .continuous
  }
}
