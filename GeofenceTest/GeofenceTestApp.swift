import SwiftUI
import UserNotifications

@main
struct GeofenceTestApp: App {
    init() {
        UNUserNotificationCenter.current().requestAuthorization(options: [.alert, .sound, .badge]) { granted, error in
            if let error = error {
                print("Notification permission error: \(error)")
            }
            print("Notifications permitted: \(granted)")
        }
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
