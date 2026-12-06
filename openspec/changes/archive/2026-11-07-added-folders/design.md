# Design: Added folders and virtual folders (D55)

## Context

Replaces the folder rules of Phase 4 (D52), which were built on the Phase 1 indexer. The index still filters at index time, so a change to the added folders needs a full scan, as a rule change did. The flow of adding a folder is drawn in ARCHITECTURE.adoc §5.10, the sync in §5.1.

## Decisions

### D55: Which folders are shown

**Gap:** D52 showed every folder with images unless a rule hid it, so the app read the whole phone

**Decision:** The owner decides: "Use the android directory picker to add/remove folders. Only added folders are shown." **Added folders:** the user adds folders with the system picker (`ACTION_OPEN_DOCUMENT_TREE`). The picker only chooses a path: no persistable URI permission is taken, and images keep coming from MediaStore with the existing media permissions. A new installation has no folders. Folder rules and exclude patterns are gone with no migration: after an update the app starts without folders and the index empties, as asked for. **Indexing:** an image is indexed if its volume matches, its path is an added folder or below it, and no folder below the added one starts with a dot (this replaces the old default exclude of WhatsApp's `.Statuses`; a dot folder the user added on purpose is shown). `.nomedia` stays with MediaStore (D6). With no added folder on a volume, MediaStore is not queried for it and its rows are deleted. Otherwise the paths go into the query (`RELATIVE_PATH LIKE ? ESCAPE`), for full scans, changes and the ID comparison, and the matcher is the final filter. A change to the added folders runs one debounced full scan. Subfolders show as their own tiles, since tiles are per bucket. **Virtual folders:** any number, each with a name and member folders chosen from the folders that are shown now, stored by bucket id in the settings (no Room change). A member that is not indexed is ignored and comes back if its folder is added again. A virtual folder without images is only listed in Settings. In the folder list they come first, marked with an icon. A copy saved in the editor from a virtual folder opens the real folder. **Limit:** from memory, not checked on a device, Android's picker refuses volume roots, the Download folder itself, `Android/data` and `Android/obb`. Such folders cannot be added; a subfolder of Download can. A choice the app cannot map to a volume and path (a root, another provider) shows a message.

### From the picker's document id to a folder

The picker's URI is only read for its document id; the `Uri` itself stays in `:feature:settings`. `TreeDocumentIds` maps `primary:DCIM/Camera` to the volume `external_primary` and the path `DCIM/Camera`, and `1234-ABCD:DCIM` to `1234-abcd` and `DCIM`; a root or anything else gives null, which the screen shows as a message.

### One query for both kinds of folder

A real folder is a virtual folder with one member: the DAO and store queries use `bucket_id IN (...)` and replace the single-folder ones, and `FolderGridViewModel`, `MediaSource.VirtualFolder` and `ViewContext.VirtualFolder` serve both. The route takes either a bucket id or a virtual folder id as optional arguments.

### The scan starts from the application

`AddedFolderObserver` replaces `RuleChangeObserver` and runs from `NextGalleryApplication`, so a change still reaches the index when the user leaves the app right after it. A virtual folder only stores a name and member bucket ids, so creating or changing one starts no scan.

## Risks / Trade-offs

- Killing the process within the 2 s debounce after adding a folder loses the rescan: the new folder then stays empty until the next full scan, for example after removing and adding it again.
- The picker's limits in D55 are from memory and not yet checked on a device.
- Paths in the MediaStore query pass on the phone with plain names; a folder name with an underscore or a percent sign is not yet checked against the real MediaStore.
- The benchmark journeys cannot drive the system folder picker. A folder with photos has to be added by hand before running them, and app data kept between runs; they open the first folder in the list (sorted by name), so for D24 that has to be the large one.
- Users who set up folder rules lose them on the update and have to add their folders again.
