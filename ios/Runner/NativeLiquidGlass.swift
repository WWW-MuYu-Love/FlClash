import Flutter
import UIKit

/// iOS's own Liquid Glass (UIGlassEffect, iOS 26+) as a platform view,
/// used when the theme's glass style is set to iOS native instead of
/// prism_ui's shader. Dart only asks for it on iOS 26+; the material
/// fallback below is just a safety net.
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

/// Flutter creates platform views at a provisional frame and resizes
/// them later without asking again, so the corner shape has to follow
/// every layout, not the frame at creation.
private final class NativeLiquidGlassContainer: UIView {
  var onLayout: (() -> Void)?

  override func layoutSubviews() {
    super.layoutSubviews()
    onLayout?()
  }
}

final class NativeLiquidGlassView: NSObject, FlutterPlatformView {
  private let container: NativeLiquidGlassContainer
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

    container = NativeLiquidGlassContainer(frame: frame)
    container.isUserInteractionEnabled = false
    container.backgroundColor = .clear
    container.overrideUserInterfaceStyle = dark ? .dark : .light
    effectView.frame = container.bounds
    effectView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
    container.addSubview(effectView)
    super.init()
    container.onLayout = { [weak self] in self?.applyCorners() }
    applyCorners()
  }

  func view() -> UIView {
    container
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
    for layer in [container.layer, effectView.layer] {
      layer.cornerRadius = radius
      layer.maskedCorners = masked
      layer.cornerCurve = .continuous
    }
    container.clipsToBounds = true
  }
}
