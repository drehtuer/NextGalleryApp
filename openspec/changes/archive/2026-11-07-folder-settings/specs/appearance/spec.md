# Delta for appearance

## ADDED Requirements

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
