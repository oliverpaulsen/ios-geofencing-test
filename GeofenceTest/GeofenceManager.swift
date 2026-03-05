import Foundation
import CoreLocation
import UserNotifications

class GeofenceManager: NSObject, ObservableObject, CLLocationManagerDelegate {
    static let shared = GeofenceManager()

    private let locationManager = CLLocationManager()
    private let regionIdentifier = "GeofenceTestRegion"

    private let latKey = "geofence_lat"
    private let lngKey = "geofence_lng"
    private let radiusKey = "geofence_radius"

    @Published var logContents: String = ""
    @Published var isMonitoring: Bool = false
    @Published var authorizationStatus: String = "Unknown"

    private var monitoredLat: Double {
        get { UserDefaults.standard.double(forKey: latKey) }
        set { UserDefaults.standard.set(newValue, forKey: latKey) }
    }

    private var monitoredLng: Double {
        get { UserDefaults.standard.double(forKey: lngKey) }
        set { UserDefaults.standard.set(newValue, forKey: lngKey) }
    }

    private var logFileURL: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
        return docs.appendingPathComponent("geofence_log.txt")
    }

    override init() {
        super.init()
        locationManager.delegate = self
        locationManager.allowsBackgroundLocationUpdates = true
        locationManager.pausesLocationUpdatesAutomatically = false
        syncMonitoringState()
        reloadLog()
        updateAuthStatus()
    }

    func requestPermission() {
        locationManager.requestAlwaysAuthorization()
    }

    func startMonitoring(lat: Double, lng: Double, radius: Double) {
        requestPermission()

        monitoredLat = lat
        monitoredLng = lng

        let coordinate = CLLocationCoordinate2D(latitude: lat, longitude: lng)
        let clampedRadius = min(radius, locationManager.maximumRegionMonitoringDistance)
        let region = CLCircularRegion(center: coordinate, radius: clampedRadius, identifier: regionIdentifier)
        region.notifyOnEntry = true
        region.notifyOnExit = true

        locationManager.startMonitoring(for: region)
        isMonitoring = true
        appendLog("STARTED monitoring | lat: \(lat), lng: \(lng), radius: \(clampedRadius)m")
    }

    func stopMonitoring() {
        for region in locationManager.monitoredRegions {
            locationManager.stopMonitoring(for: region)
        }
        isMonitoring = false
        appendLog("STOPPED monitoring")
    }

    // MARK: - CLLocationManagerDelegate

    func locationManagerDidChangeAuthorization(_ manager: CLLocationManager) {
        updateAuthStatus()
    }

    func locationManager(_ manager: CLLocationManager, didEnterRegion region: CLRegion) {
        let message = "ENTERED | lat: \(monitoredLat), lng: \(monitoredLng)"
        appendLog(message)
        sendNotification(title: "Geofence ENTERED", body: message)
    }

    func locationManager(_ manager: CLLocationManager, didExitRegion region: CLRegion) {
        let message = "LEFT    | lat: \(monitoredLat), lng: \(monitoredLng)"
        appendLog(message)
        sendNotification(title: "Geofence LEFT", body: message)
    }

    func locationManager(_ manager: CLLocationManager, monitoringDidFailFor region: CLRegion?, withError error: Error) {
        appendLog("ERROR   | \(error.localizedDescription)")
    }

    func locationManager(_ manager: CLLocationManager, didFailWithError error: Error) {
        appendLog("ERROR   | \(error.localizedDescription)")
    }

    // MARK: - Helpers

    private func syncMonitoringState() {
        isMonitoring = locationManager.monitoredRegions.contains { $0.identifier == regionIdentifier }
    }

    private func updateAuthStatus() {
        switch locationManager.authorizationStatus {
        case .notDetermined: authorizationStatus = "Not Determined"
        case .restricted: authorizationStatus = "Restricted"
        case .denied: authorizationStatus = "Denied"
        case .authorizedWhenInUse: authorizationStatus = "When In Use"
        case .authorizedAlways: authorizationStatus = "Always"
        @unknown default: authorizationStatus = "Unknown"
        }
    }

    private func appendLog(_ message: String) {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]
        let timestamp = formatter.string(from: Date())
        let line = "\(timestamp) | \(message)\n"

        if let handle = try? FileHandle(forWritingTo: logFileURL) {
            handle.seekToEndOfFile()
            if let data = line.data(using: .utf8) {
                handle.write(data)
            }
            handle.closeFile()
        } else {
            try? line.write(to: logFileURL, atomically: true, encoding: .utf8)
        }

        DispatchQueue.main.async {
            self.reloadLog()
        }
    }

    func reloadLog() {
        logContents = (try? String(contentsOf: logFileURL, encoding: .utf8)) ?? "(no log entries yet)"
    }

    func clearLog() {
        try? FileManager.default.removeItem(at: logFileURL)
        reloadLog()
    }

    private func sendNotification(title: String, body: String) {
        let content = UNMutableNotificationContent()
        content.title = title
        content.body = body
        content.sound = .default

        let request = UNNotificationRequest(
            identifier: UUID().uuidString,
            content: content,
            trigger: nil
        )

        UNUserNotificationCenter.current().add(request) { error in
            if let error = error {
                print("Notification error: \(error)")
            }
        }
    }
}
