# Delta for map

## Purpose

The Map tab shows the geotagged images of the added folders as clusters on an OpenStreetMap map, names them offline after the nearest town, and opens their images in the viewer.

## ADDED Requirements

### Requirement: Geotagged images as clusters

The app SHALL show every indexed image that has a location as part of a cluster marker on the Map tab, and SHALL leave images without a location off the map. The map MUST work without Google Play Services. (D23)

#### Scenario: Geotagged and untagged images

- **GIVEN** a folder with three geotagged images and two images without a location
- **WHEN** the user opens the Map tab
- **THEN** the markers on the map count three images in total
- **AND** the two images without a location appear on no marker

### Requirement: Clusters split on zoom

The app SHALL group images into clusters on a grid fixed to the world, so that clusters split into smaller ones when the user zooms in and do not change when the map is only moved.

#### Scenario: Zooming in splits a cluster

- **GIVEN** one cluster of images taken in two towns 50 km apart
- **WHEN** the user zooms in far enough
- **THEN** the map shows two clusters, one per town

#### Scenario: Panning keeps the clusters

- **WHEN** the user drags the map without changing the zoom
- **THEN** the clusters that stay on screen keep their position and image count

### Requirement: Cluster marker

The app SHALL draw a cluster as a circle with the cover photo of the cluster and a count pill, showing `999+` for more than 999 images, and SHALL give the marker a content description with the place and the image count, such as "near Bolzano, 128 images", or only the count without a town.

#### Scenario: Large cluster count

- **WHEN** a cluster holds 1,200 images
- **THEN** its count pill shows `999+`

#### Scenario: Marker description

- **WHEN** a cluster of 128 images is named after Bolzano
- **THEN** its content description is "near Bolzano, 128 images"

### Requirement: Start at the current location

The app SHALL open the map centred on the device's current location at zoom 8 and SHALL mark that location with a dot, when location access (`ACCESS_COARSE_LOCATION`) is granted. The location MUST come from the platform location service, not from Google Play Services. (D44)

#### Scenario: Location allowed

- **GIVEN** `ACCESS_COARSE_LOCATION` is granted and the device knows its position
- **WHEN** the map opens
- **THEN** it is centred on the current location at zoom 8
- **AND** the location dot is shown there

### Requirement: Start without a location

The app SHALL open the map on the centre of the largest cluster at zoom 8 when location access is not granted or no position is available. (D44)

#### Scenario: Location denied

- **GIVEN** `ACCESS_COARSE_LOCATION` is denied
- **WHEN** the map opens
- **THEN** it is centred on the area with the most geotagged images at zoom 8
- **AND** no location dot is shown

### Requirement: Location prompt only once

The app SHALL ask for `ACCESS_COARSE_LOCATION` the first time the map opens and SHALL NOT ask again when the map opens later. The "Show my location" button SHALL ask again when the permission is missing, and SHALL say "Your location isn't available right now." when no position can be found. (D44)

#### Scenario: First and second opening

- **WHEN** the user opens the map for the first time and declines the prompt
- **THEN** the map opens without the current location
- **AND** opening the map again shows no prompt

#### Scenario: Show my location without permission

- **GIVEN** `ACCESS_COARSE_LOCATION` is not granted
- **WHEN** the user taps "Show my location"
- **THEN** Android's location prompt appears
- **AND** after a grant the map moves to the current location at zoom 8

#### Scenario: No position available

- **GIVEN** location access is granted but the device has no position
- **WHEN** the user taps "Show my location"
- **THEN** the app shows "Your location isn't available right now."

### Requirement: Zoom and gestures

The app SHALL allow zoom levels from 0 (the whole globe) to 19 (OpenStreetMap's maximum), SHALL repeat the world horizontally, SHALL move the map with a one-finger drag, zoom with a two-finger pinch and move it with a two-finger drag, and SHALL always show zoom in, zoom out and "Show my location" buttons. (D44)

#### Scenario: Zoom limits

- **WHEN** the user taps zoom out at zoom 0
- **THEN** the zoom stays at 0
- **AND** tapping zoom in at zoom 19 keeps the zoom at 19

#### Scenario: World repeats

- **WHEN** the user drags the map east past the antimeridian
- **THEN** the map continues with the same world again instead of an empty area

### Requirement: OpenStreetMap tiles over HTTPS

The app SHALL load map tiles over HTTPS from the OpenStreetMap tile server by default, with a user agent that names the app and carries no personal data, SHALL cache tiles in the app's cache folder, and SHALL request tiles only while the map is shown. (D23)

#### Scenario: Default tile server

- **GIVEN** no tile server is set in Settings
- **WHEN** the map shows an area
- **THEN** the tiles are requested from `https://tile.openstreetmap.org/{z}/{x}/{y}.png` with the user agent `NextGalleryApp (Android, osmdroid)`

### Requirement: Tile server setting

The app SHALL offer a "Map" row in Settings ("Tile server") where the user can set the tile server address, SHALL accept only an `https://` address that contains `{z}`, `{x}` and `{y}`, and SHALL offer "Use OpenStreetMap" to go back to the default. (D23, D19)

#### Scenario: Custom tile server

- **WHEN** the user saves `https://tiles.example.org/{z}/{x}/{y}.png`
- **THEN** the map loads its tiles from that server

#### Scenario: Invalid address

- **WHEN** the user enters `http://tiles.example.org/{z}/{x}/{y}.png`
- **THEN** the app shows "The address must start with https:// and contain {z}, {x} and {y}."
- **AND** the address is not saved

### Requirement: Attribution on the map

The app SHALL show the attribution "© OpenStreetMap contributors" in a corner of the map.

#### Scenario: Attribution visible

- **WHEN** the map is shown
- **THEN** "© OpenStreetMap contributors" is visible below the map buttons

### Requirement: Offline place names for clusters

The app SHALL name a cluster after the nearest place within 30 km from the bundled GeoNames list of places with more than 15,000 inhabitants, SHALL name a merged cluster after its largest place with a town ("Near Bolzano and 7 more places"), and MUST NOT send locations over the network to find a name. (D45)

#### Scenario: Town within 30 km

- **WHEN** a cluster lies 10 km from Bolzano and holds no image near another town
- **THEN** its sheet title is "Near Bolzano"

#### Scenario: Merged cluster

- **WHEN** a cluster holds images near Bolzano, the largest place, and near 7 other places
- **THEN** its sheet title is "Near Bolzano and 7 more places"

#### Scenario: No town within 30 km

- **WHEN** no place of the list lies within 30 km of a cluster of 4 images
- **THEN** its sheet title is "4 images" and its subtitle is the coordinates, such as "72.50° N, 40.00° W"

### Requirement: Place name in the details sheet

The app SHALL show the location in the viewer's details sheet with the nearest place within 30 km from the bundled list and the coordinates, such as "near Desenzano del Garda, Italy · 45.62° N, 10.68° E", and only the coordinates when no place is within 30 km. (D45)

#### Scenario: Photo near a town

- **WHEN** the user opens the details of a photo taken near Desenzano del Garda
- **THEN** the location reads "near Desenzano del Garda, Italy · 45.62° N, 10.68° E"

#### Scenario: Photo far from any town

- **WHEN** the user opens the details of a photo taken more than 30 km from every listed place
- **THEN** the location shows only the coordinates

### Requirement: Cluster sheet

The app SHALL open a bottom sheet when the user taps a cluster, with the cluster's title, the image count as subtitle (or the coordinates when the title is the count), and a 4-column grid of the cluster's images with its own fast scrollbar.

#### Scenario: Tap a cluster

- **WHEN** the user taps a cluster of 128 images near Bolzano
- **THEN** a sheet opens titled "Near Bolzano" with the subtitle "128 images"
- **AND** it shows the 128 images in a 4-column grid with a fast scrollbar

### Requirement: Viewer from a cluster

The app SHALL open the viewer on the tapped image when the user taps an image in the cluster sheet, and the viewer SHALL swipe through exactly the images of that cluster.

#### Scenario: Swipe through a cluster

- **GIVEN** the sheet of a cluster of 5 images is open
- **WHEN** the user taps the second image and swipes
- **THEN** the viewer shows the images of that cluster and no other image

### Requirement: Selecting on the map

The app SHALL let the user select images in the cluster sheet with a long-press, change the selection with a tap while selecting, share and delete the selection, and open the selection overview from the map; the selection is the app-wide one. (D33)

#### Scenario: Select in the cluster sheet

- **WHEN** the user long-presses an image in the cluster sheet and taps another
- **THEN** both images are selected
- **AND** the selection bar shows "2 selected" with share and delete

### Requirement: Photo location card

The app SHALL show the card "See where your photos were taken" / "Android hides the location in photos until you allow it. NextGallery only reads it to place photos on the map." with "Not now" and "Allow" while photo location access (`ACCESS_MEDIA_LOCATION`) is not granted. "Allow" SHALL ask for the permission; "Not now" SHALL hide the card.

#### Scenario: Allow photo locations

- **GIVEN** `ACCESS_MEDIA_LOCATION` is not granted
- **WHEN** the user taps "Allow" on the card and grants the permission
- **THEN** the card disappears
- **AND** the map fills with the geotagged images once their locations are read

#### Scenario: Not now

- **WHEN** the user taps "Not now"
- **THEN** the card disappears and the map stays usable

### Requirement: No geotagged images card

The app SHALL show the card "No geotagged images" / "None of the photos in the folders you added has a location saved. Add more folders in Settings, or turn on location in your camera app to see new photos here." when photo location access is granted, indexing is not running and no indexed image has a location.

#### Scenario: Library without locations

- **GIVEN** photo location access is granted and indexing has finished
- **WHEN** no image in the added folders has a location
- **THEN** the map shows the "No geotagged images" card

#### Scenario: While indexing

- **WHEN** indexing is still running and no location has been read yet
- **THEN** the "No geotagged images" card is not shown

### Requirement: Map position kept

The app SHALL keep the map's position and zoom when the user returns to the map from the viewer, the selection overview or another tab.

#### Scenario: Back from the viewer

- **GIVEN** the user has moved the map to Bolzano at zoom 12
- **WHEN** the user opens an image from a cluster and goes back
- **THEN** the map shows Bolzano at zoom 12
