import SwiftUI

struct DeviceItem: View {
    let profileDevice: ProfileDevice
    let priority: Int
    let isConnected: Bool
    let displayName: String
    let onRename: (String) -> Void
    let onRemove: () -> Void

    @State private var isEditing = false
    @State private var editedName = ""

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: "line.3.horizontal")
                .foregroundStyle(.secondary)
                .font(.caption)

            Text("\(priority)")
                .font(.caption)
                .foregroundStyle(.secondary)
                .frame(width: 16)

            ConnectionIndicator(isConnected: isConnected)

            if isEditing {
                TextField("Device name", text: $editedName)
                    .textFieldStyle(.plain)
                    .onSubmit {
                        if !editedName.isEmpty {
                            onRename(editedName)
                        }
                        isEditing = false
                    }
                    .onExitCommand {
                        isEditing = false
                    }
            } else {
                Text(displayName)
                    .lineLimit(1)
            }

            Spacer()

            if !isConnected {
                Text("Disconnected")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.secondary.opacity(0.2))
                    .cornerRadius(4)
            }

            Button(action: {
                editedName = profileDevice.customName ?? displayName
                isEditing = true
            }) {
                Image(systemName: "pencil")
                    .font(.caption)
            }
            .buttonStyle(.plain)

            Button(action: onRemove) {
                Image(systemName: "trash")
                    .font(.caption)
            }
            .buttonStyle(.plain)
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background(Color.primary.opacity(0.05))
        .cornerRadius(6)
    }
}
