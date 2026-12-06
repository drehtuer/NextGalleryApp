# Delta for release

## Purpose

How a release of the app is built, versioned, signed and published, and what a GitHub release contains (D61).

## ADDED Requirements

### Requirement: Minified release build

The release build SHALL be minified and resource-shrunk with R8 in full mode, and every screen and background job SHALL still work in it.

#### Scenario: Building a release

- **WHEN** `:app:assembleRelease` is built
- **THEN** the APK is minified and its unused resources are removed
- **AND** R8's mapping file is written next to it

### Requirement: Version from the Git tag

The app's version name and version code SHALL come from a Git tag `vMAJOR.MINOR.PATCH`: the name is the tag without its `v`, and the code is MAJOR × 1 000 000 + MINOR × 1 000 + PATCH. A tag given to the build SHALL win over the nearest tag in the Git history; a build without either SHALL be version 0.1.0.

#### Scenario: Tagged build

- **WHEN** the build gets the tag `v1.2.3`
- **THEN** the app's version name is 1.2.3 and its version code is 1002003

#### Scenario: Later version

- **WHEN** a release has a higher major, minor or patch number than an earlier one
- **THEN** its version code is higher, so Android installs it as an update

#### Scenario: No tag available

- **WHEN** the build finds no tag, or Git is not available
- **THEN** the version is 0.1.0

### Requirement: Invalid version tags are refused

The build MUST refuse a version tag without the leading `v`, with a pre-release suffix, `v0.0.0`, or one whose version code would exceed Android's limit.

#### Scenario: Pre-release tag

- **WHEN** the build gets the tag `v1.2.3-rc1`
- **THEN** the build fails

#### Scenario: Version code too large

- **WHEN** the build gets the tag `v2101.0.0`
- **THEN** the build fails

### Requirement: Local release signing

A release build SHALL be signed with the keystore named in a `keystore.properties` next to `settings.gradle.kts`, which is never committed. Without that file the release APK SHALL be built unsigned and named `NextGallery-<version>-unsigned.apk`; a file naming a missing keystore SHALL fail the signing step.

#### Scenario: With a keystore

- **GIVEN** a `keystore.properties` pointing to a valid keystore
- **WHEN** the release build runs
- **THEN** it writes a signed `NextGallery-<version>.apk` that Android installs

#### Scenario: Without a keystore

- **GIVEN** no `keystore.properties`
- **WHEN** the release build runs
- **THEN** it writes `NextGallery-<version>-unsigned.apk`

### Requirement: APK names and location

Builds SHALL name their APK after the version and write it to `app/build/outputs/nextgallery/<variant>/`: `NextGallery-<version>.apk` for release and `NextGallery-debug-<version>-<timestamp>.apk` for debug, with the build time in UTC as `yyyyMMdd-HHmmss`. Only the latest APK of each variant SHALL be kept there.

#### Scenario: Debug build

- **WHEN** `assembleDebug` runs for version 0.2.0 at 14:30:05 UTC on 6 December 2026
- **THEN** it writes `NextGallery-debug-0.2.0-20261206-143005.apk`
- **AND** the earlier debug APK in that folder is removed

### Requirement: Tag push publishes a signed release

Pushing a tag `vMAJOR.MINOR.PATCH` SHALL build the release APK with the version from that tag, sign it with the key held in the repository's `release` environment, verify the signature, and publish a GitHub release for it (D61). Only release tags SHALL be able to use the signing key.

#### Scenario: Pushing a release tag

- **WHEN** a maintainer pushes the tag `v0.2.0`
- **THEN** a GitHub release "NextGallery 0.2.0" is published with a signed APK of version 0.2.0

#### Scenario: Tag of the wrong form

- **WHEN** a tag that is not of the form `vMAJOR.MINOR.PATCH` reaches the release workflow
- **THEN** the run fails before building

#### Scenario: Signing key missing or wrong

- **WHEN** the keystore secret or its password is missing, or the keystore cannot be opened with it, or it holds several keys and none is chosen
- **THEN** the run fails before the build with a message naming the problem

### Requirement: Release assets

A published release SHALL contain `NextGallery-<version>.apk`, R8's mapping file `NextGallery-<version>-mapping.txt`, and a `SHA256SUMS` file with the checksums of both (D61).

#### Scenario: Downloading a release

- **WHEN** a user opens a published release on GitHub
- **THEN** it offers the signed APK, its mapping file and `SHA256SUMS`
- **AND** the APK's checksum matches the entry in `SHA256SUMS`

### Requirement: Release notes from the changelog

The release notes SHALL be the version's section of the changelog, and the release run MUST stop before building if the changelog has no section for that version.

#### Scenario: Changelog section present

- **WHEN** the changelog has a section for 0.2.0 and the tag `v0.2.0` is pushed
- **THEN** that section is the release's notes

#### Scenario: Changelog section missing

- **WHEN** the tag `v0.3.0` is pushed and the changelog has no section for 0.3.0
- **THEN** the run fails and no release is created

### Requirement: Releases are immutable

A release SHALL be built and attached to a draft first and published as the last step, because a published release cannot be changed and its tag cannot be moved. A run for an already published version MUST fail; a draft left by an earlier failed run SHALL be replaced.

#### Scenario: Re-running a failed release

- **GIVEN** a draft release left by a failed run for `v0.2.0`
- **WHEN** the workflow runs again for `v0.2.0`
- **THEN** the old draft is replaced by the new one and published

#### Scenario: Version already published

- **WHEN** the workflow runs for a version whose release is already published
- **THEN** it fails and asks for a new version
