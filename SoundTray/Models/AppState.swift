import Foundation

@Observable
@MainActor
class AppState {
    var config: Config
    var connectedDevices: [AudioDevice] = []
    var currentInputDevice: AudioDevice?
    var currentOutputDevice: AudioDevice?
    var userOverrideActive: Bool = false
    var lastError: String?

    var activeProfile: Profile? {
        guard let id = config.activeProfileId else { return nil }
        return config.profiles.first { $0.id == id }
    }

    var shouldAutoSwitch: Bool {
        config.activeProfileId != nil && !userOverrideActive
    }

    init(config: Config = .empty) {
        self.config = config
    }

    func setActiveProfile(_ profileId: UUID?) {
        config.activeProfileId = profileId
        userOverrideActive = false
    }

    func updateProfile(_ profile: Profile) {
        if let index = config.profiles.firstIndex(where: { $0.id == profile.id }) {
            config.profiles[index] = profile
        }
    }

    func addProfile(_ profile: Profile) {
        config.profiles.append(profile)
    }

    func deleteProfile(_ profileId: UUID) {
        config.profiles.removeAll { $0.id == profileId }
        if config.activeProfileId == profileId {
            config.activeProfileId = nil
        }
    }

    func connectedDevices(ofType type: DeviceType) -> [AudioDevice] {
        connectedDevices.filter { $0.deviceType == type }
    }

    func currentDevice(for type: DeviceType) -> AudioDevice? {
        type == .output ? currentOutputDevice : currentInputDevice
    }

    func isDeviceConnected(uid: String) -> Bool {
        connectedDevices.contains { $0.uid == uid }
    }

    func displayName(for uid: String, type: DeviceType) -> String {
        if let connected = connectedDevices.first(where: { $0.uid == uid }) {
            if let known = config.knownDevices.first(where: { $0.uid == uid }), known.customName != nil {
                return known.displayName
            }
            return connected.name
        }
        if let known = config.knownDevices.first(where: { $0.uid == uid }) {
            return known.displayName
        }
        return uid
    }
}
