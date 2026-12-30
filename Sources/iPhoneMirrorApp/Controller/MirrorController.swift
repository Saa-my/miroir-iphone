import AppKit
import AVFoundation
import Foundation
import MirrorCore
import Observation

@MainActor
@Observable
final class MirrorController {
    private static let languageDefaultsKey = "appLanguageSelection"

    private(set) var state: MirrorState = .needsPermission(.notDetermined)
    private(set) var devices: [MirrorDevice] = []
    private(set) var preferences = DisplayPreferences()
    private(set) var languageSelection: LanguageSelection
    private(set) var lastScreenshotURL: URL?
    private(set) var toastMessage: String?
    private(set) var isOverlayVisible = true

    var language: AppLanguage {
        languageSelection.resolved(preferredLanguages: Locale.preferredLanguages)
    }

    var displayLayer: AVSampleBufferDisplayLayer {
        engine.displayLayer
    }

    var isStreaming: Bool {
        if case .streaming = state { return true }
        return false
    }

    var effectiveAspect: VideoAspect {
        let baseAspect: VideoAspect = switch state {
        case .streaming(_, let metrics):
            metrics.aspect
        case .needsPermission, .waitingForDevice, .connecting, .failed:
            .portraitDefault
        }
        return baseAspect.rotated(by: preferences.rotation)
    }

    private let engine = CaptureEngine()
    private weak var window: NSWindow?
    private var toastTask: Task<Void, Never>?
    private var hideOverlayTask: Task<Void, Never>?
    private var isHoveringOverlay = false
    private var hasLaunched = false

    init() {
        self.languageSelection = LanguageSelection(
            storageValue: UserDefaults.standard.string(forKey: Self.languageDefaultsKey)
        )
        engine.setLanguage(language)
        engine.configure(callbacks: CaptureCallbacks(
            onDevicesChanged: { [weak self] devices in
                Task { @MainActor [weak self] in
                    self?.send(.devicesChanged(devices))
                }
            },
            onSessionStarted: { [weak self] deviceID in
                Task { @MainActor [weak self] in
                    self?.send(.sessionStarted(deviceID))
                }
            },
            onDimensionsChanged: { [weak self] aspect in
                Task { @MainActor [weak self] in
                    self?.send(.videoDimensionsChanged(aspect))
                }
            },
            onFPSUpdated: { [weak self] fps in
                Task { @MainActor [weak self] in
                    self?.send(.fpsUpdated(fps))
                }
            },
            onSessionFailed: { [weak self] error in
                Task { @MainActor [weak self] in
                    self?.send(.sessionFailed(error))
                }
            }
        ))
    }

    func launchIfNeeded() {
        guard !hasLaunched else { return }
        hasLaunched = true
        send(.appLaunched)
    }

    func recheckPermissionIfNeeded() {
        guard case .needsPermission(let status) = state,
              status == .denied || status == .restricted else {
            return
        }
        let current = mapAuthorizationStatus(AVCaptureDevice.authorizationStatus(for: .video))
        if current != status {
            send(.permissionResolved(current))
        }
    }

    func setLanguageSelection(_ selection: LanguageSelection) {
        languageSelection = selection
        UserDefaults.standard.set(selection.storageValue, forKey: Self.languageDefaultsKey)
        let resolved = language
        engine.setLanguage(resolved)
        window?.title = LocalizedStrings.text(.appName, language: resolved)
    }

    func attachWindow(_ window: NSWindow) {
        self.window = window
        window.title = LocalizedStrings.text(.appName, language: language)
        window.appearance = NSAppearance(named: .darkAqua)
        window.backgroundColor = DesignTokens.canvasNSColor
        window.titlebarAppearsTransparent = true
        window.titleVisibility = .hidden
        window.styleMask.insert(.fullSizeContentView)
        window.minSize = NSSize(width: 320, height: 420)
        window.isMovableByWindowBackground = true
        window.level = preferences.isAlwaysOnTop ? .floating : .normal
    }

    func send(_ event: MirrorEvent) {
        let transition = MirrorReducer.reduce(
            state: state,
            devices: devices,
            preferences: preferences,
            event: event
        )
        state = transition.state
        devices = transition.devices
        preferences = transition.preferences

        for effect in transition.effects {
            execute(effect)
        }
    }

    func fitWindowToAspect() {
        guard let window else { return }
        let visibleFrame = (window.screen ?? NSScreen.main)?.visibleFrame
            ?? NSRect(x: 0, y: 0, width: 1440, height: 900)
        let fitted = WindowGeometry.fittedSize(
            for: effectiveAspect,
            within: (width: Double(visibleFrame.width), height: Double(visibleFrame.height))
        )
        let targetContentSize = NSSize(width: fitted.width, height: fitted.height)
        let targetFrameSize = window.frameRect(
            forContentRect: NSRect(origin: .zero, size: targetContentSize)
        ).size

        let currentFrame = window.frame
        var originX = currentFrame.midX - targetFrameSize.width / 2
        var originY = currentFrame.midY - targetFrameSize.height / 2

        originX = min(max(originX, visibleFrame.minX), max(visibleFrame.minX, visibleFrame.maxX - targetFrameSize.width))
        originY = min(max(originY, visibleFrame.minY), max(visibleFrame.minY, visibleFrame.maxY - targetFrameSize.height))

        let newFrame = NSRect(origin: NSPoint(x: originX, y: originY), size: targetFrameSize)
        let shouldAnimate = !NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        window.setFrame(newFrame, display: true, animate: shouldAnimate)
    }

    func revealLastScreenshot() {
        guard let url = lastScreenshotURL else { return }
        NSWorkspace.shared.activateFileViewerSelecting([url])
    }

    func revealOverlayTemporarily() {
        isOverlayVisible = true
        scheduleOverlayHide()
    }

    func setOverlayHovering(_ hovering: Bool) {
        isHoveringOverlay = hovering
        if hovering {
            hideOverlayTask?.cancel()
            isOverlayVisible = true
        } else {
            scheduleOverlayHide()
        }
    }

    func scheduleOverlayHide() {
        hideOverlayTask?.cancel()
        guard isStreaming, !isHoveringOverlay else { return }
        hideOverlayTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(2.6))
            guard !Task.isCancelled, let self, !self.isHoveringOverlay, self.isStreaming else { return }
            self.isOverlayVisible = false
        }
    }

    func resetOverlayVisibilityForStreamChange(isStreaming: Bool) {
        if isStreaming {
            revealOverlayTemporarily()
        } else {
            hideOverlayTask?.cancel()
            isOverlayVisible = true
        }
    }

    private func execute(_ effect: MirrorEffect) {
        switch effect {
        case .enableScreenCaptureDAL:
            if case .failure(let error) = CoreMediaIOBridge.enableScreenCaptureDevices() {
                send(.sessionFailed(.sessionSetupFailed(
                    LocalizedStrings.coreMediaIODenied(status: error.status, language: language)
                )))
            }

        case .checkCameraPermission:
            let mapped = mapAuthorizationStatus(AVCaptureDevice.authorizationStatus(for: .video))
            send(.permissionResolved(mapped))

        case .requestCameraPermission:
            Task { @MainActor [weak self] in
                let granted = await AVCaptureDevice.requestAccess(for: .video)
                self?.send(.permissionResolved(granted ? .authorized : .denied))
            }

        case .openCameraPrivacySettings:
            if let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Camera") {
                NSWorkspace.shared.open(url)
            }

        case .startDiscovery:
            engine.startDiscovery()

        case .refreshDevices:
            engine.refreshDevices()

        case .startCapture(let deviceID):
            engine.startCapture(deviceID: deviceID)

        case .stopCapture:
            engine.stopCapture()

        case .applyAudio(let muted, let volume):
            engine.applyAudio(muted: muted, volume: volume)

        case .applyWindowFloat(let isFloating):
            window?.level = isFloating ? .floating : .normal

        case .takeScreenshot:
            engine.captureScreenshot { [weak self] result in
                Task { @MainActor [weak self] in
                    self?.handleScreenshotResult(result)
                }
            }
        }
    }

    private func mapAuthorizationStatus(_ status: AVAuthorizationStatus) -> PermissionStatus {
        switch status {
        case .notDetermined: .notDetermined
        case .authorized: .authorized
        case .denied: .denied
        case .restricted: .restricted
        @unknown default: .denied
        }
    }

    private func handleScreenshotResult(_ result: ScreenshotOutcome) {
        switch result {
        case .png(let pngData):
            do {
                let savedURL = try saveScreenshot(pngData)
                if let image = NSImage(data: pngData) {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.writeObjects([image])
                }
                lastScreenshotURL = savedURL
                showToast(LocalizedStrings.text(.toastScreenshotSaved, language: language))
            } catch {
                showToast(LocalizedStrings.screenshotSaveFailed(
                    detail: error.localizedDescription,
                    language: language
                ))
            }

        case .failed(let error):
            switch error {
            case .screenshotFailed(let detail):
                showToast(detail)
            default:
                showToast(LocalizedStrings.text(.errorScreenshotGeneric, language: language))
            }
        }
    }

    private func saveScreenshot(_ pngData: Data) throws -> URL {
        let picturesURL = FileManager.default.urls(for: .picturesDirectory, in: .userDomainMask).first
            ?? FileManager.default.homeDirectoryForCurrentUser.appendingPathComponent("Pictures", isDirectory: true)
        let folderURL = picturesURL.appendingPathComponent("iPhone Mirror", isDirectory: true)
        try FileManager.default.createDirectory(at: folderURL, withIntermediateDirectories: true)

        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "yyyyMMdd-HHmmss"
        let filename = "Capture-\(formatter.string(from: Date())).png"
        let destinationURL = folderURL.appendingPathComponent(filename)

        try pngData.write(to: destinationURL, options: .atomic)
        return destinationURL
    }

    private func showToast(_ message: String) {
        toastTask?.cancel()
        toastMessage = message
        toastTask = Task { @MainActor [weak self] in
            try? await Task.sleep(for: .seconds(4))
            guard !Task.isCancelled else { return }
            self?.toastMessage = nil
        }
    }
}
