# Delta for privacy

## Purpose

What the app does with the user's data: no tracking, network traffic only where the user sends it, no backups of app data.

## ADDED Requirements

### Requirement: No analytics or tracking

The app SHALL contain no analytics, tracking or crash reporting code or library and no Google Play Services, and SHALL send no usage, diagnostic or crash data anywhere.

#### Scenario: Using the app sends no usage data

- **WHEN** the user browses, edits, shares and deletes images
- **THEN** the app sends no request to an analytics, tracking or crash reporting service

#### Scenario: App crashes

- **WHEN** the app ends with an error
- **THEN** no crash report is sent by the app

### Requirement: Network traffic only to the user's server and the map tiles

The app SHALL make network requests only to the Nextcloud server the user signed in to and to the map tile server set in Settings (OpenStreetMap by default). No other host SHALL be contacted by the app itself.

#### Scenario: Signed out and map not opened

- **GIVEN** no Nextcloud account and the Map tab not opened
- **WHEN** the user browses local images
- **THEN** the app makes no network request

#### Scenario: Signed in to Nextcloud

- **WHEN** the user browses the Nextcloud tab
- **THEN** requests go only to the server the user entered

### Requirement: Map tiles carry no personal data

Tile requests SHALL go over HTTPS to the configured tile server with a user agent that names the app (`NextGalleryApp (Android, osmdroid)`), SHALL carry no personal data, and SHALL only be made when the map is shown. Place names SHALL be looked up on the phone, so no location is sent to a geocoding service (D45).

#### Scenario: Opening the map

- **WHEN** the user opens the Map tab
- **THEN** the app downloads tiles over HTTPS from the configured tile server with the user agent `NextGalleryApp (Android, osmdroid)`
- **AND** the request contains no photo, location or account data beyond the tile coordinates

#### Scenario: Reading a place name

- **WHEN** the viewer's details or a cluster sheet show a place name
- **THEN** the name comes from the list bundled with the app and no request is made for it

### Requirement: Links open outside the app only when tapped

The app SHALL open a browser only when the user taps a link: the Nextcloud login page in the default browser, and the source code link in About.

#### Scenario: Signing in

- **WHEN** the user taps "Sign in" in the Nextcloud settings
- **THEN** the login page opens in the default browser

#### Scenario: No link tapped

- **WHEN** the user uses the app without tapping one of these links
- **THEN** no browser is opened by the app

### Requirement: No backup or device transfer of app data

The app SHALL exclude all of its data from cloud backup and from device-to-device transfer, so the index, settings and credentials never leave the device this way (D42). On a new device the user sets up added folders, virtual folders and the Nextcloud login again.

#### Scenario: Moving to a new phone

- **GIVEN** the app with added folders and a Nextcloud login on the old phone
- **WHEN** the user transfers data to a new phone with Android's device transfer or restores a cloud backup
- **THEN** the app on the new phone starts with no folders and signed out

#### Scenario: Credentials in a backup

- **WHEN** Android makes a cloud backup of the device
- **THEN** the backup contains no app data, so no Nextcloud app password is in it
