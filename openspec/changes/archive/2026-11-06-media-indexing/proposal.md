# Phase 1 – Skeleton, permissions, MediaStore indexing into Room

## Why

The app needs a fast local index of the phone's images before any view can show them. Phase 1 makes the app ask for media access and keeps a Room index of all local images in sync with MediaStore, so that later grids query only the index and stay fast with tens of thousands of images.

## What Changes

- Ask for photo access (full or "select photos"), show a limited-access banner for partial access and offer the app's system settings when access was denied.
- Index the images MediaStore returns into Room: a full scan the first time, afterwards incremental syncs through `GENERATION_MODIFIED`, with deletions found by comparing ID sets.
- Start a sync on app start, on MediaStore changes (debounced 2 s) and after the access changed; run it in the background through WorkManager.
- Resolve each image's date as `DATE_TAKEN` → EXIF `DateTimeOriginal` → `DATE_MODIFIED`, in the device's local time zone.
- Index only JPEG, PNG, WebP, HEIC/HEIF and GIF images; no video.
- Leave out two default folders (`WhatsApp/Media/.Statuses`, `Android/data`); MediaStore already leaves out folders with a `.nomedia` file.
- Add the app shell: bottom navigation with Folders, Timeline, Map and Nextcloud, with placeholder screens until the features replace them.
- Add the first theme with placeholder values and the common loading, empty and error states.
- Record that no app data is backed up or moved to a new device (D42): the index can be rebuilt from MediaStore. The backup settings themselves were set in Phase 0.

## Capabilities

### New Capabilities

- `media-access`: media permissions, full and partial access, the access request screen, the limited-access banner and photo location access.
- `media-index`: what the local index holds, which image types it covers, how it stays in sync with MediaStore, and how dates are resolved.
- `indexed-folders`: which device folders the app reads images from (the default excludes of this phase and `.nomedia`).
- `navigation`: the app shell, the bottom navigation tabs and the start screen.

### Modified Capabilities

None.

## Impact

- Modules: `:core:common`, `:core:model`, `:core:data`, `:core:database`, `:core:media`, `:core:platform`, `:core:ui` and `:app` get their first code.
- Permissions: `READ_MEDIA_IMAGES`, `READ_MEDIA_VISUAL_USER_SELECTED`, `ACCESS_MEDIA_LOCATION`.
- Data: Room database version 1 (`media`, `sync_state`), with the schema exported to `core/database/schemas`.
- Work: unique WorkManager work `index`, run by a Hilt worker.
- Tests: plain JVM tests for the logic, Robolectric for the adapters, instrumented tests for the MediaStore scanner on the Pixel 10a.
