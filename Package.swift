// swift-tools-version: 6.0

import Foundation
import PackageDescription

let cltTestingMacrosPath = "/Library/Developer/CommandLineTools/usr/lib/swift/host/plugins/testing/libTestingMacros.dylib"
let testSwiftSettings: [SwiftSetting] = FileManager.default.fileExists(atPath: cltTestingMacrosPath)
    ? [.unsafeFlags(["-load-plugin-library", cltTestingMacrosPath])]
    : []

let package = Package(
    name: "iPhoneMirror",
    platforms: [
        .macOS(.v14)
    ],
    products: [
        .library(name: "MirrorCore", targets: ["MirrorCore"]),
        .executable(name: "iPhoneMirrorApp", targets: ["iPhoneMirrorApp"])
    ],
    targets: [
        .target(
            name: "MirrorCore",
            path: "Sources/MirrorCore",
            linkerSettings: [
                .linkedFramework("AVFoundation"),
                .linkedFramework("CoreMedia")
            ]
        ),
        .executableTarget(
            name: "iPhoneMirrorApp",
            dependencies: ["MirrorCore"],
            path: "Sources/iPhoneMirrorApp",
            linkerSettings: [
                .linkedFramework("AVFoundation"),
                .linkedFramework("AppKit"),
                .linkedFramework("CoreImage"),
                .linkedFramework("CoreMedia"),
                .linkedFramework("CoreMediaIO"),
                .linkedFramework("SwiftUI")
            ]
        ),
        .testTarget(
            name: "MirrorCoreTests",
            dependencies: ["MirrorCore"],
            path: "Tests/MirrorCoreTests",
            swiftSettings: testSwiftSettings,
            linkerSettings: [
                .linkedFramework("AVFoundation"),
                .linkedFramework("CoreMedia"),
                .linkedFramework("CoreMediaIO"),
                .linkedFramework("CoreVideo")
            ]
        )
    ]
)
