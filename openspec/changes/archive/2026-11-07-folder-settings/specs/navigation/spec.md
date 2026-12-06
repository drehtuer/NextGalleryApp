# Delta for navigation

## ADDED Requirements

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
