# remote-file-operations Specification

## Purpose

Reorganising images on the user's Nextcloud without a second app: moving them to another server folder, with name conflicts and read-only folders handled, and deleting them, each with Undo where the server allows it.

## Requirements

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

Delete SHALL first check whether the server's trash bin is on. With the trash bin on, it SHALL delete the images on the server with WebDAV `DELETE`, which puts them in the Nextcloud trash bin, without a dialog, and then show the snackbar "1 image moved to the Nextcloud trash bin" (or "3 images moved to the Nextcloud trash bin") with Undo. With the trash bin off or unknown, it SHALL ask before deleting. (D46, D56)

#### Scenario: Deleting one image

- **GIVEN** the server's trash bin is on
- **WHEN** the user chooses Delete in the context menu of one server image
- **THEN** the image is removed from the folder without a dialog
- **AND** a snackbar says "1 image moved to the Nextcloud trash bin" with Undo

#### Scenario: Deleting a selection

- **GIVEN** the server's trash bin is on and three server images are selected
- **WHEN** the user chooses Delete
- **THEN** all three are deleted and the snackbar says "3 images moved to the Nextcloud trash bin"

#### Scenario: Trash bin off

- **GIVEN** the server's trash bin is off
- **WHEN** the user chooses Delete
- **THEN** the dialog "Delete permanently?" appears and nothing is deleted yet

### Requirement: Undo a delete from the trash bin

Undo SHALL only be offered when the deleted images went to the Nextcloud trash bin. It SHALL restore them from the trash bin to their folder, found by their file id, and by their path only if the file id is unknown. (D46, D56)

#### Scenario: Undoing a delete

- **GIVEN** the user deleted three server images with the trash bin on
- **WHEN** the user taps Undo
- **THEN** the three images are restored from the trash bin and shown in the folder again

#### Scenario: Permanent delete

- **WHEN** the user deleted images after confirming "Delete permanently?"
- **THEN** the snackbar offers no Undo

### Requirement: Moving and deleting need a connection

Without a network, moving and deleting SHALL be refused with "You're offline. Moving needs a connection to your server." or "You're offline. Deleting needs a connection to your server.". (D46)

#### Scenario: Moving offline

- **WHEN** the user chooses "Move to folder..." without a network
- **THEN** the app shows "You're offline. Moving needs a connection to your server." and moves nothing

#### Scenario: Deleting offline

- **WHEN** the user chooses Delete without a network
- **THEN** the app shows "You're offline. Deleting needs a connection to your server." and deletes nothing

### Requirement: Confirm a permanent delete

With the trash bin off or unknown, Delete SHALL first show the dialog "Delete permanently?" with "The trash bin on your Nextcloud is off or couldn't be checked, so this image can't be restored." (for several: "so these 3 images can't be restored."), "Cancel" (filled) and "Delete" (text button in `error`). After deleting it SHALL show "3 images deleted" without Undo. (D56)

#### Scenario: Cancel

- **GIVEN** the dialog "Delete permanently?" is open
- **WHEN** the user taps "Cancel", taps outside the dialog or presses Back
- **THEN** the dialog closes and the images stay on the server

#### Scenario: Confirm

- **GIVEN** the dialog "Delete permanently?" is open for three images
- **WHEN** the user taps "Delete"
- **THEN** the three images are deleted on the server
- **AND** a snackbar says "3 images deleted" without Undo

### Requirement: Trash bin check

Before a delete, the app SHALL ask the server's capabilities (`ocs/v2.php/cloud/capabilities`) whether the trash bin is on, which it reports as `files.undelete = true`. A missing value, `false`, an unreadable or failed answer, or being logged out SHALL count as off. (D56)

#### Scenario: Trash bin app enabled

- **WHEN** the server's capabilities report `files.undelete = true`
- **THEN** Delete puts the images in the trash bin without a dialog

#### Scenario: Capabilities cannot be read

- **WHEN** the capabilities request fails or its answer cannot be read
- **THEN** Delete shows the dialog "Delete permanently?"

### Requirement: Trash bin answer kept for the session

The app SHALL keep a known answer of the trash bin check in memory for the signed-in account (server and user id) until the process ends, so only the first delete waits for it. A failed check SHALL NOT be kept, and the answer SHALL NOT be stored on disk; a change of the server setting is noticed after a restart. (D56)

#### Scenario: Second delete in a session

- **GIVEN** the app learned that the trash bin is on at the first delete
- **WHEN** the user deletes again in the same session
- **THEN** the app does not ask the server's capabilities again

#### Scenario: Check failed before

- **GIVEN** the trash bin check failed at the first delete
- **WHEN** the user deletes again
- **THEN** the app asks the server's capabilities again

#### Scenario: Other account

- **WHEN** the user signs in to another account and deletes
- **THEN** the app asks that server's capabilities instead of using the earlier answer

### Requirement: Confirmation closed on account change

An open "Delete permanently?" dialog SHALL close when the account changes, so it can never delete paths on the next account. (D56)

#### Scenario: Logout while the dialog is open

- **GIVEN** the dialog "Delete permanently?" is open
- **WHEN** the account is logged out or replaced
- **THEN** the dialog closes and nothing is deleted
