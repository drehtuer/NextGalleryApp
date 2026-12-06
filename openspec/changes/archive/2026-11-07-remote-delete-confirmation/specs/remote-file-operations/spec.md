# Delta for remote-file-operations

## MODIFIED Requirements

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

## ADDED Requirements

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
