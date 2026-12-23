# image-viewer Specification

## Purpose

The full-screen viewer for local images: opening it from a grid, swiping, zooming, showing and hiding its controls, the info sheet, and images that other apps open in NextGallery.

## Requirements

### Requirement: Opening the viewer

When the user is not selecting, a tap on a thumbnail SHALL open the full-screen viewer on that image, also far down a large folder. The viewer SHALL hide the bottom navigation, and Back SHALL return to the grid it was opened from.

#### Scenario: Open from a folder grid

- **GIVEN** nothing is selected and the folder grid of "Camera" is open
- **WHEN** the user taps the 3 000th image
- **THEN** the viewer opens showing that image, without the bottom navigation

#### Scenario: Back to the grid

- **GIVEN** the viewer was opened from the folder grid of "Camera"
- **WHEN** the user presses Back
- **THEN** the folder grid of "Camera" is shown with the bottom navigation and the system bars

### Requirement: Swiping through the caller's images

The viewer SHALL let the user swipe between images in the same list and order as the view it was opened from; opened from a folder grid, that is the folder's images, newest first.

#### Scenario: Swipe to the next image

- **GIVEN** the viewer shows an image of "Camera"
- **WHEN** the user swipes to the left
- **THEN** the viewer shows the next older image of "Camera"

#### Scenario: End of the folder

- **GIVEN** the viewer shows the oldest image of "Camera"
- **WHEN** the user swipes to the left
- **THEN** the viewer stays on that image

### Requirement: Zoom

The viewer SHALL zoom with a pinch and with a double tap, and SHALL show very large images at full detail when zoomed in by loading only the visible part at full resolution, without running out of memory. Panning a zoomed image SHALL NOT switch to another image before its edge is reached. (D9)

#### Scenario: Double tap

- **WHEN** the user double-taps an image in the viewer
- **THEN** the image zooms in around the tapped point
- **AND** a second double tap zooms back out

#### Scenario: Very large image

- **GIVEN** an image of 100 megapixels
- **WHEN** the user zooms into a detail
- **THEN** the detail is shown sharp and the app does not crash

### Requirement: Hiding the controls

A tap on the image SHALL hide the viewer's top bar together with the system bars, and the next tap SHALL show them again.

#### Scenario: Tap toggles the controls

- **GIVEN** the viewer shows its top bar
- **WHEN** the user taps the image once
- **THEN** the top bar, the status bar and the navigation bar are hidden
- **AND** another tap shows them again

### Requirement: Viewer top bar

The viewer's top bar SHALL show a back button, the image's file name, and the actions Share, Delete and Details for the image on screen.

#### Scenario: Top bar content

- **WHEN** the viewer shows the image "IMG_2041.jpg"
- **THEN** the top bar shows back, "IMG_2041.jpg", Share, Delete and Details

### Requirement: Info sheet

The Details action SHALL open a sheet with label and value rows for the image on screen: name, date, size, resolution, type, folder, location, camera, exposure, aperture, ISO and focal length. A value the image does not have SHALL be left out together with its label.

#### Scenario: Photo with camera data

- **GIVEN** a JPEG with EXIF camera make, model, exposure time and ISO
- **WHEN** the user taps Details
- **THEN** the sheet shows these values with the date, size, resolution and folder

#### Scenario: Missing values

- **GIVEN** a screenshot without location and camera data
- **WHEN** the user taps Details
- **THEN** the sheet has no Location, Camera, Exposure, Aperture, ISO or Focal length row

### Requirement: Image disappears while open

When the image on screen disappears from the index, for example because another app deleted it, the viewer SHALL show the next image in its place, and SHALL close when no image is left.

#### Scenario: Deleted by another app

- **GIVEN** the viewer shows image A of a folder with more images
- **WHEN** another app deletes image A and the index is synced
- **THEN** the viewer shows the image that followed A

#### Scenario: Last image deleted

- **GIVEN** the viewer shows the only image of a folder
- **WHEN** the image is deleted
- **THEN** the viewer closes

### Requirement: Images opened from other apps

When another app opens an image content URI in NextGallery ("Open with"), or a camera app asks to review a photo, the app SHALL show only that image, zoomable, without info, share or delete, also when the image is not in the index and when no media permission was granted.

#### Scenario: Open with from a file manager

- **GIVEN** NextGallery has no media permission
- **WHEN** the user opens a JPEG from a file manager with NextGallery
- **THEN** the image is shown full screen and can be zoomed
- **AND** no top bar with actions is shown

#### Scenario: Last photo opened from a camera app

- **GIVEN** a camera app that asks Android for an app to review the photo just taken
- **WHEN** the user taps the photo's thumbnail there and chooses NextGallery
- **THEN** NextGallery shows that photo alone, zoomable
