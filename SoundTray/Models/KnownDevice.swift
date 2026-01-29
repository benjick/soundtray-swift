import Foundation

struct KnownDevice: Identifiable, Codable, Equatable {
    let uid: String
    let systemName: String
    var customName: String?
    let deviceType: DeviceType

    var id: String { uid }

    var displayName: String {
        customName ?? systemName
    }
}
