# Design: Phase 4 – Settings: folder include/exclude list

## Context

Depends on Phase 1 (folder rules, `IndexScheduler`) and on the design applied in task 10.0, which already defined the Appearance and About layouts and the accent values. The index filters at index time (Phase 1), so a rule change needs a full scan before the views follow it. The folder rules of this phase were replaced by added folders in D55; the decisions below are kept as they were taken.

## Decisions

### D52: Meaning of folder rules (replaced by D55)

**Gap:** Phase 1 treated includes as an allow list (any include hides all other folders), which contradicts the wording in DESIGN.adoc

**Decision:** "Default shows a folder if it has images. Include always shows it; Exclude always hides it." So the rule nearest to a folder decides (on the folder, else on its closest parent), and an include can open up a subfolder of an excluded folder. A folder without a rule is shown unless it matches an exclude pattern. There is no allow list. The default excludes are ordinary rules, written when settings are first stored, and can be removed.

### D53: Showing `.nomedia` folders

**Gap:** DESIGN.adoc asks for a read-only lock chip on them

**Decision:** The app cannot list them: MediaStore hides their images (D6), the `.nomedia` file itself is not visible through MediaStore, and the app has no all-files access and should not ask for it (the README's minimal permissions). The Folders settings screen says in a note that Android hides these folders. Since D55 the app does not list folders by itself anyway, and if a user adds such a folder, it shows no images.

### Settings in a Preferences DataStore

All user settings live in one Preferences DataStore file, `settings.preferences_pb`, mapped to `UserSettings` by `SettingsDataSource` in `:core:data` (the JVM artifact of DataStore); `:core:platform` provides the file location. A corrupt file is replaced by the defaults. Adding a setting means a field in `UserSettings`, a key in `SettingsDataSource` and a setter in `SettingsRepository`.

### Rule changes start a full scan from the application

A rule change can bring images back that an incremental sync would not look at, so `RuleChangeObserver` enqueues one full scan, debounced by 2 s. It runs from `NextGalleryApplication`, not from a screen, so a change still reaches the index when the user leaves the app right after it.

### Device folders from the scan source

The folder rules screen needs every folder, also those the rules hide. `FolderRepository.observeAllDeviceFolders()` is built on the existing `MediaScanSource.fullScan` and `MediaChangeSource`, so no new adapter code was needed.

### Version from `:app`

A library's `BuildConfig` has no version, so `BuildConfig` is enabled in `:app`, which passes the version name and code to the About screen through `AboutInfo`. The Settings root has no ViewModel until Phase 8 adds the account.

### Column count through the theme

The column count goes through `NextGalleryTheme.dimensions.gridColumns`, so every grid follows the Appearance setting without reading the settings itself; the folder list keeps its two covers per row (DESIGN.adoc).

## Risks / Trade-offs

- Killing the process within the 2 s debounce after a rule change loses the rescan until the next full scan.
- Until the full scan after a rule change has finished, the views show the previous state.
- The licence list was a hand-kept resource until task 10.5 generated it from the dependencies.
