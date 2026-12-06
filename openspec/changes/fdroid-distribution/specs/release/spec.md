# Delta for release

## ADDED Requirements

### Requirement: F-Droid reproducible release APK

Two builds of the release APK from the same Git tag SHALL give identical APKs apart from the signature, so F-Droid can verify its own build against the published one. The build MUST NOT embed build timestamps or other values that change between builds. (D28)

#### Scenario: Building the same tag twice

- **GIVEN** a release tag `vMAJOR.MINOR.PATCH`
- **WHEN** the unsigned release APK is built twice from that tag in the build image
- **THEN** both APKs are byte for byte the same

### Requirement: F-Droid APK without dependency metadata

The release APK SHALL NOT contain the encrypted dependency metadata block that the Android Gradle plugin adds to the APK signing block by default, because F-Droid cannot inspect it. (D28)

#### Scenario: Inspecting the signing block

- **WHEN** the signing block of a release APK is inspected
- **THEN** it contains no dependency metadata block

### Requirement: F-Droid store listing

The repository SHALL provide the app's store listing in English as Fastlane metadata in `fastlane/metadata/android/`: title, short description, full description, icon and phone screenshots. (D28)

#### Scenario: Listing read by F-Droid

- **WHEN** F-Droid builds the app from the repository
- **THEN** it takes the title, descriptions, icon and screenshots from `fastlane/metadata/android/en-US/`

### Requirement: F-Droid changelog per version

Every released version SHALL have a changelog in the Fastlane metadata, in a file named after its version code, with the content of that version's section in the changelog. (D28)

#### Scenario: Changelog for a new version

- **GIVEN** a release tag `v1.2.3`, which gives version code 1002003
- **WHEN** the tag is pushed
- **THEN** `fastlane/metadata/android/en-US/changelogs/1002003.txt` exists with the notes of version 1.2.3

### Requirement: F-Droid availability

The app SHALL be available in the F-Droid main repository, built by F-Droid from the tagged source of each release. (D28)

#### Scenario: New release reaches F-Droid

- **GIVEN** the app is included in F-Droid
- **WHEN** a new release tag `vMAJOR.MINOR.PATCH` is pushed
- **THEN** F-Droid builds that version from the tag and offers it as an update
