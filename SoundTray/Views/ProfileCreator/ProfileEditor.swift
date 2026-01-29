import SwiftUI

struct ProfileEditor: View {
    @Binding var profile: Profile
    let isActive: Bool
    let appState: AppState
    let onActivate: () -> Void
    let onDeactivate: () -> Void
    let onDelete: () -> Void
    let onSave: () -> Void

    @State private var showingDeleteConfirmation = false
    @State private var showingAddOutputDevice = false
    @State private var showingAddInputDevice = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                HStack {
                    TextField("Profile Name", text: $profile.name)
                        .textFieldStyle(.roundedBorder)
                        .font(.title2)
                        .onChange(of: profile.name) { _, _ in
                            onSave()
                        }

                    Spacer()

                    if isActive {
                        Text("Active")
                            .font(.caption)
                            .padding(.horizontal, 8)
                            .padding(.vertical, 4)
                            .background(Color.green.opacity(0.2))
                            .foregroundColor(.green)
                            .cornerRadius(4)

                        Button("Deactivate") {
                            onDeactivate()
                        }
                    } else {
                        Button("Activate") {
                            onActivate()
                        }
                        .buttonStyle(.borderedProminent)
                    }

                    Button(role: .destructive) {
                        showingDeleteConfirmation = true
                    } label: {
                        Image(systemName: "trash")
                    }
                }

                Divider()

                DevicePriorityList(
                    title: "OUTPUT DEVICES",
                    deviceType: .output,
                    devices: $profile.outputDevices,
                    appState: appState,
                    onAddDevice: { showingAddOutputDevice = true },
                    onSave: onSave
                )

                DevicePriorityList(
                    title: "INPUT DEVICES",
                    deviceType: .input,
                    devices: $profile.inputDevices,
                    appState: appState,
                    onAddDevice: { showingAddInputDevice = true },
                    onSave: onSave
                )

                Spacer()
            }
            .padding()
        }
        .confirmationDialog("Delete Profile", isPresented: $showingDeleteConfirmation) {
            Button("Delete", role: .destructive) {
                onDelete()
            }
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Are you sure you want to delete \"\(profile.name)\"? This action cannot be undone.")
        }
        .sheet(isPresented: $showingAddOutputDevice) {
            AddDeviceSheet(
                deviceType: .output,
                appState: appState,
                existingUIDs: Set(profile.outputDevices.map { $0.uid }),
                onSelect: { uid in
                    profile.outputDevices.append(ProfileDevice(uid: uid, customName: nil))
                    onSave()
                }
            )
        }
        .sheet(isPresented: $showingAddInputDevice) {
            AddDeviceSheet(
                deviceType: .input,
                appState: appState,
                existingUIDs: Set(profile.inputDevices.map { $0.uid }),
                onSelect: { uid in
                    profile.inputDevices.append(ProfileDevice(uid: uid, customName: nil))
                    onSave()
                }
            )
        }
    }
}
