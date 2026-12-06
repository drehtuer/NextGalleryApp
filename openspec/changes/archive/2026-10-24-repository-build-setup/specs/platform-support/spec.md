# Delta for platform-support

## Purpose

Which Android versions, devices and screen configurations the app runs on, and the platform requirements its APK meets on them.

## ADDED Requirements

### Requirement: Android 17 or later only

The app SHALL install and run only on Android 17 (API level 37) or later; older Android versions are not supported. (D21)

#### Scenario: Installing on an older Android version

- **WHEN** the APK is installed on a device running Android 16 (API level 36) or older
- **THEN** the system refuses the installation because the device's Android version is too old

#### Scenario: Installing on Android 17

- **WHEN** the APK is installed on a device running Android 17
- **THEN** the installation succeeds and the app starts

### Requirement: Target API level 37

The app SHALL target API level 37, so Android 17 applies the behaviour of current apps to it and no compatibility behaviour for older target levels. (D21)

#### Scenario: Target level reported by the system

- **WHEN** the installed package's target SDK is read on the device
- **THEN** it is 37

### Requirement: Same features on every supported version

The app SHALL offer the same features on every supported Android version, without fallbacks or reduced modes for missing platform features, because all the platform features it uses exist from API level 37 on. (D21)

#### Scenario: Running on any supported version

- **GIVEN** a device running Android 17 or later
- **WHEN** the user opens any screen of the app
- **THEN** the screen offers the same functions as on the reference Pixel 10a with Android 17

### Requirement: No orientation lock

The app SHALL NOT lock the screen orientation; every screen follows the rotation of the device. (D40)

#### Scenario: Rotating the device

- **GIVEN** auto-rotate is on
- **WHEN** the user turns the phone to landscape on any screen
- **THEN** the screen is redrawn in landscape

### Requirement: Usable in landscape

The app SHALL keep every screen usable in landscape, with all content and actions reachable, scrolling where the height is not enough. (D40)

#### Scenario: Screen in landscape

- **WHEN** any screen of the app is shown in landscape
- **THEN** all its content and actions can be reached
- **AND** nothing is cut off without a way to scroll to it

### Requirement: Large screens and resizable windows

The app SHALL work on large screens (smallest width 600 dp or more) and in resizable windows, where Android 17 ignores orientation and resizability restrictions, and SHALL fill the window it is given. (D40)

#### Scenario: Large screen

- **WHEN** the app runs on a device whose smallest width is 600 dp or more
- **THEN** it fills the whole window in both orientations and stays usable

#### Scenario: Window resized

- **WHEN** the app's window is resized, for example in split screen
- **THEN** the layout adapts to the new window size

### Requirement: Edge-to-edge drawing

The app SHALL draw its screens edge-to-edge behind transparent status and navigation bars, while keeping its text and controls clear of the system bars.

#### Scenario: System bars over the app

- **WHEN** a screen of the app is shown
- **THEN** its background extends behind the status bar and the navigation bar
- **AND** no button, text or tab is covered by a system bar

### Requirement: 16 KB page alignment

Every native library in the APK SHALL be aligned for a 16 KB memory page size, so the app runs on devices that use 16 KB pages. (D40)

#### Scenario: Checking the native libraries

- **WHEN** the release APK is checked with `zipalign -c -P 16`
- **THEN** the check passes for every native library in it
- **AND** the native libraries are stored uncompressed and all their LOAD segments have an alignment (`p_align`) of 0x4000

### Requirement: No Google Play services needed

The app SHALL work with all its features on a device without Google Play services or any other proprietary Google component. (D28)

#### Scenario: Device without Google Play services

- **WHEN** the app is installed on a device that has no Google Play services
- **THEN** it installs, starts and offers all its features
