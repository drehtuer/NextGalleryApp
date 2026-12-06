# Delta for accessibility

## Purpose

How the app works with a screen reader such as TalkBack, with large fonts and for users who cannot hit small targets or read low-contrast text.

## ADDED Requirements

### Requirement: Thumbnails say their name and date

A thumbnail SHALL be announced by a screen reader with its file name and its date, with English month names (for example "IMG_1042.jpg, 6 Nov 2026").

#### Scenario: Focusing a thumbnail

- **WHEN** TalkBack focuses a thumbnail in the folder grid or the timeline
- **THEN** it reads the image's file name and the date the image was taken

### Requirement: Thumbnails say their state

A thumbnail SHALL also announce its state: while selecting, whether it is "Selected"; "Not shown in this view" when it is greyed out in the selection overview; "Could not be loaded" when its thumbnail failed; and, while signed in, its upload state.

#### Scenario: Thumbnail while selecting

- **GIVEN** a selection is active
- **WHEN** TalkBack focuses a selected thumbnail
- **THEN** it reads "Selected" in addition to the name and date

#### Scenario: Greyed-out thumbnail

- **WHEN** TalkBack focuses a greyed-out image in the selection overview
- **THEN** it reads "Not shown in this view"

#### Scenario: Failed thumbnail

- **WHEN** a thumbnail could not be loaded and TalkBack focuses it
- **THEN** it reads "Could not be loaded"

### Requirement: Every action has a name

Every button and action SHALL have a name a screen reader reads, including icon-only buttons.

#### Scenario: Icon-only button

- **WHEN** TalkBack focuses an icon-only button such as Share, Delete or Settings
- **THEN** it reads the action's name

### Requirement: Long-press says what it does

A control with a long-press action SHALL tell the screen reader what the long-press does: "Select" on local thumbnails, opening the menu on server images.

#### Scenario: Long-press on a local thumbnail

- **WHEN** TalkBack focuses a thumbnail in the folder grid or the timeline
- **THEN** it announces that a long-press selects the image

### Requirement: Touch targets of at least 48 dp

Every interactive control SHALL have a touch target of at least 48 × 48 dp. Where the visible control is smaller, as with breadcrumbs and pen swatches, the touch target SHALL surround it.

#### Scenario: Small visual control

- **WHEN** the user taps just outside the drawn shape of a breadcrumb or a pen swatch, within 48 dp
- **THEN** the tap reaches that control

### Requirement: Readable text contrast

The text colour roles SHALL meet WCAG AA contrast against their backgrounds in every accent colour and in both light and dark mode.

#### Scenario: Any accent and mode

- **WHEN** the user picks any of the five accents in light or dark mode
- **THEN** all text in the app meets WCAG AA contrast against its background

### Requirement: Font scaling up to 200 %

The app SHALL remain usable at a system font scale of 200 %; the bottom navigation labels SHALL stay on one line.

#### Scenario: Largest font

- **GIVEN** the system font size set to 200 %
- **WHEN** the user opens the app
- **THEN** the "Nextcloud" tab label and the other tab labels each fit on one line
- **AND** all screens can still be read and used

### Requirement: Scrollbars work without dragging

The fast scrollbar of the folder grid and the timeline's date rail SHALL each be a slider for a screen reader: it reads the position (in the timeline, the date there) and accepts setting the position and scrolling forward and backward. The date rail's own date labels SHALL be hidden from the screen reader, because the slider says the same.

#### Scenario: Reading the timeline position

- **WHEN** TalkBack focuses the timeline's date rail
- **THEN** it reads the date at the current position

#### Scenario: Moving with accessibility actions

- **WHEN** a screen reader user scrolls the scrollbar forward or sets its position
- **THEN** the grid jumps to that position

### Requirement: Alternatives to gesture-only controls

Where a control can only be used by sight and gesture, the app SHALL offer another way to the same information or result: map clusters cannot be reached with TalkBack, but a photo's place SHALL be readable in the viewer's details and every photo SHALL be reachable in the folder and timeline views; rotating and scaling in the editor SHALL use ordinary buttons and fields. Cropping and drawing need sight.

#### Scenario: Place without the map

- **WHEN** a screen reader user wants to know where a photo was taken
- **THEN** the viewer's details read the place name

#### Scenario: Rotating without gestures

- **WHEN** a screen reader user edits an image
- **THEN** rotating and scaling can be done with buttons and text fields
