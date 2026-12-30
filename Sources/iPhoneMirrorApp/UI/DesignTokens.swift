import AppKit
import SwiftUI

enum DesignTokens {
    static let canvas = Color(red: 0x0A / 255.0, green: 0x0A / 255.0, blue: 0x0C / 255.0)
    static let surface = Color(red: 0x14 / 255.0, green: 0x14 / 255.0, blue: 0x18 / 255.0)
    static let surfaceElevated = Color(red: 0x1C / 255.0, green: 0x1C / 255.0, blue: 0x22 / 255.0)
    static let surfaceBorder = Color.white.opacity(0.10)
    static let textPrimary = Color(red: 0xF5 / 255.0, green: 0xF5 / 255.0, blue: 0xF7 / 255.0)
    static let textSecondary = Color(red: 0x9A / 255.0, green: 0x9A / 255.0, blue: 0xA6 / 255.0)
    static let liveGreen = Color(red: 0x30 / 255.0, green: 0xD1 / 255.0, blue: 0x58 / 255.0)
    static let accentBlue = Color(red: 0x0A / 255.0, green: 0x84 / 255.0, blue: 0xFF / 255.0)
    static let accentBlueFill = Color(red: 0x00 / 255.0, green: 0x68 / 255.0, blue: 0xD6 / 255.0)
    static let errorRed = Color(red: 0xFF / 255.0, green: 0x45 / 255.0, blue: 0x3A / 255.0)

    static let canvasNSColor = NSColor(
        srgbRed: 0x0A / 255.0,
        green: 0x0A / 255.0,
        blue: 0x0C / 255.0,
        alpha: 1.0
    )

    static let overlayCornerRadius: CGFloat = 14
    static let cardCornerRadius: CGFloat = 16
    static let overlayTransitionDuration: Double = 0.18
}
