# local-selection Specification

## Purpose

The one selection of local images that the whole app shares: how it starts, changes and ends, the selection bar, and the selection overview that lists everything selected.

## Requirements

### Requirement: One app-wide selection

The app SHALL keep a single selection of local images for the whole app. A selected image SHALL stay selected when the user opens another folder or switches between the Folders, Timeline and Map tabs, even where the current view cannot show it. (D33)

#### Scenario: Selection survives switching folders

- **GIVEN** image A in folder "Camera" is selected
- **WHEN** the user goes back, opens folder "Screenshots" and long-presses image B
- **THEN** the selection bar shows "2 selected"
- **AND** image A is still marked as selected when the user opens "Camera" again

### Requirement: Long-press starts selecting

A long-press on a thumbnail in a local grid SHALL select that image and start selecting, as in Material 3 galleries. (D49)

#### Scenario: Long-press with nothing selected

- **GIVEN** nothing is selected
- **WHEN** the user long-presses a thumbnail in a folder grid
- **THEN** the image is selected
- **AND** the selection bar replaces the top bar and shows "1 selected"

### Requirement: Select action

The Select action in the top bar of a local grid SHALL start selecting with nothing selected yet. (D49)

#### Scenario: Select from the top bar

- **GIVEN** nothing is selected
- **WHEN** the user taps Select in the top bar of a folder grid
- **THEN** the selection bar shows "0 selected"
- **AND** the next tap on a thumbnail selects that image instead of opening it

### Requirement: Tap changes the selection

While the user is selecting, a tap on a thumbnail SHALL select or deselect that image instead of opening it.

#### Scenario: Tap an unselected image

- **GIVEN** the user is selecting and image A is not selected
- **WHEN** the user taps image A
- **THEN** image A is selected and the viewer does not open

#### Scenario: Tap a selected image

- **GIVEN** the user is selecting and image A is selected
- **WHEN** the user taps image A
- **THEN** image A is no longer selected

### Requirement: Selection bar shows the total

While the user is selecting, the selection bar SHALL replace the top bar and show the number of selected images in the whole app as "N selected", with a close button. (D33)

#### Scenario: Count across folders

- **GIVEN** 3 images in "Camera" and 2 images in "Screenshots" are selected
- **WHEN** the folder grid of "Screenshots" is open
- **THEN** the selection bar shows "5 selected"

### Requirement: Selected thumbnails are marked

A grid SHALL mark each selected thumbnail with a 3 dp accent border and a filled accent disc with a check at the top right, and while the user is selecting, show an empty white ring on a dark backing on the thumbnails that are not selected.

#### Scenario: Marks while selecting

- **GIVEN** the user is selecting and image A is selected, image B is not
- **WHEN** both are on screen
- **THEN** image A shows the accent border and the disc with a check
- **AND** image B shows the empty ring

### Requirement: Select all

Select all in the selection bar SHALL add every image of the open view to the selection, including images not loaded yet, and keep the images selected elsewhere.

#### Scenario: Select all in a folder

- **GIVEN** image A in "Camera" is selected and the folder "Screenshots" with 40 images is open
- **WHEN** the user taps Select all
- **THEN** all 40 images of "Screenshots" are selected
- **AND** the selection bar shows "41 selected"

### Requirement: Clearing the selection

The close button of the selection bar and the system Back action SHALL clear the whole selection and end selecting. While the user is selecting, Back SHALL clear the selection before it leaves the screen.

#### Scenario: Back while selecting

- **GIVEN** the folder grid of "Camera" is open and 3 images are selected
- **WHEN** the user presses Back
- **THEN** nothing is selected and the top bar is shown again
- **AND** the folder grid of "Camera" stays open

#### Scenario: Close button

- **GIVEN** images in two folders are selected
- **WHEN** the user taps the close button of the selection bar
- **THEN** no image in either folder is selected

### Requirement: Selection is not kept after the process ends

The selection SHALL live in memory only and SHALL be empty after Android ended the app's process. (D33)

#### Scenario: Process killed

- **GIVEN** images are selected and the app is in the background
- **WHEN** Android ends the app's process and the user returns to the app
- **THEN** nothing is selected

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

### Requirement: Map context greys out images without a location

The app SHALL grey out, in the selection overview opened from the map, every selected image that has no location, because the map cannot show it; the actions still apply to the whole selection. (D33)

#### Scenario: Overview from the map

- **GIVEN** the selection holds three geotagged images and two images without a location
- **WHEN** the user opens the selection overview from the map
- **THEN** the two images without a location are greyed out
- **AND** sharing from the overview shares all five images
