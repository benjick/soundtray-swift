import Foundation
import CoreAudio

class AudioDeviceManager {
    static let shared = AudioDeviceManager()

    var onDevicesChanged: (() -> Void)?
    var onDefaultOutputChanged: (() -> Void)?
    var onDefaultInputChanged: (() -> Void)?

    private var listenerBlocks: [AudioObjectPropertySelector: AudioObjectPropertyListenerBlock] = [:]

    private init() {}

    // MARK: - Device Enumeration

    func getAllDevices() -> [AudioDevice] {
        var devices: [AudioDevice] = []

        guard let deviceIDs = getDeviceIDs() else { return devices }

        for deviceID in deviceIDs {
            guard let uid = getDeviceUID(deviceID: deviceID),
                  let name = getDeviceName(deviceID: deviceID) else {
                continue
            }

            let hasOutput = hasStreams(deviceID: deviceID, scope: kAudioDevicePropertyScopeOutput)
            let hasInput = hasStreams(deviceID: deviceID, scope: kAudioDevicePropertyScopeInput)

            if hasOutput {
                devices.append(AudioDevice(uid: uid, name: name, deviceType: .output))
            }
            if hasInput {
                devices.append(AudioDevice(uid: AudioDevice.inputUID(from: uid), name: name, deviceType: .input))
            }
        }

        return devices
    }

    private func getDeviceIDs() -> [AudioDeviceID]? {
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var dataSize: UInt32 = 0
        var status = AudioObjectGetPropertyDataSize(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0,
            nil,
            &dataSize
        )

        guard status == noErr else { return nil }

        let deviceCount = Int(dataSize) / MemoryLayout<AudioDeviceID>.size
        var deviceIDs = [AudioDeviceID](repeating: 0, count: deviceCount)

        status = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0,
            nil,
            &dataSize,
            &deviceIDs
        )

        guard status == noErr else { return nil }

        return deviceIDs
    }

    private func getDeviceUID(deviceID: AudioDeviceID) -> String? {
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyDeviceUID,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var uid: Unmanaged<CFString>?
        var dataSize = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)

        let status = AudioObjectGetPropertyData(
            deviceID,
            &propertyAddress,
            0,
            nil,
            &dataSize,
            &uid
        )

        guard status == noErr, let cfString = uid?.takeRetainedValue() else { return nil }
        return cfString as String
    }

    private func getDeviceName(deviceID: AudioDeviceID) -> String? {
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyDeviceNameCFString,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var name: Unmanaged<CFString>?
        var dataSize = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)

        let status = AudioObjectGetPropertyData(
            deviceID,
            &propertyAddress,
            0,
            nil,
            &dataSize,
            &name
        )

        guard status == noErr, let cfString = name?.takeRetainedValue() else { return nil }
        return cfString as String
    }

    private func hasStreams(deviceID: AudioDeviceID, scope: AudioObjectPropertyScope) -> Bool {
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyStreams,
            mScope: scope,
            mElement: kAudioObjectPropertyElementMain
        )

        var dataSize: UInt32 = 0
        let status = AudioObjectGetPropertyDataSize(
            deviceID,
            &propertyAddress,
            0,
            nil,
            &dataSize
        )

        return status == noErr && dataSize > 0
    }

    // MARK: - Get/Set Default Devices

    func getDefaultOutputDevice() -> AudioDevice? {
        guard let deviceID = getDefaultDeviceID(selector: kAudioHardwarePropertyDefaultOutputDevice),
              let uid = getDeviceUID(deviceID: deviceID),
              let name = getDeviceName(deviceID: deviceID) else {
            return nil
        }
        return AudioDevice(uid: uid, name: name, deviceType: .output)
    }

    func getDefaultInputDevice() -> AudioDevice? {
        guard let deviceID = getDefaultDeviceID(selector: kAudioHardwarePropertyDefaultInputDevice),
              let uid = getDeviceUID(deviceID: deviceID),
              let name = getDeviceName(deviceID: deviceID) else {
            return nil
        }
        return AudioDevice(uid: AudioDevice.inputUID(from: uid), name: name, deviceType: .input)
    }

    private func getDefaultDeviceID(selector: AudioObjectPropertySelector) -> AudioDeviceID? {
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: selector,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var deviceID: AudioDeviceID = 0
        var dataSize = UInt32(MemoryLayout<AudioDeviceID>.size)

        let status = AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0,
            nil,
            &dataSize,
            &deviceID
        )

        guard status == noErr else { return nil }
        return deviceID
    }

    func setDefaultDevice(uid: String, type: DeviceType) throws {
        let actualUID = AudioDevice.baseUID(from: uid, type: type)

        guard let deviceID = getDeviceID(forUID: actualUID) else {
            throw AudioError.deviceNotFound
        }

        let selector = type == .output
            ? kAudioHardwarePropertyDefaultOutputDevice
            : kAudioHardwarePropertyDefaultInputDevice

        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: selector,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var mutableDeviceID = deviceID
        let status = AudioObjectSetPropertyData(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            0,
            nil,
            UInt32(MemoryLayout<AudioDeviceID>.size),
            &mutableDeviceID
        )

        guard status == noErr else {
            throw AudioError.failedToSetProperty(status)
        }
    }

    private func getDeviceID(forUID uid: String) -> AudioDeviceID? {
        guard let deviceIDs = getDeviceIDs() else { return nil }

        for deviceID in deviceIDs {
            if let deviceUID = getDeviceUID(deviceID: deviceID), deviceUID == uid {
                return deviceID
            }
        }

        return nil
    }

    // MARK: - Listeners

    func startListening() {
        addListener(for: kAudioHardwarePropertyDevices) { [weak self] in
            self?.onDevicesChanged?()
        }
        addListener(for: kAudioHardwarePropertyDefaultOutputDevice) { [weak self] in
            self?.onDefaultOutputChanged?()
        }
        addListener(for: kAudioHardwarePropertyDefaultInputDevice) { [weak self] in
            self?.onDefaultInputChanged?()
        }
    }

    func stopListening() {
        let selectors = Array(listenerBlocks.keys)
        for selector in selectors {
            removeListener(for: selector)
        }
    }

    private func addListener(for selector: AudioObjectPropertySelector, callback: @escaping () -> Void) {
        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: selector,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        let block: AudioObjectPropertyListenerBlock = { _, _ in
            Task { @MainActor in
                callback()
            }
        }

        listenerBlocks[selector] = block

        let status = AudioObjectAddPropertyListenerBlock(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            nil,
            block
        )

        if status != noErr {
            print("Failed to add listener for \(selector): \(status)")
        }
    }

    private func removeListener(for selector: AudioObjectPropertySelector) {
        guard let block = listenerBlocks[selector] else { return }

        var propertyAddress = AudioObjectPropertyAddress(
            mSelector: selector,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        AudioObjectRemovePropertyListenerBlock(
            AudioObjectID(kAudioObjectSystemObject),
            &propertyAddress,
            nil,
            block
        )

        listenerBlocks[selector] = nil
    }
}
