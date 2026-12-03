import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "HapticsPlugin") {
      HapticsPlugin.register(with: registrar)
    }
  }
}

/// Haptics on the `rumad/haptics` channel. Flutter's own `HapticFeedback`
/// creates view-less feedback generators, which iOS deprecated in 17.5 and
/// which stay silent (https://github.com/flutter/flutter/issues/157442).
/// These are attached to the Flutter view instead.
final class HapticsPlugin: NSObject, FlutterPlugin {
  private weak var registrar: FlutterPluginRegistrar?

  init(registrar: FlutterPluginRegistrar) {
    self.registrar = registrar
  }

  static func register(with registrar: FlutterPluginRegistrar) {
    let channel = FlutterMethodChannel(
      name: "rumad/haptics", binaryMessenger: registrar.messenger())
    registrar.addMethodCallDelegate(HapticsPlugin(registrar: registrar), channel: channel)
  }

  func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
    let view = registrar?.viewController?.view
    let arg = call.arguments as? String
    switch call.method {
    case "impact":
      let style: UIImpactFeedbackGenerator.FeedbackStyle =
        switch arg {
        case "medium": .medium
        case "heavy": .heavy
        default: .light
        }
      let generator: UIImpactFeedbackGenerator
      if #available(iOS 17.5, *), let view {
        generator = UIImpactFeedbackGenerator(style: style, view: view)
      } else {
        generator = UIImpactFeedbackGenerator(style: style)
      }
      generator.impactOccurred()
      result(nil)
    case "notify":
      let type: UINotificationFeedbackGenerator.FeedbackType =
        switch arg {
        case "success": .success
        case "warning": .warning
        default: .error
        }
      let generator: UINotificationFeedbackGenerator
      if #available(iOS 17.5, *), let view {
        generator = UINotificationFeedbackGenerator(view: view)
      } else {
        generator = UINotificationFeedbackGenerator()
      }
      generator.notificationOccurred(type)
      result(nil)
    default:
      result(FlutterMethodNotImplemented)
    }
  }
}
