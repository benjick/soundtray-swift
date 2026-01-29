import Foundation

enum AudioError: Error, LocalizedError {
    case deviceNotFound
    case failedToGetProperty(OSStatus)
    case failedToSetProperty(OSStatus)
    case failedToAddListener(OSStatus)

    var errorDescription: String? {
        switch self {
        case .deviceNotFound:
            return "Audio device not found"
        case .failedToGetProperty(let status):
            return "Failed to get audio property: \(status)"
        case .failedToSetProperty(let status):
            return "Failed to set audio property: \(status)"
        case .failedToAddListener(let status):
            return "Failed to add audio listener: \(status)"
        }
    }
}
