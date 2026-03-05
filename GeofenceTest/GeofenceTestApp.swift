import SwiftUI
import UserNotifications
import CoreLocation

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        // Initialize the shared manager early so its CLLocationManager delegate
        // is ready to receive geofence events on background launch.
        _ = GeofenceManager.shared

        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
            print("Notifications permitted: \(granted)")
        }

        // Log if launched due to a location event
        if let _ = launchOptions?[.location] {
            GeofenceManager.shared.reloadLog()
        }

        return true
    }
}

@main
struct GeofenceTestApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
