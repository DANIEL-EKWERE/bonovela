import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  private var guardChannel: FlutterMethodChannel?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      // iOS can't block screenshots; the reader hides the chapter while the
      // screen is recorded or mirrored, and is told when a screenshot is taken.
      let channel = FlutterMethodChannel(name: "bonovela/screen_guard", binaryMessenger: controller.binaryMessenger)
      channel.setMethodCallHandler { call, result in
        switch call.method {
        case "isCaptured": result(UIScreen.main.isCaptured)
        case "protect", "release": result(nil)
        default: result(FlutterMethodNotImplemented)
        }
      }
      guardChannel = channel
      NotificationCenter.default.addObserver(
        forName: UIScreen.capturedDidChangeNotification, object: nil, queue: .main
      ) { [weak self] _ in
        self?.guardChannel?.invokeMethod("captureChanged", arguments: UIScreen.main.isCaptured)
      }
      NotificationCenter.default.addObserver(
        forName: UIApplication.userDidTakeScreenshotNotification, object: nil, queue: .main
      ) { [weak self] _ in
        self?.guardChannel?.invokeMethod("screenshot", arguments: nil)
      }
    }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
