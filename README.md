# Pult

Pult is a local-first iPhone remote for Android and Google TV. It discovers a TV on the home network, pairs with the six-character code shown on screen, and sends remote-control commands directly from the phone.

There is no account, cloud backend, analytics SDK, advertising SDK, or developer mode requirement.

## MVP

- Native SwiftUI app for iOS 17 and later
- Three-step welcome and setup guide
- Bonjour discovery with manual IP/hostname fallback
- Android TV Remote Service v2 pairing
- D-pad, OK, Back, Home, Play/Pause, volume, and mute
- Remembered TV and foreground reconnect
- Local-only operation

The Google TV iPhone app has already been verified against the target TCL Android TV, which confirms that the TV-side protocol is available.

## Start here

1. Read [Prerequisites](docs/PREREQUISITES.md).
2. Install a compatible full version of Xcode.
3. Run `make project`.
4. Open `Pult.xcodeproj`.
5. Choose your signing team and run on the connected iPhone.
6. Follow [Real-device testing](docs/TESTING.md) for the first TV pairing.

The checked-in `Pult.xcodeproj` is generated from `project.yml`. Change project settings in `project.yml`, then regenerate with `make project`.

## Architecture

SwiftUI views talk to `AppModel`, which coordinates discovery, persistence, and a protocol-neutral `TVDriving` interface. `AndroidTVDriver` is the first implementation and wraps the open-source Android TV Remote Protocol v2 package.

See [Architecture](docs/ARCHITECTURE.md) and [Product roadmap](docs/PRODUCT_ROADMAP.md) for the extension strategy.

## Scope

Power-on, TV inputs, keyboard entry, voice, screen mirroring, other TV operating systems, subscriptions, and ads are intentionally outside V1. They should be added only after the core TCL experience is reliable.

The previous Node/ADB experiment, including its Git history, is archived locally at:

`/Users/nikitanikolajev/projects/archive/pult-ot-televizora-adb`
