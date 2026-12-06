# Delta for local-selection

## ADDED Requirements

### Requirement: Selection bar actions

While the user is selecting, the selection bar SHALL offer, after the count, the actions Select all, Show selection, Share and Delete. Share and Delete SHALL apply to the whole app-wide selection, including images the current view does not show. (D33)

#### Scenario: Delete across folders

- **GIVEN** 3 images in "Camera" and 2 in "Screenshots" are selected and the grid of "Screenshots" is open
- **WHEN** the user taps Delete in the selection bar and confirms the system dialog
- **THEN** all 5 images are moved to the trash
- **AND** the message reads "5 images moved to the trash"

#### Scenario: Share across folders

- **GIVEN** images in two folders are selected
- **WHEN** the user taps Share in the selection bar
- **THEN** the share sheet receives all selected images

### Requirement: Deleted images leave the selection

Images that the user deleted SHALL be removed from the selection once the delete is confirmed.

#### Scenario: Selection after delete

- **GIVEN** 4 images are selected
- **WHEN** the user deletes them and confirms
- **THEN** none of them is selected any more

### Requirement: Selection overview

Show selection in the selection bar SHALL open the selection overview: a screen with the top bar "Selection" and a grid of all selected images in the whole app, newest first. (D33)

#### Scenario: Open the overview

- **GIVEN** 3 images in "Camera" and 2 in "Screenshots" are selected
- **WHEN** the user taps Show selection
- **THEN** the overview opens with the top bar "Selection" and shows all 5 images

### Requirement: Greyed-out images in the overview

The overview SHALL grey out the selected images the view it was opened from cannot show; opened from a folder grid, these are the images of other folders. A note above the grid SHALL give the total and the number greyed out, such as "5 selected in all folders. Greyed out: 2 in other folders, which this view can't open.", or only "5 selected in all folders." when none is greyed out. (D33)

#### Scenario: Opened from a folder

- **GIVEN** 3 images in "Screenshots" and 2 in "Camera" are selected
- **WHEN** the user opens the overview from the grid of "Screenshots"
- **THEN** the 2 images of "Camera" are greyed out
- **AND** the note reads "5 selected in all folders. Greyed out: 2 in other folders, which this view can't open."

#### Scenario: Nothing greyed out

- **GIVEN** only images of "Screenshots" are selected
- **WHEN** the user opens the overview from the grid of "Screenshots"
- **THEN** no image is greyed out and the note gives only the total

### Requirement: Tapping in the overview deselects

A tap on an image in the selection overview SHALL remove it from the selection and from the overview.

#### Scenario: Remove one image

- **GIVEN** the overview shows 5 selected images
- **WHEN** the user taps one of them
- **THEN** the overview shows 4 images and the image is no longer selected anywhere

### Requirement: Overview actions

The selection overview's top bar SHALL offer Share and Delete for the whole selection, including the greyed-out images. (D33)

#### Scenario: Share from the overview

- **GIVEN** the overview shows 5 images, 2 of them greyed out
- **WHEN** the user taps Share
- **THEN** the share sheet receives all 5 images

### Requirement: Empty overview

When nothing is selected, the selection overview SHALL show "Nothing selected" with the detail "Long-press a photo in any folder to start selecting."

#### Scenario: Last image removed

- **GIVEN** the overview shows one image
- **WHEN** the user taps it
- **THEN** the overview shows "Nothing selected" and "Long-press a photo in any folder to start selecting."
