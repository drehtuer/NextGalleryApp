# Tasks

All entries named below are in the list "To verify on the device" of `docs/STATUS.adoc`.

## 1. Nextcloud client on the device (TODO 8.3)

- [ ] 1.1 On-device check: LAN IP, `.local` name, VPN/Tailscale address, login page in the default browser (D39, D54).
  * Note: Open: needs a server and the device. Also check how a blocked connection actually fails; the mapping turns any network failure on a local address without the permission into the clear error.
  * STATUS.adoc entry: "Nextcloud, needs a real server: login with a return to the app after it was killed meanwhile (D54), behind a reverse proxy or on a custom port (a server reporting another address is refused); LAN IP, `.local` and VPN/Tailscale addresses, and how a blocked connection fails without `ACCESS_LOCAL_NETWORK` (D39)."
- [ ] 1.2 On-device check that an accepted self-signed certificate still works with Certificate Transparency on by default (D40).
  * Note: Open: needs a server and the device. Also check there that a rejected certificate reaches the dialog (`UntrustedCertificateException` as cause under Conscrypt; if the cause were lost, the connection still fails, with a network error instead of the dialog).
  * STATUS.adoc entry: "Nextcloud, needs a real server: an accepted self-signed certificate with Certificate Transparency on (D40); ...", which also lists move, conflict, replace and undo, trash-bin restore, read-only shares and logout on a real server.

## 2. Accessibility on the device (TODO 10.2)

- [ ] 2.1 TalkBack traversal of grids and viewer.
  * Note: The content descriptions are done and tested; the traversal needs TalkBack on a device. Not reachable without sight: the map's markers and the crop handles, see ARCHITECTURE.adoc §11.1.
  * STATUS.adoc entry: "Phase 10: TalkBack traversal; ...".
- [ ] 2.2 Accessibility Scanner pass.
  * Note: The Compose UI tests asserting semantics on key screens are done; the scanner needs a device.
  * STATUS.adoc entry: "Phase 10: ... Accessibility Scanner; ...".

## 3. Release build on the device (TODO 10.4)

- [ ] 3.1 Run instrumented smoke tests on `release`-like `benchmark` build type: the open part, which needs a server, arguments or a restart.
  * Note: The build and the rules are done, `:app:assembleRelease` runs in CI, and the classes and members the rules are for were checked in the DEX file. On the Pixel 10a, `benchmarkRelease` indexed 50 000 images and ran the benchmarks, and the folder grid, viewer, timeline, editor (crop, scale, draw), map with its cluster sheet and place names, Settings, Appearance, About and the Nextcloud screens opened without errors (2026-11-20). Signing in, the remote viewer and the upload hand-off still need a server.
  * STATUS.adoc entries: "Release build, because R8 can break these with no build error ..." (every screen with arguments; the index survives a restart; `IndexWorker` and `UploadStateSyncWorker` run) and "Release build: sign in, close the app, still signed in, then log out; ..." (server browsing, previews, moving with a CA and a self-signed certificate, map, place names, licence list, edit and save, share, upload hand-off, very large share). ARCHITECTURE.adoc §3.1 explains why each needs the release build.

## 4. Final checks (TODO 10.5)

- [ ] 4.1 Full manual pass on the reference Pixel 10a (Android 17).
  * Note: The instrumented suite (38 tests in 12 APKs) is green on the Pixel 10a (2026-11-20); the manual pass is open.
  * STATUS.adoc: the whole list "To verify on the device", in particular the entry "Phase 10: ... the full manual pass".
- [ ] 4.2 Instrumented suite green on a local API 37 emulator.
  * Note: The emulator run is open.
  * STATUS.adoc: the Phase 10 row of the phase table ("Open: ... the emulator run").

## 5. Added folders and virtual folders (D55)

- [ ] 5.1 Checks on the device, see STATUS.adoc. Folder picker: check which folders Android really refuses (volume roots, the Download folder itself, `Android/data`, `Android/obb`; D55 says this from memory); an SD card folder and a subfolder of Download can be added and show images.
  * STATUS.adoc entry: "Folder picker: ...".
- [ ] 5.2 Paths in the query work on the real MediaStore with a folder name containing an underscore or a percent sign.
  * Note: Plain paths pass in `MediaStoreScannerTest` on the phone.
  * STATUS.adoc entry: "Paths in the query work on the real MediaStore ...".
- [ ] 5.3 Removing a folder takes its images out of all tabs and touches no file; adding it again brings them back, and it comes back in the virtual folders it was in.
  * STATUS.adoc entry: "Removing a folder ...".
- [ ] 5.4 Updating over an earlier build: the app starts with no folders and an empty timeline and map.
  * STATUS.adoc entry: "Updating over an earlier build ...".
- [ ] 5.5 Virtual folder details: images in date order across the member folders; the viewer swipes through all of them; Select All selects all of them; the overview greys out images of other folders; deleting all members' images hides it in the list but not in Settings; the stacked-folder icon looks right.
  * STATUS.adoc entry: "Virtual folder details: ...".
- [ ] 5.6 Virtual folder editor: the keyboard does not cover the name field; a folder with a `.nomedia` file shows no images when added.
  * STATUS.adoc entry: "About: the source link opens the browser. Virtual folder editor: ...".

## 6. Delete confirmation without trash bin (D56)

- [ ] 6.1 Checks on the device, see STATUS.adoc: with a real server, delete with the trash bin on (no dialog, Undo restores) and off (the "Delete permanently?" dialog, Cancel keeps the images, Delete removes them, no Undo).
  * STATUS.adoc entry: "Nextcloud, needs a real server: an accepted self-signed certificate ... delete with the trash bin on ... and off ... (D56)".

## 7. Photos opened from camera apps (D65)

- [ ] 7.1 Check on the device, see STATUS.adoc: tapping the last photo in a camera app that asks Android for a gallery offers NextGallery and opens the photo.
  * STATUS.adoc entry: "Tapping the last photo in a camera app ...".
