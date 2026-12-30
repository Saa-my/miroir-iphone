import CoreMediaIO
import Foundation

struct CoreMediaIOError: Error, Equatable, Sendable {
    let status: OSStatus
}

enum CoreMediaIOBridge {
    static func enableScreenCaptureDevices() -> Result<Void, CoreMediaIOError> {
        var property = CMIOObjectPropertyAddress(
            mSelector: CMIOObjectPropertySelector(kCMIOHardwarePropertyAllowScreenCaptureDevices),
            mScope: CMIOObjectPropertyScope(kCMIOObjectPropertyScopeGlobal),
            mElement: CMIOObjectPropertyElement(kCMIOObjectPropertyElementMain)
        )
        var allow: UInt32 = 1
        let dataSize = UInt32(MemoryLayout<UInt32>.size)
        let status = CMIOObjectSetPropertyData(
            CMIOObjectID(kCMIOObjectSystemObject),
            &property,
            0,
            nil,
            dataSize,
            &allow
        )
        if status == OSStatus(kCMIOHardwareNoError) {
            return .success(())
        }
        return .failure(CoreMediaIOError(status: status))
    }
}
