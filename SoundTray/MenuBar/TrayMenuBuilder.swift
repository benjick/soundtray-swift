import AppKit

@MainActor
class TrayMenuBuilder {
    private weak var appState: AppState?

    var onProfileSelected: ((UUID?) -> Void)?
    var onDeviceSelected: ((AudioDevice) -> Void)?
    var onResumeAutoSwitching: (() -> Void)?
    var onDismissError: (() -> Void)?
    var onLaunchAtLoginToggled: (() -> Void)?
    var onOpenProfileCreator: (() -> Void)?
    var onBluetoothToggled: (() -> Void)?
    var onOpenBluetoothSettings: (() -> Void)?
    var onQuit: (() -> Void)?

    init(appState: AppState) {
        self.appState = appState
    }

    func buildMenu() -> NSMenu {
        let menu = NSMenu()

        if let error = appState?.lastError {
            let errorItem = NSMenuItem(
                title: "⚠ \(error)",
                action: #selector(dismissErrorClicked(_:)),
                keyEquivalent: ""
            )
            errorItem.target = self
            menu.addItem(errorItem)
            menu.addItem(NSMenuItem.separator())
        }

        addProfileSection(to: menu)
        menu.addItem(NSMenuItem.separator())
        addDeviceSubmenus(to: menu)
        menu.addItem(NSMenuItem.separator())
        addBluetoothSection(to: menu)
        menu.addItem(NSMenuItem.separator())
        addSettingsSection(to: menu)
        menu.addItem(NSMenuItem.separator())
        addQuitItem(to: menu)

        return menu
    }

    private func addProfileSection(to menu: NSMenu) {
        guard let appState = appState else { return }

        for profile in appState.config.profiles {
            let item = NSMenuItem(
                title: profile.name,
                action: #selector(profileItemClicked(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = profile.id
            item.state = appState.config.activeProfileId == profile.id ? .on : .off
            menu.addItem(item)
        }

        let noProfileItem = NSMenuItem(
            title: "No Profile",
            action: #selector(noProfileClicked(_:)),
            keyEquivalent: ""
        )
        noProfileItem.target = self
        noProfileItem.state = appState.config.activeProfileId == nil ? .on : .off
        menu.addItem(noProfileItem)

        if appState.userOverrideActive && appState.activeProfile != nil {
            menu.addItem(NSMenuItem.separator())
            let resumeItem = NSMenuItem(
                title: "Resume Auto-Switching",
                action: #selector(resumeAutoSwitchingClicked(_:)),
                keyEquivalent: ""
            )
            resumeItem.target = self
            menu.addItem(resumeItem)
        }
    }

    private func addDeviceSubmenus(to menu: NSMenu) {
        guard let appState = appState else { return }

        let outputSubmenu = NSMenu()
        let outputDevices = appState.connectedDevices(ofType: .output)

        for device in outputDevices {
            let item = NSMenuItem(
                title: appState.displayName(for: device.uid, type: .output),
                action: #selector(deviceItemClicked(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = device
            item.state = appState.currentOutputDevice?.uid == device.uid ? .on : .off
            outputSubmenu.addItem(item)
        }

        let outputItem = NSMenuItem(title: "Output", action: nil, keyEquivalent: "")
        outputItem.submenu = outputSubmenu
        menu.addItem(outputItem)

        let inputSubmenu = NSMenu()
        let inputDevices = appState.connectedDevices(ofType: .input)

        for device in inputDevices {
            let item = NSMenuItem(
                title: appState.displayName(for: device.uid, type: .input),
                action: #selector(deviceItemClicked(_:)),
                keyEquivalent: ""
            )
            item.target = self
            item.representedObject = device
            item.state = appState.currentInputDevice?.uid == device.uid ? .on : .off
            inputSubmenu.addItem(item)
        }

        let inputItem = NSMenuItem(title: "Input", action: nil, keyEquivalent: "")
        inputItem.submenu = inputSubmenu
        menu.addItem(inputItem)
    }

    private func addSettingsSection(to menu: NSMenu) {
        let launchAtLoginItem = NSMenuItem(
            title: "Launch at Login",
            action: #selector(launchAtLoginClicked(_:)),
            keyEquivalent: ""
        )
        launchAtLoginItem.target = self
        launchAtLoginItem.state = LaunchAtLoginManager.shared.isEnabled ? .on : .off
        menu.addItem(launchAtLoginItem)

        let profileCreatorItem = NSMenuItem(
            title: "Open Profile Creator...",
            action: #selector(openProfileCreatorClicked(_:)),
            keyEquivalent: ""
        )
        profileCreatorItem.target = self
        menu.addItem(profileCreatorItem)
    }

    private func addBluetoothSection(to menu: NSMenu) {
        let bluetoothItem = NSMenuItem(
            title: "Bluetooth enabled",
            action: #selector(bluetoothClicked(_:)),
            keyEquivalent: ""
        )
        bluetoothItem.target = self
        bluetoothItem.state = BluetoothManager.shared.isEnabled ? .on : .off
        menu.addItem(bluetoothItem)

        let openBluetoothItem = NSMenuItem(
            title: "Open Bluetooth...",
            action: #selector(openBluetoothSettingsClicked(_:)),
            keyEquivalent: ""
        )
        openBluetoothItem.target = self
        menu.addItem(openBluetoothItem)
    }

    private func addQuitItem(to menu: NSMenu) {
        let quitItem = NSMenuItem(
            title: "Quit SoundTray",
            action: #selector(quitClicked(_:)),
            keyEquivalent: "q"
        )
        quitItem.target = self
        menu.addItem(quitItem)
    }

    @objc private func profileItemClicked(_ sender: NSMenuItem) {
        guard let profileId = sender.representedObject as? UUID else { return }
        onProfileSelected?(profileId)
    }

    @objc private func noProfileClicked(_ sender: NSMenuItem) {
        onProfileSelected?(nil)
    }

    @objc private func resumeAutoSwitchingClicked(_ sender: NSMenuItem) {
        onResumeAutoSwitching?()
    }

    @objc private func dismissErrorClicked(_ sender: NSMenuItem) {
        onDismissError?()
    }

    @objc private func deviceItemClicked(_ sender: NSMenuItem) {
        guard let device = sender.representedObject as? AudioDevice else { return }
        onDeviceSelected?(device)
    }

    @objc private func launchAtLoginClicked(_ sender: NSMenuItem) {
        onLaunchAtLoginToggled?()
    }

    @objc private func openProfileCreatorClicked(_ sender: NSMenuItem) {
        onOpenProfileCreator?()
    }

    @objc private func bluetoothClicked(_ sender: NSMenuItem) {
        onBluetoothToggled?()
    }

    @objc private func openBluetoothSettingsClicked(_ sender: NSMenuItem) {
        onOpenBluetoothSettings?()
    }

    @objc private func quitClicked(_ sender: NSMenuItem) {
        onQuit?()
    }
}
