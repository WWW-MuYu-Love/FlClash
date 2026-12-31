import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    let registry = engineBridge.pluginRegistry
    GeneratedPluginRegistrant.register(with: registry)
    if let registrar = registry.registrar(forPlugin: "\(TunnelPlugin.self)") {
      TunnelPlugin.register(with: registrar)
    }
    if let registrar = registry.registrar(forPlugin: "NativeTabBar") {
      registrar.register(
        NativeTabBarFactory(messenger: registrar.messenger()),
        withId: NativeTabBarFactory.viewType
      )
    }
    if let registrar = registry.registrar(forPlugin: "\(UpdateSharePlugin.self)") {
      UpdateSharePlugin.register(with: registrar)
    }
  }
}
