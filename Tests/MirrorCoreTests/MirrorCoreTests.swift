import AVFoundation
import CoreMedia
import CoreMediaIO
import CoreVideo
import MirrorCore
import Testing

@Suite("MirrorCore")
struct MirrorCoreTests {
    @Test("DeviceID trims whitespace and rejects empty strings")
    func deviceIDValidation() {
        #expect(DeviceID(rawValue: "") == nil)
        #expect(DeviceID(rawValue: "   \n\t ") == nil)
        #expect(DeviceID(rawValue: "  00008130-001234567890001E \n")?.rawValue == "00008130-001234567890001E")
    }

    @Test("parseWiredUSB accepts direct USB muxed iPhone")
    func parseWiredUSBAcceptsUSBDirectIPhone() {
        let raw = RawDeviceDescriptor(
            uniqueID: "00008130-001A2B3C4D5E",
            localizedName: "iPhone de Paul",
            modelID: "iOS Device",
            manufacturer: "Apple Inc.",
            hasMuxedMedia: true,
            isContinuityCamera: false,
            transportType: MirrorDevice.usbTransportCode
        )

        let device = MirrorDevice.parseWiredUSB(raw)
        #expect(device?.id.rawValue == "00008130-001A2B3C4D5E")
        #expect(device?.name == "iPhone de Paul")
        #expect(device?.transport == .usbDirect)
        #expect(device?.isAppleMobileDevice == true)
    }

    @Test("parseWiredUSB accepts muxed DAL iPhone with transportType 0")
    func parseWiredUSBAcceptsMuxedDALTransportZero() {
        let raw = RawDeviceDescriptor(
            uniqueID: "00008120-ABCDEF",
            localizedName: "iPhone 15 Pro",
            modelID: "iPhone16,1",
            manufacturer: "Apple Inc.",
            hasMuxedMedia: true,
            isContinuityCamera: false,
            transportType: 0
        )

        let device = MirrorDevice.parseWiredUSB(raw)
        #expect(device != nil)
        #expect(device?.transport == .usbMuxedDAL)
        #expect(device?.isAppleMobileDevice == true)
    }

    @Test("parseWiredUSB rejects AirPlay, Bluetooth, Continuity Camera, non-muxed webcam, and empty ID")
    func parseWiredUSBRejectsWirelessContinuityAndNonMuxedDevices() {
        let cases = [
            RawDeviceDescriptor(
                uniqueID: "airplay-1",
                localizedName: "iPhone AirPlay",
                modelID: "iOS Device",
                manufacturer: "Apple Inc.",
                hasMuxedMedia: true,
                isContinuityCamera: false,
                transportType: 0x61697270
            ),
            RawDeviceDescriptor(
                uniqueID: "bt-1",
                localizedName: "iPhone BT",
                modelID: "iOS Device",
                manufacturer: "Apple Inc.",
                hasMuxedMedia: true,
                isContinuityCamera: false,
                transportType: 0x626C7565
            ),
            RawDeviceDescriptor(
                uniqueID: "ble-1",
                localizedName: "iPhone BLE",
                modelID: "iOS Device",
                manufacturer: "Apple Inc.",
                hasMuxedMedia: true,
                isContinuityCamera: false,
                transportType: 0x626C6561
            ),
            RawDeviceDescriptor(
                uniqueID: "cont-1",
                localizedName: "iPhone Continuity",
                modelID: "iPhone16,1",
                manufacturer: "Apple Inc.",
                hasMuxedMedia: true,
                isContinuityCamera: true,
                transportType: MirrorDevice.usbTransportCode
            ),
            RawDeviceDescriptor(
                uniqueID: "cam-1",
                localizedName: "FaceTime HD Camera",
                modelID: "UVC Camera",
                manufacturer: "Apple Inc.",
                hasMuxedMedia: false,
                isContinuityCamera: false,
                transportType: MirrorDevice.usbTransportCode
            ),
            RawDeviceDescriptor(
                uniqueID: "   ",
                localizedName: "iPhone",
                modelID: "iOS Device",
                manufacturer: "Apple Inc.",
                hasMuxedMedia: true,
                isContinuityCamera: false,
                transportType: MirrorDevice.usbTransportCode
            )
        ]

        for raw in cases {
            #expect(MirrorDevice.parseWiredUSB(raw) == nil)
        }
    }

    @Test("VideoAspect validates positive dimensions and rotates quarter turns")
    func videoAspectRotation() throws {
        #expect(VideoAspect(width: 0, height: 100) == nil)
        #expect(VideoAspect(width: 100, height: -5) == nil)

        let portrait = try #require(VideoAspect(width: 1179, height: 2556))
        #expect(portrait.rotated(by: .deg0) == portrait)
        #expect(portrait.rotated(by: .deg180) == portrait)
        #expect(portrait.rotated(by: .deg90) == VideoAspect(width: 2556, height: 1179))
        #expect(portrait.rotated(by: .deg270) == VideoAspect(width: 2556, height: 1179))
        #expect(RotationTurns.deg0.nextClockwise() == .deg90)
        #expect(RotationTurns.deg270.nextClockwise() == .deg0)
    }

    @Test("WindowGeometry fits portrait and landscape within screen bounds while preserving ratio")
    func windowGeometryFittedSize() throws {
        let screen = (width: 1470.0, height: 956.0)
        let portrait = try #require(VideoAspect(width: 1179, height: 2556))
        let fittedPortrait = WindowGeometry.fittedSize(for: portrait, within: screen)

        #expect(fittedPortrait.width <= screen.width * 0.82 + 1)
        #expect(fittedPortrait.height <= screen.height * 0.82 + 1)
        #expect(fittedPortrait.width >= WindowGeometry.minimumSide)
        #expect(fittedPortrait.height >= WindowGeometry.minimumSide)
        #expect(abs((fittedPortrait.width / fittedPortrait.height) - portrait.ratio) < 0.01)

        let landscape = portrait.rotated(by: .deg90)
        let fittedLandscape = WindowGeometry.fittedSize(for: landscape, within: screen)

        #expect(fittedLandscape.width <= screen.width * 0.82 + 1)
        #expect(fittedLandscape.height <= screen.height * 0.82 + 1)
        #expect(fittedLandscape.width >= WindowGeometry.minimumSide)
        #expect(fittedLandscape.height >= WindowGeometry.minimumSide)
        #expect(abs((fittedLandscape.width / fittedLandscape.height) - landscape.ratio) < 0.01)

        let tinyBounds = WindowGeometry.fittedSize(for: portrait, within: (width: 200, height: 200))
        #expect(tinyBounds.width >= WindowGeometry.minimumSide)
        #expect(tinyBounds.height >= WindowGeometry.minimumSide)
    }

    @Test("MirrorReducer handles full wired mirroring lifecycle")
    func reducerFullLifecycle() throws {
        let iphone1 = MirrorDevice(
            id: try #require(DeviceID(rawValue: "iphone-1")),
            name: "iPhone 15 Pro",
            modelID: "iOS Device",
            transport: .usbDirect,
            isAppleMobileDevice: true
        )
        let iphone2 = MirrorDevice(
            id: try #require(DeviceID(rawValue: "iphone-2")),
            name: "iPad Pro",
            modelID: "iPad14,3",
            transport: .usbMuxedDAL,
            isAppleMobileDevice: true
        )
        let genericMuxed = MirrorDevice(
            id: try #require(DeviceID(rawValue: "generic-1")),
            name: "Capture Card",
            modelID: "HDMI USB",
            transport: .usbDirect,
            isAppleMobileDevice: false
        )

        var state: MirrorState = .needsPermission(.notDetermined)
        var devices: [MirrorDevice] = []
        var prefs = DisplayPreferences()

        func send(_ event: MirrorEvent) -> [MirrorEffect] {
            let transition = MirrorReducer.reduce(
                state: state,
                devices: devices,
                preferences: prefs,
                event: event
            )
            state = transition.state
            devices = transition.devices
            prefs = transition.preferences
            return transition.effects
        }

        #expect(send(.appLaunched) == [.enableScreenCaptureDAL, .checkCameraPermission])
        #expect(send(.permissionResolved(.notDetermined)) == [.requestCameraPermission])
        #expect(state == .needsPermission(.notDetermined))

        #expect(send(.permissionResolved(.denied)) == [])
        #expect(state == .needsPermission(.denied))
        #expect(send(.retry) == [.openCameraPrivacySettings])

        #expect(send(.permissionResolved(.authorized)) == [.startDiscovery])
        #expect(state == .waitingForDevice)

        #expect(send(.devicesChanged([genericMuxed, iphone1])) == [.startCapture(iphone1.id)])
        #expect(state == .connecting(iphone1))

        #expect(send(.sessionStarted(iphone1.id)) == [.applyAudio(muted: true, volume: 0.8)])
        #expect(state == .streaming(device: iphone1, metrics: StreamMetrics(fps: 0, aspect: .portraitDefault)))

        let landscapeAspect = try #require(VideoAspect(width: 2556, height: 1179))
        #expect(send(.videoDimensionsChanged(landscapeAspect)) == [])
        #expect(send(.fpsUpdated(60)) == [])
        #expect(send(.fpsUpdated(-5)) == [])
        #expect(state == .streaming(device: iphone1, metrics: StreamMetrics(fps: 0, aspect: landscapeAspect)))

        #expect(send(.fpsUpdated(59)) == [])
        #expect(state == .streaming(device: iphone1, metrics: StreamMetrics(fps: 59, aspect: landscapeAspect)))

        #expect(send(.toggleAudioMute) == [.applyAudio(muted: false, volume: 0.8)])
        #expect(send(.setAudioVolume(1.5)) == [.applyAudio(muted: false, volume: 1.0)])
        #expect(prefs.audioVolume == 1.0)
        #expect(send(.toggleAlwaysOnTop) == [.applyWindowFloat(true)])
        #expect(prefs.isAlwaysOnTop == true)
        #expect(send(.rotateClockwise) == [])
        #expect(prefs.rotation == .deg90)
        #expect(send(.captureScreenshot) == [.takeScreenshot])

        #expect(send(.devicesChanged([iphone1, iphone2])) == [])
        #expect(send(.selectDevice(iphone2.id)) == [.startCapture(iphone2.id)])
        #expect(state == .connecting(iphone2))

        #expect(send(.devicesChanged([iphone1])) == [.startCapture(iphone1.id)])
        #expect(state == .connecting(iphone1))

        #expect(send(.sessionFailed(.sessionRuntimeError("USB reset"))) == [])
        #expect(state == .failed(device: iphone1, error: .sessionRuntimeError("USB reset")))
        #expect(send(.retry) == [.startCapture(iphone1.id)])
        #expect(state == .connecting(iphone1))

        #expect(send(.sessionFailed(.deviceUnavailable)) == [])
        #expect(send(.devicesChanged([])) == [])
        #expect(send(.retry) == [.refreshDevices])
        #expect(state == .waitingForDevice)

        #expect(send(.captureScreenshot) == [])

        #expect(send(.devicesChanged([iphone1])) == [.startCapture(iphone1.id)])
        #expect(send(.devicesChanged([])) == [.stopCapture])
        #expect(state == .waitingForDevice)
    }

    @Test("CoreMediaIO accepts kCMIOHardwarePropertyAllowScreenCaptureDevices opt-in")
    func coreMediaIOEnableScreenCaptureDevices() {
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
        #expect(status == OSStatus(kCMIOHardwareNoError))
    }

    @MainActor
    @Test("SampleBufferDisplay prepares immediate iPhone frame and renders on AVSampleBufferDisplayLayer")
    func sampleBufferDisplayRendersImmediateIPhoneFrame() throws {
        let width = 1126
        let height = 2436
        var rawPixelBuffer: CVPixelBuffer?
        let pixelBufferStatus = CVPixelBufferCreate(
            kCFAllocatorDefault,
            width,
            height,
            kCVPixelFormatType_32BGRA,
            nil,
            &rawPixelBuffer
        )
        #expect(pixelBufferStatus == kCVReturnSuccess)
        let pixelBuffer = try #require(rawPixelBuffer)

        var rawFormatDescription: CMVideoFormatDescription?
        let formatStatus = CMVideoFormatDescriptionCreateForImageBuffer(
            allocator: kCFAllocatorDefault,
            imageBuffer: pixelBuffer,
            formatDescriptionOut: &rawFormatDescription
        )
        #expect(formatStatus == noErr)
        let formatDescription = try #require(rawFormatDescription)

        var timingInfo = CMSampleTimingInfo(
            duration: CMTime(value: 1, timescale: 60),
            presentationTimeStamp: CMTime(value: 987654, timescale: 60),
            decodeTimeStamp: .invalid
        )
        var rawSampleBuffer: CMSampleBuffer?
        let sampleStatus = CMSampleBufferCreateReadyWithImageBuffer(
            allocator: kCFAllocatorDefault,
            imageBuffer: pixelBuffer,
            formatDescription: formatDescription,
            sampleTiming: &timingInfo,
            sampleBufferOut: &rawSampleBuffer
        )
        #expect(sampleStatus == noErr)
        let sampleBuffer = try #require(rawSampleBuffer)

        let displayLayer = AVSampleBufferDisplayLayer()
        let renderer = displayLayer.sampleBufferRenderer

        let preparedBuffer = try #require(
            SampleBufferDisplay.enqueueImmediate(sampleBuffer, on: renderer)
        )

        let attachments = try #require(
            CMSampleBufferGetSampleAttachmentsArray(preparedBuffer, createIfNecessary: false)
        )
        #expect(CFArrayGetCount(attachments) == 1)
        let attachmentDict = unsafeBitCast(
            CFArrayGetValueAtIndex(attachments, 0),
            to: CFDictionary.self
        )
        let displayImmediatelyValue = try #require(
            CFDictionaryGetValue(
                attachmentDict,
                Unmanaged.passUnretained(kCMSampleAttachmentKey_DisplayImmediately).toOpaque()
            )
        )
        let displayImmediately = unsafeBitCast(displayImmediatelyValue, to: CFBoolean.self)
        #expect(CFBooleanGetValue(displayImmediately) == true)

        #expect(renderer.status == .rendering)
        #expect(renderer.error == nil)

        renderer.flush(removingDisplayedImage: true, completionHandler: nil)
    }
}
