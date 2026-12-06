# Delta for indexed-folders

## ADDED Requirements

### Requirement: Folder rules screen

The app SHALL list in Settings > Folders every folder on the phone that has images, whatever the rules, plus every folder that only has a rule. Each folder has a segmented choice "Include", "Default" and "Exclude". The screen starts with "Default shows a folder if it has images. Include always shows it; Exclude always hides it." (D52)

#### Scenario: Excluded folder still listed

- **GIVEN** the folder `Pictures/Screenshots` has images and the rule Exclude
- **WHEN** the user opens Settings > Folders
- **THEN** `Pictures/Screenshots` is listed with "Exclude" chosen

### Requirement: Nearest folder rule decides

The app SHALL decide whether a folder is indexed by the rule nearest to it: the rule on the folder itself, or else the rule on its closest parent. Include always shows the folder, Exclude always hides it. An include MUST NOT hide other folders, and an include on a subfolder of an excluded folder shows that subfolder. (D52)

#### Scenario: Include does not hide other folders

- **GIVEN** `DCIM/Camera` has the rule Include and no other folder has a rule
- **WHEN** the index is synced
- **THEN** the images of `Pictures` are indexed too

#### Scenario: Include inside an excluded folder

- **GIVEN** `Pictures` has the rule Exclude and `Pictures/Holiday` has the rule Include
- **WHEN** the index is synced
- **THEN** the images of `Pictures/Holiday` are indexed and the other images of `Pictures` are not

#### Scenario: Exclude covers subfolders

- **GIVEN** `Download` has the rule Exclude
- **WHEN** the index is synced
- **THEN** the images of `Download/Memes` are not indexed

### Requirement: Exclude patterns

The app SHALL offer the field "Also exclude folders matching", with the hint that an asterisk matches any characters and that there is one pattern per line. A folder without a rule that matches a pattern, ignoring case, is not indexed, nor are its subfolders. A rule on the folder or a parent wins over the patterns. (D52)

#### Scenario: Pattern with an asterisk

- **GIVEN** the pattern `Pictures/Temp` with an asterisk at the end
- **WHEN** the index is synced
- **THEN** the images of `Pictures/temp-2024` and its subfolders are not indexed

#### Scenario: Rule wins over a pattern

- **GIVEN** the pattern `Pictures/Temp` with an asterisk at the end, and the rule Include on `Pictures/Temp-keep`
- **WHEN** the index is synced
- **THEN** the images of `Pictures/Temp-keep` are indexed

### Requirement: Default excludes are removable rules

The app SHALL write the default excludes `WhatsApp/Media/.Statuses` and `Android/data` as ordinary Exclude rules when the settings are first stored, so that they show in the list and the user can remove them like any rule. (D52)

#### Scenario: Removing a default exclude

- **GIVEN** a new installation with the default rules
- **WHEN** the user sets `WhatsApp/Media/.Statuses` to "Default"
- **THEN** the WhatsApp status images are indexed at the next scan

### Requirement: Re-index after a rule change

The app SHALL run one full scan about 2 seconds after the rules or patterns change, also when the user leaves the app right after the change. Excluded images MUST then leave all views, and images that are shown again come back. Until the scan has finished the views show the previous state.

#### Scenario: Excluding a folder

- **WHEN** the user sets a folder to "Exclude"
- **THEN** after the re-index its images are gone from the folder list, the timeline and the map

#### Scenario: Including it again

- **GIVEN** a folder was excluded
- **WHEN** the user sets it back to "Default"
- **THEN** after the re-index its images are shown again

#### Scenario: Several quick changes

- **WHEN** the user changes three rules within one second
- **THEN** one full scan runs

### Requirement: Note on .nomedia folders

The app SHALL end the folder list in Settings > Folders with the note "Folders with a .nomedia file are hidden by Android, so they aren't listed here and can't be changed.", because it cannot list these folders. (D53)

#### Scenario: Folder with a .nomedia file

- **GIVEN** a folder contains a `.nomedia` file
- **WHEN** the user opens Settings > Folders
- **THEN** the folder is not listed and the note about `.nomedia` folders is shown
