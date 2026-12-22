# AGENTS.md

## Invariants

- Keep `PlatformInfo > Generic` serial, MLB, UUID and ROM blank; never commit real values.
- `EFI` mirrors the working USB stick; update both together.
- Regenerate `patches/` from the source branches with `git format-patch`; strip author email addresses.

## Verification

- `plutil -lint EFI/OC/config.plist`
- `gitleaks dir . --redact`
