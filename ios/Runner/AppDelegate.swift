import Flutter
import UIKit
import UserNotifications

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate,
  FlutterSceneLifeCycleDelegate
{
  private var sceneNotificationPayload: String?

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    guard let registrar = engineBridge.pluginRegistry.registrar(forPlugin: "ObservatoryReleaseNotifications") else {
      return
    }

    registrar.addSceneDelegate(self)
    let sceneNotifications = FlutterMethodChannel(
      name: "observatory/release_notification_scene",
      binaryMessenger: registrar.messenger()
    )
    sceneNotifications.setMethodCallHandler { [weak self] call, result in
      guard call.method == "takeLaunchPayload" else {
        result(FlutterMethodNotImplemented)
        return
      }
      let payload = self?.sceneNotificationPayload
      self?.sceneNotificationPayload = nil
      result(payload)
    }
  }

  func scene(
    _ scene: UIScene,
    willConnectTo session: UISceneSession,
    options connectionOptions: UIScene.ConnectionOptions?
  ) -> Bool {
    if let response = connectionOptions?.notificationResponse,
       response.actionIdentifier == UNNotificationDefaultActionIdentifier {
      sceneNotificationPayload = response.notification.request.content.userInfo["payload"] as? String
    }
    return false
  }
}
