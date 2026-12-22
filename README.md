# MiniBook X N150 Hackintosh

OpenCore EFI for the CHUWI MiniBook X N150 (Intel Twin Lake, iGPU `8086:46D4`)
running macOS Tahoe 26.7.3 with SMBIOS `MacBookPro16,2`.

## Status

| Feature | State |
| --- | --- |
| Graphics | Metal acceleration via [WhateverXe](https://github.com/b00t0x/WhateverXe) |
| Display | 1920×1200 at 90 Hz, rotated in OpenCore and macOS, brightness |
| Touchscreen | Goodix `GDIX1002`, patched VoodooI2CGoodix |
| Keyboard & Touchpad | VoodooPS2 |
| Wi-Fi | Native Wi-Fi menu, AirDrop and Continuity via [ForbiddenItlwm](https://github.com/retropineaple/ForbiddenItlwm) (AX101) |
| Bluetooth | IntelBluetoothFirmware with BTLEAdvFixup |
| Audio | Speakers and microphone via [SimpleHDA](https://github.com/laobamac/SimpleHDA) generic backend (`-shdavd`) |
| Sleep | Not working: WindowServer hangs after wake on the DSI panel; keep sleep disabled |

## Usage

1. Generate a `MacBookPro16,2` serial, MLB and UUID with
   [GenSMBIOS](https://github.com/corpnewt/GenSMBIOS), and set `ROM` to the
   Wi-Fi MAC address. They are blank in `PlatformInfo > Generic`.
2. Copy `EFI` to the internal EFI partition; `LauncherOption` `Full` registers
   OpenCore as the first firmware boot entry. For a USB stick, set it to
   `Disabled` and boot with F7.
3. Install the [WhateverXe Graphics](https://github.com/b00t0x/WhateverXe-Graphics)
   package once macOS boots.
4. Disable sleep: `sudo pmset -a sleep 0 disablesleep 1`.

### Display Settings

- `-wex-dsi-adopt` lets WhateverXe take over the MIPI DSI panel lit by firmware.
- iGPU property `xelp-dsi-refresh` sets the refresh rate (`5A000000` = 90 Hz,
  the panel maximum). Remove it for the firmware default.
- Choose **Rotation** in System Settings → Displays; it persists.

## Patches

The custom kexts are built from these patches:

- `patches/WhateverXe`: WhateverXe 0.9.0 with the Rotation menu for DSI panels,
  `xelp-dsi-refresh`, and the Display13 wake-gate fix from
  [#252](https://github.com/b00t0x/WhateverXe/issues/252). Source:
  https://github.com/maxexcloo/WhateverXe/tree/local-n150
- `patches/VoodooI2CGoodix`: VoodooI2CGoodix on Tahoe without IOGraphics, with a
  polling fallback for `-vi2c-force-polling` and room for the larger macOS 26
  `IOHIDEventService`.

Upstream submission: https://github.com/b00t0x/WhateverXe/issues/371

## Licence

OpenCore, kexts and patches retain their upstream licences.
