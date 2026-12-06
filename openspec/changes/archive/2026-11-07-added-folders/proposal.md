# Added folders and virtual folders (D55)

## Why

The folder rules of Phase 4 (D52) showed every folder with images unless a rule hid it, so the app read the whole phone. The owner decided that the user chooses what is shown: only folders added with Android's folder picker, plus virtual folders that combine several of them.

## What Changes

- **BREAKING**: Folder rules, exclude patterns and the default excludes are removed, with no migration. After an update the app starts without folders and the index empties.
- Settings > Folders adds folders with the system folder picker (`ACTION_OPEN_DOCUMENT_TREE`) and removes them. The picker only chooses a path: no persistable URI permission is taken, and images keep coming from MediaStore with the existing media permissions.
- Only images in an added folder or below it, on the same volume, are indexed; folders below an added folder whose name starts with a dot are left out. A volume without an added folder is not queried.
- A change to the added folders runs one debounced full scan.
- Virtual folders: any number, each with a name and member folders, stored in the settings by bucket id. They come first in the folder list, marked with an icon, and open a grid over all their members' images.
- The folder list has new empty states ("No folders added", "No photos in your folders"); the timeline and map wording refers to the added folders.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `indexed-folders`: the folder rules, exclude patterns and default excludes are removed; added folders through the system picker replace them.
- `media-index`: the index holds only the images of the added folders, and a volume without one is not queried.
- `folder-browsing`: virtual folders in the folder list, their grid, viewer and selection, and their editor in Settings.

## Impact

- Modules: `:core:model` (`AddedFolder`, `VirtualFolder`, `VirtualFolderSummary`; `UserSettings` loses `folderRules` and `excludePatterns`), `:core:data` (`AddedFolderCodec`, `VirtualFolderCodec`, `FolderSettingsRepository`, `TreeDocumentIds`, `AddedFolderMatcher`, `AddedFolderObserver`, `FolderRepository.observeVirtualFolders()`), `:core:media` (paths in the MediaStore selection), `:core:database` (queries over `bucket_id IN (...)`), `:feature:settings`, `:feature:folders`, `:feature:timeline`, `:feature:map`.
- Removed: `FolderRuleMatcher`, `ExcludePatterns`, `RuleChangeObserver`, `DeviceFolder`, `observeAllDeviceFolders`.
- Data: the settings DataStore stores added folders and virtual folders as string sets; the old `folder_rules` and `exclude_patterns` values are ignored. No Room schema change.
- Permissions: none added; the folder picker needs no permission.
