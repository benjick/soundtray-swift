import Foundation

enum DeviceType: String, Codable, CaseIterable {
    case input
    case output
}

struct AudioDevice: Identifiable, Codable, Equatable {
    static let inputSuffix = "_input"

    let uid: String
    let name: String
    let deviceType: DeviceType

    var id: String { uid }

    /// Creates a UID for an input device by appending the input suffix
    static func inputUID(from baseUID: String) -> String {
        baseUID + inputSuffix
    }

    /// Extracts the base hardware UID from a potentially suffixed UID
    static func baseUID(from uid: String, type: DeviceType) -> String {
        if type == .input && uid.hasSuffix(inputSuffix) {
            return String(uid.dropLast(inputSuffix.count))
        }
        return uid
    }
}
