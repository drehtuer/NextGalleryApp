# Delta for upload-status

## Purpose

Shows which local images are already on the user's Nextcloud and hands the others to the Nextcloud Android app for uploading: the background status check, the upload badges in the folder grid and the timeline, the remote root setting and the Upload action.

## ADDED Requirements

### Requirement: Upload badges on thumbnails

While signed in, the folder grid and the timeline SHALL show an upload badge at the bottom left of each thumbnail: a cloud with a check for uploaded, an outlined cloud for not uploaded, and a cloud with a question mark for unknown. Screen readers SHALL hear "On your Nextcloud", "Not on your Nextcloud" or "Not checked yet". The map's cluster sheet shows no badges.

#### Scenario: Folder grid while signed in

- **GIVEN** the user is signed in and the check found some images of a folder on the server
- **WHEN** the user opens that folder
- **THEN** those thumbnails show the cloud with a check and the others the outlined cloud

#### Scenario: Timeline while signed in

- **WHEN** the user opens the Timeline tab while signed in
- **THEN** each thumbnail shows its upload badge

### Requirement: Badges never wait on the network

The badges SHALL come only from the locally cached results of the last check, so the grid and the timeline never wait on the server. An image without a result, or with a result for an older version of it (size or modification date differ), SHALL show the unknown badge.

#### Scenario: Grid without a network

- **GIVEN** the user is signed in and has no network
- **WHEN** the user opens a folder
- **THEN** the thumbnails and their cached badges appear without delay

#### Scenario: Image edited since the last check

- **WHEN** an image's size or modification date changed after the last check
- **THEN** its badge shows the cloud with a question mark until the next check

### Requirement: Upload status hidden while signed out

While logged out, the app SHALL show no upload badges and no Upload action. (D35)

#### Scenario: Logged out

- **GIVEN** the user is logged out
- **WHEN** the user opens a folder, the timeline, the viewer or a selection
- **THEN** no thumbnail shows an upload badge and no Upload action is offered

### Requirement: Uploaded means same name and size

The check SHALL map each indexed local folder to `<remoteRoot>/<folder relative path>` on the server and count an image as uploaded when a file with the same name and size is there. A missing server folder SHALL mark all images of that folder as not uploaded. Files the Nextcloud app renamed show as not uploaded. (D13)

#### Scenario: Image on the server

- **GIVEN** the remote root is `/Photos` and the local image `DCIM/Camera/IMG_1.jpg` has 2 MB
- **WHEN** the check finds `/Photos/DCIM/Camera/IMG_1.jpg` with the same size
- **THEN** the image counts as uploaded

#### Scenario: Different size

- **WHEN** the server file has the same name but another size
- **THEN** the image counts as not uploaded

#### Scenario: Renamed by the Nextcloud app

- **WHEN** the Nextcloud app stored the image as `IMG_1 (2).jpg` because of a name conflict
- **THEN** the image counts as not uploaded

### Requirement: Checksums confirm a match

When the server reports checksums for a file that matches by name and size, the check SHALL compare a SHA-1 or MD5 of the local image's original bytes; different content counts as not uploaded. Without server checksums, or if the image cannot be read, a name-and-size match SHALL count as uploaded without confirmation. (D13)

#### Scenario: Same name and size, different content

- **WHEN** the server checksum differs from the local image's checksum
- **THEN** the image counts as not uploaded

#### Scenario: Server without checksums

- **WHEN** the server sends no checksums for a name-and-size match
- **THEN** the image counts as uploaded

### Requirement: Each image version read once

The check SHALL read a local image only for a name-and-size match, and not again for the same local file (size, modification date) and server file (etag) once it confirmed the match or found a difference. A server folder whose etag is unchanged, with a current result for every image, SHALL NOT be compared again.

#### Scenario: Second check without changes

- **GIVEN** a check compared a folder and nothing changed locally or on the server
- **WHEN** the next check runs
- **THEN** no local image of that folder is read

### Requirement: When the check runs

The app SHALL run the upload status check every 6 hours while a network is available, right after a sign-in, after the remote root changed, and when the app returns to the foreground after a hand-off to the Nextcloud app. (D31)

#### Scenario: After a sign-in

- **WHEN** the user signs in
- **THEN** a check runs and the badges appear when it ends

#### Scenario: Returning from the Nextcloud app

- **GIVEN** the user handed images to the Nextcloud app
- **WHEN** the user returns to NextGallery
- **THEN** a check runs and the badges of the uploaded images change to uploaded

#### Scenario: Upload not finished on return

- **WHEN** the Nextcloud app finishes the upload after the user returned
- **THEN** the badges change at the next periodic check

### Requirement: Check failures

A network, disk or server error SHALL end the check and retry it later. A rejected password, an untrusted certificate or a blocked local network SHALL end it without a retry until the next periodic run. Any other error, such as no permission for one folder, SHALL only skip that folder. Logged out, the check SHALL do nothing and send nothing; a logout or account change during a check SHALL store none of its results.

#### Scenario: Offline check

- **WHEN** the check runs and the server cannot be reached
- **THEN** the cached badges stay as they are and the check is retried

#### Scenario: Logout during a check

- **WHEN** the user logs out while a check runs
- **THEN** no result of that check is stored

### Requirement: Upload status folder setting

The Nextcloud settings SHALL offer "Upload status folder", the server folder the check compares against (the server root by default), chosen with a folder picker. It should match the folder the Nextcloud app uploads to. Changing it SHALL request a check. (D13)

#### Scenario: Choosing another folder

- **WHEN** the user picks `/Photos` as upload status folder
- **THEN** the setting shows `/Photos` and a check runs against it

### Requirement: Upload action hands off to the Nextcloud app

The viewer, the selection bar and the selection overview SHALL offer "Upload", which hands the chosen images that are not on the server to the Nextcloud Android app (`com.nextcloud.client`) with an explicit `ACTION_SEND` or `ACTION_SEND_MULTIPLE` intent and read access. The Nextcloud app chooses the target folder and does the upload. (D31)

#### Scenario: Uploading a selection

- **GIVEN** five images are selected and two of them are on the server
- **WHEN** the user taps Upload
- **THEN** the Nextcloud app's upload screen opens with the three images that are not on the server

#### Scenario: Uploading from the viewer

- **WHEN** the user taps Upload in the viewer on an image that is not on the server
- **THEN** the Nextcloud app's upload screen opens with that image

### Requirement: Nothing to upload

If all chosen images are already on the server, Upload SHALL hand nothing over and show "Already on your Nextcloud.".

#### Scenario: All images uploaded

- **WHEN** the user taps Upload on images that all show the uploaded badge
- **THEN** the Nextcloud app does not open and the app shows "Already on your Nextcloud."

### Requirement: Nextcloud app missing

If the Nextcloud app is not installed, the Upload action SHALL be drawn at 38 % and a tap SHALL show "Install the Nextcloud app to upload photos.". The app SHALL look for the Nextcloud app again on each tap and each return to the foreground, so an app installed in the meantime works at once. (D31)

#### Scenario: App not installed

- **GIVEN** the Nextcloud app is not installed
- **WHEN** the user taps the dimmed Upload action
- **THEN** the app shows "Install the Nextcloud app to upload photos."

#### Scenario: App installed meanwhile

- **GIVEN** the Upload action is dimmed
- **WHEN** the user installs the Nextcloud app and returns to NextGallery
- **THEN** Upload works with the next tap

### Requirement: Refused hand-off

If the system refuses the hand-off, for example because there are too many images for one intent, the app SHALL show "Couldn't pass these photos to the Nextcloud app. Try fewer at a time." instead of ending.

#### Scenario: Very large selection

- **WHEN** the user taps Upload after "Select all" on a very large folder and the system refuses the intent
- **THEN** the app shows "Couldn't pass these photos to the Nextcloud app. Try fewer at a time." and keeps running

### Requirement: No upload by the app itself

The app SHALL NOT upload files itself: it has no upload queue, no foreground service and no notification for uploads. (D31)

#### Scenario: After a hand-off

- **WHEN** the user hands images to the Nextcloud app
- **THEN** NextGallery sends no file to the server and shows no upload progress
