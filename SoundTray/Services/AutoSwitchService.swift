import Foundation

@MainActor
class AutoSwitchService {
    private weak var appState: AppState?
    private var pollTimer: Timer?

    init(appState: AppState) {
        self.appState = appState
    }

    func start() {
        pollTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.poll()
            }
        }
    }

    func stop() {
        pollTimer?.invalidate()
        pollTimer = nil
    }

    private func poll() {
        detectExternalChange()
        checkAndAutoSwitch()
    }

    func checkAndAutoSwitch() {
        guard let appState = appState,
              appState.shouldAutoSwitch,
              let profile = appState.activeProfile else {
            return
        }

        for deviceType in DeviceType.allCases {
            let profileDevices = profile.devices(for: deviceType)
            guard !profileDevices.isEmpty else { continue }

            for profileDevice in profileDevices {
                if appState.isDeviceConnected(uid: profileDevice.uid) {
                    if appState.currentDevice(for: deviceType)?.uid != profileDevice.uid {
                        do {
                            try AudioDeviceManager.shared.setDefaultDevice(uid: profileDevice.uid, type: deviceType)
                        } catch {
                            appState.lastError = "Auto-switch failed for \(deviceType)"
                        }
                    }
                    break
                }
            }
        }
    }

    func detectExternalChange() {
        guard let appState = appState,
              let profile = appState.activeProfile,
              !appState.userOverrideActive else {
            return
        }

        for deviceType in DeviceType.allCases {
            let profileDevices = profile.devices(for: deviceType)
            guard !profileDevices.isEmpty,
                  let current = appState.currentDevice(for: deviceType) else {
                continue
            }

            if !profileDevices.contains(where: { $0.uid == current.uid }) {
                appState.userOverrideActive = true
                return
            }
        }
    }
}
