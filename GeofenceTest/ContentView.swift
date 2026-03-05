import SwiftUI

struct ContentView: View {
    @ObservedObject private var manager = GeofenceManager.shared

    @State private var latitude: String = "48.2082"
    @State private var longitude: String = "16.3738"
    @State private var radius: String = "100"

    var body: some View {
        NavigationView {
            VStack(spacing: 16) {
                // Status
                HStack {
                    Circle()
                        .fill(manager.isMonitoring ? Color.green : Color.gray)
                        .frame(width: 12, height: 12)
                    Text(manager.isMonitoring ? "Monitoring Active" : "Monitoring Inactive")
                        .font(.headline)
                    Spacer()
                }
                .padding(.horizontal)

                Text("Location permission: \(manager.authorizationStatus)")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)

                // Input fields
                GroupBox("Geofence Configuration") {
                    VStack(spacing: 8) {
                        HStack {
                            Text("Latitude")
                                .frame(width: 80, alignment: .leading)
                            TextField("Latitude", text: $latitude)
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.decimalPad)
                        }
                        HStack {
                            Text("Longitude")
                                .frame(width: 80, alignment: .leading)
                            TextField("Longitude", text: $longitude)
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.decimalPad)
                        }
                        HStack {
                            Text("Radius (m)")
                                .frame(width: 80, alignment: .leading)
                            TextField("Radius", text: $radius)
                                .textFieldStyle(.roundedBorder)
                                .keyboardType(.decimalPad)
                        }
                    }
                }
                .padding(.horizontal)

                // Buttons
                HStack(spacing: 12) {
                    Button(action: startMonitoring) {
                        Label("Start", systemImage: "location.fill")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.green)
                    .disabled(manager.isMonitoring)

                    Button(action: { manager.stopMonitoring() }) {
                        Label("Stop", systemImage: "location.slash")
                            .frame(maxWidth: .infinity)
                    }
                    .buttonStyle(.borderedProminent)
                    .tint(.red)
                    .disabled(!manager.isMonitoring)
                }
                .padding(.horizontal)

                // Log
                GroupBox("Event Log") {
                    ScrollViewReader { proxy in
                        ScrollView {
                            Text(manager.logContents)
                                .font(.system(.caption, design: .monospaced))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .id("logBottom")
                        }
                        .onChange(of: manager.logContents) { _ in
                            proxy.scrollTo("logBottom", anchor: .bottom)
                        }
                    }
                }
                .padding(.horizontal)

                Button("Clear Log", role: .destructive) {
                    manager.clearLog()
                }
                .font(.caption)
            }
            .padding(.vertical)
            .navigationTitle("Geofence Test")
            .navigationBarTitleDisplayMode(.inline)
        }
    }

    private func startMonitoring() {
        guard let lat = Double(latitude),
              let lng = Double(longitude),
              let rad = Double(radius) else { return }
        manager.startMonitoring(lat: lat, lng: lng, radius: rad)
    }
}
