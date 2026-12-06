# Tasks

## 1. Performance (TODO 10.1)

- [x] 1.1 Baseline Profile generator (`androidx.baselineprofile` plugin) for `:app`; commit `baseline-prof.txt`. Verify startup improvement.
  * Note: Generated on the Pixel 10a and committed. Cold start is 188 ms with it and 187 ms without, so there is no measurable gain at this size (D63).
- [x] 1.2 Profile indexing on 50k images (time, memory); tune batch size, Room transactions. Record results in DESIGN_DECISIONS.adoc.
  * Note: D63: the folder pass takes under 31 s; the location pass was the slow part (over 5 minutes) and now reads four files at once, 77 s in all. Batch size and transactions stay as they are.
- [x] 1.3 StrictMode in debug builds; fix disk/network on main thread.
  * Note: The log on the Pixel 10a showed that opening a folder built the Nextcloud HTTP clients on the main thread through the upload badges (over 300 ms, also when signed out). They are now built on the first request. What is left: osmdroid's setup, DataStore checking for its file, and a stream Telephoto leaves open (ARCHITECTURE.adoc §12).
  * Open part moved to the change fast-scroll-performance: the `:benchmark` module task (cold start, folder grid scroll, timeline fast-scroll, viewer swipe against the D24 targets), which stays open because timeline fast-scroll misses D24.

## 2. Accessibility (TODO 10.2)

- [x] 2.1 Content descriptions for thumbnails (date/name), badges, actions.
  * Note: The descriptions are done and tested; the traversal needs TalkBack on a device. Not reachable without sight: the map's markers and the crop handles, see ARCHITECTURE.adoc §11.1.
  * Open part moved to the change verify-on-device: TalkBack traversal of grids and viewer.
- [x] 2.2 Touch targets ≥ 48 dp, contrast check, font scaling 200 %; scrollbar operable via accessibility actions.
  * Note: Touch targets, the contrast of the text roles (WCAG AA in all accents and modes) and both scrollbars are done and tested. At 200 % on the Pixel 10a the "Nextcloud" tab label broke over two lines, now fixed; the timeline rail's labels cover more of the headers, as it floats over the grid by design.
- [x] 2.3 Compose UI tests asserting semantics on key screens.
  * Note: The tests are done; the scanner needs a device.
  * Open part moved to the change verify-on-device: Accessibility Scanner pass.

## 3. Strings (TODO 10.3)

- [x] 3.1 All user strings in `strings.xml` (lint `HardcodedText` as error); plurals for counts.
  * Note: The lint check only sees XML. A search of the Kotlin sources found no user text and no count built by hand. The numbers left in plain strings are units and "x of y".
- [x] 3.2 English only (D34); no translations or per-app language support in v1.

## 4. Release build (TODO 10.4)

- [x] 4.1 R8 full mode, `isMinifyEnabled`/`isShrinkResources`; keep rules for kotlinx.serialization routes, Tink, osmdroid, Room. Run instrumented smoke tests on `release`-like `benchmark` build type.
  * Note: The build and the rules are done, `:app:assembleRelease` runs in CI, and the classes and members the rules are for were checked in the DEX file. On the Pixel 10a, `benchmarkRelease` indexed 50 000 images and ran the benchmarks, and the folder grid, viewer, timeline, editor (crop, scale, draw), map with its cluster sheet and place names, Settings, Appearance, About and the Nextcloud screens opened without errors (2026-11-20). Signing in, the remote viewer and the upload hand-off still need a server.
  * Open part moved to the change verify-on-device: the release-build checks that need a server, arguments or a restart.
- [x] 4.2 Check that all native libraries in the APK are 16 KB page aligned (D40).
  * Note: `zipalign -c -P 16` passes for all 8 libraries; they are stored uncompressed and all their LOAD segments have `p_align` 0x4000.
- [x] 4.3 Verify the dependency tree has no proprietary dependencies (GMS/Firebase) and only GPL-3.0-compatible licenses.
  * Note: Of the 150 shipped libraries, 149 are Apache-2.0 and one BSD-3-Clause, according to their POM files. The build now fails on a proprietary group or on any other licence.
- [x] 4.4 Release signing with a local keystore via `keystore.properties` (never committed); `signingConfigs.release`.
  * Note: Set up: without the file the release build is unsigned. The wiring was checked with a file naming a missing keystore, which the signing step refuses. Signed releases are built by `release.yml` with the keystore of the `release` environment (D61); 0.1.1 is the first.
- [x] 4.5 Versioning scheme (`versionCode` from tag), CHANGELOG.
  * Note: `v1.2.3` gives version 1.2.3 and code 1002003. CHANGELOG.adoc is in `docs/`, as all documentation is. Tags so far: `v0.1.0` (never released) and `v0.1.1`.
- [x] 4.6 GitHub Actions `release.yml` building signed artifacts on tag (D61).
  * Note: Signed with the key from the `release` environment; draft first, published last, because releases are immutable. APKs are named `NextGallery-<version>.apk` and `NextGallery-debug-<version>-<timestamp>.apk`.
- [x] 4.7 Security checks: Dependabot (D59), CodeQL, dependency review and OpenSSF Scorecard (D60), SECURITY.md with private vulnerability reporting, status badges in the README.
- [x] 4.8 Documentation site: `pages.yml` publishes `README.adoc` and `docs/` to GitHub Pages when a release is published (D58).
  * Note: First deployed with 0.1.1 (2026-11-08), then built with Jekyll from Markdown.
  * The deferred item (reproducible build settings, Fastlane metadata, F-Droid submission; D28) is in the change fdroid-distribution, and the item "Documentation in AsciiDoc, site built with Antora (D58)" is the change asciidoc-documentation.

## 5. Final checks (TODO 10.5)

- [x] 5.1 Instrumented suite green on the Pixel 10a. TODO item: Full manual pass on the reference Pixel 10a (Android 17); instrumented suite green on a local API 37 emulator and on the Pixel 10a.
  * Note: The suite (38 tests in 12 APKs) is green on the Pixel 10a (2026-11-20); the emulator run and the manual pass are open.
  * Open part moved to the change verify-on-device: the full manual pass and the run on a local API 37 emulator.
- [x] 5.2 Third-party license screen (`:feature:settings` About) generated from dependencies.
  * Note: The AboutLibraries Gradle plugin writes the list during the build; only its data ships, not its library. GeoNames and OpenStreetMap stay as entries by hand. The screen shows the licence names, not their full texts, which the owner decided is enough (D57).
- [x] 5.3 Privacy: confirm no analytics/tracking, network only to user's Nextcloud and OSM tiles.
  * Note: Confirmed by reading the code and the APK; all entry points are listed in ARCHITECTURE.adoc §11. The two links that open a browser are what the user tapped. Not watched on the wire.

## 6. Update docs (TODO 10.6)

- [x] 6.1 README (status, building, installing the release build), ARCHITECTURE.adoc final state, DESIGN_DECISIONS.adoc resolved questions.

## Definition of done

Signed, minified release build passes benchmarks and accessibility checks, contains no proprietary dependencies and installs on the Pixel 10a.
