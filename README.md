# TCL TV Local Web Remote

This is a small local web app for controlling a TCL Android/Google TV from a MacBook over `adb` on the same Wi-Fi network.

## What it does

- Runs a local backend on `127.0.0.1`
- Serves a browser-based remote UI
- Sends a fixed set of navigation and volume commands to the TV via `adb`
- Attempts one reconnect before failing an action
- Surfaces setup and connection state in the UI

## Requirements

- macOS with Node.js 22.18+ or 23+
- Android platform tools installed so `adb` is available in your shell
- TCL Android/Google TV on the same network
- Developer Options and wireless debugging enabled on the TV

## Setup

1. Run `npm install` to install the TypeScript tooling used by the project.
2. Copy `.env.example` to `.env` and set your TV address.
3. Install Android platform tools if `adb` is not installed yet.
4. Pair or connect your MacBook to the TV with `adb`.

Typical commands:

```bash
adb pair TV_IP:PAIRING_PORT
adb connect TV_IP:DEBUG_PORT
adb devices
```

Notes:

- Some TVs use a random wireless debugging port rather than `5555`.
- `TV_PORT` should match the port you use with `adb connect`.
- This app does not automate pairing because the pairing flow varies by TV software version.

## Run

```bash
npm start
```

Then open [http://127.0.0.1:4312](http://127.0.0.1:4312) unless you changed `APP_PORT`.

## Test

```bash
npm test
```

## Typecheck

```bash
npm run typecheck
```

## Supported actions

- `up`
- `down`
- `left`
- `right`
- `enter`
- `back`
- `home`
- `volume_up`
- `volume_down`
- `mute`

## Limitations

- Power and input switching are intentionally out of scope in v1.
- Volume behavior can vary if the TV is routing audio through HDMI-CEC or Bluetooth.
- Text entry is not included yet.
