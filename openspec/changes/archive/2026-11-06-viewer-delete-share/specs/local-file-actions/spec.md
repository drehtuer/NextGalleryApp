# Delta for local-file-actions

## Purpose

Actions on local image files: moving them to the system trash with the system's confirmation and an Undo, and sharing them with other apps through the Android share sheet.

## ADDED Requirements

### Requirement: Delete moves to the system trash

Delete SHALL move the images to the Android system trash, from where they can be restored, and SHALL NOT delete them for good. No screen SHALL offer a permanent delete. (D10)

#### Scenario: Delete one image

- **WHEN** the user taps Delete in the viewer and confirms
- **THEN** the image is in the system trash, not deleted for good

### Requirement: System confirmation before deleting

Every delete SHALL ask for the user's confirmation in Android's own dialog first, and SHALL change nothing if the user cancels it. (D10)

#### Scenario: Cancel the dialog

- **GIVEN** the user tapped Delete for 3 images
- **WHEN** the system dialog appears and the user cancels it
- **THEN** all 3 images are still in the grid and in their folder

### Requirement: Deleted images disappear at once

After the user confirmed a delete, the images SHALL disappear from all grids and from the viewer right away, without waiting for the next index sync.

#### Scenario: Grid updates after delete

- **GIVEN** 2 images of the open folder are selected
- **WHEN** the user deletes them and confirms
- **THEN** the folder grid no longer shows them
- **AND** the folder's image count drops by 2

### Requirement: Undo a delete

After a confirmed delete, the app SHALL show a message with the number of images, such as "5 images moved to the trash" or "1 image moved to the trash", with an Undo action. Undo SHALL restore the images from the system trash after a second system confirmation, and they SHALL appear again after the next index sync.

#### Scenario: Undo

- **GIVEN** the user deleted 5 images and sees "5 images moved to the trash"
- **WHEN** the user taps Undo and confirms the system dialog
- **THEN** the 5 images are restored from the trash
- **AND** they appear in their folder again after the next sync

### Requirement: Delete failure

If Android refuses to create the trash request, the app SHALL show "The images could not be moved to the trash" and change nothing.

#### Scenario: Request refused

- **WHEN** the trash request for the selected images fails
- **THEN** the message "The images could not be moved to the trash" is shown
- **AND** the images stay in the grid

### Requirement: Share through the share sheet

Share SHALL open the Android share sheet with the images and give the receiving app read access to them. One image SHALL be shared as a single item with its own type; several images SHALL be shared as one multiple share, typed with their common image type, or with image/* when their types differ.

#### Scenario: Share one image

- **WHEN** the user taps Share in the viewer on a PNG
- **THEN** the share sheet opens with that one image as image/png

#### Scenario: Share several images

- **GIVEN** a JPEG and a PNG are selected
- **WHEN** the user taps Share in the selection bar
- **THEN** the share sheet opens with both images as one share of image/*
- **AND** the app the user picks can read both images

### Requirement: Too many images to share

If Android refuses a share because it holds too many images, the app SHALL show "Couldn't share this many photos at once. Try fewer." instead of ending.

#### Scenario: Very large selection

- **GIVEN** several thousand images are selected
- **WHEN** the user taps Share and Android refuses the request as too large
- **THEN** the message "Couldn't share this many photos at once. Try fewer." is shown
- **AND** the app keeps running
