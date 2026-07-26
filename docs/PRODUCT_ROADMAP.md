# Product roadmap

## V1: prove the remote

The goal is a reliable, elegant TCL Android TV remote:

- Discovery and manual connection
- Pairing
- Navigation and media controls
- Volume and mute
- Remembered reconnect
- Clear local-only privacy positioning

Do not add subscriptions or advertising before retention and reliability are understood. Both would weaken a strong first-run promise without improving the remote itself.

## V1.1: quality

- Text entry when the TV requests a keyboard
- Better connection diagnostics
- Capability-driven button visibility
- App Shortcuts and configurable Action Button commands
- Widgets for a few safe commands
- Accessibility and localization pass
- Opt-in, user-exported diagnostic bundle with no backend

## V1.5: more TV operating systems

Add drivers by TV operating system, not by logo:

- Roku through External Control Protocol
- LG webOS through its paired WebSocket API
- Samsung Tizen through its token-based WebSocket interface

Each driver should declare capabilities so the shared UI can hide unsupported controls. Fire TV is a separate investigation rather than an assumption that all Android-derived TVs behave alike.

## V2: casting and mirroring

Media casting and full screen mirroring are different products:

- Casting hands a media URL or app session to a receiver and is the easier path.
- Mirroring captures the phone screen, encodes it continuously, transports it, and needs a compatible receiver. It introduces latency, battery, audio, DRM, and App Review concerns.

Treat this as a separate technical spike after the remote has stable usage.

## Monetization principles

Potential later models:

- One-time paid unlock for premium convenience features
- Subscription only if there is recurring value such as multi-device automation, rich customization, or continued platform support
- Advertising only if it can be kept completely away from the remote interaction and does not require invasive tracking

The core remote should remain instant. Avoid interstitial ads, delayed button presses, forced accounts, or network dependency for local commands.
