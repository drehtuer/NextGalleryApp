# Delta for indexed-folders

## ADDED Requirements

### Requirement: No folders on a new installation

The app SHALL start with no added folders on a new installation and show no images until the user adds a folder. The folder list then shows a photo icon, "No folders added", "You choose which folders NextGallery shows. Add a folder to see its photos here." and an "Add folder" button that opens Settings > Folders. (D55)

#### Scenario: First start

- **GIVEN** a new installation with photo access
- **WHEN** the user opens the Folders tab
- **THEN** it shows "No folders added" and an "Add folder" button

#### Scenario: Add folder button

- **GIVEN** the folder list shows "No folders added"
- **WHEN** the user taps "Add folder"
- **THEN** Settings > Folders opens

### Requirement: Added folders without images

The app SHALL show a photo icon, "No photos in your folders", "The folders you added have no photos, or they are still being read." and a "Manage folders" button that opens Settings > Folders, when folders are added but none of them has indexed images. (D55)

#### Scenario: Empty added folder

- **GIVEN** the only added folder has no images
- **WHEN** the user opens the Folders tab
- **THEN** it shows "No photos in your folders" and a "Manage folders" button

### Requirement: Folders settings screen

The app SHALL show in Settings > Folders the text "NextGallery only shows the folders you add here, with their subfolders. Removing a folder only hides it in NextGallery. No file is touched.", then each added folder with its name and path, on an SD card with the volume before the path, and a "Remove" text button, or "No folders added." when there are none. (D55)

#### Scenario: Folder on an SD card

- **GIVEN** the user added the folder `DCIM` on an SD card
- **WHEN** the user opens Settings > Folders
- **THEN** the row shows the name, and the volume before the path

#### Scenario: No folders

- **GIVEN** no folder is added
- **WHEN** the user opens Settings > Folders
- **THEN** it shows "No folders added."

### Requirement: Adding a folder with the system picker

The app SHALL open the system folder picker when the user taps "Add folder" in Settings > Folders, and add the chosen folder. The picker only chooses a path: the app MUST NOT keep a URI permission for it, and reads its images from MediaStore with the media permissions it has. (D55)

#### Scenario: Adding the camera folder

- **WHEN** the user taps "Add folder" and chooses `DCIM/Camera` in the picker
- **THEN** `DCIM/Camera` is listed in Settings > Folders and its images appear after the re-index

#### Scenario: No URI permission kept

- **WHEN** the user has added a folder
- **THEN** the app holds no persisted URI permission for it

### Requirement: Adding a folder twice

The app SHALL ignore a folder that is already added when the user picks it again.

#### Scenario: Same folder again

- **GIVEN** `DCIM/Camera` is added
- **WHEN** the user picks `DCIM/Camera` in the picker again
- **THEN** it is listed once

### Requirement: Folder that cannot be added

The app SHALL show, in the error colour, "This folder can't be added. Choose a folder on the phone's storage or on an SD card, not the top level of the storage." when the picker returns a choice it cannot map to a volume and a path, such as a storage root or a folder of another provider. (D55)

#### Scenario: Storage root

- **WHEN** the picker returns the top level of the phone's storage
- **THEN** the message is shown and no folder is added

### Requirement: Note on hidden folders

The app SHALL show in Settings > Folders the note "Android's folder picker doesn't offer every folder, such as the top level of the storage or the Download folder itself. Inside an added folder, Android hides folders with a .nomedia file, and NextGallery hides folders whose name starts with a dot." (D53, D55)

#### Scenario: Note shown

- **WHEN** the user opens Settings > Folders
- **THEN** the note about the folders the picker does not offer and the hidden folders is shown

### Requirement: Only images of added folders

The app SHALL index an image only if it is on the same volume as an added folder and in that folder or below it. Each subfolder with images shows as its own folder in the folder list. (D55)

#### Scenario: Subfolder of an added folder

- **GIVEN** `Pictures` is added
- **WHEN** the index is synced
- **THEN** the images of `Pictures/Holiday` are indexed and `Holiday` is its own folder in the folder list

#### Scenario: Folder outside the added folders

- **GIVEN** only `DCIM/Camera` is added
- **WHEN** the index is synced
- **THEN** the images of `Pictures/Screenshots` are not indexed

#### Scenario: Same path on another volume

- **GIVEN** `DCIM` is added on the phone's storage
- **WHEN** an SD card has images in its own `DCIM`
- **THEN** the SD card's images are not indexed

#### Scenario: Added folder with a .nomedia file

- **WHEN** the user adds a folder that contains a `.nomedia` file
- **THEN** it shows no images

### Requirement: Dot folders below an added folder

The app MUST NOT index images in a folder whose name starts with a dot below an added folder. A folder starting with a dot that the user added on purpose is shown. (D55)

#### Scenario: WhatsApp status images

- **GIVEN** `WhatsApp/Media` is added
- **WHEN** the index is synced
- **THEN** the images of `WhatsApp/Media/.Statuses` are not indexed

#### Scenario: Dot folder added on purpose

- **WHEN** the user adds `WhatsApp/Media/.Statuses` itself
- **THEN** its images are indexed

### Requirement: Removing a folder

The app SHALL remove an added folder when the user taps its "Remove" button, without a confirmation. Its images MUST then leave every view after the re-index, and no file on the phone is changed. Adding the folder again brings them back. (D55)

#### Scenario: Removing the camera folder

- **GIVEN** `DCIM/Camera` is added
- **WHEN** the user taps "Remove" on it
- **THEN** after the re-index its images are gone from the folder list, the timeline and the map, and the files are still on the phone

### Requirement: Re-index after an added folder change

The app SHALL run one full scan about 2 seconds after the added folders change, also when the user leaves the app right after the change. Until that scan has finished the views show the previous state. (D55)

#### Scenario: Two folders added quickly

- **WHEN** the user adds two folders within 2 seconds
- **THEN** one full scan runs for both

### Requirement: Images moved out of the added folders

The app SHALL remove an image from the index at the next sync when it is moved out of the added folders or into a dot folder below one. (D55)

#### Scenario: Image moved to another folder

- **GIVEN** only `DCIM/Camera` is added and one of its images is in the index
- **WHEN** another app moves the image to `Pictures`
- **THEN** it is removed from the index at the next sync

### Requirement: Added folders with partial access

The app SHALL show an image under partial access only if the user selected it and it is in an added folder. (D15, D55)

#### Scenario: Selected image outside the added folders

- **GIVEN** the app has partial access and the user selected an image in `Pictures`
- **WHEN** only `DCIM/Camera` is added
- **THEN** the image is not shown

### Requirement: No migration of folder rules

The app MUST NOT carry folder rules or exclude patterns of an earlier version over. After an update from a version with folder rules, it starts with no added folders and its index empties. (D55)

#### Scenario: Update over a build with folder rules

- **GIVEN** an installed build with folder rules and a filled index
- **WHEN** the app is updated and opened
- **THEN** it has no added folders, and the folder list, the timeline and the map show no images

## REMOVED Requirements

### Requirement: Default excluded folders

**Reason**: Replaced by added folders (D55): nothing is indexed unless the user adds it, and dot folders below an added folder are left out, which covers WhatsApp's `.Statuses`.

**Migration**: Add the wanted folders in Settings > Folders. `Android/data` cannot be added through the system picker.

### Requirement: Images moved into an excluded folder

**Reason**: There are no excluded folders since D55.

**Migration**: Covered by "Images moved out of the added folders".

### Requirement: Folder rules screen

**Reason**: Replaced by added folders (D55); the app no longer lists the phone's folders by itself.

**Migration**: Settings > Folders lists the added folders; add folders with the system picker. Existing rules are not migrated.

### Requirement: Nearest folder rule decides

**Reason**: Folder rules are removed (D55).

**Migration**: Add the folders to show; a subfolder of a folder that is not added can be added on its own.

### Requirement: Exclude patterns

**Reason**: Exclude patterns are removed (D55).

**Migration**: Add only the folders to show; folders below an added folder can be hidden by a name that starts with a dot.

### Requirement: Default excludes are removable rules

**Reason**: There are no default excludes since D55; a new installation has no folders.

**Migration**: None needed.

### Requirement: Re-index after a rule change

**Reason**: Folder rules are removed (D55).

**Migration**: Covered by "Re-index after an added folder change".

### Requirement: Note on .nomedia folders

**Reason**: The screen no longer lists folders by itself (D55), so the note about unlisted `.nomedia` folders does not apply.

**Migration**: Covered by "Note on hidden folders".
