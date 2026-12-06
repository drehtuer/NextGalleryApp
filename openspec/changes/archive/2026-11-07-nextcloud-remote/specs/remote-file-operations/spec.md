# Delta for remote-file-operations

## Purpose

Reorganising images on the user's Nextcloud without a second app: moving them to another server folder, with name conflicts and read-only folders handled, and deleting them, each with Undo where the server allows it.

## ADDED Requirements

### Requirement: Move to another server folder

"Move to folder..." SHALL open a sheet "Move 3 images" with "Choose a folder on your Nextcloud. The images are moved on the server, without downloading them.", breadcrumbs, the subfolders, "New folder", the target ("To: Photos/2024/Holiday/Italy"), "Cancel" and "Move here". "Move here" SHALL move the images on the server with WebDAV `MOVE` without overwriting, and download nothing. (D46)

#### Scenario: Moving images

- **GIVEN** three server images are selected
- **WHEN** the user chooses "Move to folder...", opens the folder Italy and taps "Move here"
- **THEN** the images are moved to Italy on the server
- **AND** a snackbar says "3 images moved to Italy" with Undo

### Requirement: Read-only folders disabled as targets

The move sheet SHALL show folders where the account lacks write permission (server permissions without `C` and `K`) at 38 % with "Read-only share: you can't add files here", and SHALL NOT move images into them. (D46)

#### Scenario: Read-only share

- **WHEN** the move sheet lists a folder from a read-only share
- **THEN** the folder is drawn at 38 % with "Read-only share: you can't add files here" and cannot be chosen as target

### Requirement: No move into the source folder

"Move here" SHALL be disabled in the images' own folder, with "The images are already in this folder.".

#### Scenario: Target is the source folder

- **WHEN** the move sheet shows the folder the images are in
- **THEN** "Move here" is disabled and the sheet says "The images are already in this folder."

### Requirement: New folder in the move sheet

"New folder" SHALL ask for a "Folder name" and create the folder on the server inside the folder the sheet shows. A name the server cannot take (empty, dot segments, slashes or control characters) SHALL be refused with "This name can't be used.". (D46)

#### Scenario: Creating a target folder

- **WHEN** the user taps "New folder", enters "Italy" and taps "Create"
- **THEN** the folder Italy is created on the server and can be chosen as target

#### Scenario: Invalid folder name

- **WHEN** the user enters a name with a slash
- **THEN** no folder is created and the app shows "This name can't be used."

### Requirement: Name conflicts ask per file

When an image with the same name is already in the target folder, the app SHALL ask "IMG_2524.jpg is already in Italy" with the dates and sizes of both files and the stacked buttons "Keep both" (filled), "Replace the one in Italy" and "Skip this image", plus a checkbox "Do the same for the other conflict" (or conflicts) when more follow. (D46)

#### Scenario: Keep both

- **WHEN** the user taps "Keep both" for `IMG_1.jpg`
- **THEN** the moved file is named `IMG_1 (2).jpg` in the target folder

#### Scenario: Replace

- **WHEN** the user taps "Replace the one in Italy"
- **THEN** the moved image replaces the file in Italy

#### Scenario: Skip with "do the same"

- **GIVEN** three images of the move have conflicts
- **WHEN** the user ticks "Do the same for the other conflicts" and taps "Skip this image"
- **THEN** all three stay where they are without further questions

### Requirement: Safe replace

A replace SHALL never overwrite a folder, and "do the same for the other conflicts" with Replace SHALL never replace an image that was moved by the same move.

#### Scenario: Conflict with a folder of the same name

- **WHEN** the target contains a folder with the name of the moved image
- **THEN** the app does not replace that folder

### Requirement: Undo a move

The snackbar after a move SHALL offer Undo, which moves the images back to their folder in reverse order. After a replace, Undo SHALL move the image back; the replaced file stays in the Nextcloud trash bin. (D46)

#### Scenario: Undoing a move

- **GIVEN** the user moved three images to Italy
- **WHEN** the user taps Undo
- **THEN** the three images are back in their original folder

### Requirement: Delete server images

Delete SHALL delete the images on the server with WebDAV `DELETE`, which puts them in the Nextcloud trash bin, and then show the snackbar "1 image moved to the Nextcloud trash bin" (or "3 images moved to the Nextcloud trash bin") with Undo. (D46)

#### Scenario: Deleting one image

- **WHEN** the user chooses Delete in the context menu of one server image
- **THEN** the image is removed from the folder
- **AND** a snackbar says "1 image moved to the Nextcloud trash bin" with Undo

#### Scenario: Deleting a selection

- **GIVEN** three server images are selected
- **WHEN** the user chooses Delete
- **THEN** all three are deleted and the snackbar says "3 images moved to the Nextcloud trash bin"

### Requirement: Undo a delete from the trash bin

Undo after a delete SHALL restore the images from the Nextcloud trash bin to their folder, found by their file id, and by their path only if the file id is unknown. (D46)

#### Scenario: Undoing a delete

- **GIVEN** the user deleted three server images
- **WHEN** the user taps Undo
- **THEN** the three images are restored from the trash bin and shown in the folder again

### Requirement: Moving and deleting need a connection

Without a network, moving and deleting SHALL be refused with "You're offline. Moving needs a connection to your server." or "You're offline. Deleting needs a connection to your server.". (D46)

#### Scenario: Moving offline

- **WHEN** the user chooses "Move to folder..." without a network
- **THEN** the app shows "You're offline. Moving needs a connection to your server." and moves nothing

#### Scenario: Deleting offline

- **WHEN** the user chooses Delete without a network
- **THEN** the app shows "You're offline. Deleting needs a connection to your server." and deletes nothing
