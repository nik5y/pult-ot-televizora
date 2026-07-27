# Pult Repository Guide

## What this project is

Pult is a local-first SwiftUI iPhone remote for Android and Google TV. The
initial target is the owner's TCL Android TV. The app discovers TVs over
Bonjour, pairs using the six-character code displayed by the TV, and sends
remote commands directly over the local network.

V1 deliberately has no account, cloud backend, analytics, ads, subscription,
ADB, or TV developer-mode requirement. Keep the core remote usable without
internet infrastructure.

The app targets iOS 17 and later. The development iPhone currently runs iOS
18.6.2 and is intentionally not being upgraded.

## Start here

Read these documents before substantial changes:

- `README.md` for scope and setup
- `docs/ARCHITECTURE.md` for data flow and protocol details
- `docs/PREREQUISITES.md` for the Mac, Xcode, iPhone, and TV setup
- `docs/TESTING.md` for physical-device validation
- `docs/PRODUCT_ROADMAP.md` for deliberate scope boundaries

The previous Node/ADB prototype and its Git history are archived outside this
repository at `/Users/nikitanikolajev/projects/archive/pult-ot-televizora-adb`.

## Architecture

The primary flow is:

```text
SwiftUI views
    -> AppModel
        -> TVDiscovering -> AndroidTVDiscoveryService -> Bonjour
        -> TVDriving     -> AndroidTVDriver           -> TV ports 6467/6466
        -> TVStoring     -> TVDeviceStore             -> UserDefaults
```

- `Pult/App/AppModel.swift` owns navigation state, discovery, connection,
  pairing, reconnection, persistence coordination, and user-facing errors.
- `Pult/Services/TVDriver.swift` defines protocol-neutral service boundaries.
- `Pult/Services/AndroidTVDriver.swift` is the only layer that should know
  Android key codes or the Android TV Remote Service v2 package API.
- `Pult/Services/AndroidTVDiscoveryService.swift` browses
  `_androidtvremote2._tcp` on the local Bonjour domain.
- `Pult/Features` contains presentation grouped by user flow.
- `Pult/Design` contains shared visual language and preview support.

Views should express user intent and presentation. Do not put TLS, Bonjour,
Android key mappings, persistence, or connection lifecycle logic into views.
New TV platforms should implement the existing service interfaces rather than
adding brand checks throughout the app.

## Android TV protocol

The project pins the MIT-licensed `AndroidTVRemoteControl` Swift package in
`project.yml`. Pairing uses port 6467 and normal remote traffic uses port 6466.
The app first attempts an existing trusted connection, then starts pairing when
needed.

`Pult/Resources/pult-client.der` and `pult-client.p12` are bundled protocol
identity files, not backend credentials. Do not delete, rename, regenerate, or
log their contents casually. Review the identity and TLS trust strategy before
any public release. Never log pairing codes.

The protocol is unofficial and real behavior can change with TV software
updates. Keep dependency-specific code behind `AndroidTVDriver`.

## Project generation and commands

`Pult.xcodeproj` is generated from `project.yml` with XcodeGen. Make durable
project-setting, package, target, and source changes in `project.yml`, then
regenerate. Avoid hand-editing `project.pbxproj`.

```bash
make doctor   # check the selected Xcode, Swift, and XcodeGen
make project  # regenerate Pult.xcodeproj from project.yml
make open     # regenerate and open the project
make test     # regenerate and run unit tests in the configured simulator
```

The first Xcode open resolves the pinned Swift package. Signing is local to the
developer: use automatic signing and a Personal Team for device testing. Do
not bake a personal development team into shared project configuration unless
that is an intentional repository decision.

## Testing expectations

Use unit tests for `AppModel`, storage, state transitions, and service fakes.
Use previews or Simulator for layout and non-network flows. Bonjour permission,
pairing, TLS, commands, reconnect behavior, haptics, and actual TV compatibility
must be verified on a physical iPhone and TV.

Before considering protocol or connection work complete:

1. Run available unit tests.
2. Test first discovery and Local Network permission on the iPhone.
3. Test fresh pairing and all visible remote commands on the TCL.
4. Force-quit and verify remembered reconnect.
5. Exercise TV-offline failure and recovery.
6. Check light/dark mode, larger text, and VoiceOver labels.

If full Xcode or the TV is unavailable, say exactly which checks were not run.
Do not present Simulator-only validation as proof that TV control works.

## Product and UI principles

- Keep interaction fast, minimal, modern, and consistent with native iOS.
- Preserve the local-only privacy promise and localhost-free architecture.
- Prefer clear recovery states over technical protocol errors.
- Keep remote controls accessible, well labeled, and comfortable one-handed.
- Do not add infrastructure, accounts, tracking, monetization, mirroring,
  input switching, or power-on claims to V1 without an explicit product change.
- Treat volume differences involving HDMI-CEC, receivers, or soundbars as
  capability/setup questions before changing key mappings.

The near-term goal is reliability on the existing TCL. Additional brands should
be expanded by operating system and capability-driven drivers, not by assuming
all TVs expose the same protocol.

## Working safely

- Preserve uncommitted user changes and inspect the worktree before editing.
- Keep commits short and lowercase.
- Prefer focused changes with tests over broad rewrites.
- Update relevant documentation when architecture, setup, scope, or known
  hardware behavior changes.
- Keep the deployment target at iOS 17 unless a product decision changes it.
- Do not modify the archived ADB repository unless explicitly requested.
