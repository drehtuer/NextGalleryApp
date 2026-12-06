# Delta for media-index

## ADDED Requirements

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
