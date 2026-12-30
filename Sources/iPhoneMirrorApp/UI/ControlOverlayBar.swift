import MirrorCore
import SwiftUI

struct ControlOverlayBar: View {
    let device: MirrorDevice
    let devices: [MirrorDevice]
    let metrics: StreamMetrics
    let preferences: DisplayPreferences
    let language: AppLanguage
    let onSelectDevice: (DeviceID) -> Void
    let onRotate: () -> Void
    let onFitWindow: () -> Void
    let onToggleMute: () -> Void
    let onVolumeChange: (Float) -> Void
    let onToggleAlwaysOnTop: () -> Void
    let onCaptureScreenshot: () -> Void

    private var displayedAspect: VideoAspect {
        metrics.aspect.rotated(by: preferences.rotation)
    }

    var body: some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: 14) {
                statusCluster
                Spacer(minLength: 8)
                metricsLabel
                dividerVertical
                actionCluster
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)

            VStack(spacing: 10) {
                HStack(spacing: 8) {
                    statusCluster
                    Spacer(minLength: 6)
                    metricsLabel
                }
                Rectangle()
                    .fill(DesignTokens.surfaceBorder)
                    .frame(height: 1)
                actionCluster
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
        }
        .background(
            RoundedRectangle(cornerRadius: DesignTokens.overlayCornerRadius, style: .continuous)
                .fill(DesignTokens.surface.opacity(0.88))
                .background(
                    .ultraThinMaterial,
                    in: RoundedRectangle(cornerRadius: DesignTokens.overlayCornerRadius, style: .continuous)
                )
        )
        .overlay(
            RoundedRectangle(cornerRadius: DesignTokens.overlayCornerRadius, style: .continuous)
                .strokeBorder(DesignTokens.surfaceBorder, lineWidth: 1)
        )
        .shadow(color: Color.black.opacity(0.45), radius: 18, x: 0, y: 8)
    }

    private var statusCluster: some View {
        HStack(spacing: 8) {
            HStack(spacing: 4) {
                Image(systemName: "cable.connector")
                    .font(.system(size: 10, weight: .semibold))
                Text("USB-C")
                    .font(.system(size: 11, weight: .semibold))
            }
            .foregroundStyle(DesignTokens.textPrimary)
            .padding(.horizontal, 7)
            .padding(.vertical, 3)
            .background(
                Capsule(style: .continuous)
                    .fill(DesignTokens.surfaceElevated)
                    .overlay(
                        Capsule(style: .continuous)
                            .strokeBorder(DesignTokens.surfaceBorder, lineWidth: 1)
                    )
            )
            .accessibilityLabel(LocalizedStrings.text(.overlayUSBCConnectionAccessibility, language: language))

            Circle()
                .fill(DesignTokens.liveGreen)
                .frame(width: 7, height: 7)
                .accessibilityHidden(true)

            deviceTitleControl
        }
    }

    @ViewBuilder
    private var deviceTitleControl: some View {
        if devices.count > 1 {
            Menu {
                ForEach(devices) { candidate in
                    Button {
                        onSelectDevice(candidate.id)
                    } label: {
                        if candidate.id == device.id {
                            Label(candidate.name, systemImage: "checkmark")
                        } else {
                            Text(candidate.name)
                        }
                    }
                }
            } label: {
                HStack(spacing: 4) {
                    Text(device.name)
                        .font(.system(size: 12.5, weight: .medium))
                        .foregroundStyle(DesignTokens.textPrimary)
                        .lineLimit(1)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.system(size: 9, weight: .semibold))
                        .foregroundStyle(DesignTokens.textSecondary)
                }
            }
            .menuStyle(.borderlessButton)
            .fixedSize()
            .accessibilityLabel(LocalizedStrings.devicePickerAccessibility(deviceName: device.name, language: language))
            .help(LocalizedStrings.text(.overlaySwitchUSBDeviceHelp, language: language))
        } else {
            Text(device.name)
                .font(.system(size: 12.5, weight: .medium))
                .foregroundStyle(DesignTokens.textPrimary)
                .lineLimit(1)
        }
    }

    private var metricsLabel: some View {
        Text("\(displayedAspect.width) × \(displayedAspect.height) · \(metrics.fps) fps")
            .font(.system(size: 11.5, weight: .regular))
            .monospacedDigit()
            .foregroundStyle(DesignTokens.textSecondary)
            .lineLimit(1)
            .fixedSize()
    }

    private var dividerVertical: some View {
        Rectangle()
            .fill(DesignTokens.surfaceBorder)
            .frame(width: 1, height: 18)
    }

    private var actionCluster: some View {
        HStack(spacing: 6) {
            overlayIconButton(
                systemImage: "rotate.right",
                label: LocalizedStrings.text(.menuRotate90, language: language),
                helpText: LocalizedStrings.text(.overlayRotateHelp, language: language),
                isActive: false,
                action: onRotate
            )

            overlayIconButton(
                systemImage: "aspectratio",
                label: LocalizedStrings.text(.overlayFitWindowAccessibility, language: language),
                helpText: LocalizedStrings.text(.overlayFitWindowHelp, language: language),
                isActive: false,
                action: onFitWindow
            )

            overlayIconButton(
                systemImage: preferences.isAudioMuted ? "speaker.slash" : "speaker.wave.2",
                label: LocalizedStrings.text(
                    preferences.isAudioMuted ? .menuUnmuteAudio : .menuMuteAudio,
                    language: language
                ),
                helpText: LocalizedStrings.text(
                    preferences.isAudioMuted ? .overlayUnmuteAudioHelp : .overlayMuteAudioHelp,
                    language: language
                ),
                isActive: !preferences.isAudioMuted,
                action: onToggleMute
            )

            if !preferences.isAudioMuted {
                Slider(
                    value: Binding(
                        get: { Double(preferences.audioVolume) },
                        set: { onVolumeChange(Float($0)) }
                    ),
                    in: 0.0...1.0
                )
                .controlSize(.small)
                .tint(DesignTokens.accentBlue)
                .frame(width: 68)
                .accessibilityLabel(LocalizedStrings.text(.overlayAudioVolume, language: language))
                .help(LocalizedStrings.text(.overlayAudioVolume, language: language))
            }

            overlayIconButton(
                systemImage: preferences.isAlwaysOnTop ? "pin.fill" : "pin",
                label: LocalizedStrings.text(
                    preferences.isAlwaysOnTop ? .menuDisableAlwaysOnTop : .menuAlwaysOnTop,
                    language: language
                ),
                helpText: LocalizedStrings.text(.overlayAlwaysOnTopHelp, language: language),
                isActive: preferences.isAlwaysOnTop,
                action: onToggleAlwaysOnTop
            )

            overlayIconButton(
                systemImage: "camera",
                label: LocalizedStrings.text(.overlayTakeScreenshotAccessibility, language: language),
                helpText: LocalizedStrings.text(.overlayScreenshotHelp, language: language),
                isActive: false,
                action: onCaptureScreenshot
            )
        }
    }

    private func overlayIconButton(
        systemImage: String,
        label: String,
        helpText: String,
        isActive: Bool,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(isActive ? DesignTokens.accentBlue : DesignTokens.textPrimary)
                .frame(width: 30, height: 28)
                .background(
                    RoundedRectangle(cornerRadius: 7, style: .continuous)
                        .fill(isActive ? DesignTokens.accentBlue.opacity(0.16) : Color.white.opacity(0.05))
                )
                .contentShape(RoundedRectangle(cornerRadius: 7, style: .continuous))
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .help(helpText)
    }
}
