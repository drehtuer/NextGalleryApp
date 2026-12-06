# Delta for performance

## Purpose

The speed the app must reach with a large library: the D24 targets for start-up, scrolling, fast-scrolling and indexing, measured on the reference Pixel 10a.

## ADDED Requirements

### Requirement: Reference device and library size

The performance targets SHALL be measured on the reference Pixel 10a (Android 17) with a library of 50 000 images, using the release build with its Baseline Profile (D24).

#### Scenario: Measuring a target

- **WHEN** a performance target is checked
- **THEN** it is measured on the Pixel 10a with at least 50 000 images indexed, on a release-like build

### Requirement: Start to the first grid within 1 second

With an existing index, a warm start SHALL show the first grid in under 1 s (D24).

#### Scenario: Warm start

- **GIVEN** 50 000 images already indexed
- **WHEN** the user starts the app while its process is still cached
- **THEN** the first grid is shown in under 1 s

### Requirement: Scrolling without dropped frames

Scrolling the folder grid and swiping in the viewer SHALL drop no frames at the display's refresh rate with 50 000 images (D24).

#### Scenario: Scrolling a large folder

- **GIVEN** a folder of 45 000 images
- **WHEN** the user scrolls through its grid
- **THEN** no frame misses its deadline

#### Scenario: Swiping in the viewer

- **WHEN** the user swipes between images in the viewer
- **THEN** no frame misses its deadline

### Requirement: Fast-scrolling without dropped frames

Dragging the folder grid's scrollbar or the timeline's date rail through a library of 50 000 images SHALL drop no frames at the display's refresh rate (D24).

#### Scenario: Dragging the date rail

- **GIVEN** 50 000 images in the timeline
- **WHEN** the user drags the date rail's thumb from top to bottom
- **THEN** no frame misses its deadline

### Requirement: The grid waits during a fast drag

While the scrollbar thumb of the folder grid or the timeline moves by more than a quarter screen per drag step, the grid SHALL stay where it is while the date labels follow the thumb; it SHALL jump to the thumb's position once the steps get small again, the thumb rests for 80 ms, or the drag ends (D63).

#### Scenario: Fast drag

- **WHEN** the user drags the timeline's date rail thumb quickly across many months
- **THEN** the date labels follow the thumb
- **AND** the grid does not scroll while the thumb moves fast

#### Scenario: Thumb rests

- **WHEN** the user stops moving the thumb for 80 ms without lifting the finger
- **THEN** the grid jumps to the thumb's position

#### Scenario: Drag ends

- **WHEN** the user lifts the finger after a fast drag
- **THEN** the grid shows the position where the thumb was released

### Requirement: Indexing 50 000 images

After the user adds folders with 50 000 images, all of them SHALL appear in the folder list within about 1 minute; photo locations SHALL be read in a later pass that does not hold up the folder list (D24, D63).

#### Scenario: First index of a large library

- **WHEN** the user adds folders holding 50 000 images
- **THEN** all of them are listed within about 1 minute
- **AND** their locations are filled in afterwards

### Requirement: Opening a folder sets up no network connection

Opening a folder or the timeline SHALL NOT wait for the Nextcloud connection to be prepared; the connection SHALL be set up on the first request to the server.

#### Scenario: Opening a folder while signed out

- **GIVEN** no Nextcloud account
- **WHEN** the user opens a folder
- **THEN** the grid opens without waiting for any network setup
