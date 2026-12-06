# Delta for local-selection

## Purpose

The one selection of local images that the whole app shares: how it starts, changes and ends, the selection bar, and the selection overview that lists everything selected.

## ADDED Requirements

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
