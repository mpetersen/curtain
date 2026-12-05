import CoreMediaIO
import Foundation

/// Watches whether any app is using a camera, via Core Media IO's
/// `kCMIODevicePropertyDeviceIsRunningSomewhere`. Reading it needs no camera
/// permission, and Curtain never opens the camera itself.
@MainActor
final class CameraMonitor {
    private(set) var inUse = false
    var onChange: ((Bool) -> Void)?

    private var listeners: [CMIOObjectID: CMIOObjectPropertyListenerBlock] = [:]

    init() {
        var address = Self.address(kCMIOHardwarePropertyDevices)
        CMIOObjectAddPropertyListenerBlock(CMIOObjectID(kCMIOObjectSystemObject), &address, .main) { [weak self] _, _ in
            MainActor.assumeIsolated { self?.refresh() }
        }
        refresh()
    }

    /// Re-reads the device list, starts watching new cameras and recomputes `inUse`.
    private func refresh() {
        let devices = Self.devices()

        for (id, block) in listeners where !devices.contains(id) {
            var address = Self.address(kCMIODevicePropertyDeviceIsRunningSomewhere)
            CMIOObjectRemovePropertyListenerBlock(id, &address, .main, block)
            listeners[id] = nil
        }
        for id in devices where listeners[id] == nil {
            var address = Self.address(kCMIODevicePropertyDeviceIsRunningSomewhere)
            let block: CMIOObjectPropertyListenerBlock = { [weak self] _, _ in
                MainActor.assumeIsolated { self?.update() }
            }
            if CMIOObjectAddPropertyListenerBlock(id, &address, .main, block) == noErr {
                listeners[id] = block
            }
        }
        update()
    }

    private func update() {
        let running = listeners.keys.contains(where: Self.isRunning)
        guard running != inUse else { return }
        inUse = running
        onChange?(running)
    }

    private static func devices() -> Set<CMIOObjectID> {
        let system = CMIOObjectID(kCMIOObjectSystemObject)
        var address = address(kCMIOHardwarePropertyDevices)
        var size: UInt32 = 0
        guard CMIOObjectGetPropertyDataSize(system, &address, 0, nil, &size) == noErr, size > 0 else { return [] }
        var ids = [CMIOObjectID](repeating: 0, count: Int(size) / MemoryLayout<CMIOObjectID>.size)
        var used: UInt32 = 0
        guard CMIOObjectGetPropertyData(system, &address, 0, nil, size, &used, &ids) == noErr else { return [] }
        return Set(ids.prefix(Int(used) / MemoryLayout<CMIOObjectID>.size))
    }

    private static func isRunning(_ device: CMIOObjectID) -> Bool {
        var address = address(kCMIODevicePropertyDeviceIsRunningSomewhere)
        var value: UInt32 = 0
        var used: UInt32 = 0
        let status = CMIOObjectGetPropertyData(device, &address, 0, nil, UInt32(MemoryLayout<UInt32>.size), &used, &value)
        return status == noErr && value != 0
    }

    private static func address(_ selector: Int) -> CMIOObjectPropertyAddress {
        CMIOObjectPropertyAddress(
            mSelector: CMIOObjectPropertySelector(selector),
            mScope: CMIOObjectPropertyScope(kCMIOObjectPropertyScopeGlobal),
            mElement: CMIOObjectPropertyElement(kCMIOObjectPropertyElementMain)
        )
    }
}
