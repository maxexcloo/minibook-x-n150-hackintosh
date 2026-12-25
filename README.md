# MiniBook X N150 Hackintosh

OpenCore EFI for the CHUWI MiniBook X N150 (Intel Twin Lake, iGPU `8086:46D4`)
running macOS Tahoe 26.7.3 with SMBIOS `MacBookPro16,2`.

## Status

| Feature     | State                                                                                                                   |
| ----------- | ----------------------------------------------------------------------------------------------------------------------- |
| Graphics    | Metal acceleration via [WhateverXe](https://github.com/b00t0x/WhateverXe)                                               |
| Display     | 1920×1200 at 90 Hz, rotated in OpenCore and macOS, brightness slider and keys                                           |
| Touchscreen | Goodix `GDIX1002` via VoodooI2C and patched VoodooI2CGoodix (GPIO interrupts)                                           |
| Keyboard    | VoodooPS2                                                                                                               |
| Touchpad    | VoodooI2CHID (GPIO interrupts)                                                                                          |
| Wi-Fi       | Native Wi-Fi menu, AirDrop and Continuity via [ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm) (AX101) |
| Bluetooth   | IntelBluetoothFirmware with BTLEAdvFixup; idle-suspends via BTIdle                                                      |
| Audio       | Speakers and microphone via [SimpleHDA](https://github.com/laobamac/SimpleHDA) generic backend (`-shdavd`)              |
| Sleep       | Working, including lid sleep; the panel briefly flashes green on wake                                                   |

## Usage

1. Generate a `MacBookPro16,2` serial, MLB and UUID with
   [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS), and set `ROM` to the
   Wi-Fi MAC address. They are blank in `PlatformInfo > Generic`.
2. Copy `EFI` to the internal EFI partition; `LauncherOption` `Full` registers
   OpenCore as the first firmware boot entry. For a USB stick, set it to
   `Disabled` and boot with F7.
   The boot picker is hidden; hold Option or Esc at power-on to show it.
   It also lists macOS installer USB drives (`ScanPolicy` allows USB and HFS+).
3. Install the [WhateverXe Graphics](https://github.com/b00t0x/WhateverXe-Graphics)
   package once macOS boots.
4. Optional, for a smoother interface on this GPU:
   `defaults write com.apple.universalaccess reduceTransparency -bool true` and
   `defaults write com.apple.universalaccess reduceMotion -bool true`, then log
   out and back in.

### Display, Power & ACPI

- `-wex-dsi-adopt` lets WhateverXe take over the MIPI DSI panel lit by firmware.
- iGPU property `xelp-dsi-refresh` sets the refresh rate (`5A000000` = 90 Hz,
  the panel maximum). Remove it for the firmware default.
- Choose **Rotation** in System Settings → Displays; it persists.
- `-wex-dsi-power-test` enables the DSI sleep/wake path; without it wake hangs.
- `cstates=0x1ff` enables the deeper XCPM idle states: cores reach C7 and the
  package C2/C3 (C6 with Bluetooth off). Without it package residency is 0%.
- `SSDT-BRTKEYS` with the `_Q05`/`_Q06` renames sends the EC brightness keys to
  VoodooPS2.
- `SSDT-LID` with the `_LID` rename reads the lid bit directly; the stock
  method fails in macOS's ACPI interpreter, so closing the lid did nothing.
- `SSDT-GPRW` with the `GPRW` rename drops wake on GPE 0x6D, which woke the
  machine seconds after it slept (not yet confirmed over a long sleep).

## Patches

The custom kexts are built from these patches:

- `patches/WhateverXe`: WhateverXe 0.9.0 with the Rotation menu for DSI panels,
  `xelp-dsi-refresh`, the Display13 wake-gate fix from
  [#252](https://github.com/b00t0x/WhateverXe/issues/252), a retried gate on DSI
  resume, and the panel left lit across restart (firmware re-powering a parked
  panel garbles the next boot). Source:
  https://github.com/maxexcloo/WhateverXe/tree/local-n150
- `patches/VoodooI2CGoodix`: VoodooI2CGoodix on Tahoe without IOGraphics, with a
  polling fallback when no interrupt is available.
- VoodooI2C, VoodooI2CHID and VoodooI2CGoodix are built together from
  [VoodooI2C](https://github.com/VoodooI2C/VoodooI2C) master `2134ba8`; mixing
  the 2.9.1 release with a satellite built from other headers passes touch
  events with the wrong layout and panics.
- `patches/BTIdle`: [BTIdle](https://github.com/keenerdavid18/hackintosh-power-tools/tree/main/macos/btidle)
  retargeted to the AX101 Bluetooth controller (`8087:0026`). With it, and with
  the IntelBluetoothFirmware "on" power state patched to require only
  `kIOPMLowPower` (the binary edit its README describes), the controller
  idle-suspends and the package reaches C6 with Bluetooth on: about 2.6 W idle
  instead of 3.15 W
  ([IntelBluetoothFirmware#516](https://github.com/OpenIntelWireless/IntelBluetoothFirmware/issues/516)).

Upstream submission: https://github.com/b00t0x/WhateverXe/issues/371

## Licence

OpenCore, kexts and patches retain their upstream licences.
