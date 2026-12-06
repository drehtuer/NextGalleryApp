# Delta for licensing

## Purpose

The licence of the app and the licence rules for the libraries it ships, so that the app stays free software and can later be distributed through F-Droid.

## ADDED Requirements

### Requirement: GPL-3.0 licence

The app SHALL be licensed under the GNU General Public License version 3, with the full licence text in the `LICENSE` file at the root of the repository and the licence named in the README. (D27)

#### Scenario: Reading the licence

- **WHEN** someone opens `LICENSE` in the repository
- **THEN** it contains the full text of the GNU GPL v3
- **AND** the README names the GNU General Public License v3.0 and points to `LICENSE`

### Requirement: GPL-3.0-compatible shipped libraries

Every library that ships in the APK SHALL be under a licence compatible with GPL-3.0, such as Apache-2.0, MIT, BSD or LGPL. (D27)

#### Scenario: Licences of the shipped libraries

- **WHEN** the licences of all libraries in the release APK are read from their POM files
- **THEN** every one of them is a GPL-3.0-compatible licence

### Requirement: Build and test tools outside the rule

The licence rule SHALL apply only to libraries that are distributed in the APK; tools and libraries used only to build or test the app, such as JUnit 4 (EPL-1.0), MUST NOT reach the APK. (D27)

#### Scenario: Test-only library under another licence

- **GIVEN** a test library under a licence that is not GPL-3.0-compatible, such as JUnit 4 under EPL-1.0
- **WHEN** the release APK is built
- **THEN** the library is not part of the APK
- **AND** its licence does not break the licence rule

### Requirement: No proprietary libraries

The APK SHALL contain no proprietary libraries: no Google Play services, no Firebase, and no other closed-source SDK, so the build stays fit for F-Droid. (D28)

#### Scenario: Dependency tree of the release build

- **WHEN** the dependency tree of the release build is listed
- **THEN** no group such as `com.google.android.gms` or `com.google.firebase` appears in it
- **AND** every library in it has its source code published under a free licence
