# Phase 4 – Settings: folder include/exclude list (folder rules replaced by D55)

## Why

Phase 1 indexed every folder except two fixed defaults, and the theme, accent and column count could not be changed. Phase 4 lets users choose which folders are indexed, with changes re-indexing, and adds the settings screens: Appearance, About and the root list. The folder rules were later replaced by added folders (D55, change `added-folders`).

## What Changes

- Store user settings in a Preferences DataStore (`settings.preferences_pb`): folder rules, exclude patterns, grid columns, theme mode and accent colour, with defaults and a handler for a corrupt file.
- Add a settings icon to the Folders top bar that opens Settings, a list with Folders, Appearance, a Nextcloud placeholder and About & licences (the Map row came with Phase 6), in a navigation graph of its own without the bottom navigation.
- Folders: list the device's folders with an Include / Default / Exclude choice each, plus a field for exclude patterns; the rule nearest to a folder decides (D52). Folders with a `.nomedia` file cannot be listed, which a note says (D53).
- Write the Phase 1 default excludes as ordinary rules that can be removed (D52).
- Run one debounced full scan after a change to the rules or patterns, so excluded images leave all views and included ones come back.
- Appearance: theme mode (System, Light, Dark), grid columns (3, 4 or 5; D51) and the five accents (D34), applied live through `NextGalleryTheme`.
- About: app name, licence line, version, source code link and the list of open-source licences.

## Capabilities

### New Capabilities

- `about`: the About screen with the version, the source code link and the third-party licences.

### Modified Capabilities

- `appearance`: the user can choose the theme mode, the grid columns and the accent colour; the choices are kept.
- `indexed-folders`: include and exclude rules per folder, exclude patterns, removable default excludes and re-indexing after a rule change.
- `navigation`: the settings entry in the Folders top bar and the Settings list.

## Impact

- Modules: `:core:model` (`UserSettings`), `:core:data` (`SettingsDataSource`, `SettingsRepository`, `FolderRuleMatcher`, `ExcludePatterns`, `RuleChangeObserver`, `FolderRepository.observeAllDeviceFolders()`), `:feature:settings` (first screens), `:app` (wiring, theme from settings).
- `BuildConfig` is enabled in `:app`, which passes the version to the About screen.
- Data: new DataStore file `settings.preferences_pb`; no Room schema change.
- The indexer reads the rules from the settings instead of the Phase 1 defaults; `FolderRulesProvider` is gone.
