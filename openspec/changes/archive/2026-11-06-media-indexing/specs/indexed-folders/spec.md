# Delta for indexed-folders

## Purpose

Which folders on the phone the app reads images from, and which folders it leaves out, so that only the images the user wants to see enter the index.

## ADDED Requirements

### Requirement: Default excluded folders

The app SHALL leave out the images in the folders `WhatsApp/Media/.Statuses` and `Android/data` and in their subfolders, and index the images of all other folders. A folder is matched by whole path segments, so a sibling whose name only starts with the same text is not left out.

#### Scenario: WhatsApp status images

- **WHEN** WhatsApp saves status images in `WhatsApp/Media/.Statuses`
- **THEN** they are not indexed

#### Scenario: Subfolder of an excluded folder

- **WHEN** an image is in a subfolder of `Android/data`
- **THEN** it is not indexed

#### Scenario: Sibling with the same start

- **WHEN** an image is in a folder `Android/database`
- **THEN** it is indexed

### Requirement: Images moved into an excluded folder

The app SHALL remove an image from the index at the next sync when it is moved into a folder that is left out.

#### Scenario: Image moved into an excluded folder

- **GIVEN** an image in `DCIM/Camera` is in the index
- **WHEN** another app moves it into `Android/data`
- **THEN** it is removed from the index at the next sync

### Requirement: Folders with a .nomedia file

The app MUST NOT show the images of a folder that contains a `.nomedia` file. MediaStore leaves such folders out of its image collection, and the app relies on that without a check of its own; MediaStore applies it at its next scan of the folder. (D6)

#### Scenario: Folder with a .nomedia file

- **GIVEN** a folder contains a `.nomedia` file and MediaStore has scanned it
- **WHEN** the index is synced
- **THEN** none of the folder's images are in the index
