import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    excludeAppDataFromBackup()
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  /// Questions, SBD, scores and sheet pictures live in Application Support
  /// (database, images) and never go to iCloud (AGENTS.md rule 7). The flag
  /// on a folder covers everything inside it; set again on every launch.
  private func excludeAppDataFromBackup() {
    let manager = FileManager.default
    for directory in [FileManager.SearchPathDirectory.applicationSupportDirectory, .documentDirectory] {
      do {
        var url = try manager.url(
          for: directory, in: .userDomainMask, appropriateFor: nil, create: true)
        var values = URLResourceValues()
        values.isExcludedFromBackup = true
        try url.setResourceValues(values)
      } catch {
        NSLog("1001bode: could not exclude app data from iCloud backup")
      }
    }
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
  }
}
