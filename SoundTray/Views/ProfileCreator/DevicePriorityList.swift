import SwiftUI

struct DevicePriorityList: View {
    let title: String
    let deviceType: DeviceType
    @Binding var devices: [ProfileDevice]
    let appState: AppState
    let onAddDevice: () -> Void
    let onSave: () -> Void

    @State private var dropTargetIndex: Int?
    @State private var draggingIndex: Int?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack {
                Text(title)
                    .font(.headline)

                Spacer()

                Button(action: onAddDevice) {
                    Label("Add Device", systemImage: "plus")
                        .font(.caption)
                }
                .buttonStyle(.plain)
            }
            .padding(.bottom, 8)

            if devices.isEmpty {
                Text("No devices added")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .center)
                    .padding(.vertical, 20)
            } else {
                VStack(spacing: 0) {
                    ForEach(Array(devices.enumerated()), id: \.element.uid) { index, device in
                        VStack(spacing: 0) {
                            // Drop zone above this item (hide if this is the dragged item or the one after it)
                            DropZone(
                                isVisible: draggingIndex != nil && index != draggingIndex && index != (draggingIndex ?? -1) + 1,
                                isTargeted: dropTargetIndex == index,
                                onDrop: { uid in
                                    performDrop(draggedUID: uid, toIndex: index)
                                },
                                onTargetChanged: { isTargeted in
                                    if isTargeted {
                                        dropTargetIndex = index
                                    } else if dropTargetIndex == index {
                                        dropTargetIndex = nil
                                    }
                                }
                            )

                            DeviceItem(
                                profileDevice: device,
                                priority: index + 1,
                                isConnected: appState.isDeviceConnected(uid: device.uid),
                                displayName: appState.displayName(for: device.uid, type: deviceType),
                                onRename: { newName in
                                    devices[index].customName = newName
                                    updateKnownDeviceCustomName(uid: device.uid, customName: newName)
                                    onSave()
                                },
                                onRemove: {
                                    devices.remove(at: index)
                                    onSave()
                                }
                            )
                            .opacity(draggingIndex == index ? 0.4 : 1.0)
                            .onDrag {
                                draggingIndex = index
                                return NSItemProvider(object: device.uid as NSString)
                            }
                        }
                    }

                    // Drop zone at the end (hide if dragging last item)
                    DropZone(
                        isVisible: draggingIndex != nil && draggingIndex != devices.count - 1,
                        isTargeted: dropTargetIndex == devices.count,
                        onDrop: { uid in
                            performDrop(draggedUID: uid, toIndex: devices.count)
                        },
                        onTargetChanged: { isTargeted in
                            if isTargeted {
                                dropTargetIndex = devices.count
                            } else if dropTargetIndex == devices.count {
                                dropTargetIndex = nil
                            }
                        }
                    )
                }
                .onDrop(of: [.text], isTargeted: nil) { _ in
                    draggingIndex = nil
                    dropTargetIndex = nil
                    return false
                }
            }
        }
    }

    private func performDrop(draggedUID: String, toIndex: Int) {
        guard let fromIndex = devices.firstIndex(where: { $0.uid == draggedUID }) else {
            draggingIndex = nil
            dropTargetIndex = nil
            return
        }

        let targetIndex = toIndex > fromIndex ? toIndex - 1 : toIndex

        if fromIndex != targetIndex {
            withAnimation(.easeInOut(duration: 0.2)) {
                let item = devices.remove(at: fromIndex)
                devices.insert(item, at: targetIndex)
            }
            onSave()
        }

        draggingIndex = nil
        dropTargetIndex = nil
    }

    private func updateKnownDeviceCustomName(uid: String, customName: String) {
        if let index = appState.config.knownDevices.firstIndex(where: { $0.uid == uid }) {
            appState.config.knownDevices[index].customName = customName
        }
    }
}

struct DropZone: View {
    let isVisible: Bool
    let isTargeted: Bool
    let onDrop: (String) -> Void
    let onTargetChanged: (Bool) -> Void

    var body: some View {
        RoundedRectangle(cornerRadius: 2)
            .fill(isTargeted ? Color.accentColor : Color.accentColor.opacity(0.3))
            .frame(maxWidth: .infinity)
            .frame(height: isVisible ? 24 : 0)
            .clipped()
            .animation(.easeOut(duration: 0.2), value: isVisible)
            .dropDestination(for: String.self) { items, _ in
                guard let uid = items.first else { return false }
                onDrop(uid)
                return true
            } isTargeted: { targeted in
                onTargetChanged(targeted)
            }
    }
}
