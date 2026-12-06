# media-index Specification

## Purpose

The local index of the phone's images that every local view reads: which images it holds, how it is built and kept in sync with MediaStore, and how each image's date is resolved.

## Requirements

### Requirement: Supported image types

The app SHALL index only images of the types JPEG, PNG, WebP, HEIC/HEIF and GIF (shown as a still image). Videos and other types MUST NOT be indexed. (D8)

#### Scenario: Supported image

- **WHEN** MediaStore lists a WebP image
- **THEN** the image is in the index

#### Scenario: Video

- **WHEN** MediaStore lists a video
- **THEN** the video is not in the index and appears in no view

### Requirement: Pending and trashed images left out

The app MUST NOT index images that are still being written or that are in the system trash.

#### Scenario: Image in the system trash

- **WHEN** an image is moved to the system trash
- **THEN** it is removed from the index at the next sync and appears in no view

### Requirement: Images on every volume

The app SHALL index images on every storage volume MediaStore reports, including SD cards, and track the sync state of each volume separately.

#### Scenario: Image on an SD card

- **GIVEN** an SD card with images is inserted
- **WHEN** the index is synced
- **THEN** the images on the SD card are in the index

### Requirement: Full scan on first start

The app SHALL build the index with a full scan of MediaStore the first time it has photo access. (D6)

#### Scenario: First start with access

- **GIVEN** the app has never indexed
- **WHEN** the user grants photo access
- **THEN** a full scan runs in the background and fills the index

### Requirement: Incremental sync on app start

The app SHALL run an incremental sync on each later app start, which only reads the images MediaStore changed since the last sync. (D6)

#### Scenario: Later start

- **GIVEN** the index was built before
- **WHEN** the app starts
- **THEN** an incremental sync runs, not a full scan

### Requirement: Sync on MediaStore changes

The app SHALL start an incremental sync when MediaStore reports a change, debounced by 2 seconds, so that a burst of changes starts one sync. A new or deleted photo MUST show in the index within seconds. (D6)

#### Scenario: New photo

- **WHEN** the user takes a photo while the app is running
- **THEN** the photo is in the index within a few seconds

#### Scenario: Burst of changes

- **WHEN** another app adds 20 images within one second
- **THEN** one sync runs for all of them

### Requirement: Deleted images removed

The app SHALL remove from the index every image that MediaStore no longer lists, at the next sync. (D6)

#### Scenario: Photo deleted by another app

- **GIVEN** an image is in the index
- **WHEN** another app deletes it
- **THEN** it is removed from the index at the next sync

### Requirement: Full scan after a MediaStore version change

The app SHALL run a full scan instead of an incremental sync when the MediaStore version of a volume changed since the last sync, because its change numbers are then no longer valid. (D6)

#### Scenario: MediaStore rebuilt

- **GIVEN** the index was built before
- **WHEN** the MediaStore version of the volume changed and a sync starts
- **THEN** a full scan runs

### Requirement: Rebuild after an access change

The app SHALL rebuild the index with a full scan when its media access level changes and whenever the system permission dialog or photo selection closes. (D15)

#### Scenario: From partial to full access

- **GIVEN** the app has partial access
- **WHEN** the user allows all photos
- **THEN** a full scan runs and the index holds all photos

### Requirement: Indexing in the background

The app SHALL index in the background, so that a sync finishes when the user leaves the app. A failed sync MUST be retried later, except when the app has no media access, where retrying cannot help.

#### Scenario: Leaving the app during the first scan

- **WHEN** the user leaves the app while the first scan runs
- **THEN** the scan still finishes

#### Scenario: Scan failure

- **WHEN** a sync fails for a reason other than missing access
- **THEN** it is retried later

### Requirement: Indexing changes no file

The app MUST only read images when indexing; it never changes, moves or copies an image file to build the index.

#### Scenario: Index built

- **WHEN** a full scan has run
- **THEN** no image file on the phone was changed

### Requirement: Date of an image

The app SHALL date each image by MediaStore's `DATE_TAKEN`; if that is missing, by the EXIF `DateTimeOriginal` (with `OffsetTimeOriginal` when present); if that is missing too, by `DATE_MODIFIED`. (D7)

#### Scenario: Date taken known

- **WHEN** an image has a `DATE_TAKEN`
- **THEN** that is its date

#### Scenario: Only EXIF date

- **WHEN** an image has no `DATE_TAKEN` but an EXIF `DateTimeOriginal`
- **THEN** the EXIF date is its date

#### Scenario: No date at all

- **WHEN** an image has neither `DATE_TAKEN` nor an EXIF date
- **THEN** its modification date is its date

### Requirement: Calendar day in the local time zone

The app SHALL derive each image's calendar day from its date in the device's time zone at the time the image is indexed. A later time zone change MUST NOT change the day of images that are not indexed again. (D7)

#### Scenario: Photo near midnight

- **GIVEN** the device is set to Central European Time
- **WHEN** an image taken at 23:30 UTC on 1 March is indexed
- **THEN** its calendar day is 2 March

### Requirement: Photo locations read in a second pass

The app SHALL read the GPS location of indexed JPEG, HEIF and WebP images in a second pass at the end of every sync, after the data the folder grids and the timeline need is stored, so that folders appear before locations are read. Images of other formats get no location.

#### Scenario: First index

- **GIVEN** photo location access is granted and the added folders hold geotagged JPEG images
- **WHEN** the first index runs
- **THEN** the folders and their images appear before the locations are read
- **AND** the images have their locations once the pass has finished

#### Scenario: PNG image

- **WHEN** an indexed PNG image is processed by the location pass
- **THEN** it has no location

### Requirement: Interrupted location pass continues

The app SHALL continue an interrupted location pass at the next sync with the images whose location was not read yet, without reading the finished ones again.

#### Scenario: Pass stopped halfway

- **GIVEN** the location pass stopped after half of the images
- **WHEN** the next sync runs
- **THEN** the pass reads only the images not read before

### Requirement: Location kept for unchanged files

The app SHALL keep the stored location of an image when a later scan finds the file with the same size and modification date, and SHALL read the location again when either changed.

#### Scenario: Unchanged file

- **WHEN** a sync finds an indexed image with the same size and modification date
- **THEN** its stored location stays and its file is not read again

#### Scenario: Changed file

- **WHEN** a sync finds an indexed image whose modification date changed
- **THEN** its location is read again in the next location pass

### Requirement: Locations read after a later grant

The app SHALL queue a sync, which ends with the location pass, when it notices that photo location access (`ACCESS_MEDIA_LOCATION`) was granted after the images were indexed.

#### Scenario: Grant from the map

- **GIVEN** the images were indexed without photo location access
- **WHEN** the user allows photo locations from the map
- **THEN** a sync runs and reads the locations of the indexed images

### Requirement: Index limited to the added folders

The index MUST hold only images of the added folders. For a volume without an added folder the app SHALL NOT query MediaStore and SHALL delete that volume's images from the index; for the other volumes it queries only the added folders' paths, for full scans, changes and the ID comparison. Without any added folder it reads no image data from MediaStore. (D55)

#### Scenario: No added folder

- **GIVEN** the app has photo access and no folder is added
- **WHEN** a sync runs
- **THEN** the app reads no image from MediaStore and the index is empty

#### Scenario: Last folder of a volume removed

- **GIVEN** the only added folder on the SD card is removed
- **WHEN** the re-index runs
- **THEN** MediaStore is not queried for the SD card and its images are deleted from the index
