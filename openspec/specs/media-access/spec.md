# media-access Specification

## Purpose

How the app gets access to the phone's photos: the media permissions it asks for, full and partial ("select photos") access, the access request screen, the limited-access banner and access to photo locations.

## Requirements

### Requirement: Access request screen

The app SHALL show the access request screen instead of its tabs while it has no access to the phone's photos. The screen shows a photo icon tile, the title "See your photos", the text "NextGallery shows the photos on this phone. They stay on the phone: nothing is uploaded unless you choose to, and there is no tracking.", the hint "If Android asks, you can allow all photos or pick some. You can add more later.", a filled "Allow access" button and a text button "Open app settings".

#### Scenario: First start without access

- **WHEN** the user opens the app for the first time
- **THEN** the access request screen is shown with "See your photos", "Allow access" and "Open app settings"
- **AND** no tab and no bottom navigation is shown

### Requirement: Requesting photo access

The app SHALL request `READ_MEDIA_IMAGES` and `READ_MEDIA_VISUAL_USER_SELECTED` together when the user taps "Allow access", so that Android lets the user allow all photos or pick some. (D15)

#### Scenario: Allowing all photos

- **WHEN** the user taps "Allow access" and allows all photos in the system dialog
- **THEN** the app has full access and opens on the Folders tab

#### Scenario: Picking some photos

- **WHEN** the user taps "Allow access" and selects some photos in the system dialog
- **THEN** the app has partial access and opens on the Folders tab with the limited-access banner

#### Scenario: Denying access

- **WHEN** the user denies access in the system dialog
- **THEN** the access request screen stays

### Requirement: Opening the app settings

The app SHALL open its page in the Android system settings when the user taps "Open app settings", so that access can be granted after Android stopped showing the permission dialog.

#### Scenario: Access denied permanently

- **GIVEN** Android no longer shows the permission dialog for the app
- **WHEN** the user taps "Open app settings"
- **THEN** the system settings page of NextGallery opens

### Requirement: Access checked on return

The app SHALL check its media access again each time it returns to the foreground, and switch between the access request screen and its tabs to match.

#### Scenario: Access granted in the system settings

- **GIVEN** the access request screen is shown
- **WHEN** the user grants photo access in the system settings and returns to the app
- **THEN** the app shows its tabs without another request

#### Scenario: Access revoked in the system settings

- **GIVEN** the app has photo access
- **WHEN** the user revokes it in the system settings and returns to the app
- **THEN** the access request screen is shown

### Requirement: Partial access shows only selected photos

The app MUST index and show only the photos the user selected while it has partial access. (D15)

#### Scenario: Selected photos only

- **GIVEN** the user allowed access to 3 of the phone's photos
- **WHEN** the index has been built
- **THEN** only those 3 photos appear in the app

### Requirement: Limited-access banner

The app SHALL show a banner under the top bar of the Folders tab and of the folder grid while it has partial access, with the text "NextGallery can only see the photos you selected." and a text button "Select more". (D15)

#### Scenario: Banner with partial access

- **GIVEN** the app has partial access
- **WHEN** the user opens the Folders tab
- **THEN** the banner "NextGallery can only see the photos you selected." with "Select more" is shown under the top bar

#### Scenario: No banner with full access

- **GIVEN** the app has full access
- **WHEN** the user opens the Folders tab
- **THEN** no limited-access banner is shown

### Requirement: Selecting more photos

The app SHALL open the system photo access dialog again when the user taps "Select more", and rebuild its index when that dialog closes, because the new selection cannot be read from the permission state. (D15)

#### Scenario: Adding photos to the selection

- **GIVEN** the app has partial access
- **WHEN** the user taps "Select more", selects further photos and closes the dialog
- **THEN** the app rebuilds its index and the newly selected photos appear

#### Scenario: Changing to full access

- **GIVEN** the app has partial access
- **WHEN** the user taps "Select more" and allows all photos
- **THEN** the limited-access banner disappears and all photos are indexed

### Requirement: Photo locations only with permission

The app MUST read the location of a photo only while `ACCESS_MEDIA_LOCATION` is granted, and then read it from the original file, so that Android does not hide it. Without the permission the app reads no locations. (D16)

#### Scenario: Location access granted

- **GIVEN** `ACCESS_MEDIA_LOCATION` is granted
- **WHEN** the app indexes a photo with GPS data
- **THEN** the photo's location is stored with it

#### Scenario: Location access not granted

- **GIVEN** `ACCESS_MEDIA_LOCATION` is not granted
- **WHEN** the app indexes a photo with GPS data
- **THEN** no location is stored for it

### Requirement: Minimal media permissions

The app MUST NOT ask for all-files access or for a permission to write to shared storage. For local images it only declares `READ_MEDIA_IMAGES`, `READ_MEDIA_VISUAL_USER_SELECTED` and `ACCESS_MEDIA_LOCATION`. (D53)

#### Scenario: Installed permissions

- **WHEN** the installed app's permissions are listed
- **THEN** they contain no all-files access and no storage write permission

### Requirement: Photo location access is optional

The app SHALL ask for photo location access (`ACCESS_MEDIA_LOCATION`) only from the map, and SHALL work without it: the app then reads no photo locations, keeps all other features, and the map asks for the permission with a card.

#### Scenario: Photo locations not allowed

- **GIVEN** media access is granted but `ACCESS_MEDIA_LOCATION` is not
- **WHEN** the user browses folders, the timeline and the viewer
- **THEN** everything works as with the permission
- **AND** no image has a location on the map

#### Scenario: Asked from the map

- **WHEN** the user taps "Allow" on the map's photo location card
- **THEN** Android's prompt for photo location access appears
