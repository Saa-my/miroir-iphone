import MirrorCore
import SwiftUI

struct WaitingForDeviceView: View {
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
                Text("Branchez votre iPhone en USB-C")
                    .font(.system(size: 20, weight: .semibold))
                    .foregroundStyle(DesignTokens.textPrimary)
                    .multilineTextAlignment(.center)

                Text("Connexion filaire directe sans Wi-Fi ni AirPlay, pour une latence minimale.")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(DesignTokens.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            VStack(alignment: .leading, spacing: 12) {
                checklistRow(step: 1, text: "Brancher le câble USB-C sur le MacBook Air")
                checklistRow(step: 2, text: "Déverrouiller l'iPhone")
                checklistRow(step: 3, text: "Toucher « Faire confiance » sur l'iPhone si demandé")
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
                Label("Rechercher", systemImage: "arrow.clockwise")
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
            .help("Rechercher un iPhone connecté en USB-C (⌘⇧R)")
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

    var body: some View {
        VStack(spacing: 16) {
            ProgressView()
                .controlSize(.regular)
                .tint(DesignTokens.accentBlue)

            VStack(spacing: 6) {
                Text("Connexion à \(device.name)…")
                    .font(.system(size: 16, weight: .semibold))
                    .foregroundStyle(DesignTokens.textPrimary)

                Text("Initialisation du flux vidéo USB-C")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(DesignTokens.textSecondary)
            }
        }
        .padding(28)
    }
}

struct PermissionView: View {
    let status: PermissionStatus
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
                Text(status == .notDetermined ? "Autorisation caméra demandée" : "Accès caméra requis par macOS")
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
                        Label("Ouvrir Réglages Système", systemImage: "gear")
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
                        Text("Vérifier à nouveau")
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
            "macOS expose l'écran de l'iPhone en USB comme périphérique vidéo. Validez la demande système pour démarrer la détection."
        case .denied:
            "macOS exige l'autorisation Appareil photo pour lire le flux vidéo USB de l'iPhone. Activez Miroir iPhone dans Réglages Système › Confidentialité et sécurité › Appareil photo."
        case .restricted:
            "L'accès à l'appareil photo est restreint sur ce Mac par un profil ou Temps d'écran. Vérifiez les réglages de confidentialité système."
        case .authorized:
            "Autorisation accordée."
        }
    }
}

struct ErrorStateView: View {
    let device: MirrorDevice?
    let error: MirrorError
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
                Text(titleText)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundStyle(DesignTokens.textPrimary)
                    .multilineTextAlignment(.center)

                Text(detailText)
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(DesignTokens.textSecondary)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Button(action: onRetry) {
                Label("Réessayer", systemImage: "arrow.clockwise")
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

    private var titleText: String {
        switch error {
        case .permissionDenied:
            "Autorisation refusée"
        case .deviceUnavailable:
            "iPhone introuvable"
        case .sessionSetupFailed:
            "Impossible de démarrer la capture"
        case .sessionRuntimeError:
            "Flux vidéo interrompu"
        case .screenshotFailed:
            "Échec de la capture d'écran"
        }
    }

    private var detailText: String {
        let devicePrefix = device.map { "\($0.name) : " } ?? ""
        switch error {
        case .permissionDenied:
            return "Autorisez l'accès caméra dans Réglages Système puis réessayez."
        case .deviceUnavailable:
            return "\(devicePrefix)l'appareil a été déconnecté ou verrouillé. Vérifiez le câble USB-C et déverrouillez l'iPhone."
        case .sessionSetupFailed(let reason):
            return "\(devicePrefix)\(reason) Débranchez puis rebranchez le câble USB-C si le problème persiste."
        case .sessionRuntimeError(let reason):
            return "\(devicePrefix)\(reason) Cliquez sur Réessayer pour relancer le flux."
        case .screenshotFailed(let reason):
            return reason
        }
    }
}
