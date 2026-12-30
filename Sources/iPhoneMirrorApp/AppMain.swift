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
        let language = controller.language

        WindowGroup(LocalizedStrings.text(.appName, language: language)) {
            MirrorRootView(controller: controller)
                .preferredColorScheme(.dark)
        }
        .defaultSize(width: 420, height: 820)
        .commands {
            CommandMenu(LocalizedStrings.text(.menuMirror, language: language)) {
                Button(LocalizedStrings.text(.menuRotate90, language: language)) {
                    controller.send(.rotateClockwise)
                }
                .keyboardShortcut("r", modifiers: .command)

                Button(LocalizedStrings.text(.menuFitWindow, language: language)) {
                    controller.fitWindowToAspect()
                }
                .keyboardShortcut("0", modifiers: .command)

                Divider()

                Button(LocalizedStrings.text(
                    controller.preferences.isAudioMuted ? .menuUnmuteAudio : .menuMuteAudio,
                    language: language
                )) {
                    controller.send(.toggleAudioMute)
                }
                .keyboardShortcut("m", modifiers: .command)

                Button(LocalizedStrings.text(
                    controller.preferences.isAlwaysOnTop ? .menuDisableAlwaysOnTop : .menuAlwaysOnTop,
                    language: language
                )) {
                    controller.send(.toggleAlwaysOnTop)
                }
                .keyboardShortcut("t", modifiers: .command)

                Divider()

                Button(LocalizedStrings.text(.menuScreenshot, language: language)) {
                    controller.send(.captureScreenshot)
                }
                .keyboardShortcut("s", modifiers: .command)
                .disabled(!controller.isStreaming)

                Button(LocalizedStrings.text(.menuScanForIPhone, language: language)) {
                    controller.send(.retry)
                }
                .keyboardShortcut("r", modifiers: [.command, .shift])

                Divider()

                Menu(LocalizedStrings.text(.menuLanguage, language: language)) {
                    Button {
                        controller.setLanguageSelection(.system)
                    } label: {
                        if controller.languageSelection == .system {
                            Label(
                                LocalizedStrings.text(.languageSystemDefault, language: language),
                                systemImage: "checkmark"
                            )
                        } else {
                            Text(LocalizedStrings.text(.languageSystemDefault, language: language))
                        }
                    }

                    Divider()

                    ForEach(AppLanguage.allCases) { option in
                        Button {
                            controller.setLanguageSelection(.explicit(option))
                        } label: {
                            if controller.languageSelection == .explicit(option) {
                                Label(option.nativeName, systemImage: "checkmark")
                            } else {
                                Text(option.nativeName)
                            }
                        }
                    }
                }
            }
        }
    }
}
