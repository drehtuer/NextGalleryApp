# appearance Specification

## Purpose

How the app looks on every screen: light and dark theme, the accent colour, the always-black viewer and editor, type, grid layout and the visual states of thumbnails, as delivered in DESIGN.adoc (D22).

## Requirements

### Requirement: Theme follows the system

The app SHALL show its light theme while the system is in light mode and its dark theme while the system is in dark mode, unless the user chose otherwise.

#### Scenario: System in dark mode

- **GIVEN** the user has not chosen a theme
- **WHEN** the system switches to dark mode
- **THEN** the app's screens use the dark theme, with a near-black background (`#121212`)

#### Scenario: System in light mode

- **GIVEN** the user has not chosen a theme
- **WHEN** the system is in light mode
- **THEN** the app's screens use the light theme, with a light grey background (`#F8F8F8`)

### Requirement: Neutral surfaces with one accent

The app SHALL draw its surfaces, text and icons in neutral greys and use one accent colour, blue by default, for section headers, filled buttons, the selection bar, the selection border and check, the scrollbar thumb, the date-rail pill, the active navigation item, the map's location dot and cluster counts. Each accent has its own light and dark values. (D34)

#### Scenario: Default accent

- **GIVEN** the user has not chosen an accent
- **WHEN** a filled button is shown in the light theme
- **THEN** it is filled with the blue accent (`#00639B`)

### Requirement: No dynamic colour

The app MUST NOT take its colours from the wallpaper; its colours come only from the chosen accent and the fixed neutral roles. (D34)

#### Scenario: Wallpaper changed

- **WHEN** the user changes the wallpaper to one with strong colours
- **THEN** the app's colours stay the same

### Requirement: Fixed warning and error colours

The app SHALL show warnings and errors in colours that never change with the accent: error text and Delete in menus in the error colour, failed thumbnails and the "session ended" banner in the error container colour, the offline banners in the warning container colour.

#### Scenario: Error colour with another accent

- **GIVEN** the coral accent is chosen
- **WHEN** an error text is shown in the light theme
- **THEN** it uses the error colour `#A3161A`, not the accent

### Requirement: Black viewer and editor

The app SHALL show the image viewer, the editor and an image opened from another app on a black background with light text and icons in every theme.

#### Scenario: Viewer in the light theme

- **GIVEN** the app uses the light theme
- **WHEN** the user opens an image in the viewer
- **THEN** the viewer is black with light controls

### Requirement: System font

The app SHALL use the system font and ship no font files. Counts and times use tabular figures, so that digits keep their width.

#### Scenario: Image count

- **WHEN** a folder's image count is shown
- **THEN** it is set in the system font with tabular figures

### Requirement: Selected thumbnail

The app SHALL mark a selected thumbnail with a 3 dp accent border and a 24 dp accent disc with a check at its top right. While a selection is active, an unselected thumbnail shows an empty white ring on a dark backing at the same place.

#### Scenario: Selecting an image

- **WHEN** the user selects an image in a grid
- **THEN** its thumbnail gets the accent border and the disc with a check

#### Scenario: Unselected image during a selection

- **GIVEN** a selection is active
- **WHEN** a thumbnail is not selected
- **THEN** it shows an empty white ring on a dark backing at its top right

### Requirement: Greyed-out items

The app SHALL draw an item that cannot be used in the current view at 38 % opacity.

#### Scenario: Greyed-out image

- **WHEN** an image cannot be opened in the current view
- **THEN** its thumbnail is drawn at 38 % opacity

### Requirement: Fixed grid columns

The app SHALL show image grids with a fixed number of columns, 3 by default, with square cells, a 2 dp gap and no rounding. The count MUST stay the same in landscape and on large screens, where the cells get larger; there is no automatic column count. (D51)

#### Scenario: Default grid

- **WHEN** the user opens a folder in portrait
- **THEN** the grid has 3 columns of square cells with 2 dp gaps

#### Scenario: Landscape

- **WHEN** the user turns the phone to landscape in a folder grid
- **THEN** the grid still has 3 columns, with larger cells

### Requirement: Flat loading placeholders

The app SHALL show cells that are still loading as flat blocks in the placeholder colour, without a shimmer.

#### Scenario: Grid loading

- **WHEN** a grid's images have not loaded yet
- **THEN** their cells are flat grey blocks

### Requirement: Edge to edge

The app SHALL draw its backgrounds behind the status and navigation bars and keep its content clear of them.

#### Scenario: Folder list

- **WHEN** the folder list is shown
- **THEN** its background runs behind the system bars and no text or control lies under them

### Requirement: Launcher icon

The app SHALL use the "stacked frames" launcher icon in the Cloudsync colours, with a monochrome layer, so that themed icons show it too. (D22)

#### Scenario: Themed icons

- **GIVEN** themed icons are turned on in the system
- **WHEN** the launcher shows NextGallery
- **THEN** the icon is drawn from its monochrome layer

### Requirement: English only

The app SHALL show all its text in English, whatever the device language. (D34)

#### Scenario: German device

- **GIVEN** the device language is German
- **WHEN** the user opens the app
- **THEN** all of the app's own text is in English

### Requirement: Appearance screen

The app SHALL open the Appearance screen when the user taps "Appearance" (secondary line "Theme, grid columns and accent colour") in Settings. It has three sections: "Theme", "Grid columns" and "Accent colour".

#### Scenario: Opening Appearance

- **GIVEN** Settings is open
- **WHEN** the user taps "Appearance"
- **THEN** the screen shows the sections "Theme", "Grid columns" and "Accent colour"

### Requirement: Theme mode setting

The app SHALL offer the theme as a segmented choice "System", "Light" and "Dark", with the note "The photo viewer and the editor stay black in every theme." "System" follows the system; "Light" and "Dark" force that theme on every screen and on the status bar icons. The viewer and the editor stay black in every mode. The default is "System".

#### Scenario: Forcing the dark theme

- **GIVEN** the system is in light mode
- **WHEN** the user chooses "Dark"
- **THEN** the app's screens switch to the dark theme at once, with light status bar icons

#### Scenario: Viewer with the light theme forced

- **GIVEN** the user chose "Light"
- **WHEN** the user opens an image in the viewer
- **THEN** the viewer is black

### Requirement: Grid columns setting

The app SHALL offer the number of grid columns as a segmented choice "3", "4" and "5" with a live preview of two rows, and apply the choice to the folder grid, the timeline, the selection overview and the Nextcloud browser. The folder list keeps two covers per row, and the map's cluster sheet keeps its own grid. The default is 3. (D51)

#### Scenario: Five columns

- **WHEN** the user chooses "5"
- **THEN** the preview shows two rows of 5 cells and the folder grid and the timeline show 5 columns

#### Scenario: Folder list unchanged

- **GIVEN** the user chose "5"
- **WHEN** the folder list is shown
- **THEN** it still shows two folders per row

### Requirement: Accent colour setting

The app SHALL offer the accents Blue, Teal, Plum, Moss and Coral as five 52 dp swatches; the chosen one has a check and a 3 dp ring. Below them a note names the chosen accent, followed by "Colours buttons, selections and the scrollbar. Warning and error colours never change." The chosen accent applies at once to the whole app. The default is Blue. (D34)

#### Scenario: Choosing teal

- **WHEN** the user taps the teal swatch
- **THEN** the swatch shows a check and a ring, the note reads "Teal. Colours buttons, selections and the scrollbar. Warning and error colours never change." and the app's accent elements turn teal

### Requirement: Settings kept across restarts

The app MUST keep the theme mode, the grid columns and the accent colour when it is closed or stopped, and start with them again. If the settings file cannot be read, the app starts with the defaults instead of failing.

#### Scenario: Restart after a force stop

- **GIVEN** the user chose "Dark", 4 columns and Moss
- **WHEN** the app is force-stopped and opened again
- **THEN** it shows the dark theme, 4 columns and the moss accent

#### Scenario: Corrupt settings file

- **GIVEN** the settings file is corrupt
- **WHEN** the app starts
- **THEN** it starts with the default settings
