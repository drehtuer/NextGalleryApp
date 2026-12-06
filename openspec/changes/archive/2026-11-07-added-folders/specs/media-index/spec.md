# Delta for media-index

## ADDED Requirements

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
