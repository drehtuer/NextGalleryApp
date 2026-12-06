# Phase 0 – Repository and build setup

## Why

The project starts from an empty repository. Before any feature can be built, it needs a building, linting, CI-checked multi-module Gradle project with empty modules, and the ground rules every later phase relies on: the supported Android versions, the licence and the dependency rules.

## What Changes

- Gradle wrapper, settings, root build file and `gradle.properties`; a version catalog in `gradle/libs.versions.toml` with the libraries, test libraries and plugin aliases the plan needs.
- Convention plugins in `build-logic/convention` for the application, Android libraries, Compose, Hilt, Room, the pure JVM modules, tests, detekt and ktlint. Min, compile and target SDK 37 (Android 17), JVM toolchain 21.
- 16 module skeletons: `:app`, four pure JVM core modules, four Android core modules and seven feature modules, with namespace `net.drehtuer.nextgallery.<module>` and application ID `net.drehtuer.nextgallery`. The build fails if a feature module depends on another feature module.
- Static analysis: ktlint through `.editorconfig`, detekt 2.0 alpha, Android Lint with warnings as errors.
- A review of the Android 15–17 behaviour changes for apps targeting SDK 37, recorded as D39 and D40.
- CI in GitHub Actions: ktlint, detekt, lint, JVM and Robolectric tests, `assembleDebug`, reports on failure, Gradle wrapper validation.
- Repository hygiene: the GNU GPL v3 `LICENSE`, a licence check of every catalogued dependency, the "Building" section in the README and a pull request template.
- The decisions on architecture, dependency injection, modules, navigation, testing, code style, tech stack, SDK levels, the Android-independent core, package name, licence, distribution, build environment, the API 37 platform findings and code quality reports (D1–D4, D17, D18, D20, D21, D25–D28, D38–D41).

## Capabilities

### New Capabilities

- `platform-support`: the Android versions the app runs on, screen orientations and sizes, edge-to-edge drawing, 16 KB page alignment of native libraries and independence from Google Play services.
- `licensing`: the GPL-3.0 licence of the app and the licence rules for the libraries that ship in the APK, including the ban on proprietary libraries.

### Modified Capabilities

None.

## Impact

- New modules: `:app`; `:core:model`, `:core:common`, `:core:data`, `:core:nextcloud` (pure Kotlin/JVM); `:core:database`, `:core:media`, `:core:platform`, `:core:ui` (Android); `:feature:folders`, `:feature:timeline`, `:feature:map`, `:feature:viewer`, `:feature:editor`, `:feature:remote`, `:feature:settings`.
- New build code: `build-logic/convention`, `gradle/libs.versions.toml`, `config/detekt/detekt.yml`, `config/lint/lint.xml`, `.editorconfig`.
- CI: `.github/workflows/ci.yml`, built inside the devcontainer image (D38); later the shared build image `ghcr.io/drehtuer/android`.
- Repository: `LICENSE`, `.gitignore`, `.github/pull_request_template.md`, README "Building" section, ARCHITECTURE.adoc module list.
- No permissions, no data and no Room schema yet.
