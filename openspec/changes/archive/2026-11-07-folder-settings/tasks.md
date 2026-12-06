# Tasks

## 1. Settings storage (`:core:data`) (TODO 4.1)

- [x] 1.1 `UserSettings` model in `:core:model` (folderRules, gridColumns, theme mode, accent colour). `AccentColor` already exists.
  * Note: Also `excludePatterns`, for the pattern field in DESIGN.adoc.
  * Note: Replaced by D55.
- [x] 1.2 Proto or Preferences DataStore `SettingsDataSource` (`settings.preferences_pb`), serializer for rules. Tests: read defaults, write/read each field, corrupt-file handler.
- [x] 1.3 `SettingsRepository`: `observeSettings()`, `addRule()`, `removeRule()`, `setGridColumns()`, `setThemeMode()`, `setAccentColor()`. Tests per function.
  * Note: Also `setExcludePatterns()`.

## 2. Rule application (TODO 4.2)

- [x] 2.1 `MediaIndexer` reads rules from `SettingsRepository` (replace Phase 1 defaults). Test: rules respected.
  * Note: `FolderRulesProvider` is gone. `FolderRuleMatcher` changed to the meaning in DESIGN.adoc (D52): an include no longer hides all other folders.
  * Note: Replaced by D55.
- [x] 2.2 `RuleChangeObserver`: rules change → enqueue full scan (rule change can add items). Test: change → enqueue once.
  * Note: Debounced by 2 s; started from `NextGalleryApplication`.
  * Note: Replaced by D55.
- [x] 2.3 `FolderRepository.observeAllDeviceFolders()` – folders from MediaStore regardless of rules (needed to pick includes). Test.
  * Note: Built on the existing `MediaScanSource.fullScan` and `MediaChangeSource`, so no new adapter code.
  * Note: Replaced by D55.

## 3. `:feature:settings` (TODO 4.3)

- [x] 3.1 `SettingsViewModel` / `SettingsScreen` (root list: Folders, Appearance, Nextcloud placeholder, About/licenses), opened from a settings icon in the Folders top bar. About needs `BuildConfig` enabled for the version. Tests: state mapping, navigation callbacks.
  * Note: No `SettingsViewModel` yet: the root has no state until Phase 8 adds the account. `BuildConfig` is enabled in `:app`, which passes the version to the screen, because a library's `BuildConfig` has no version. The licence list is a hand-kept resource until task 10.5 generates it.
- [x] 3.2 `FolderRulesViewModel` / `FolderRulesScreen`: list of device folders with Include/Exclude/Default toggles, add custom exclude pattern, show `.nomedia` folders as excluded (read-only). Tests: each toggle event; Compose test: toggling updates UI.
  * Note: `.nomedia` folders cannot be listed (D53); a note on the screen says so.
  * Note: Replaced by D55.
- [x] 3.3 Appearance: theme mode, grid columns (3, 4 or 5; D51), accent colour (the five accents in DESIGN.adoc; D34). Tests.
- [x] 3.4 Wire `NextGalleryTheme` and grids to settings. Test: `MainViewModel` emits theme.
  * Note: The column count goes through `NextGalleryTheme.dimensions.gridColumns`, so every grid follows it; the folder list keeps its two covers (DESIGN.adoc).

## 4. Update docs (TODO 4.4)

- [x] 4.1 Update docs – ARCHITECTURE.adoc (settings storage) and README match code.

## Definition of done

Excluding a folder removes its items from all views after re-index; including restores them; settings persist across restarts; tests for every function; CI green.
