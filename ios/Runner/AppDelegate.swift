import UIKit
import Flutter

@UIApplicationMain
@objc class AppDelegate: FlutterAppDelegate {
  var methodChannel: FlutterMethodChannel!

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)

    let crashPluginRegistry = registrar(forPlugin: "Crasher")!
    registerCrashPlugin(with: crashPluginRegistry)

    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  @objc func registerCrashPlugin(with registrar: FlutterPluginRegistrar) {
    methodChannel = FlutterMethodChannel(name: "com.datadoghq.shopistFlutter.crasher",
                                       binaryMessenger: registrar.messenger())
    methodChannel.setMethodCallHandler { call, result in
      // swiftlint:disable:next force_try
      try! self.handle(methodCall: call, result: result)
    }
  }

  func handle(methodCall: FlutterMethodCall, result: FlutterResult) throws {
    switch methodCall.method {
    case "crash":
      let crashValue: Int? = nil
      _ = crashValue! + 5
    default:
      break
    }
  }
}
