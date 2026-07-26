# Real-device testing

The target TCL has already passed the most important compatibility check: the official Google TV iPhone app discovers, pairs with, and controls it. Pult now needs to prove its own discovery and protocol integration.

## First run

1. Complete [Prerequisites](PREREQUISITES.md).
2. Keep the TV awake on its home screen.
3. Run Pult on the physical iPhone.
4. Complete the welcome guide and tap **Find my TV**.
5. Allow Local Network access.
6. Select the TCL TV.
7. Wait for the six-character code on the TV.
8. Enter the code and tap **Pair TV**.
9. Test every visible control.

Expected result:

- The app reaches the remote screen.
- D-pad and OK navigate the TV.
- Back, Home, and Play/Pause invoke the matching Android keys.
- Volume Up, Volume Down, and Mute affect the active audio route.
- Closing and reopening the app reconnects without another code.

## Command matrix

Record actual TCL behavior here during the first session:

| Command | Expected | TCL result |
| --- | --- | --- |
| Up / Down / Left / Right | Move focus | Not tested |
| OK | Select focused item | Not tested |
| Back | Go back | Not tested |
| Home | Open TV home | Not tested |
| Play/Pause | Toggle active media | Not tested |
| Volume Up / Down | Change volume | Not tested |
| Mute | Toggle mute | Not tested |

Volume can be influenced by HDMI-CEC, a soundbar, receiver, or fixed digital output. Treat mismatches as a capability/setup issue before changing the protocol mapping.

## Discovery diagnostics

From the Mac on the same network:

```bash
dns-sd -B _androidtvremote2._tcp local.
```

The TCL should appear as a Bonjour service. Press Control-C to stop browsing.

If automatic discovery fails but the Google TV app still works:

1. Check **Settings > Privacy & Security > Local Network > Pult** on the iPhone.
2. Turn off iPhone VPN software temporarily.
3. Confirm neither device is on guest Wi-Fi.
4. Use **Enter address manually** with the TV's IP address.
5. Delete and reinstall Pult to reset its local-network prompt during development.

Apple notes that the Simulator does not reproduce local-network privacy behavior, so permission testing must happen on a physical device.

## Pairing diagnostics

- A code never appears: reboot the TV, verify the official Google TV remote still pairs, then retry Pult.
- The code is rejected: choose **Start pairing again** and enter the newly displayed code; old codes expire.
- The TV is reachable but Pult loops back to setup: capture the Xcode console and the exact screen state before retrying.
- Reinstalling the app clears the remembered TV. The bundled protocol identity stays the same in this development build, but rediscovery may still be required.

## Regression pass

Before merging protocol or state changes:

1. Run the unit tests.
2. Test a fresh install and accept Local Network access.
3. Test a first pairing.
4. Force-quit and reopen to test remembered reconnect.
5. Turn TV Wi-Fi off, send a command, and verify the app shows a recoverable error.
6. Restore TV Wi-Fi and use **Reconnect**.
7. Deny Local Network access and verify the setup screen points to Settings.
8. Check light mode, dark mode, larger text, and VoiceOver labels.

## Current limitations

- No power-on guarantee from deep standby
- No input switching
- No text or voice entry
- No screen mirroring
- No background remote session when iOS suspends the app
- Android/Google TV Remote Service v2 only
