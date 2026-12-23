# Delta: image-viewer

## MODIFIED Requirements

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
