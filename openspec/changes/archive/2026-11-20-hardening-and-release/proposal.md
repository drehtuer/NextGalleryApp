# Phase 10 – Hardening & release

## Why

Phase 10's goal is a fast, accessible release build for local installation; F-Droid distribution is deferred (D28). After phases 1–9 the app had all its features, but no measured performance, no checked accessibility, no signed or versioned release and no published documentation.

## What Changes

- Measure the app on the Pixel 10a against the D24 targets with Macrobenchmark (cold start, folder grid scroll, timeline fast-scroll, viewer swipe) and record the results (D63); commit a Baseline Profile; profile and speed up indexing of 50 000 images; turn on StrictMode in debug builds and fix what it reports.
- The grid no longer follows a fast scrollbar thumb: it waits while the thumb moves fast and jumps once it slows, rests or is released, while the date labels follow the thumb (D63).
- Accessibility: content descriptions for thumbnails, badges and actions; 48 dp touch targets; text contrast checked in all accents and modes; font scaling at 200 %; scrollbars operable with accessibility actions; semantics tests on key screens.
- All user strings in resources with plurals for counts; English only (D34).
- Release build: R8 full mode with resource shrinking and keep rules; 16 KB alignment of native libraries checked (D40); no proprietary dependencies and only allowed licences, enforced by the build; release signing from a local `keystore.properties`; version name and code from the Git tag; CHANGELOG.
- `release.yml` builds, signs and publishes a GitHub release for each tag `vMAJOR.MINOR.PATCH` (D61); 0.1.1 is the first published release.
- Security checks: Dependabot, CodeQL, dependency review, OpenSSF Scorecard, SECURITY.md with private vulnerability reporting and status badges (D59, D60; decided in the change security-findings).
- A documentation site: `pages.yml` builds `README.md` and `docs/` with Jekyll and publishes them to GitHub Pages when a release is published (D58, first form).
- Privacy confirmed: no analytics or tracking; network traffic only to the user's Nextcloud server and the map tile server.
- Not in this change: task 10.0 (applied design, change apply-design), the AsciiDoc conversion (change asciidoc-documentation), the open timeline fast-scroll and folder scrollbar measurements (change fast-scroll-performance), the open device checks (change verify-on-device) and F-Droid distribution (change fdroid-distribution).

## Capabilities

### New Capabilities

- `privacy`: no tracking, where the app's network traffic goes, no backups of app data (D42).
- `accessibility`: screen reader names and states, touch targets, contrast, font scaling, scrollbars without dragging.
- `performance`: the D24 targets for start, scrolling, fast-scrolling and indexing, and how the grid behaves during a fast drag (D63).
- `release`: release build, version from the tag, signing, APK names, the GitHub release workflow and its release notes (D61).
- `documentation-site`: the documentation published as a GitHub Pages site for each release (D58, Jekyll form).

### Modified Capabilities

- `licensing`: the build itself now refuses a proprietary library or a licence outside the allowed list.

## Impact

- New module `:benchmark` (`com.android.test`) with Macrobenchmarks and the Baseline Profile generator; `androidx.baselineprofile` plugin on `:app`, which adds the `nonMinifiedRelease` and `benchmarkRelease` build types; profile files committed under `app/src/release/generated/baselineProfiles/`.
- `:core:data` location pass reads four files at once; the Nextcloud HTTP clients are built on their first request.
- Build logic: R8 full mode, `app/proguard-rules.pro`, version from the Git tag, signing from `keystore.properties`, APK naming task, failure on proprietary groups, AboutLibraries licence check.
- CI: `.github/workflows/release.yml` (environment `release` with the signing secrets), `.github/workflows/pages.yml` and `.github/pages/` (Jekyll config), `.github/workflows/security.yml`, `.github/workflows/scorecard.yml`, dependency review.
- Docs: `docs/CHANGELOG.md`, `docs/SECURITY.md`, README sections on the release build, publishing a release and the documentation site.
