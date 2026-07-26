# Prerequisites

This guide is tailored to the current development Mac:

- MacBook Pro with Apple M4 Pro and 24 GB RAM
- macOS Sequoia 15.7.4
- Swift 6.1 command-line tools installed
- XcodeGen 2.46 installed
- Full Xcode not yet installed

The hardware is more than sufficient. The only blocking prerequisite is a full Xcode installation whose device support matches the iPhone's iOS version.

## 1. Choose the right Xcode

First check **Settings > General > About > iOS Version** on the iPhone.

### Recommended path

If the iPhone is on iOS 26.3 or later, update the Mac to a current macOS Tahoe release and install the current stable Xcode from the Mac App Store. This is the least fragile long-term setup.

### Stay on macOS Sequoia

Apple lists Xcode 26.3 as compatible with macOS Sequoia 15.6 and later, so it can run on this Mac and supports physical devices through iOS 26.2. Download that Xcode release from [Apple Developer Downloads](https://developer.apple.com/download/all/) after signing in.

Xcode 16.4 also runs on this Mac, but its physical-device support stops at the iOS 18 generation. It is only a sensible fallback when the iPhone is still on iOS 18.

Use Apple's current [Xcode system requirements](https://developer.apple.com/xcode/system-requirements/) table as the source of truth before downloading. Xcode is large, so leave roughly 40 GB free for the app, SDKs, simulator runtimes, indexes, and build data.

## 2. Finish Xcode setup

1. Move the downloaded `Xcode.app` to `/Applications`.
2. Open Xcode once and let it install required components.
3. In **Xcode > Settings > Apple Accounts**, sign in with your Apple Account.
4. In Terminal, verify the selected toolchain:

```bash
sudo xcode-select -s /Applications/Xcode.app/Contents/Developer
xcodebuild -version
swift --version
```

An Apple Developer Program subscription is not needed to run Pult on your own iPhone. A free Personal Team works, but Apple says free provisioning expires after seven days, so the app must periodically be rebuilt and installed again. Paid membership becomes relevant for TestFlight and App Store distribution. See Apple's [developer account overview](https://developer.apple.com/help/account/basics/about-your-developer-account) and [device-running guide](https://developer.apple.com/documentation/xcode/running-your-app-on-simulated-or-physical-devices).

## 3. Prepare the project

From the repository:

```bash
make doctor
make project
open Pult.xcodeproj
```

Xcode will resolve the pinned `AndroidTVRemoteControl` Swift package the first time the project opens.

`make doctor` reports the selected Xcode, Swift, and XcodeGen versions. It currently fails intentionally until full Xcode is installed and selected. On a different Mac, install the project generator with `brew install xcodegen`.

Select the blue **Pult** project in the navigator, select the **Pult** app target, then open **Signing & Capabilities**:

1. Keep **Automatically manage signing** enabled.
2. Select your Personal Team or paid developer team.
3. If Xcode says the bundle identifier is unavailable, change `PRODUCT_BUNDLE_IDENTIFIER` in `project.yml` to a unique value such as `com.yourname.pult.dev`.
4. Run `make project` again after changing `project.yml`.

## 4. Prepare the iPhone

The reliable first-time setup uses a cable:

1. Connect the unlocked iPhone to the Mac.
2. Tap **Trust This Computer** on the iPhone and enter its passcode.
3. Open Xcode's device picker or **Xcode > Open Developer Tool > Device Hub** and select the iPhone.
4. If prompted, enable **Settings > Privacy & Security > Developer Mode** on the iPhone.
5. Allow the restart, unlock the phone, confirm Developer Mode, and enter the passcode again.
6. Choose the iPhone as Pult's run destination and press **Command-R**.

Apple's [Developer Mode guide](https://developer.apple.com/documentation/xcode/enabling-developer-mode-on-a-device) and [Device Hub guide](https://developer.apple.com/documentation/xcode/pairing-your-devices-with-your-mac) cover the system prompts in detail.

## 5. Prepare the TV and network

- Keep the iPhone and TV on the same normal home Wi-Fi network.
- Avoid guest Wi-Fi, client isolation, or AP isolation.
- Temporarily disable VPN software on the iPhone if discovery fails.
- No Android developer mode, USB debugging, or ADB is needed.
- Keep the Google TV app installed as a known-good comparison while developing.

When Pult first scans, iOS asks for Local Network permission. Tap **Allow**. The app declares `_androidtvremote2._tcp` in `NSBonjourServices` and explains the request with `NSLocalNetworkUsageDescription`, following Apple's [local network privacy guidance](https://developer.apple.com/documentation/technotes/tn3179-understanding-local-network-privacy).

## 6. A convenient daily loop

Use different tools for different jobs:

- **SwiftUI previews:** fastest for visual spacing, typography, light/dark mode, and Dynamic Type.
- **iOS Simulator:** useful for onboarding, navigation, and state-error UI; it is not the final authority for local-network permission or TV behavior.
- **Cable-connected iPhone:** most reliable loop for discovery, pairing, networking, and haptics.
- **Wireless device run:** convenient after the phone has first been paired by cable. If it remains available in Device Hub after unplugging, select it and use Command-R over Wi-Fi. Keep a cable nearby because wireless deployment can be less predictable on a busy home network.

For a change on the phone:

1. Edit in Xcode or another editor.
2. Press **Command-R**.
3. Xcode rebuilds, installs, and launches Pult on the selected iPhone.
4. Use breakpoints and the Xcode debug console for failures.

The phone, Mac, and TV sharing one Wi-Fi network is intentional: Xcode deploys to the phone while Pult communicates locally with the TV.

## 7. Swift and SwiftUI ramp-up

A focused sequence is more useful than trying to read everything:

1. Work through [A Swift Tour](https://docs.swift.org/swift-book/documentation/the-swift-programming-language/guidedtour/) for syntax, optionals, structs, enums, closures, and protocols.
2. Use Apple's [Hello, SwiftUI](https://developer.apple.com/tutorials/develop-in-swift/hello-swiftui) tutorial to learn views, modifiers, state, and previews.
3. Follow the [SwiftUI Pathway](https://developer.apple.com/swiftui/get-started/) for layout, navigation, data flow, and accessibility.
4. Keep [The Swift Programming Language](https://www.swift.org/documentation/) as a reference rather than reading it cover to cover.
5. Learn this repository from the outside inward: `PultApp` -> `RootView` -> feature views -> `AppModel` -> service protocols -> `AndroidTVDriver`.

Good first exercises in this codebase:

- Change the welcome copy and inspect the preview.
- Add a remote button backed by an existing `RemoteCommand`.
- Add a fake failure state to `PreviewSupport`.
- Write a unit test for a new `AppModel` transition.
- Read `AndroidTVDiscoveryService` only after the SwiftUI flow feels familiar.
