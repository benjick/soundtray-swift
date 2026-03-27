import IOBluetooth

// Private IOBluetooth functions for controlling power state
@_silgen_name("IOBluetoothPreferenceSetControllerPowerState")
func IOBluetoothPreferenceSetControllerPowerState(_ state: CInt)

@_silgen_name("IOBluetoothPreferenceGetControllerPowerState")
func IOBluetoothPreferenceGetControllerPowerState() -> CInt

@MainActor
class BluetoothManager {
    static let shared = BluetoothManager()

    var isEnabled: Bool {
        IOBluetoothPreferenceGetControllerPowerState() == 1
    }

    func toggle() {
        let newState: CInt = isEnabled ? 0 : 1
        IOBluetoothPreferenceSetControllerPowerState(newState)
    }
}
