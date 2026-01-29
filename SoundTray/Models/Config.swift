import Foundation

struct Config: Codable {
    var profiles: [Profile]
    var knownDevices: [KnownDevice]
    var activeProfileId: UUID?

    static let empty = Config(profiles: [], knownDevices: [], activeProfileId: nil)
}
