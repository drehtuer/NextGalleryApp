# Tasks

## 1. Model

- [x] 1.1 `AddedFolder`, `VirtualFolder`, `VirtualFolderSummary`; `UserSettings` loses `folderRules` and `excludePatterns`. No migration of old rules.

## 2. Persistence

- [x] 2.1 Persistence with `AddedFolderCodec` and `VirtualFolderCodec`; `FolderSettingsRepository` to add, remove, create, update and delete.

## 3. Folder picker

- [x] 3.1 `TreeDocumentIds` parser; `rememberFolderPicker` with `OpenDocumentTree`, without a persistable URI permission.

## 4. Matcher

- [x] 4.1 `AddedFolderMatcher` replaces `FolderRuleMatcher` and `ExcludePatterns`; dot folders below an added folder are left out.

## 5. Queries and indexer

- [x] 5.1 `MediaStoreQuery` puts the paths in the selection for full scans, changes and IDs; `MediaIndexer` makes no query for a volume without an added folder and deletes its rows.
  * Note: `MediaStoreScannerTest` passes on the phone with plain paths.

## 6. Observer

- [x] 6.1 `AddedFolderObserver` replaces `RuleChangeObserver`; `DeviceFolder` and `observeAllDeviceFolders` are gone.

## 7. Virtual folder sources

- [x] 7.1 `MediaSource.VirtualFolder`, `ViewContext.VirtualFolder`, DAO and store queries over `bucket_id IN (...)`, which also replace the single-folder ones, optional route arguments, `FolderGridViewModel` for both kinds of folder.

## 8. Virtual folder list

- [x] 8.1 `FolderRepository.observeVirtualFolders()` with live cover and count.

## 9. Screens

- [x] 9.1 Settings "Folders" screen with the picker and the virtual folder editor; folder list with virtual folders first and new empty states; timeline and map wording.

## 10. Update docs

- [x] 10.1 Update docs.
