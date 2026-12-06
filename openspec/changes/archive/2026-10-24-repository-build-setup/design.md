# Design: Phase 0 – Repository and build setup

## Context

This is the first change; there is no earlier phase. The README set only the direction (an Android gallery for local photos with an optional Nextcloud layer, "target the latest SDK", licence "TBD"), so this phase fixes the baseline the later phases build on: the architecture and module layout, the tooling, the SDK levels and the licence. The Android 15–17 platform review (TODO 0.5a) also ran in this phase; its findings (D39, D40) mostly become tasks of later phases. Some decisions here were written or revised later (D38 for the shared build image, D41 for SonarCloud, D28 after D61); their text is as it stands today.

## Decisions

### D1: Architecture pattern

**Gap:** Not specified

**Decision:** MVVM with unidirectional data flow. ViewModels expose `StateFlow<UiState>`; repositories are the single source of truth.

### D2: Dependency injection

**Gap:** Not specified

**Decision:** Hilt (incl. `HiltWorker` for WorkManager). Pure JVM modules use only `javax.inject` annotations; their Hilt bindings live in Android modules (D25).

### D3: Modularisation

**Gap:** Not specified

**Decision:** Multi-module Gradle build (`:app`, the core modules, the feature modules) with a version catalog and convention plugins in `build-logic/`. `:core:model`, `:core:common`, `:core:data` and `:core:nextcloud` are pure Kotlin/JVM modules (D25).

### D4: Navigation

**Gap:** Not specified

**Decision:** Navigation Compose with type-safe routes (kotlinx.serialization).

### D17: Testing stack

**Gap:** Not specified

**Decision:** JUnit 4, MockK, Turbine, kotlinx-coroutines-test, Robolectric (4.17 or later, the first release with SDK 37 support; needs JDK 21), in-memory Room, OkHttp MockWebServer, Compose UI tests. Behaviour Robolectric cannot reproduce (real MediaStore, Android Keystore, HEIC decoding, system dialogs, map rendering) is tested with instrumented tests (`src/androidTest`). CI runs only JVM tests (plain JUnit and Robolectric); instrumented tests run locally on an API 37 emulator or the Pixel 10a.

### D18: Code style / CI

**Gap:** Not specified

**Decision:** ktlint (configured via `.editorconfig`) and detekt; GitHub Actions runs build, unit tests and lint. detekt 2.0 (alpha) is used because detekt 1.23 relies on AGP APIs removed in AGP 9; revisit when detekt 2.0 is stable.

### D20: Tech stack

**Gap:** Listed as "planned"

**Decision:** Confirmed by the project owner: Kotlin, Jetpack Compose (Material 3 components) and Room as the local database.

### D21: Target device and SDK levels

**Gap:** "Target the latest SDK" only

**Decision:** Reference device is a **Pixel 10a on Android 17**. `minSdk`, `compileSdk` and `targetSdk` are all 37 (Android 17); older Android versions are not supported. The platform APIs the app needs are therefore always available, so there are no API-level branches. Manual testing and performance acceptance run on the Pixel 10a.

### D25: Android-independent core

**Gap:** Not specified

**Decision:** Business logic is kept free of Android so most tests run as plain JVM tests on CI. Repositories and all domain logic live in pure Kotlin/JVM modules (`:core:data`, `:core:nextcloud`, `:core:model`, `:core:common`). Android APIs (Room, MediaStore, EXIF, bitmaps, WorkManager, Keystore) sit behind interfaces (ports) declared in `:core:data` and implemented by thin adapter modules (`:core:database`, `:core:media`, `:core:platform`) that only map data. ViewModels use no types from the `android` packages: routes are passed through Hilt assisted injection, and system dialogs and rendered images cross the boundary as opaque handles (`PlatformConfirmation`, `PreviewImage`). The build enforces the split, because a JVM module cannot depend on an Android library.

### D26: Application ID / package name

**Gap:** Placeholder only (was O15)

**Decision:** `net.drehtuer.nextgallery` for the application ID and as package root; modules use `net.drehtuer.nextgallery.<module>` as namespace.

### D27: License

**Gap:** "TBD" (was O1)

**Decision:** GNU GPL v3. All dependencies must be GPL-3.0-compatible (Apache-2.0, MIT, BSD and LGPL are fine).

### D28: Distribution

**Gap:** Not specified (was O4)

**Decision:** Signed APKs are published on GitHub Releases (D61). If the app is distributed further, it will be through F-Droid, so the build stays free of proprietary dependencies; F-Droid metadata and reproducible-build tuning are deferred until then.

### D38: Build environment

**Gap:** Not specified

**Decision:** Builds run in the shared Android build image `ghcr.io/drehtuer/android` from BuildContainers (<https://github.com/drehtuer/BuildContainers>) (Ubuntu 26.04, OpenJDK 21, Android command-line tools, platforms 37.0–37.2, build-tools 36.0.0 and 37.0.0), as the user `builder`. The devcontainer uses it directly (`.devcontainer/devcontainer.json`), and every CI job that builds (ci.yml, release.yml, CodeQL and the dependency submission in security.yml) runs in it as a `container:` job pinned to the same digest, so local and CI builds match and a CI failure can be reproduced locally. Builds from the host go through `devcontainer exec`. The Gradle cache is the volume `nextgallery-gradle`, this repository's own. In 2026-11 it replaced the volume `gradle-cache` shared with the other Android repositories: Gradle's lock handoff does not cross containers, so parallel builds in two devcontainers blocked each other. Until 2026-11 the repository had its own Dockerfile (Temurin JDK 21), and CI built it on every run with `devcontainers/ci`. Instrumented tests run on the host (emulator or Pixel 10a), not in the container.

### D39: Local network access (Android 17)

**Gap:** Found in the platform review (TODO 0.5a)

**Decision:** Apps targeting API 37 cannot open TCP connections to local-network addresses without the runtime permission `ACCESS_LOCAL_NETWORK` (NEARBY_DEVICES group); blocked connections typically time out. Self-hosted servers on the LAN need it. The app declares the permission and requests it when the user starts the Nextcloud login, with a short explanation; if it is denied, connections to LAN addresses fail with a clear error instead of a timeout. How VPN/Tailscale addresses and the browser are treated is not documented and must be tested on the device (Phase 8).

### D40: Other platform findings for API 37

**Gap:** Found in the platform review (TODO 0.5a)

**Decision:** (1) Certificate Transparency is on by default; it is documented as skipped for custom trust anchors in the network security config, but not for a custom `X509TrustManager` – test that accepted self-signed certificates still work (Phase 8). (2) On large screens (sw ≥ 600dp) orientation and resizability restrictions are ignored, so the UI must not lock orientation and must work in landscape. (3) Android 17 enforces per-app memory limits based on device RAM; the editor's memory check (D30) must use the app's real limit, not only the system's free memory – verify on the Pixel 10a (Phase 7). (4) `MediaStore.getVersion()` is opaque and per-app; it is only compared for equality (already the plan). (5) Expedited/regular WorkManager quotas depend on the standby bucket, so the first index may be delayed; the indexing UI should show progress rather than assume an immediate start (not built yet: `IndexWorker` reports no progress, see STATUS.adoc). (6) Implicit URI grants for `ACTION_SEND` end with Android 18; share intents always set `FLAG_GRANT_READ_URI_PERMISSION` explicitly (already the plan). (7) Native libraries must be 16 KB page aligned; check in Phase 10. Sources: developer.android.com behaviour-change pages for Android 15, 16 and 17.

### D41: Code quality reports

**Gap:** Not specified

**Decision:** SonarCloud (project `drehtuer_NextGalleryApp`) shows code issues plus line and branch coverage. CI runs the scan on pull requests and on `main`, because SonarCloud's Automatic Analysis cannot import coverage; it must stay disabled in SonarCloud, or the CI scan fails. Coverage comes from JaCoCo (`./gradlew coverageReport`) and only reflects the JVM and Robolectric tests CI runs, so code covered only by instrumented tests (D17), e.g. `MediaStoreScanner`, shows as uncovered. No minimum coverage is enforced by the build.

### Feature modules stay independent

A feature module depends only on core modules; cross-feature navigation is wired in `:app`. The check sits in the feature convention plugin itself, which throws when a feature module declares a dependency on another feature module, rather than in a separate Gradle task or detekt rule. The rule is unit-tested in `FeatureDependencyRuleTest`.

### No placeholder tests

Instead of a placeholder test per module, `failOnNoDiscoveredTests` is disabled, so empty modules pass the test task. It stays disabled, because Hilt generates test sources even in test tasks that have no tests.

## Risks / Trade-offs

- detekt 2.0 is an alpha release, because detekt 1.23 does not work with AGP 9 (D18).
- SonarCloud coverage only counts the tests CI runs, so adapters covered only by instrumented tests show as uncovered (D41).
- Espresso is pinned to 3.7.0 for tests; the version pulled in by Compose UI test calls an API removed in SDK 37.
- The Gradle wrapper retries the distribution download 5 times, starting with a 5 s back-off (`gradle-wrapper.properties`): the download is redirected to GitHub's release storage, which answered with HTTP 504 for an hour on 2026-11-08 and failed the v0.1.1 release build three times. `./gradlew wrapper` resets these values; set them again after a wrapper update.
