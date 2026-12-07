import Flutter
import Security
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private static let hasLaunchedKey = "sure_app.has_launched_before"

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    clearKeychainOnFreshInstall()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// iOS Keychain items survive app uninstall, while UserDefaults is wiped.
  /// On a fresh install (or reinstall), clear leftover Keychain tokens so the
  /// user is not silently logged back in.
  private func clearKeychainOnFreshInstall() {
    let defaults = UserDefaults.standard
    guard !defaults.bool(forKey: Self.hasLaunchedKey) else { return }
    let secClasses = [
      kSecClassGenericPassword,
      kSecClassInternetPassword,
      kSecClassCertificate,
      kSecClassKey,
      kSecClassIdentity,
    ]
    for secClass in secClasses {
      SecItemDelete([kSecClass as String: secClass] as CFDictionary)
    }
    defaults.set(true, forKey: Self.hasLaunchedKey)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "DeviceCaps") {
      DeviceCapsChannel.register(messenger: registrar.messenger())
    }
  }
}

/// Accessibility facts Flutter doesn't expose (Reduce Transparency), used to
/// pick the glass tier. See lib/core/platform/device_caps.dart.
final class DeviceCapsChannel: NSObject, FlutterStreamHandler {
  private static var instance: DeviceCapsChannel?
  private var sink: FlutterEventSink?

  static func register(messenger: FlutterBinaryMessenger) {
    let handler = DeviceCapsChannel()
    instance = handler
    FlutterMethodChannel(name: "sure_app/device_caps", binaryMessenger: messenger)
      .setMethodCallHandler { call, result in
        guard call.method == "read" else { return result(FlutterMethodNotImplemented) }
        result(["reduceTransparency": UIAccessibility.isReduceTransparencyEnabled])
      }
    FlutterEventChannel(name: "sure_app/reduce_transparency", binaryMessenger: messenger)
      .setStreamHandler(handler)
  }

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    sink = events
    NotificationCenter.default.addObserver(
      self, selector: #selector(changed),
      name: UIAccessibility.reduceTransparencyStatusDidChangeNotification, object: nil)
    events(UIAccessibility.isReduceTransparencyEnabled)
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    NotificationCenter.default.removeObserver(self)
    sink = nil
    return nil
  }

  @objc private func changed() {
    sink?(UIAccessibility.isReduceTransparencyEnabled)
  }
}
