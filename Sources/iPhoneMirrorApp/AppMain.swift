import AppKit
import MirrorCore
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate {
    func applicationDidFinishLaunching(_ notification: Notification) {
        NSApp.setActivationPolicy(.regular)
        NSApp.activate(ignoringOtherApps: true)
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        true
    }
}

@main
struct iPhoneMirrorApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate
    private let controller = MirrorController()

    var body: some Scene {
        WindowGroup("Miroir iPhone") {
            MirrorRootView(controller: controller)
                .preferredColorScheme(.dark)
        }
        .defaultSize(width: 420, height: 820)
        .commands {
            CommandMenu("Miroir") {
                Button("Pivoter de 90°") {
                    controller.send(.rotateClockwise)
                }
                .keyboardShortcut("r", modifiers: .command)

                Button("Ajuster la fenêtre") {
                    controller.fitWindowToAspect()
                }
                .keyboardShortcut("0", modifiers: .command)

                Divider()

                Button(controller.preferences.isAudioMuted ? "Activer le son" : "Couper le son") {
                    controller.send(.toggleAudioMute)
                }
                .keyboardShortcut("m", modifiers: .command)

                Button(controller.preferences.isAlwaysOnTop
                       ? "Désactiver toujours au premier plan"
                       : "Toujours au premier plan") {
                    controller.send(.toggleAlwaysOnTop)
                }
                .keyboardShortcut("t", modifiers: .command)

                Divider()

                Button("Capture d'écran") {
                    controller.send(.captureScreenshot)
                }
                .keyboardShortcut("s", modifiers: .command)
                .disabled(!controller.isStreaming)

                Button("Rechercher un iPhone") {
                    controller.send(.retry)
                }
                .keyboardShortcut("r", modifiers: [.command, .shift])
            }
        }
    }
}
