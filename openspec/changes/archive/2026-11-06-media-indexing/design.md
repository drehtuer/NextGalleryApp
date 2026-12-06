# Design: Phase 1 – Skeleton, permissions, MediaStore indexing into Room

## Context

Builds on the empty multi-module project of Phase 0. The app supports only Android 17 (API 37), so `GENERATION_MODIFIED`, partial media access and trash requests are always available and there are no API-level branches. The logic (indexer, scheduler, date resolution) goes into the pure JVM module `:core:data` behind ports; `:core:database`, `:core:media` and `:core:platform` are thin adapters for Room, MediaStore and WorkManager (D25). The Room index is the only thing grids query, so it must stay in sync with MediaStore without user action. The flow is drawn in ARCHITECTURE.adoc §5.1.

## Decisions

### D6: Index sync

**Gap:** Room and MediaStore, but no sync strategy

**Decision:** Full scan on first start, then incremental sync: `GENERATION_MODIFIED` (deletions found by comparing ID sets). Triggered by a debounced `ContentObserver` and on app start. `.nomedia` is respected by MediaStore itself (folders containing it are not in the image collection), so the app does no own `.nomedia` check. Only the folders the user added are read (D55).

### D7: Timeline date source

**Gap:** Not specified

**Decision:** `DATE_TAKEN` → EXIF `DateTimeOriginal` → `DATE_MODIFIED`, grouped in the device's local time zone.

### D8: Media types

**Gap:** "Images" only

**Decision:** v1 supports images only (JPEG, PNG, WebP, HEIC/HEIF, static GIF). No video.

### D15: Partial media access

**Gap:** Not mentioned

**Decision:** Support `READ_MEDIA_VISUAL_USER_SELECTED`: show a "limited access" banner with an option to grant more. Added folders (D55) apply on top: an image is shown if it is both selected and in an added folder.

### D16: Location redaction

**Gap:** Not mentioned

**Decision:** Use `MediaStore.setRequireOriginal()` when reading EXIF GPS (requires `ACCESS_MEDIA_LOCATION`).

### D42: App data backup

**Gap:** Not specified

**Decision:** No app data is backed up or moved to a new device: `allowBackup="false"` plus data extraction rules that exclude everything, for device transfer too. The index can be rebuilt from MediaStore, and this keeps credentials (Phase 8) out of backups. The cost is that settings, such as the added folders, virtual folders and the Nextcloud login, must be set up again on a new device.

### Index-time filtering

Folders that are left out are filtered when the index is written, not when it is read: an image the folder filter rejects is never inserted, and a sync removes images that moved into a left-out folder. Grids then need no filter in their queries. The cost is that a change to the filter needs a full scan before the views follow it.

### Rebuild after the access dialog closes

With partial access the selected photos cannot be read from the permission state. The index is therefore rebuilt with a full scan whenever the permission dialog or the photo selection closes, even if the access level stayed the same, and whenever the access level changes.

### Deletions by ID comparison

Generation queries do not report deletions. A full scan deletes the stored IDs it did not see; an incremental sync reads the current ID set with a projection-only query and deletes the stored IDs that are missing. Rows are removed in chunks of 900 because of SQLite's variable limit.

## Risks / Trade-offs

- `IndexWorker` does not report progress yet; there is no indexing indicator in the UI, so the folder list briefly says "No photos in your folders" during the first scan.
- `local_year`, `local_month` and `local_day` are computed at index time in the device time zone and are not recomputed when the time zone changes; only rows written again by a later scan get the new zone.
- `.nomedia` is applied by MediaStore when it scans, so an image disappears after the next scan of that folder, not at the moment the `.nomedia` file is created.
- The fakes of the ports live in the module's tests; they move to `testFixtures` once another module needs them.
