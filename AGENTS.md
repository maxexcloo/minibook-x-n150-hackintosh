# AGENTS.md

## Invariants

- Keep `PlatformInfo > Generic` serial, MLB, UUID and ROM blank; never commit real values.
- `EFI` mirrors the internal EFI partition (`LauncherOption` `Full`); the USB stick copy keeps `Disabled`.
- Regenerate `patches/` from the source branches with `git format-patch`; strip author email addresses.

## Verification

- `mise run check` (runs `arbitre`, `oxfmt`, `mise fmt`, whitespace, `EFI/OC/config.plist` plist & blank SMBIOS check, and `gitleaks dir . --redact`)
- `plutil -lint EFI/OC/config.plist`
