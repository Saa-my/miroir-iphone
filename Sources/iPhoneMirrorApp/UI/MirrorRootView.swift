import AppKit
import MirrorCore
import SwiftUI

struct MirrorRootView: View {
    let controller: MirrorController

    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    private var overlayAnimation: Animation? {
        reduceMotion ? nil : .easeOut(duration: DesignTokens.overlayTransitionDuration)
    }

    var body: some View {
        ZStack {
            DesignTokens.canvas
                .ignoresSafeArea()

            contentView

            if let toastMessage = controller.toastMessage {
                toastBanner(message: toastMessage)
                    .transition(reduceMotion ? .identity : .opacity.combined(with: .move(edge: .top)))
            }
        }
        .background(WindowAccessor { window in
            controller.attachWindow(window)
        })
        .frame(minWidth: 320, minHeight: 420)
        .animation(overlayAnimation, value: controller.isOverlayVisible)
        .animation(overlayAnimation, value: controller.toastMessage)
        .task {
            controller.launchIfNeeded()
        }
        .onReceive(NotificationCenter.default.publisher(for: NSApplication.didBecomeActiveNotification)) { _ in
            controller.recheckPermissionIfNeeded()
        }
        .onChange(of: controller.isStreaming) { _, streaming in
            controller.resetOverlayVisibilityForStreamChange(isStreaming: streaming)
        }
    }

    @ViewBuilder
    private var contentView: some View {
        let language = controller.language

        switch controller.state {
        case .needsPermission(let status):
            PermissionView(
                status: status,
                language: language,
                onOpenSettings: { controller.send(.retry) },
                onRecheck: { controller.recheckPermissionIfNeeded() }
            )

        case .waitingForDevice:
            WaitingForDeviceView(
                language: language,
                onRefresh: { controller.send(.retry) }
            )

        case .connecting(let device):
            ConnectingView(device: device, language: language)

        case .streaming(let device, let metrics):
            ZStack(alignment: .bottom) {
                PreviewLayerView(
                    displayLayer: controller.displayLayer,
                    rotation: controller.preferences.rotation
                )
                .ignoresSafeArea()
                .onContinuousHover { phase in
                    switch phase {
                    case .active:
                        controller.revealOverlayTemporarily()
                    case .ended:
                        controller.scheduleOverlayHide()
                    }
                }

                if controller.isOverlayVisible {
                    ControlOverlayBar(
                        device: device,
                        devices: controller.devices,
                        metrics: metrics,
                        preferences: controller.preferences,
                        language: language,
                        onSelectDevice: { controller.send(.selectDevice($0)) },
                        onRotate: { controller.send(.rotateClockwise) },
                        onFitWindow: { controller.fitWindowToAspect() },
                        onToggleMute: { controller.send(.toggleAudioMute) },
                        onVolumeChange: { controller.send(.setAudioVolume($0)) },
                        onToggleAlwaysOnTop: { controller.send(.toggleAlwaysOnTop) },
                        onCaptureScreenshot: { controller.send(.captureScreenshot) }
                    )
                    .padding(.horizontal, 14)
                    .padding(.bottom, 16)
                    .onHover { hovering in
                        controller.setOverlayHovering(hovering)
                    }
                    .transition(reduceMotion ? .identity : .opacity.combined(with: .move(edge: .bottom)))
                }
            }

        case .failed(let device, let error):
            ErrorStateView(
                device: device,
                error: error,
                language: language,
                onRetry: { controller.send(.retry) }
            )
        }
    }

    private func toastBanner(message: String) -> some View {
        let language = controller.language

        return VStack {
            HStack(spacing: 10) {
                Image(systemName: "checkmark.circle.fill")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(DesignTokens.liveGreen)

                Text(message)
                    .font(.system(size: 12.5, weight: .medium))
                    .foregroundStyle(DesignTokens.textPrimary)

                if controller.lastScreenshotURL != nil {
                    Button(LocalizedStrings.text(.toastRevealButton, language: language)) {
                        controller.revealLastScreenshot()
                    }
                    .buttonStyle(.plain)
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(DesignTokens.accentBlue)
                    .help(LocalizedStrings.text(.toastRevealHelp, language: language))
                }
            }
            .padding(.horizontal, 14)
            .padding(.vertical, 9)
            .background(
                Capsule(style: .continuous)
                    .fill(DesignTokens.surface.opacity(0.94))
                    .overlay(
                        Capsule(style: .continuous)
                            .strokeBorder(DesignTokens.surfaceBorder, lineWidth: 1)
                    )
            )
            .shadow(color: Color.black.opacity(0.4), radius: 14, x: 0, y: 6)
            .padding(.top, 36)

            Spacer()
        }
    }
}

private struct WindowAccessor: NSViewRepresentable {
    let onAttach: @MainActor (NSWindow) -> Void

    func makeNSView(context: Context) -> WindowObserverNSView {
        WindowObserverNSView(onAttach: onAttach)
    }

    func updateNSView(_ nsView: WindowObserverNSView, context: Context) {
        nsView.onAttach = onAttach
        nsView.notifyIfAttached()
    }
}

private final class WindowObserverNSView: NSView {
    var onAttach: @MainActor (NSWindow) -> Void
    private weak var lastWindow: NSWindow?

    init(onAttach: @MainActor @escaping (NSWindow) -> Void) {
        self.onAttach = onAttach
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        nil
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        notifyIfAttached()
    }

    func notifyIfAttached() {
        guard let window, window !== lastWindow else { return }
        lastWindow = window
        onAttach(window)
    }
}
