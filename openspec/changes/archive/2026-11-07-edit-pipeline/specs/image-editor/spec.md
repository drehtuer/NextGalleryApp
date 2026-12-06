# Delta for image-editor

## Purpose

The editor rotates, crops, scales and draws on local JPEG and PNG images without touching the original until the user saves, and saves a new copy or overwrites the original with its EXIF data kept.

## ADDED Requirements

### Requirement: Edit offered for JPEG and PNG only

The viewer SHALL offer the Edit action for local JPEG and PNG images only; HEIC/HEIF, WebP, GIF and other formats can be viewed, shared and deleted, but MUST NOT offer Edit. (D29)

#### Scenario: JPEG image

- **WHEN** the user views a local JPEG image
- **THEN** the viewer's top bar shows Edit
- **AND** tapping it opens the editor on that image

#### Scenario: HEIC image

- **WHEN** the user views a local HEIC image
- **THEN** the viewer's top bar shows no Edit action

### Requirement: Editor screen

The editor SHALL be black in every theme and SHALL show a top bar with close, undo, redo and a "Save" button, and the tools Rotate, Crop, Scale and Draw at the bottom as icon and label. Undo and redo SHALL be dimmed while there is nothing to undo or redo. (D50)

#### Scenario: Freshly opened

- **WHEN** the user opens the editor on an image
- **THEN** the image is shown on black with the four tools
- **AND** undo and redo are dimmed

### Requirement: Rotate

The editor SHALL turn the image by 90° clockwise each time the user taps Rotate; Rotate is an action and does not stay selected as a tool.

#### Scenario: Rotate twice

- **WHEN** the user taps Rotate twice on a landscape image
- **THEN** the preview shows the image upside down, still in landscape

### Requirement: Crop

The editor SHALL show, while the Crop tool is active, a frame with thirds lines and corner and edge handles over the image, darken the area outside it, and offer the aspect chips Free, Original, 1:1, 4:3 and 16:9; 4:3 and 16:9 follow the image's orientation. The crop SHALL be applied when the user leaves the tool, takes another action or saves.

#### Scenario: 16:9 on an upright image

- **GIVEN** an upright image is open in the Crop tool
- **WHEN** the user picks 16:9
- **THEN** the frame takes the ratio 9:16

#### Scenario: Leaving the tool applies the crop

- **WHEN** the user drags a handle and then picks Rotate
- **THEN** the image is cropped to the frame before it is rotated
- **AND** undo can take the crop back

### Requirement: Scale

The editor SHALL open the dialog "Scale image" with Percent, Width and Height fields when the user picks Scale, SHALL keep the proportions by updating the other fields when one changes, and SHALL show the original and new size, such as "Proportions are kept. Original: 4000 × 3000 (12 MP), new: 3 MP.", with Cancel and Scale. (D50)

#### Scenario: Percent updates width and height

- **GIVEN** a 4000 × 3000 image
- **WHEN** the user enters 50 in Percent
- **THEN** Width shows 2000 and Height shows 1500
- **AND** the dialog says "Proportions are kept. Original: 4000 × 3000 (12 MP), new: 3 MP."

### Requirement: Draw

The editor SHALL let the user draw freehand strokes with the Draw tool, in one of six colours (white, black, coral, orange, green, blue) and a width from 1 to 64 px of the preview, 8 px by default; a stroke SHALL look on the saved image as it did on the screen.

#### Scenario: Stroke on the saved image

- **WHEN** the user draws an 8 px blue line across the preview and saves a copy
- **THEN** the copy shows a blue line at the same place, with the same thickness relative to the image

### Requirement: Undo and redo

The editor SHALL keep every edit as a step that the user can undo and redo, without changing the file until the user saves; a new edit after an undo SHALL drop the steps that could have been redone. (D12)

#### Scenario: Undo and redo a rotation

- **WHEN** the user rotates the image, taps undo and then redo
- **THEN** the preview shows the image unrotated after undo and rotated again after redo

#### Scenario: New edit after undo

- **WHEN** the user rotates, taps undo and then crops
- **THEN** redo is unavailable

### Requirement: Preview and saved image match

The editor SHALL render the preview from a reduced image of at most 2048 px on the longer side and SHALL render the saved image at full resolution with the same crop, rotation, scale and strokes. (D12)

#### Scenario: Large photo

- **GIVEN** a 4000 × 3000 photo cropped to its left half in the preview
- **WHEN** the user saves a copy
- **THEN** the copy is 2000 × 3000 and shows the same part of the image as the preview

### Requirement: Save as copy

The editor SHALL offer "Save as copy" first in the Save menu; it SHALL save the edited image as a new file in the same folder, named after the original (`IMG_1234.jpg` becomes `IMG_1234_edited.jpg`, then `IMG_1234_edited_2.jpg` if that name is taken), and the viewer SHALL then show the new copy, which appears in the gallery at once.

#### Scenario: First copy

- **WHEN** the user saves `IMG_1234.jpg` as a copy
- **THEN** `IMG_1234_edited.jpg` appears in the same folder
- **AND** the viewer shows the copy

#### Scenario: Name taken

- **GIVEN** `IMG_1234_edited.jpg` exists
- **WHEN** the user saves `IMG_1234.jpg` as a copy again
- **THEN** the copy is named `IMG_1234_edited_2.jpg`

### Requirement: Overwrite original

The editor SHALL ask for the system's confirmation before "Overwrite original" changes the file. After a confirmed overwrite the viewer SHALL return to the same image and show the new content; if the user declines, nothing changes.

#### Scenario: Confirmed overwrite

- **WHEN** the user picks "Overwrite original" and confirms the system dialog
- **THEN** the original file holds the edited image
- **AND** the viewer and the thumbnail show the new image

#### Scenario: Declined overwrite

- **WHEN** the user picks "Overwrite original" and declines the system dialog
- **THEN** the original file is unchanged and the edits stay in the editor

### Requirement: Output format

The editor SHALL save in the format of the source: JPEG at quality 95, PNG lossless. (D29)

#### Scenario: PNG source

- **WHEN** the user saves an edited PNG image as a copy
- **THEN** the copy is a PNG file

### Requirement: EXIF kept

The editor SHALL copy the source's EXIF data to the saved image, set its orientation to normal, and write the new dimensions; the saved image SHALL show upright when the source was rotated by its EXIF orientation. The location SHALL be kept when photo location access is granted. (D12)

#### Scenario: EXIF-rotated photo

- **GIVEN** a photo stored sideways with an EXIF orientation of 90°
- **WHEN** the user crops it and saves a copy
- **THEN** the copy shows upright, has the orientation normal and its new width and height in EXIF
- **AND** it keeps the camera model and the date taken of the source

#### Scenario: Location kept

- **GIVEN** photo location access is granted and the source has a GPS location
- **WHEN** the user saves a copy
- **THEN** the copy has the same GPS location

### Requirement: Refuse what does not fit in memory

The editor SHALL estimate the memory a scale or a full-resolution save needs and refuse it when it does not fit in the memory available, leaving the image unchanged and showing "This image needs about 480 MB of memory, but only 300 MB are available. Close other apps and try again." with the real numbers. It MUST NOT crash or lower the quality without the user asking. (D30)

#### Scenario: Scale too large

- **WHEN** the user scales an image to a size whose bitmaps need more memory than is available
- **THEN** the scale is not applied
- **AND** the message names the required and the available memory in MB

#### Scenario: Save too large

- **WHEN** the user saves an edit whose full-resolution render needs more memory than is available
- **THEN** nothing is saved and the same message is shown

### Requirement: Failed save keeps the photos safe

The editor SHALL leave the gallery unchanged when a save fails: a failed copy leaves no new file, and a failed overwrite puts the original back and shows "The image could not be saved. Your photos were not changed." If the original cannot be put back, it SHALL save the previous version as a new image in the same folder and say so.

#### Scenario: Copy fails

- **WHEN** writing a copy fails
- **THEN** no new file is left in the folder
- **AND** the editor shows "The image could not be saved. Your photos were not changed."

#### Scenario: Original cannot be restored

- **WHEN** an overwrite fails and putting the original back fails too
- **THEN** the previous version is saved as a new image in the same folder
- **AND** the editor shows "The image could not be saved, and the original may be damaged. Its previous version was saved as a new image in the same folder."

### Requirement: Unsaved changes

The editor SHALL ask "Discard your changes?" / "Your changes to IMG_2041.jpg haven't been saved and will be lost." with "Keep editing" and "Discard" when the user closes it or goes back with unsaved changes, and SHALL close without asking when there are none.

#### Scenario: Close with changes

- **GIVEN** the user rotated `IMG_2041.jpg`
- **WHEN** the user taps close
- **THEN** the dialog "Discard your changes?" appears
- **AND** "Keep editing" returns to the editor with the rotation kept

#### Scenario: Close without changes

- **WHEN** the user taps close without having edited
- **THEN** the editor closes at once

### Requirement: Image that cannot be edited

The editor SHALL show "This image can't be edited" instead of the image when the source cannot be decoded.

#### Scenario: Corrupt file

- **WHEN** the user opens the editor on a JPEG file that cannot be decoded
- **THEN** the editor shows "This image can't be edited"
