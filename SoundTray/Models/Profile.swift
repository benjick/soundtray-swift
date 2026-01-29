import Foundation

struct ProfileDevice: Identifiable, Codable, Equatable {
    let uid: String
    var customName: String?

    var id: String { uid }
}

struct Profile: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var inputDevices: [ProfileDevice]
    var outputDevices: [ProfileDevice]

    init(name: String) {
        self.id = UUID()
        self.name = name
        self.inputDevices = []
        self.outputDevices = []
    }

    init(id: UUID, name: String, inputDevices: [ProfileDevice], outputDevices: [ProfileDevice]) {
        self.id = id
        self.name = name
        self.inputDevices = inputDevices
        self.outputDevices = outputDevices
    }

    func devices(for type: DeviceType) -> [ProfileDevice] {
        type == .output ? outputDevices : inputDevices
    }
}
