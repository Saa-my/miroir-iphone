import Foundation

public enum MirrorState: Equatable, Sendable {
    case needsPermission(PermissionStatus)
    case waitingForDevice
    case connecting(MirrorDevice)
    case streaming(device: MirrorDevice, metrics: StreamMetrics)
    case failed(device: MirrorDevice?, error: MirrorError)

    public var activeDevice: MirrorDevice? {
        switch self {
        case .needsPermission, .waitingForDevice:
            nil
        case .connecting(let device):
            device
        case .streaming(let device, _):
            device
        case .failed(let device, _):
            device
        }
    }
}

public enum MirrorEvent: Equatable, Sendable {
    case appLaunched
    case permissionResolved(PermissionStatus)
    case devicesChanged([MirrorDevice])
    case selectDevice(DeviceID)
    case sessionStarted(DeviceID)
    case videoDimensionsChanged(VideoAspect)
    case fpsUpdated(Int)
    case sessionFailed(MirrorError)
    case retry
    case toggleAudioMute
    case setAudioVolume(Float)
    case toggleAlwaysOnTop
    case rotateClockwise
    case captureScreenshot
}

public enum MirrorEffect: Equatable, Sendable {
    case enableScreenCaptureDAL
    case checkCameraPermission
    case requestCameraPermission
    case openCameraPrivacySettings
    case startDiscovery
    case refreshDevices
    case startCapture(DeviceID)
    case stopCapture
    case applyAudio(muted: Bool, volume: Float)
    case applyWindowFloat(Bool)
    case takeScreenshot
}

public struct MirrorTransition: Equatable, Sendable {
    public let state: MirrorState
    public let devices: [MirrorDevice]
    public let preferences: DisplayPreferences
    public let effects: [MirrorEffect]

    public init(
        state: MirrorState,
        devices: [MirrorDevice],
        preferences: DisplayPreferences,
        effects: [MirrorEffect]
    ) {
        self.state = state
        self.devices = devices
        self.preferences = preferences
        self.effects = effects
    }
}

public enum MirrorReducer {
    public static func reduce(
        state: MirrorState,
        devices: [MirrorDevice],
        preferences: DisplayPreferences,
        event: MirrorEvent
    ) -> MirrorTransition {
        switch event {
        case .appLaunched:
            return MirrorTransition(
                state: state,
                devices: devices,
                preferences: preferences,
                effects: [.enableScreenCaptureDAL, .checkCameraPermission]
            )

        case .permissionResolved(let status):
            switch status {
            case .authorized:
                if let preferred = preferredDevice(in: devices) {
                    return MirrorTransition(
                        state: .connecting(preferred),
                        devices: devices,
                        preferences: preferences,
                        effects: [.startDiscovery, .startCapture(preferred.id)]
                    )
                }
                return MirrorTransition(
                    state: .waitingForDevice,
                    devices: devices,
                    preferences: preferences,
                    effects: [.startDiscovery]
                )

            case .notDetermined:
                return MirrorTransition(
                    state: .needsPermission(.notDetermined),
                    devices: devices,
                    preferences: preferences,
                    effects: [.requestCameraPermission]
                )

            case .denied, .restricted:
                return MirrorTransition(
                    state: .needsPermission(status),
                    devices: devices,
                    preferences: preferences,
                    effects: []
                )
            }

        case .devicesChanged(let updatedDevices):
            switch state {
            case .waitingForDevice:
                if let preferred = preferredDevice(in: updatedDevices) {
                    return MirrorTransition(
                        state: .connecting(preferred),
                        devices: updatedDevices,
                        preferences: preferences,
                        effects: [.startCapture(preferred.id)]
                    )
                }
                return MirrorTransition(
                    state: .waitingForDevice,
                    devices: updatedDevices,
                    preferences: preferences,
                    effects: []
                )

            case .connecting(let active):
                if let refreshed = updatedDevices.first(where: { $0.id == active.id }) {
                    return MirrorTransition(
                        state: .connecting(refreshed),
                        devices: updatedDevices,
                        preferences: preferences,
                        effects: []
                    )
                }
                return fallbackAfterDisconnect(
                    updatedDevices: updatedDevices,
                    preferences: preferences
                )

            case .streaming(let active, let metrics):
                if let refreshed = updatedDevices.first(where: { $0.id == active.id }) {
                    return MirrorTransition(
                        state: .streaming(device: refreshed, metrics: metrics),
                        devices: updatedDevices,
                        preferences: preferences,
                        effects: []
                    )
                }
                return fallbackAfterDisconnect(
                    updatedDevices: updatedDevices,
                    preferences: preferences
                )

            case .needsPermission, .failed:
                return MirrorTransition(
                    state: state,
                    devices: updatedDevices,
                    preferences: preferences,
                    effects: []
                )
            }

        case .selectDevice(let id):
            guard let target = devices.first(where: { $0.id == id }) else {
                return MirrorTransition(
                    state: state,
                    devices: devices,
                    preferences: preferences,
                    effects: []
                )
            }
            return MirrorTransition(
                state: .connecting(target),
                devices: devices,
                preferences: preferences,
                effects: [.startCapture(target.id)]
            )

        case .sessionStarted(let id):
            guard case .connecting(let active) = state, active.id == id else {
                return MirrorTransition(
                    state: state,
                    devices: devices,
                    preferences: preferences,
                    effects: []
                )
            }
            return MirrorTransition(
                state: .streaming(
                    device: active,
                    metrics: StreamMetrics(fps: 0, aspect: .portraitDefault)
                ),
                devices: devices,
                preferences: preferences,
                effects: [.applyAudio(muted: preferences.isAudioMuted, volume: preferences.audioVolume)]
            )

        case .videoDimensionsChanged(let aspect):
            guard case .streaming(let active, var metrics) = state else {
                return MirrorTransition(
                    state: state,
                    devices: devices,
                    preferences: preferences,
                    effects: []
                )
            }
            metrics.aspect = aspect
            return MirrorTransition(
                state: .streaming(device: active, metrics: metrics),
                devices: devices,
                preferences: preferences,
                effects: []
            )

        case .fpsUpdated(let fps):
            guard case .streaming(let active, var metrics) = state else {
                return MirrorTransition(
                    state: state,
                    devices: devices,
                    preferences: preferences,
                    effects: []
                )
            }
            metrics.fps = max(0, fps)
            return MirrorTransition(
                state: .streaming(device: active, metrics: metrics),
                devices: devices,
                preferences: preferences,
                effects: []
            )

        case .sessionFailed(let error):
            return MirrorTransition(
                state: .failed(device: state.activeDevice, error: error),
                devices: devices,
                preferences: preferences,
                effects: []
            )

        case .retry:
            switch state {
            case .needsPermission:
                return MirrorTransition(
                    state: state,
                    devices: devices,
                    preferences: preferences,
                    effects: [.openCameraPrivacySettings]
                )

            case .failed(let failedDevice, _):
                if let failedDevice, let match = devices.first(where: { $0.id == failedDevice.id }) {
                    return MirrorTransition(
                        state: .connecting(match),
                        devices: devices,
                        preferences: preferences,
                        effects: [.startCapture(match.id)]
                    )
                }
                return MirrorTransition(
                    state: .waitingForDevice,
                    devices: devices,
                    preferences: preferences,
                    effects: [.refreshDevices]
                )

            case .waitingForDevice, .connecting, .streaming:
                return MirrorTransition(
                    state: state,
                    devices: devices,
                    preferences: preferences,
                    effects: [.refreshDevices]
                )
            }

        case .toggleAudioMute:
            var nextPreferences = preferences
            nextPreferences.isAudioMuted.toggle()
            return MirrorTransition(
                state: state,
                devices: devices,
                preferences: nextPreferences,
                effects: [.applyAudio(muted: nextPreferences.isAudioMuted, volume: nextPreferences.audioVolume)]
            )

        case .setAudioVolume(let volume):
            var nextPreferences = preferences
            nextPreferences.audioVolume = min(max(volume, 0.0), 1.0)
            return MirrorTransition(
                state: state,
                devices: devices,
                preferences: nextPreferences,
                effects: [.applyAudio(muted: nextPreferences.isAudioMuted, volume: nextPreferences.audioVolume)]
            )

        case .toggleAlwaysOnTop:
            var nextPreferences = preferences
            nextPreferences.isAlwaysOnTop.toggle()
            return MirrorTransition(
                state: state,
                devices: devices,
                preferences: nextPreferences,
                effects: [.applyWindowFloat(nextPreferences.isAlwaysOnTop)]
            )

        case .rotateClockwise:
            var nextPreferences = preferences
            nextPreferences.rotation = preferences.rotation.nextClockwise()
            return MirrorTransition(
                state: state,
                devices: devices,
                preferences: nextPreferences,
                effects: []
            )

        case .captureScreenshot:
            guard case .streaming = state else {
                return MirrorTransition(
                    state: state,
                    devices: devices,
                    preferences: preferences,
                    effects: []
                )
            }
            return MirrorTransition(
                state: state,
                devices: devices,
                preferences: preferences,
                effects: [.takeScreenshot]
            )
        }
    }

    private static func preferredDevice(in devices: [MirrorDevice]) -> MirrorDevice? {
        devices.first(where: \.isAppleMobileDevice) ?? devices.first
    }

    private static func fallbackAfterDisconnect(
        updatedDevices: [MirrorDevice],
        preferences: DisplayPreferences
    ) -> MirrorTransition {
        if let replacement = preferredDevice(in: updatedDevices) {
            return MirrorTransition(
                state: .connecting(replacement),
                devices: updatedDevices,
                preferences: preferences,
                effects: [.startCapture(replacement.id)]
            )
        }
        return MirrorTransition(
            state: .waitingForDevice,
            devices: updatedDevices,
            preferences: preferences,
            effects: [.stopCapture]
        )
    }
}
