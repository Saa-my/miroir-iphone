<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/banner-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="docs/banner-light.svg">
  <img alt="Miroir iPhone wired USB-C mirroring app for Apple Silicon Macs" src="docs/banner-light.svg" width="960">
</picture>

# Miroir iPhone

This macOS app mirrors the screen of an iPhone connected over a USB-C cable, without Wi-Fi or AirPlay. It reads the muxed video stream exposed by CoreMediaIO and passes frames straight to the GPU through `AVSampleBufferDisplayLayer`. The app interface and menu bar items are currently in French.

## What the app does

Plug in and unlock an iPhone to view its screen in real time. A floating bar holds the playback controls and fades out while you watch.

- Detects USB-C iPhones and iPads automatically and ignores AirPlay, Bluetooth, Continuity Camera, and regular webcams.
- Switches between multiple wired USB devices from the picker in the floating bar.
- Displays the active resolution and a live frame rate updated every second.
- Rotates the video in 90-degree steps and resizes the window to match the current aspect ratio.
- Plays iPhone audio through CoreAudio with a volume slider, muted by default on launch.
- Saves PNG screenshots to `~/Pictures/Miroir iPhone` and copies each capture to the clipboard.
- Pins the window above other apps on demand.

## Requirements

Before you build or run the app, check that your setup has these items.

- macOS 14 Sonoma or later on an Apple Silicon Mac using the `arm64` architecture.
- Xcode Command Line Tools with Swift 6.
- A USB-C or USB-C to Lightning cable that supports data transfer.
- Camera access granted to **Miroir iPhone** in **System Settings > Privacy & Security > Camera**.

## Build and install

Clone the repository and run the bundle script.

```bash
git clone https://github.com/Saa-my/miroir-iphone.git
cd miroir-iphone
./scripts/build-app.sh
```

The script `scripts/build-app.sh` runs four steps.

1. Compiles the `iPhoneMirrorApp` target in release mode with Swift Package Manager.
2. Generates `AppIcon.icns` with `scripts/generate-icon.swift`.
3. Builds `dist/Miroir iPhone.app`, checks `Info.plist` with `plutil -lint`, and applies an ad-hoc signature with `codesign --force --deep --sign -`.
4. Copies the app bundle to `~/Applications/Miroir iPhone.app` when that folder is writable.

Launch the app from Finder or the terminal.

```bash
open ~/Applications/"Miroir iPhone.app"
```

## First connection

Follow these steps the first time you launch the app.

1. Open **Miroir iPhone** from `~/Applications` or `dist/Miroir iPhone.app`.
2. Allow camera access when macOS prompts you. macOS exposes wired iOS screens as video capture devices.
3. Connect your iPhone to your Mac with a USB-C cable and unlock the phone.
4. If iOS prompts you, tap **Trust** on the iPhone. The video feed starts as soon as the USB link is ready.

## Keyboard shortcuts

Every command in the French **Miroir** menu works from the keyboard.

| Shortcut | French menu item | Action |
| --- | --- | --- |
| `Cmd+R` | Pivoter de 90° | Rotates the video 90 degrees clockwise. |
| `Cmd+0` | Ajuster la fenêtre | Resizes the window to fit the active screen aspect ratio. |
| `Cmd+M` | Activer le son or Couper le son | Unmutes or mutes iPhone audio playback. |
| `Cmd+T` | Toujours au premier plan | Keeps the window above other windows. |
| `Cmd+S` | Capture d'écran | Saves a PNG screenshot and copies it to the clipboard while streaming. |
| `Cmd+Shift+R` | Rechercher un iPhone | Scans again for wired USB devices or retries after an error. |

## Architecture and latency

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/pipeline-dark.svg">
  <source media="(prefers-color-scheme: light)" srcset="docs/pipeline-light.svg">
  <img alt="Zero-copy video pipeline from a USB-C iPhone to AVSampleBufferDisplayLayer" src="docs/pipeline-light.svg" width="960">
</picture>

`Package.swift` splits the Swift package into two targets so core logic stays separate from macOS UI code.

- `MirrorCore` holds the domain types `DeviceID`, `MirrorDevice`, `VideoAspect`, and `DisplayPreferences`, the pure state machine `MirrorReducer`, the `WindowGeometry` layout calculator, and the `SampleBufferDisplay` adapter. This module does not import AppKit or SwiftUI.
- `iPhoneMirrorApp` holds `CoreMediaIOBridge`, `CaptureEngine`, the `@Observable` `MirrorController`, and the SwiftUI views `MirrorRootView` and `ControlOverlayBar`.

At startup, `CoreMediaIOBridge.enableScreenCaptureDevices()` sets `kCMIOHardwarePropertyAllowScreenCaptureDevices` on the CoreMediaIO system object. macOS then exposes muxed video streams from `usbmuxd` iOS devices in `AVCaptureDevice.DiscoverySession`.

To avoid memory copies, `CaptureEngine` sets `AVCaptureVideoDataOutput.videoSettings` to `nil` and `alwaysDiscardsLateVideoFrames` to `true` on a `userInteractive` `DispatchQueue`. The capture pipeline keeps the native pixel format without CPU color conversion.

For each incoming frame, `SampleBufferDisplay.enqueueImmediate` creates a shallow `CMSampleBuffer` copy backed by the same pixel buffer. It attaches `kCMSampleAttachmentKey_DisplayImmediately` and enqueues the frame on `AVSampleBufferDisplayLayer` through `AVSampleBufferVideoRenderer`. The GPU renders every frame on arrival instead of waiting for its presentation timestamp.

`AVCaptureAudioPreviewOutput` runs in parallel on the same `AVCaptureSession`. PNG encoding through `CIContext` and `CGImageDestination` runs only when you press `Cmd+S`.

## Tests

Run the Swift Testing suite from the repository root.

```bash
swift test
```

The 9 tests in `Tests/MirrorCoreTests/MirrorCoreTests.swift` verify these behaviors.

- `DeviceID` trims whitespace and rejects empty strings.
- `MirrorDevice.parseWiredUSB` accepts a direct USB iPhone.
- `MirrorDevice.parseWiredUSB` accepts a muxed DAL device whose `transportType` is `0`.
- `MirrorDevice.parseWiredUSB` rejects AirPlay, Bluetooth, Bluetooth LE, Continuity Camera, non-muxed webcams, and empty IDs.
- `VideoAspect` validates positive dimensions and quarter-turn rotations.
- `WindowGeometry.fittedSize` fits portrait, landscape, and small-screen bounds and preserves the aspect ratio.
- `MirrorReducer` handles the full lifecycle across permissions, device switching, disconnects, and errors.
- CoreMediaIO accepts `kCMIOHardwarePropertyAllowScreenCaptureDevices`.
- `SampleBufferDisplay.enqueueImmediate` prepares an immediate video frame and renders it on `AVSampleBufferDisplayLayer`.

## License

Released under the MIT License. Read [LICENSE](LICENSE) for the full text.
