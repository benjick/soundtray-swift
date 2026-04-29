import AppKit

@MainActor
class MenuBarController: NSObject {
    private var statusItem: NSStatusItem?
    private var menuBuilder: TrayMenuBuilder?

    weak var appState: AppState?

    func setup(appState: AppState) {
        self.appState = appState

        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)

        if let button = statusItem?.button {
            button.image = NSImage(systemSymbolName: "speaker.wave.2", accessibilityDescription: "SoundTray")
        }

        menuBuilder = TrayMenuBuilder(appState: appState)
        menuBuilder?.onProfileSelected = { [weak self] profileId in
            self?.handleProfileSelected(profileId)
        }
        menuBuilder?.onDeviceSelected = { [weak self] device in
            self?.handleDeviceSelected(device)
        }
        menuBuilder?.onLaunchAtLoginToggled = { [weak self] in
            self?.handleLaunchAtLoginToggled()
        }
        menuBuilder?.onOpenProfileCreator = { [weak self] in
            self?.handleOpenProfileCreator()
        }
        menuBuilder?.onResumeAutoSwitching = { [weak self] in
            self?.handleResumeAutoSwitching()
        }
        menuBuilder?.onDismissError = { [weak self] in
            self?.handleDismissError()
        }
        menuBuilder?.onBluetoothToggled = { [weak self] in
            self?.handleBluetoothToggled()
        }
        menuBuilder?.onOpenBluetoothSettings = {
            if let url = URL(string: "x-apple.systempreferences:com.apple.BluetoothSettings") {
                NSWorkspace.shared.open(url)
            }
        }
        menuBuilder?.onQuit = {
            NSApplication.shared.terminate(nil)
        }

        updateMenu()
    }

    func updateMenu() {
        guard let menuBuilder = menuBuilder else { return }
        let menu = menuBuilder.buildMenu()
        menu.delegate = self
        statusItem?.menu = menu
        updateTitle()
    }

    func updateTitle() {
        guard let appState = appState else { return }

        if let profile = appState.activeProfile {
            if appState.userOverrideActive {
                statusItem?.button?.title = " \(profile.name) (paused)"
            } else {
                statusItem?.button?.title = " \(profile.name)"
            }
        } else {
            statusItem?.button?.title = ""
        }
    }

    private func handleProfileSelected(_ profileId: UUID?) {
        guard let appState = appState else { return }
        appState.setActiveProfile(profileId)
        ConfigManager.shared.save(appState.config)
        updateMenu()
        NotificationCenter.default.post(name: .profileActivated, object: nil)
    }

    private func handleDeviceSelected(_ device: AudioDevice) {
        guard let appState = appState else { return }

        appState.lastError = nil

        do {
            try AudioDeviceManager.shared.setDefaultDevice(uid: device.uid, type: device.deviceType)

            if let profile = appState.activeProfile {
                let profileDevices = profile.devices(for: device.deviceType)

                if !profileDevices.contains(where: { $0.uid == device.uid }) {
                    appState.userOverrideActive = true
                }
            }

            updateMenu()
        } catch {
            appState.lastError = "Failed to switch \(device.deviceType)"
            updateMenu()
        }
    }

    private func handleLaunchAtLoginToggled() {
        LaunchAtLoginManager.shared.toggle()
        updateMenu()
    }

    private func handleOpenProfileCreator() {
        NotificationCenter.default.post(name: .openProfileCreator, object: nil)
    }

    private func handleResumeAutoSwitching() {
        appState?.userOverrideActive = false
        updateMenu()
        NotificationCenter.default.post(name: .profileActivated, object: nil)
    }

    private func handleBluetoothToggled() {
        BluetoothManager.shared.toggle()
        updateMenu()
    }

    private func handleDismissError() {
        appState?.lastError = nil
        updateMenu()
    }
}

extension MenuBarController: NSMenuDelegate {
    func menuNeedsUpdate(_ menu: NSMenu) {
        guard let menuBuilder = menuBuilder else { return }
        menu.removeAllItems()
        let fresh = menuBuilder.buildMenu()
        for item in fresh.items {
            fresh.removeItem(item)
            menu.addItem(item)
        }
    }
}

extension Notification.Name {
    static let profileActivated = Notification.Name("profileActivated")
    static let openProfileCreator = Notification.Name("openProfileCreator")
}
