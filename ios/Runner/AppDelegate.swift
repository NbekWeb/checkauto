import Flutter
import UIKit
import YandexMapsMobile

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    // Configure Yandex MapKit safely
    if let apiKey = Bundle.main.object(forInfoDictionaryKey: "YANDEX_MAPS_API_KEY") as? String, !apiKey.isEmpty {
      YMKMapKit.setLocale("ru_RU") 
      YMKMapKit.setApiKey(apiKey)
    }
    GeneratedPluginRegistrant.register(with: self)
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
