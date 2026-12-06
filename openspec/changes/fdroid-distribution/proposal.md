# F-Droid distribution

## Why

Signed APKs are published on GitHub Releases (D61). D28 decided that if the app is distributed further, it will be through F-Droid, and deferred the F-Droid metadata and the reproducible-build tuning until then. This change holds that deferred part of TODO 10.4, so it is ready when distribution through F-Droid starts. It is not planned yet.

## What Changes

- Reproducible build settings for the release build: no build timestamps, and no dependency metadata in the APK (`dependenciesInfo { includeInApk = false }`).
- Fastlane metadata in `fastlane/metadata/android/`: the store listing, screenshots and a changelog per version.
- The submission of the app to F-Droid.

The build is already free of proprietary dependencies and only ships GPL-3.0-compatible libraries (D27, D28), which F-Droid requires.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `release`: adds the requirements for an F-Droid release: a reproducible APK without dependency metadata, the Fastlane store listing with a changelog per version, and the app being built and offered by F-Droid.

## Impact

- Build: the application convention plugin (`nextgallery.android.application`) and the release build type.
- Repository: new `fastlane/metadata/android/` tree; CHANGELOG.adoc sections also become Fastlane changelogs.
- Release process: `release.yml` and the tag scheme stay as they are; F-Droid builds from the same tags.
- Docs: README (installing), ARCHITECTURE.adoc, STATUS.adoc and the changelog.
