import Foundation

@MainActor
class ConfigManager {
    static let shared = ConfigManager()

    private let fileManager = FileManager.default

    private var configDirectory: URL {
        let appSupport = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first!
        return appSupport.appendingPathComponent("SoundTray", isDirectory: true)
    }

    private var configFileURL: URL {
        configDirectory.appendingPathComponent("config.json")
    }

    private init() {}

    func load() -> Config {
        guard fileManager.fileExists(atPath: configFileURL.path) else {
            return .empty
        }

        do {
            let data = try Data(contentsOf: configFileURL)
            let decoder = JSONDecoder()
            return try decoder.decode(Config.self, from: data)
        } catch {
            print("Failed to load config: \(error)")
            return .empty
        }
    }

    func save(_ config: Config) {
        do {
            if !fileManager.fileExists(atPath: configDirectory.path) {
                try fileManager.createDirectory(at: configDirectory, withIntermediateDirectories: true)
            }

            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            let data = try encoder.encode(config)
            try data.write(to: configFileURL, options: .atomic)
        } catch {
            print("Failed to save config: \(error)")
        }
    }

    /// Removes known devices that are neither connected nor referenced in any profile.
    /// Returns true if any devices were removed.
    @discardableResult
    func cleanKnownDevices(config: inout Config, connectedDevices: [AudioDevice]) -> Bool {
        let countBefore = config.knownDevices.count
        let connectedUIDs = Set(connectedDevices.map { $0.uid })
        let referencedUIDs = Set(
            config.profiles.flatMap { profile in
                profile.inputDevices.map { $0.uid } + profile.outputDevices.map { $0.uid }
            }
        )
        let keepUIDs = connectedUIDs.union(referencedUIDs)
        config.knownDevices.removeAll { !keepUIDs.contains($0.uid) }
        return config.knownDevices.count != countBefore
    }

    /// Adds newly connected devices to known devices cache.
    /// Returns true if any devices were added.
    @discardableResult
    func updateKnownDevices(config: inout Config, connectedDevices: [AudioDevice]) -> Bool {
        var added = false
        for device in connectedDevices {
            if !config.knownDevices.contains(where: { $0.uid == device.uid }) {
                let knownDevice = KnownDevice(
                    uid: device.uid,
                    systemName: device.name,
                    customName: nil,
                    deviceType: device.deviceType
                )
                config.knownDevices.append(knownDevice)
                added = true
            }
        }
        return added
    }
}
