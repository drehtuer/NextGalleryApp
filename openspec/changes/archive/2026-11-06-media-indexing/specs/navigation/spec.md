# Delta for navigation

## Purpose

The app shell: what the app shows when it starts, the bottom navigation between its four tabs, and which screens cover the whole window.

## ADDED Requirements

### Requirement: Start screen

The app SHALL open on the Folders tab when it has full or partial photo access, and on the access request screen otherwise. While it checks its access for the first time, it shows a loading indicator.

#### Scenario: Start with access

- **GIVEN** the app has photo access
- **WHEN** the user opens the app from the launcher
- **THEN** the Folders tab is shown and selected in the bottom navigation

#### Scenario: Start without access

- **GIVEN** the app has no photo access
- **WHEN** the user opens the app from the launcher
- **THEN** the access request screen is shown

### Requirement: Bottom navigation

The app SHALL show a bottom navigation bar with four tabs in this order: "Folders", "Timeline", "Map" and "Nextcloud", each with an icon and a one-line label. The active tab is marked.

#### Scenario: Switching tabs

- **WHEN** the user taps "Timeline" in the bottom navigation
- **THEN** the Timeline tab opens and is marked as active

#### Scenario: Large font

- **GIVEN** the system font size is 200 %
- **WHEN** the bottom navigation is shown
- **THEN** each label stays on one line

### Requirement: Tabs keep their place

The app SHALL keep each tab's back stack when the user switches tabs, so that returning to a tab shows the screen the user left there. The tab a screen belongs to stays marked while that screen is open.

#### Scenario: Returning to an open folder

- **GIVEN** the user opened a folder in the Folders tab
- **WHEN** the user switches to Timeline and back to Folders
- **THEN** the same folder is shown and the Folders tab is marked

### Requirement: Full-window screens

The app SHALL hide the bottom navigation on the image viewer, the editor, the selection overview, the remote image viewer and the settings screens.

#### Scenario: Opening the viewer

- **WHEN** the user opens an image from a grid
- **THEN** the viewer covers the window without the bottom navigation

#### Scenario: Returning from the viewer

- **GIVEN** the viewer is open
- **WHEN** the user goes back
- **THEN** the grid is shown with the bottom navigation
