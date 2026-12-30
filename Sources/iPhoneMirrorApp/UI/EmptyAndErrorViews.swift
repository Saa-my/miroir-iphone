import MirrorCore
import SwiftUI

struct WaitingForDeviceView: View {
    let language: AppLanguage
    let onRefresh: () -> Void

    var body: some View {
        VStack(spacing: 24) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(DesignTokens.surface)
                    .frame(width: 68, height: 68)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(DesignTokens.surfaceBorder, lineWidth: 1)
                    )

                Image(systemName: "iphone.gen3")
                    .font(.system(size: 28, weight: .light))
                    .foregroundStyle(DesignTokens.textPrimary)
            }
            .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text(LocalizedStrings.text(.waitingTitle, language: language))
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(DesignTokens.textPrimary)
                    .multilineTextAlignment(.center)

                Text(LocalizedStrings.text(.waitingSubtitle, language: language))
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(DesignTokens.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: 12) {
                checklistRow(step: 1, text: LocalizedStrings.text(.waitingStep1, language: language))
                checklistRow(step: 2, text: LocalizedStrings.text(.waitingStep2, language: language))
                checklistRow(step: 3, text: LocalizedStrings.text(.waitingStep3, language: language))
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(
                RoundedRectangle(cornerRadius: DesignTokens.cardCornerRadius, style: .continuous)
                    .fill(DesignTokens.surface)
                    .overlay(
                        RoundedRectangle(cornerRadius: DesignTokens.cardCornerRadius, style: .continuous)
                            .strokeBorder(DesignTokens.surfaceBorder, lineWidth: 1)
                    )
            )

            Button(action: onRefresh) {
                Label(LocalizedStrings.text(.waitingScanButton, language: language), systemImage: "arrow.clockwise")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(DesignTokens.textPrimary)
                    .padding(.horizontal, 16)
                    .padding(.vertical, 8)
                    .background(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .fill(DesignTokens.surfaceElevated)
                            .overlay(
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .strokeBorder(DesignTokens.surfaceBorder, lineWidth: 1)
                            )
                    )
            }
            .buttonStyle(.plain)
            .help(LocalizedStrings.text(.waitingScanHelp, language: language))
        }
        .frame(maxWidth: 340)
        .padding(28)
    }

    private func checklistRow(step: Int, text: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Text("\(step)")
                .font(.system(size: 11, weight: .semibold))
                .monospacedDigit()
                .foregroundStyle(DesignTokens.accentBlue)
                .frame(width: 20, height: 20)
                .background(
                    Circle()
                        .fill(DesignTokens.accentBlue.opacity(0.16))
                )

            Text(text)
                .font(.system(size: 13, weight: .regular))
                .foregroundStyle(DesignTokens.textPrimary)
                .fixedSize(horizontal: false, vertical: true)
        }
    }
}

struct ConnectingView: View {
    let device: MirrorDevice
    let language: AppLanguage

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .controlSize(.regular)
                .tint(DesignTokens.accentBlue)

            VStack(spacing: 6) {
                Text(LocalizedStrings.connectingTitle(deviceName: device.name, language: language))
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(DesignTokens.textPrimary)

                Text(LocalizedStrings.text(.connectingSubtitle, language: language))
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(DesignTokens.textSecondary)
            }
        }
        .padding(28)
    }
}

struct PermissionView: View {
    let status: PermissionStatus
    let language: AppLanguage
    let onOpenSettings: () -> Void
    let onRecheck: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(DesignTokens.surface)
                    .frame(width: 64, height: 64)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(DesignTokens.surfaceBorder, lineWidth: 1)
                    )

                Image(systemName: status == .notDetermined ? "video.badge.checkmark" : "lock.shield")
                    .font(.system(size: 26, weight: .light))
                    .foregroundStyle(status == .notDetermined ? DesignTokens.accentBlue : DesignTokens.textPrimary)
            }
            .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text(LocalizedStrings.text(
                    status == .notDetermined ? .permissionTitleRequesting : .permissionTitleRequired,
                    language: language
                ))
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(DesignTokens.textPrimary)
                    .multilineTextAlignment(.center)

                Text(explanationCopy)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(DesignTokens.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            if status == .denied || status == .restricted {
                VStack(spacing: 10) {
                    Button(action: onOpenSettings) {
                        Label(LocalizedStrings.text(.permissionOpenSettingsButton, language: language), systemImage: "gear")
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundStyle(Color.white)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 9)
                            .background(
                                RoundedRectangle(cornerRadius: 9, style: .continuous)
                                    .fill(DesignTokens.accentBlueFill)
                            )
                    }
                    .buttonStyle(.plain)

                    Button(action: onRecheck) {
                        Text(LocalizedStrings.text(.permissionRecheckButton, language: language))
                            .font(.system(size: 12.5, weight: .medium))
                            .foregroundStyle(DesignTokens.textSecondary)
                    }
                    .buttonStyle(.plain)
                }
            } else {
                ProgressView()
                    .controlSize(.small)
                    .tint(DesignTokens.accentBlue)
            }
        }
        .frame(maxWidth: 340)
        .padding(28)
    }

    private var explanationCopy: String {
        switch status {
        case .notDetermined:
            LocalizedStrings.text(.permissionExplanationNotDetermined, language: language)
        case .denied:
            LocalizedStrings.text(.permissionExplanationDenied, language: language)
        case .restricted:
            LocalizedStrings.text(.permissionExplanationRestricted, language: language)
        case .authorized:
            LocalizedStrings.text(.permissionExplanationAuthorized, language: language)
        }
    }
}

struct ErrorStateView: View {
    let device: MirrorDevice?
    let error: MirrorError
    let language: AppLanguage
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: 20) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(DesignTokens.errorRed.opacity(0.14))
                    .frame(width: 64, height: 64)
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .strokeBorder(DesignTokens.errorRed.opacity(0.32), lineWidth: 1)
                    )

                Image(systemName: "exclamationmark.triangle")
                    .font(.system(size: 26, weight: .medium))
                    .foregroundStyle(DesignTokens.errorRed)
            }
            .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text(LocalizedStrings.errorTitle(error: error, language: language))
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(DesignTokens.textPrimary)
                    .multilineTextAlignment(.center)

                Text(LocalizedStrings.errorDetail(error: error, deviceName: device?.name, language: language))
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(DesignTokens.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button(action: onRetry) {
                Label(LocalizedStrings.text(.errorRetryButton, language: language), systemImage: "arrow.clockwise")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.white)
                    .padding(.horizontal, 18)
                    .padding(.vertical, 9)
                    .background(
                        RoundedRectangle(cornerRadius: 9, style: .continuous)
                            .fill(DesignTokens.accentBlueFill)
                    )
            }
            .buttonStyle(.plain)
        }
        .frame(maxWidth: 340)
        .padding(28)
    }
}
