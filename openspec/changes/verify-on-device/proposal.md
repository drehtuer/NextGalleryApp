# Checks on the device

## Why

Several finished features have only been checked by JVM, Robolectric and instrumented tests, because the rest needs the Pixel 10a (or an API 37 emulator), a real Nextcloud server or TalkBack. TODO items 8.3, 10.2, 10.4 and 10.5 and the sections on added folders (D55) and the delete confirmation (D56) stay open until these checks are done. This change collects them; `docs/STATUS.adoc` keeps the detailed list "To verify on the device", which each task points to.

## What Changes

- Nextcloud on the device with a real server: local network, `.local` and VPN addresses, the login page in the default browser, and how a blocked connection fails (D39, D54); an accepted self-signed certificate with Certificate Transparency on, and the dialog for a rejected one (D40).
- Accessibility on the device: TalkBack traversal of the grids and the viewer; an Accessibility Scanner pass.
- Release build on the device: the R8 checks that need a server, route arguments or a restart.
- Final checks: the full manual pass on the Pixel 10a (Android 17) and the instrumented suite on a local API 37 emulator.
- Added folders and virtual folders (D55): what Android's folder picker refuses, paths with special characters, removing and adding a folder, updating from an earlier build, virtual folder details.
- Delete on the server without a trash bin (D56): the "Delete permanently?" dialog and the delete with the trash bin on.
- Fixes for anything the checks find are made in their own changes; this change only records the checks and their results.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- No code change planned. Needs the Pixel 10a, an API 37 emulator, the owner's Nextcloud server (with and without trash bin, with a self-signed certificate, on the local network and over VPN), the Nextcloud app, TalkBack and Accessibility Scanner.
- `docs/STATUS.adoc`: entries of "To verify on the device" are ticked as they are done, and the Phase 8, Phase 10, D55 and D56 rows are updated.
