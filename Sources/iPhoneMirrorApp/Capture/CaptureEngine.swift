@preconcurrency import AVFoundation
import CoreImage
import CoreMedia
import Foundation
import ImageIO
import MirrorCore
import UniformTypeIdentifiers

enum ScreenshotOutcome: Sendable {
    case png(Data)
    case failed(MirrorError)
}

struct CaptureCallbacks: Sendable {
    let onDevicesChanged: @Sendable ([MirrorDevice]) -> Void
    let onSessionStarted: @Sendable (DeviceID) -> Void
    let onDimensionsChanged: @Sendable (VideoAspect) -> Void
    let onFPSUpdated: @Sendable (Int) -> Void
    let onSessionFailed: @Sendable (MirrorError) -> Void
}

final class CaptureEngine: NSObject, AVCaptureVideoDataOutputSampleBufferDelegate, @unchecked Sendable {
    let displayLayer: AVSampleBufferDisplayLayer

    private let sampleBufferRenderer: AVSampleBufferVideoRenderer

    private let captureQueue = DispatchQueue(
        label: "com.local.iphonemirror.capture",
        qos: .userInteractive
    )
    private let session = AVCaptureSession()
    private let discoverySession: AVCaptureDevice.DiscoverySession
    private let videoDataOutput = AVCaptureVideoDataOutput()
    private let audioPreviewOutput = AVCaptureAudioPreviewOutput()
    private let ciContext = CIContext(options: [.cacheIntermediates: false])

    private var callbacks: CaptureCallbacks?
    private var devicesObservation: NSKeyValueObservation?
    private var notificationTokens: [NSObjectProtocol] = []
    private var isDiscovering = false
    private var audioMuted = true
    private var audioVolume: Float = 0.8
    private var activeLanguage: AppLanguage = AppLanguage.resolve(preferredLanguages: Locale.preferredLanguages)
    private var lastVideoWidth = 0
    private var lastVideoHeight = 0
    private var frameCounter = 0
    private var fpsWindowStart: CFAbsoluteTime = 0
    private var pendingScreenshotCompletion: (@Sendable (ScreenshotOutcome) -> Void)?

    @MainActor
    override init() {
        let layer = AVSampleBufferDisplayLayer()
        layer.videoGravity = .resizeAspect
        layer.backgroundColor = CGColor(gray: 0, alpha: 0)
        layer.preventsDisplaySleepDuringVideoPlayback = true
        self.displayLayer = layer
        self.sampleBufferRenderer = layer.sampleBufferRenderer
        self.discoverySession = AVCaptureDevice.DiscoverySession(
            deviceTypes: [.external],
            mediaType: nil,
            position: .unspecified
        )
        super.init()

        videoDataOutput.alwaysDiscardsLateVideoFrames = true
        videoDataOutput.videoSettings = nil
        videoDataOutput.setSampleBufferDelegate(self, queue: captureQueue)
        audioPreviewOutput.volume = 0.0
    }

    deinit {
        devicesObservation?.invalidate()
        for token in notificationTokens {
            NotificationCenter.default.removeObserver(token)
        }
        if session.isRunning {
            session.stopRunning()
        }
    }

    func configure(callbacks: CaptureCallbacks) {
        captureQueue.async { [weak self] in
            self?.callbacks = callbacks
        }
    }

    func setLanguage(_ language: AppLanguage) {
        captureQueue.async { [weak self] in
            self?.activeLanguage = language
        }
    }

    func startDiscovery() {
        captureQueue.async { [weak self] in
            guard let self else { return }
            if !self.isDiscovering {
                self.isDiscovering = true
                self.installObserversOnQueue()
            }
            self.publishDiscoveredDevicesOnQueue()
        }
    }

    func refreshDevices() {
        captureQueue.async { [weak self] in
            self?.publishDiscoveredDevicesOnQueue()
        }
    }

    func startCapture(deviceID: DeviceID) {
        captureQueue.async { [weak self] in
            self?.startCaptureOnQueue(deviceID: deviceID)
        }
    }

    func stopCapture() {
        captureQueue.async { [weak self] in
            self?.stopCaptureOnQueue()
        }
    }

    func applyAudio(muted: Bool, volume: Float) {
        let clamped = min(max(volume, 0.0), 1.0)
        captureQueue.async { [weak self] in
            guard let self else { return }
            self.audioMuted = muted
            self.audioVolume = clamped
            self.audioPreviewOutput.volume = muted ? 0.0 : clamped
        }
    }

    func captureScreenshot(completion: @escaping @Sendable (ScreenshotOutcome) -> Void) {
        captureQueue.async { [weak self] in
            guard let self else {
                let fallbackLanguage = AppLanguage.resolve(preferredLanguages: Locale.preferredLanguages)
                completion(.failed(.screenshotFailed(
                    LocalizedStrings.text(.captureErrorEngineUnavailable, language: fallbackLanguage)
                )))
                return
            }
            guard self.session.isRunning else {
                completion(.failed(.screenshotFailed(
                    LocalizedStrings.text(.captureErrorNoActiveStream, language: self.activeLanguage)
                )))
                return
            }
            if let previous = self.pendingScreenshotCompletion {
                previous(.failed(.screenshotFailed(
                    LocalizedStrings.text(.captureErrorScreenshotSuperseded, language: self.activeLanguage)
                )))
            }
            self.pendingScreenshotCompletion = completion
        }
    }

    func captureOutput(
        _ output: AVCaptureOutput,
        didOutput sampleBuffer: CMSampleBuffer,
        from connection: AVCaptureConnection
    ) {
        SampleBufferDisplay.enqueueImmediate(sampleBuffer, on: sampleBufferRenderer)

        if let formatDescription = CMSampleBufferGetFormatDescription(sampleBuffer) {
            let dimensions = CMVideoFormatDescriptionGetDimensions(formatDescription)
            let width = Int(dimensions.width)
            let height = Int(dimensions.height)
            if (width != lastVideoWidth || height != lastVideoHeight),
               let aspect = VideoAspect(width: width, height: height) {
                lastVideoWidth = width
                lastVideoHeight = height
                callbacks?.onDimensionsChanged(aspect)
            }
        }

        let now = CFAbsoluteTimeGetCurrent()
        frameCounter += 1
        if fpsWindowStart == 0 {
            fpsWindowStart = now
        } else {
            let elapsed = now - fpsWindowStart
            if elapsed >= 1.0 {
                let fps = Int((Double(frameCounter) / elapsed).rounded())
                frameCounter = 0
                fpsWindowStart = now
                callbacks?.onFPSUpdated(fps)
            }
        }

        if let completion = pendingScreenshotCompletion {
            pendingScreenshotCompletion = nil
            completion(encodePNG(from: sampleBuffer))
        }
    }

    private func installObserversOnQueue() {
        devicesObservation = discoverySession.observe(\.devices, options: [.new]) { [weak self] _, _ in
            self?.refreshDevices()
        }

        let center = NotificationCenter.default
        let connectedToken = center.addObserver(
            forName: AVCaptureDevice.wasConnectedNotification,
            object: nil,
            queue: nil
        ) { [weak self] _ in
            self?.refreshDevices()
        }
        let disconnectedToken = center.addObserver(
            forName: AVCaptureDevice.wasDisconnectedNotification,
            object: nil,
            queue: nil
        ) { [weak self] _ in
            self?.refreshDevices()
        }
        let runtimeErrorToken = center.addObserver(
            forName: AVCaptureSession.runtimeErrorNotification,
            object: session,
            queue: nil
        ) { [weak self] notification in
            let nsErrorMessage = (notification.userInfo?[AVCaptureSessionErrorKey] as? NSError)?.localizedDescription
            self?.captureQueue.async { [weak self] in
                guard let self else { return }
                let message = nsErrorMessage
                    ?? LocalizedStrings.text(.captureErrorUnexpectedSession, language: self.activeLanguage)
                self.callbacks?.onSessionFailed(.sessionRuntimeError(message))
            }
        }

        notificationTokens = [connectedToken, disconnectedToken, runtimeErrorToken]
    }

    private func publishDiscoveredDevicesOnQueue() {
        let parsed = discoverySession.devices.compactMap { device -> MirrorDevice? in
            let descriptor = RawDeviceDescriptor(
                uniqueID: device.uniqueID,
                localizedName: device.localizedName,
                modelID: device.modelID,
                manufacturer: device.manufacturer,
                hasMuxedMedia: device.hasMediaType(.muxed),
                isContinuityCamera: device.isContinuityCamera || device.deviceType == .continuityCamera,
                transportType: device.transportType
            )
            return MirrorDevice.parseWiredUSB(descriptor)
        }
        callbacks?.onDevicesChanged(parsed)
    }

    private func startCaptureOnQueue(deviceID: DeviceID) {
        let matchedDevice = discoverySession.devices.first(where: { $0.uniqueID == deviceID.rawValue })
            ?? AVCaptureDevice(uniqueID: deviceID.rawValue)

        guard let device = matchedDevice else {
            callbacks?.onSessionFailed(.deviceUnavailable)
            return
        }

        resetMetricsOnQueue()
        sampleBufferRenderer.flush(removingDisplayedImage: true, completionHandler: nil)

        let input: AVCaptureDeviceInput
        do {
            input = try AVCaptureDeviceInput(device: device)
        } catch {
            callbacks?.onSessionFailed(.sessionSetupFailed(error.localizedDescription))
            return
        }

        session.beginConfiguration()
        for existingInput in session.inputs {
            session.removeInput(existingInput)
        }

        guard session.canAddInput(input) else {
            session.commitConfiguration()
            callbacks?.onSessionFailed(.sessionSetupFailed(
                LocalizedStrings.text(.captureErrorAddInputFailed, language: activeLanguage)
            ))
            return
        }
        session.addInput(input)

        if !session.outputs.contains(videoDataOutput) {
            guard session.canAddOutput(videoDataOutput) else {
                session.commitConfiguration()
                callbacks?.onSessionFailed(.sessionSetupFailed(
                    LocalizedStrings.text(.captureErrorAddOutputFailed, language: activeLanguage)
                ))
                return
            }
            session.addOutput(videoDataOutput)
        }

        if !session.outputs.contains(audioPreviewOutput), session.canAddOutput(audioPreviewOutput) {
            session.addOutput(audioPreviewOutput)
        }
        audioPreviewOutput.volume = audioMuted ? 0.0 : audioVolume
        session.commitConfiguration()

        if !session.isRunning {
            session.startRunning()
        }

        callbacks?.onSessionStarted(deviceID)
    }

    private func stopCaptureOnQueue() {
        if let pending = pendingScreenshotCompletion {
            pendingScreenshotCompletion = nil
            pending(.failed(.screenshotFailed(
                LocalizedStrings.text(.captureErrorScreenshotCancelled, language: activeLanguage)
            )))
        }
        if session.isRunning {
            session.stopRunning()
        }
        session.beginConfiguration()
        for existingInput in session.inputs {
            session.removeInput(existingInput)
        }
        session.commitConfiguration()
        sampleBufferRenderer.flush(removingDisplayedImage: true, completionHandler: nil)
        resetMetricsOnQueue()
    }

    private func resetMetricsOnQueue() {
        lastVideoWidth = 0
        lastVideoHeight = 0
        frameCounter = 0
        fpsWindowStart = 0
    }

    private func encodePNG(from sampleBuffer: CMSampleBuffer) -> ScreenshotOutcome {
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else {
            return .failed(.screenshotFailed(
                LocalizedStrings.text(.captureErrorFrameUnavailable, language: activeLanguage)
            ))
        }

        let ciImage = CIImage(cvPixelBuffer: pixelBuffer)
        guard let cgImage = ciContext.createCGImage(ciImage, from: ciImage.extent) else {
            return .failed(.screenshotFailed(
                LocalizedStrings.text(.captureErrorFrameConversionFailed, language: activeLanguage)
            ))
        }

        let mutableData = NSMutableData()
        guard let destination = CGImageDestinationCreateWithData(
            mutableData,
            UTType.png.identifier as CFString,
            1,
            nil
        ) else {
            return .failed(.screenshotFailed(
                LocalizedStrings.text(.captureErrorPNGPrepFailed, language: activeLanguage)
            ))
        }

        CGImageDestinationAddImage(destination, cgImage, nil)
        guard CGImageDestinationFinalize(destination) else {
            return .failed(.screenshotFailed(
                LocalizedStrings.text(.captureErrorPNGEncodeFailed, language: activeLanguage)
            ))
        }

        return .png(mutableData as Data)
    }
}
