import AppKit

@MainActor
class AppDelegate: NSObject, NSApplicationDelegate {
    private let appState = AppState()
    private let menuBarController = MenuBarController()
    private let profileCreatorController = ProfileCreatorWindowController()
    private let audioManager = AudioDeviceManager.shared
    private let configManager = ConfigManager.shared
    private var autoSwitchService: AutoSwitchService?

    func applicationDidFinishLaunching(_ notification: Notification) {
        loadConfig()
        setupAudioManager()
        refreshDevices()
        menuBarController.setup(appState: appState)
        profileCreatorController.setup(appState: appState)

        autoSwitchService = AutoSwitchService(appState: appState)
        autoSwitchService?.start()

        if appState.activeProfile != nil {
            autoSwitchService?.checkAndAutoSwitch()
        }

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleOpenProfileCreator),
            name: .openProfileCreator,
            object: nil
        )

        NotificationCenter.default.addObserver(
            self,
            selector: #selector(handleProfileActivated),
            name: .profileActivated,
            object: nil
        )
    }

    func applicationWillTerminate(_ notification: Notification) {
        audioManager.stopListening()
        autoSwitchService?.stop()
    }

    private func loadConfig() {
        appState.config = configManager.load()
    }

    private func setupAudioManager() {
        audioManager.onDevicesChanged = { [weak self] in
            self?.handleDevicesChanged()
        }

        audioManager.onDefaultOutputChanged = { [weak self] in
            self?.handleDefaultDeviceChanged()
        }

        audioManager.onDefaultInputChanged = { [weak self] in
            self?.handleDefaultDeviceChanged()
        }

        audioManager.startListening()
    }

    private func refreshDevices() {
        appState.connectedDevices = audioManager.getAllDevices()
        appState.currentOutputDevice = audioManager.getDefaultOutputDevice()
        appState.currentInputDevice = audioManager.getDefaultInputDevice()

        let added = configManager.updateKnownDevices(config: &appState.config, connectedDevices: appState.connectedDevices)
        let removed = configManager.cleanKnownDevices(config: &appState.config, connectedDevices: appState.connectedDevices)

        if added || removed {
            configManager.save(appState.config)
        }
    }

    private func handleDevicesChanged() {
        refreshDevices()
        menuBarController.updateMenu()
        autoSwitchService?.checkAndAutoSwitch()
    }

    private func handleDefaultDeviceChanged() {
        appState.currentOutputDevice = audioManager.getDefaultOutputDevice()
        appState.currentInputDevice = audioManager.getDefaultInputDevice()
        menuBarController.updateMenu()
    }

    @objc private func handleOpenProfileCreator() {
        profileCreatorController.showWindow()
    }

    @objc private func handleProfileActivated() {
        autoSwitchService?.checkAndAutoSwitch()
        menuBarController.updateMenu()
    }
}
