# navigation Specification

## Purpose

The app shell: what the app shows when it starts, the bottom navigation between its four tabs, and which screens cover the whole window.

## Requirements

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

### Requirement: Settings entry

The app SHALL show a settings icon in the top bar of the folder list that opens Settings. Settings and its screens form their own section without the bottom navigation; Back from Settings returns to the folder list.

#### Scenario: Opening Settings

- **WHEN** the user taps the settings icon in the folder list's top bar
- **THEN** Settings opens without the bottom navigation

#### Scenario: Leaving Settings

- **GIVEN** Settings is open
- **WHEN** the user goes back
- **THEN** the folder list is shown with the bottom navigation

### Requirement: Settings list

The app SHALL list in Settings the rows "Folders", "Appearance", "Map", "Nextcloud" and "About & licences", each with an icon, a title, a secondary line and a chevron, and open the matching screen on a tap. The "Nextcloud" row's secondary line shows the account, or "Not connected" while signed out.

#### Scenario: Rows while signed out

- **GIVEN** the user is not signed in to a Nextcloud
- **WHEN** Settings is open
- **THEN** it lists Folders, Appearance, Map, Nextcloud with "Not connected", and About & licences
