import SwiftUI

struct AddDeviceSheet: View {
    let deviceType: DeviceType
    let appState: AppState
    let existingUIDs: Set<String>
    let onSelect: (String) -> Void
    @Environment(\.dismiss) private var dismiss

    var availableConnectedDevices: [AudioDevice] {
        appState.connectedDevices(ofType: deviceType)
            .filter { !existingUIDs.contains($0.uid) }
    }

    var availableKnownDevices: [KnownDevice] {
        appState.config.knownDevices
            .filter { $0.deviceType == deviceType }
            .filter { !existingUIDs.contains($0.uid) }
            .filter { !appState.isDeviceConnected(uid: $0.uid) }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Add \(deviceType == .output ? "Output" : "Input") Device")
                .font(.headline)

            if availableConnectedDevices.isEmpty && availableKnownDevices.isEmpty {
                Text("No devices available to add")
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                if !availableConnectedDevices.isEmpty {
                    Text("Connected Devices")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    ForEach(availableConnectedDevices) { device in
                        Button(action: {
                            onSelect(device.uid)
                            dismiss()
                        }) {
                            HStack {
                                ConnectionIndicator(isConnected: true)
                                Text(appState.displayName(for: device.uid, type: deviceType))
                                Spacer()
                            }
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.plain)
                    }
                }

                if !availableKnownDevices.isEmpty {
                    if !availableConnectedDevices.isEmpty {
                        Divider()
                    }

                    Text("Known Disconnected Devices")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)

                    ForEach(availableKnownDevices) { device in
                        Button(action: {
                            onSelect(device.uid)
                            dismiss()
                        }) {
                            HStack {
                                ConnectionIndicator(isConnected: false)
                                Text(device.displayName)
                                Spacer()
                                Text("Disconnected")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            .padding(.vertical, 4)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }

            HStack {
                Spacer()
                Button("Cancel") {
                    dismiss()
                }
            }
        }
        .padding()
        .frame(width: 300)
    }
}
