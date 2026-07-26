# Architecture

## Data flow

```text
SwiftUI views
    |
    v
AppModel
    |-- TVDiscovering ----> AndroidTVDiscoveryService ----> Bonjour
    |-- TVDriving --------> AndroidTVDriver --------------> TV ports 6467/6466
    `-- TVStoring --------> TVDeviceStore ----------------> UserDefaults
```

`AppModel` owns the screen state and connection lifecycle. Views know about user intent and presentation, but not TLS, ports, Android key codes, or protocol messages.

## Protocol boundary

`TVDriving` is deliberately operating-system-neutral:

```swift
func connect(to device: TVDevice, pairingIfNeeded: Bool)
func submitPairingCode(_ code: String)
func send(_ command: RemoteCommand)
func disconnect()
```

The Android implementation maps `RemoteCommand` to Android key codes in one private switch. A future Roku, LG webOS, or Samsung Tizen driver can implement the same interface while reusing most app state and UI.

## Android TV implementation

The app uses the MIT-licensed [AndroidTVRemoteControl](https://github.com/odyshewroman/AndroidTVRemoteControl) Swift package at pinned revision `8ba2de44c410c37f631b60f269a7c57daf10b22b`.

Connection flow:

1. Browse `_androidtvremote2._tcp` with Bonjour.
2. Resolve the TV's local hostname.
3. Attempt the TLS remote connection on port 6466.
4. If the TV does not yet trust this client, start pairing on port 6467.
5. Ask the user for the TV's six-character code.
6. Complete the protocol's certificate/public-key proof.
7. Reconnect on port 6466 and send static key events.

The package is wrapped only by `AndroidTVDriver`. If it becomes unmaintained or incompatible, we can fork or replace it without changing feature views.

## Pairing identity

`pult-client.der` contains the public certificate and `pult-client.p12` contains the client identity required by the protocol library. They were generated specifically for this project and are bundled in the app.

This is protocol identity, not an internet secret: a public iOS app necessarily ships the material it uses to authenticate to a paired TV. The six-character code is the user-presence check that grants trust on the local TV. Pult does not log the pairing code.

Before a public release, review this identity strategy, the dependency's server-trust behavior, and the threat model. The current package accepts the TV's self-signed TLS certificate and verifies pairing using the protocol code and certificate keys.

## Persistence

V1 stores only the selected TV's display name and local host in `UserDefaults`. It stores no account, viewing history, analytics identifier, or remote command log.

## Known technical debt

- `NetServiceBrowser` is used to resolve Bonjour services into hostnames because the dependency accepts a host string rather than an `NWEndpoint`. A future dependency fork should accept `NWEndpoint` directly and move discovery fully onto Network framework APIs.
- The protocol is unofficial and can change with Android TV Remote Service updates.
- Connection callbacks are adapted from dispatch queues into the main-actor app model.
- Real-device integration tests cannot be fully automated without TV hardware.
