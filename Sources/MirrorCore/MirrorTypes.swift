import Foundation

public struct DeviceID: Hashable, Sendable {
    public let rawValue: String

    public init?(rawValue: String) {
        let trimmed = rawValue.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return nil }
        self.rawValue = trimmed
    }
}

public enum TransportKind: Equatable, Sendable {
    case usbDirect
    case usbMuxedDAL
}

public struct RawDeviceDescriptor: Sendable {
    public let uniqueID: String
    public let localizedName: String
    public let modelID: String
    public let manufacturer: String
    public let hasMuxedMedia: Bool
    public let isContinuityCamera: Bool
    public let transportType: Int32

    public init(
        uniqueID: String,
        localizedName: String,
        modelID: String,
        manufacturer: String,
        hasMuxedMedia: Bool,
        isContinuityCamera: Bool,
        transportType: Int32
    ) {
        self.uniqueID = uniqueID
        self.localizedName = localizedName
        self.modelID = modelID
        self.manufacturer = manufacturer
        self.hasMuxedMedia = hasMuxedMedia
        self.isContinuityCamera = isContinuityCamera
        self.transportType = transportType
    }
}

public struct MirrorDevice: Identifiable, Equatable, Sendable {
    public static let usbTransportCode: Int32 = 0x75736220
    private static let airPlayTransportCode: Int32 = 0x61697270
    private static let bluetoothTransportCode: Int32 = 0x626C7565
    private static let bluetoothLETransportCode: Int32 = 0x626C6561
    private static let disallowedWirelessTransports: Set<Int32> = [
        airPlayTransportCode,
        bluetoothTransportCode,
        bluetoothLETransportCode
    ]

    public let id: DeviceID
    public let name: String
    public let modelID: String
    public let transport: TransportKind
    public let isAppleMobileDevice: Bool

    public init(
        id: DeviceID,
        name: String,
        modelID: String,
        transport: TransportKind,
        isAppleMobileDevice: Bool
    ) {
        self.id = id
        self.name = name
        self.modelID = modelID
        self.transport = transport
        self.isAppleMobileDevice = isAppleMobileDevice
    }

    public static func parseWiredUSB(_ raw: RawDeviceDescriptor) -> MirrorDevice? {
        guard raw.hasMuxedMedia,
              !raw.isContinuityCamera,
              !disallowedWirelessTransports.contains(raw.transportType),
              let deviceID = DeviceID(rawValue: raw.uniqueID)
        else {
            return nil
        }

        let trimmedName = raw.localizedName.trimmingCharacters(in: .whitespacesAndNewlines)
        let displayName = trimmedName.isEmpty ? "iPhone" : trimmedName
        let transport: TransportKind = raw.transportType == usbTransportCode ? .usbDirect : .usbMuxedDAL
        let lowerModel = raw.modelID.lowercased()
        let isAppleMobile = lowerModel.contains("ios")
            || lowerModel.contains("iphone")
            || lowerModel.contains("ipad")
            || raw.manufacturer == "Apple Inc."

        return MirrorDevice(
            id: deviceID,
            name: displayName,
            modelID: raw.modelID,
            transport: transport,
            isAppleMobileDevice: isAppleMobile
        )
    }
}

public enum PermissionStatus: Equatable, Sendable {
    case notDetermined
    case authorized
    case denied
    case restricted
}

public enum RotationTurns: Int, CaseIterable, Equatable, Sendable {
    case deg0 = 0
    case deg90 = 90
    case deg180 = 180
    case deg270 = 270

    public func nextClockwise() -> RotationTurns {
        switch self {
        case .deg0: .deg90
        case .deg90: .deg180
        case .deg180: .deg270
        case .deg270: .deg0
        }
    }

    public var isQuarterTurn: Bool {
        self == .deg90 || self == .deg270
    }
}

public struct VideoAspect: Equatable, Sendable {
    public let width: Int
    public let height: Int

    public static let portraitDefault = VideoAspect(width: 1179, height: 2556)!

    public init?(width: Int, height: Int) {
        guard width > 0, height > 0 else { return nil }
        self.width = width
        self.height = height
    }

    public func rotated(by turns: RotationTurns) -> VideoAspect {
        turns.isQuarterTurn
            ? VideoAspect(width: height, height: width)!
            : self
    }

    public var ratio: Double {
        Double(width) / Double(height)
    }
}

public struct StreamMetrics: Equatable, Sendable {
    public var fps: Int
    public var aspect: VideoAspect

    public init(fps: Int, aspect: VideoAspect) {
        self.fps = max(0, fps)
        self.aspect = aspect
    }
}

public struct DisplayPreferences: Equatable, Sendable {
    public var isAudioMuted: Bool
    public var audioVolume: Float
    public var isAlwaysOnTop: Bool
    public var rotation: RotationTurns

    public init(
        isAudioMuted: Bool = true,
        audioVolume: Float = 0.8,
        isAlwaysOnTop: Bool = false,
        rotation: RotationTurns = .deg0
    ) {
        self.isAudioMuted = isAudioMuted
        self.audioVolume = min(max(audioVolume, 0.0), 1.0)
        self.isAlwaysOnTop = isAlwaysOnTop
        self.rotation = rotation
    }
}

public enum MirrorError: Equatable, Sendable {
    case permissionDenied
    case deviceUnavailable
    case sessionSetupFailed(String)
    case sessionRuntimeError(String)
    case screenshotFailed(String)
}
