# about Specification

## Purpose

The About screen: what the app is, its version, where its source code is, and the licences of the third-party software and data it ships.

## Requirements

### Requirement: Opening About

The app SHALL open the About screen when the user taps "About & licences" in Settings. The screen has a top bar with a back button and the title "About & licences".

#### Scenario: From Settings

- **GIVEN** Settings is open
- **WHEN** the user taps "About & licences"
- **THEN** the About screen opens

### Requirement: App identity

The app SHALL show at the top of the About screen its icon, the name "NextGallery" and the line "Free software, GPL-3.0. No tracking."

#### Scenario: Header

- **WHEN** the About screen is open
- **THEN** it shows the app icon, "NextGallery" and "Free software, GPL-3.0. No tracking."

### Requirement: Version

The app SHALL show a "Version" row with the installed version name followed by the build number in brackets.

#### Scenario: Release 1.2.3

- **GIVEN** version 1.2.3 with build number 1002003 is installed
- **WHEN** the About screen is open
- **THEN** the "Version" row reads "1.2.3 (1002003)"

### Requirement: Source code link

The app SHALL show a "Source code" row with the address <https://github.com/drehtuer/NextGalleryApp>, and open that address in the browser when the user taps the row.

#### Scenario: Tapping the link

- **WHEN** the user taps "Source code"
- **THEN** the repository page opens in the browser

### Requirement: Open-source licences

The app SHALL open a list titled "Open-source licences" when the user taps that row. It lists every third-party library in the app with its name, its version and the names of its licences, taken from the build's dependencies, so that it cannot get out of date. It shows the licence names, not their full texts. (D57)

#### Scenario: Licence list

- **WHEN** the user taps "Open-source licences"
- **THEN** a list opens with one row per library, such as a library's name with "1.0.0 · Apache-2.0"

#### Scenario: List loading

- **WHEN** the licence list is opened and not read yet
- **THEN** a loading indicator is shown in the list until it is read

### Requirement: Map data and place name attribution

The About screen SHALL show the note "Map data © OpenStreetMap contributors, available under the Open Database Licence. Place names from GeoNames (geonames.org), CC BY 4.0, looked up on the phone." (D45)

#### Scenario: Attribution in About

- **WHEN** the user opens Settings → About & licences
- **THEN** the screen shows the OpenStreetMap and GeoNames attribution note

### Requirement: Licence list without full licence texts

The open-source licences list in About SHALL show each library with its version and licence names, and the app SHALL NOT show or bundle the full licence texts. (D57)

#### Scenario: Opening the licence list

- **WHEN** the user opens "Open-source licences" in About & licences
- **THEN** each library is listed with its version and licence names
- **AND** no full licence text is shown
