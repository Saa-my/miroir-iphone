import CoreGraphics
import Foundation
import ImageIO
import UniformTypeIdentifiers

func drawAppIcon(in ctx: CGContext, size: CGFloat) {
    let s = size / 1024.0
    ctx.saveGState()
    ctx.scaleBy(x: s, y: s)
    ctx.setAllowsAntialiasing(true)
    ctx.setShouldAntialias(true)

    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!

    let iconRect = CGRect(x: 100, y: 100, width: 824, height: 824)
    let iconPath = CGPath(roundedRect: iconRect, cornerWidth: 184, cornerHeight: 184, transform: nil)

    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -14),
        blur: 32,
        color: CGColor(colorSpace: colorSpace, components: [0, 0, 0, 0.55])!
    )
    ctx.addPath(iconPath)
    ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [0.055, 0.055, 0.075, 1.0])!)
    ctx.fillPath()
    ctx.restoreGState()

    ctx.saveGState()
    ctx.addPath(iconPath)
    ctx.clip()

    let bgColors = [
        CGColor(colorSpace: colorSpace, components: [0.11, 0.115, 0.15, 1.0])!,
        CGColor(colorSpace: colorSpace, components: [0.045, 0.047, 0.062, 1.0])!
    ] as CFArray
    if let bgGradient = CGGradient(colorsSpace: colorSpace, colors: bgColors, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(
            bgGradient,
            start: CGPoint(x: 512, y: 924),
            end: CGPoint(x: 512, y: 100),
            options: []
        )
    }

    let glowColors = [
        CGColor(colorSpace: colorSpace, components: [0.04, 0.52, 1.0, 0.34])!,
        CGColor(colorSpace: colorSpace, components: [0.04, 0.52, 1.0, 0.0])!
    ] as CFArray
    if let glowGradient = CGGradient(colorsSpace: colorSpace, colors: glowColors, locations: [0.0, 1.0]) {
        ctx.drawRadialGradient(
            glowGradient,
            startCenter: CGPoint(x: 512, y: 245),
            startRadius: 10,
            endCenter: CGPoint(x: 512, y: 245),
            endRadius: 340,
            options: []
        )
    }

    let cablePath = CGMutablePath()
    cablePath.move(to: CGPoint(x: 512, y: 95))
    cablePath.addLine(to: CGPoint(x: 512, y: 268))
    ctx.saveGState()
    ctx.addPath(cablePath)
    ctx.setStrokeColor(CGColor(colorSpace: colorSpace, components: [0.18, 0.64, 1.0, 0.92])!)
    ctx.setLineWidth(14)
    ctx.setLineCap(.round)
    ctx.setShadow(
        offset: .zero,
        blur: 22,
        color: CGColor(colorSpace: colorSpace, components: [0.04, 0.52, 1.0, 0.9])!
    )
    ctx.strokePath()
    ctx.restoreGState()

    let usbPlugRect = CGRect(x: 478, y: 200, width: 68, height: 74)
    let usbPlugPath = CGPath(roundedRect: usbPlugRect, cornerWidth: 16, cornerHeight: 16, transform: nil)
    ctx.addPath(usbPlugPath)
    ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [0.16, 0.17, 0.21, 1.0])!)
    ctx.fillPath()
    ctx.addPath(usbPlugPath)
    ctx.setStrokeColor(CGColor(colorSpace: colorSpace, components: [1.0, 1.0, 1.0, 0.18])!)
    ctx.setLineWidth(3)
    ctx.strokePath()

    let usbTipRect = CGRect(x: 492, y: 268, width: 40, height: 22)
    let usbTipPath = CGPath(roundedRect: usbTipRect, cornerWidth: 6, cornerHeight: 6, transform: nil)
    ctx.addPath(usbTipPath)
    ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [0.58, 0.62, 0.68, 1.0])!)
    ctx.fillPath()

    let phoneRect = CGRect(x: 344, y: 286, width: 336, height: 556)
    let phonePath = CGPath(roundedRect: phoneRect, cornerWidth: 58, cornerHeight: 58, transform: nil)

    ctx.saveGState()
    ctx.setShadow(
        offset: CGSize(width: 0, height: -10),
        blur: 28,
        color: CGColor(colorSpace: colorSpace, components: [0, 0, 0, 0.7])!
    )
    ctx.addPath(phonePath)
    ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [0.13, 0.135, 0.165, 1.0])!)
    ctx.fillPath()
    ctx.restoreGState()

    let screenRect = phoneRect.insetBy(dx: 18, dy: 18)
    let screenPath = CGPath(roundedRect: screenRect, cornerWidth: 44, cornerHeight: 44, transform: nil)

    ctx.saveGState()
    ctx.addPath(screenPath)
    ctx.clip()

    let screenColors = [
        CGColor(colorSpace: colorSpace, components: [0.05, 0.14, 0.28, 1.0])!,
        CGColor(colorSpace: colorSpace, components: [0.03, 0.05, 0.09, 1.0])!
    ] as CFArray
    if let screenGradient = CGGradient(colorsSpace: colorSpace, colors: screenColors, locations: [0.0, 1.0]) {
        ctx.drawLinearGradient(
            screenGradient,
            start: CGPoint(x: screenRect.minX, y: screenRect.maxY),
            end: CGPoint(x: screenRect.maxX, y: screenRect.minY),
            options: []
        )
    }

    let beamColors = [
        CGColor(colorSpace: colorSpace, components: [0.12, 0.65, 1.0, 0.45])!,
        CGColor(colorSpace: colorSpace, components: [0.04, 0.52, 1.0, 0.0])!
    ] as CFArray
    if let beamGradient = CGGradient(colorsSpace: colorSpace, colors: beamColors, locations: [0.0, 1.0]) {
        ctx.drawRadialGradient(
            beamGradient,
            startCenter: CGPoint(x: 512, y: screenRect.minY + 36),
            startRadius: 12,
            endCenter: CGPoint(x: 512, y: screenRect.minY + 120),
            endRadius: 230,
            options: []
        )
    }

    let sheenPath = CGMutablePath()
    sheenPath.move(to: CGPoint(x: screenRect.minX, y: screenRect.maxY - 40))
    sheenPath.addLine(to: CGPoint(x: screenRect.maxX, y: screenRect.maxY - 190))
    sheenPath.addLine(to: CGPoint(x: screenRect.maxX, y: screenRect.maxY))
    sheenPath.addLine(to: CGPoint(x: screenRect.minX, y: screenRect.maxY))
    sheenPath.closeSubpath()
    ctx.addPath(sheenPath)
    ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [1.0, 1.0, 1.0, 0.06])!)
    ctx.fillPath()

    let mirrorFrameRect = CGRect(x: 410, y: 472, width: 204, height: 184)
    let mirrorFramePath = CGPath(roundedRect: mirrorFrameRect, cornerWidth: 26, cornerHeight: 26, transform: nil)
    ctx.addPath(mirrorFramePath)
    ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [0.04, 0.52, 1.0, 0.14])!)
    ctx.fillPath()
    ctx.addPath(mirrorFramePath)
    ctx.setStrokeColor(CGColor(colorSpace: colorSpace, components: [0.35, 0.76, 1.0, 0.78])!)
    ctx.setLineWidth(5)
    ctx.strokePath()

    let liveDotRect = CGRect(x: 496, y: 548, width: 32, height: 32)
    ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [0.19, 0.82, 0.35, 1.0])!)
    ctx.fillEllipse(in: liveDotRect)

    let islandRect = CGRect(x: 462, y: screenRect.maxY - 40, width: 100, height: 24)
    let islandPath = CGPath(roundedRect: islandRect, cornerWidth: 12, cornerHeight: 12, transform: nil)
    ctx.addPath(islandPath)
    ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [0.03, 0.03, 0.04, 1.0])!)
    ctx.fillPath()

    let indicatorRect = CGRect(x: 454, y: screenRect.minY + 18, width: 116, height: 8)
    let indicatorPath = CGPath(roundedRect: indicatorRect, cornerWidth: 4, cornerHeight: 4, transform: nil)
    ctx.addPath(indicatorPath)
    ctx.setFillColor(CGColor(colorSpace: colorSpace, components: [1.0, 1.0, 1.0, 0.55])!)
    ctx.fillPath()

    ctx.restoreGState()

    ctx.addPath(phonePath)
    ctx.setStrokeColor(CGColor(colorSpace: colorSpace, components: [1.0, 1.0, 1.0, 0.28])!)
    ctx.setLineWidth(5)
    ctx.strokePath()

    ctx.addPath(iconPath)
    ctx.setStrokeColor(CGColor(colorSpace: colorSpace, components: [1.0, 1.0, 1.0, 0.14])!)
    ctx.setLineWidth(4)
    ctx.strokePath()

    ctx.restoreGState()
    ctx.restoreGState()
}

func renderPNGData(pixelSize: Int) throws -> Data {
    let colorSpace = CGColorSpace(name: CGColorSpace.sRGB)!
    guard let ctx = CGContext(
        data: nil,
        width: pixelSize,
        height: pixelSize,
        bitsPerComponent: 8,
        bytesPerRow: 0,
        space: colorSpace,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else {
        throw NSError(domain: "IconGenerator", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to allocate CGContext"])
    }

    drawAppIcon(in: ctx, size: CGFloat(pixelSize))

    let mutableData = NSMutableData()
    guard let image = ctx.makeImage(),
          let destination = CGImageDestinationCreateWithData(mutableData, UTType.png.identifier as CFString, 1, nil)
    else {
        throw NSError(domain: "IconGenerator", code: 2, userInfo: [NSLocalizedDescriptionKey: "Failed to create PNG image"])
    }

    CGImageDestinationAddImage(destination, image, nil)
    guard CGImageDestinationFinalize(destination) else {
        throw NSError(domain: "IconGenerator", code: 3, userInfo: [NSLocalizedDescriptionKey: "Failed to finalize PNG destination"])
    }

    return mutableData as Data
}

func buildICNSData(entries: [(fourCC: String, png: Data)]) -> Data {
    var payload = Data()
    for entry in entries {
        payload.append(contentsOf: entry.fourCC.utf8.prefix(4))
        var chunkLength = UInt32(8 + entry.png.count).bigEndian
        withUnsafeBytes(of: &chunkLength) { payload.append(contentsOf: $0) }
        payload.append(entry.png)
    }

    var icns = Data()
    icns.append(contentsOf: "icns".utf8)
    var totalLength = UInt32(8 + payload.count).bigEndian
    withUnsafeBytes(of: &totalLength) { icns.append(contentsOf: $0) }
    icns.append(payload)
    return icns
}

let outputPath = CommandLine.arguments.count > 1 ? CommandLine.arguments[1] : "AppIcon.icns"
let outputURL = URL(fileURLWithPath: outputPath)
let tempDirPath = ProcessInfo.processInfo.environment["TMPDIR"] ?? "/tmp"
let tempRoot = URL(fileURLWithPath: tempDirPath, isDirectory: true)
let iconsetURL = tempRoot.appendingPathComponent("AppIcon-\(UUID().uuidString).iconset", isDirectory: true)

try FileManager.default.createDirectory(at: iconsetURL, withIntermediateDirectories: true)
defer { try? FileManager.default.removeItem(at: iconsetURL) }

let iconSpecs: [(filename: String, fourCC: String, pixels: Int)] = [
    ("icon_16x16.png", "icp4", 16),
    ("icon_16x16@2x.png", "ic11", 32),
    ("icon_32x32.png", "icp5", 32),
    ("icon_32x32@2x.png", "ic12", 64),
    ("icon_128x128.png", "ic07", 128),
    ("icon_128x128@2x.png", "ic13", 256),
    ("icon_256x256.png", "ic08", 256),
    ("icon_256x256@2x.png", "ic14", 512),
    ("icon_512x512.png", "ic09", 512),
    ("icon_512x512@2x.png", "ic10", 1024)
]

var renderedBySize: [Int: Data] = [:]
var icnsEntries: [(String, Data)] = []

for spec in iconSpecs {
    let pngData: Data
    if let cached = renderedBySize[spec.pixels] {
        pngData = cached
    } else {
        pngData = try renderPNGData(pixelSize: spec.pixels)
        renderedBySize[spec.pixels] = pngData
    }
    try pngData.write(to: iconsetURL.appendingPathComponent(spec.filename), options: .atomic)
    icnsEntries.append((spec.fourCC, pngData))
}

try FileManager.default.createDirectory(
    at: outputURL.deletingLastPathComponent(),
    withIntermediateDirectories: true
)

let process = Process()
process.executableURL = URL(fileURLWithPath: "/usr/bin/iconutil")
process.arguments = ["-c", "icns", iconsetURL.path, "-o", outputURL.path]
process.standardError = FileHandle.nullDevice
try process.run()
process.waitUntilExit()

if process.terminationStatus != 0 {
    let icnsData = buildICNSData(entries: icnsEntries)
    try icnsData.write(to: outputURL, options: .atomic)
}

guard let imageSource = CGImageSourceCreateWithURL(outputURL as CFURL, nil),
      CGImageSourceGetCount(imageSource) >= iconSpecs.count else {
    fputs("Generated ICNS verification failed at \(outputURL.path)\n", stderr)
    exit(1)
}
