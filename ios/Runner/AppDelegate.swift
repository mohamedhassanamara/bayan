import CoreLocation
import Flutter
import UIKit
import UserNotifications
import workmanager_apple

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let compass = Compass()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // without this a tapped reminder opens the app but not its page
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    // iOS decides when this runs; the app also plans again every time it opens
    WorkmanagerPlugin.registerPeriodicTask(withIdentifier: "app.bayan.bayan.refresh", frequency: NSNumber(value: 6 * 60 * 60))
    WorkmanagerPlugin.setPluginRegistrantCallback { registry in GeneratedPluginRegistrant.register(with: registry) }
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    if let r = engineBridge.pluginRegistry.registrar(forPlugin: "BayanCompass") {
      FlutterEventChannel(name: "app.bayan/compass", binaryMessenger: r.messenger()).setStreamHandler(compass)
    }
  }
}

/// Sends [magnetic heading, error in degrees or -1, 0]. The magnetic heading
/// needs no location permission; true north is worked out in Dart.
class Compass: NSObject, FlutterStreamHandler, CLLocationManagerDelegate {
  private let manager = CLLocationManager()
  private var sink: FlutterEventSink?

  func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
    guard CLLocationManager.headingAvailable() else { return FlutterError(code: "none", message: nil, details: nil) }
    sink = events
    manager.delegate = self
    manager.headingFilter = 0.5
    manager.startUpdatingHeading()
    return nil
  }

  func onCancel(withArguments arguments: Any?) -> FlutterError? {
    manager.stopUpdatingHeading()
    sink = nil
    return nil
  }

  func locationManager(_ manager: CLLocationManager, didUpdateHeading h: CLHeading) {
    sink?([h.magneticHeading, h.headingAccuracy, 0.0])
  }

  func locationManagerShouldDisplayHeadingCalibration(_ manager: CLLocationManager) -> Bool { true }
}
