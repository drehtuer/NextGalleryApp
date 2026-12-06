# Tasks

## 1. Model & data (TODO 3.1)

- [x] 1.1 `MediaSource` sealed type (`Folder(bucketId)`, `Timeline`, `Map(bounds?)`) so the viewer pages over the same list as the caller. Test: serialization round-trip (used in routes).
  * Note: `Folder` and, since Phase 5, `Timeline`; Phase 6 adds its own. `ViewerRoute` carries `mediaId` and `bucketId` as plain values, so nothing needs serializing.
- [x] 1.2 `MediaRepository.pagedItems(source)` and `indexOf(source, mediaId)`. Tests per source.
  * Note: Replaces `pagedFolderItems`.
- [x] 1.3 `ImageDetails` model (date, size, resolution, mime, path, lat/long, camera make/model, exposure, ISO, focal length...). `ImageDetailsMapper.from(rawExif, item)` in `:core:data` (JVM tests per field, missing values); `AndroidExifSource` extended with the camera tags (Robolectric fixture test).

## 2. Delete (`:core:media` + `:core:data`) (TODO 3.2)

- [x] 2.1 `MediaDeleteSource` port; `MediaStoreDeleter` adapter: `createTrashRequest` (default) / `createDeleteRequest` (permanent) wrapped in `PlatformConfirmation`. Tests (Robolectric): trash, permanent.
  * Note: Instrumented instead (`MediaStoreDeleterTest`, passes on the Pixel 10a), because the requests need the real MediaStore (ARCHITECTURE.adoc §13.1). Plus a restore request for undo.
- [x] 2.2 `MediaActionsRepository.delete(ids): DeleteOutcome` (`NeedsUserConfirmation(intentSender)`, `Failed`) and `onDeleteConfirmed(ids)` removing rows from Room immediately. Tests per outcome.
  * Note: `TrashFlow` holds the steps (request, confirmation, undo) for all screens. `delete` can delete permanently (D10), but no screen offers that yet.
- [x] 2.3 `:core:ui` `rememberConfirmationLauncher()` unwrapping `PlatformConfirmation` and launching it via `StartIntentSenderForResult`. Compose test: result forwarded.

## 3. Share (TODO 3.3)

- [x] 3.1 `ShareSpec.from(items)` in `:core:data` (single vs multiple, common mime or image/*; JVM tests) and `ShareIntentFactory` in `:core:ui` turning it into `ACTION_SEND`/`ACTION_SEND_MULTIPLE` with `FLAG_GRANT_READ_URI_PERMISSION` and `ClipData` (Robolectric test).
  * Note: `ShareSpec` is in `:core:model`, because `:core:ui` does not depend on `:core:data`.

## 4. `:feature:viewer` (TODO 3.4)

- [x] 4.1 `ViewerRoute(source: MediaSource, mediaId: Long)`.
  * Note: `ViewerRoute(mediaId, bucketId)`, see 3.1; a null `bucketId` means the timeline.
- [x] 4.2 `ViewerViewModel`: paging over source, current index, `ViewerUiState(currentItem, chromeVisible, details?, pendingDelete?)`; events `PageChanged`, `ToggleChrome`, `ShowInfo`, `Delete`, `Share`, `DeleteConfirmed`. Tests per event.
- [x] 4.3 `ViewerScreen`: `HorizontalPager` + Telephoto `ZoomableAsyncImage` (Coil, subsampling, double-tap zoom); system-bars hide/show; top bar (back, share, delete, edit placeholder, info). Compose UI tests: swipe changes page, tap toggles chrome, delete shows confirmation flow.
  * Note: No edit placeholder; the button comes with the editor (Phase 7). The confirmation flow is tested in `TrashEffectHandlerTest`. Zooming itself has only been compiled; it needs the device checks.
- [x] 4.4 `ImageInfoSheet` (ModalBottomSheet with `ImageDetails`). Compose test: fields rendered, missing values hidden.
- [x] 4.5 Handle item disappearing (deleted externally) → move to neighbour or close. Test in ViewModel.

## 5. Multi-select actions in grids (TODO 3.5)

- [x] 5.1 Add delete/share actions to `SelectionTopBar` in `FolderGridScreen`; `FolderGridViewModel` uses `MediaActionsRepository` / `ShareIntentFactory`. Actions apply to the whole app-wide selection. Tests: events → outcomes.
- [x] 5.2 Selection overview (D33): `SelectionRepresentability.canShow(item, context)` in `:core:data` (Folder: same bucket; Timeline: always; Map: has GPS – added in Phase 6). JVM tests per context. `SelectionRepository.overview(context)` → items with a `greyedOut` flag. JVM test. `SelectionOverviewRoute(context)` screen (grid, greyed-out items, same actions). ViewModel tests; Compose test: greyed-out item rendered.
  * Note: `SelectionOverviewRoute(bucketId)`, where null means the timeline (Phase 5). Tapping an image removes it from the selection.

## 6. `:app` (TODO 3.6)

- [x] 6.1 Route `ViewerRoute` from folder grid; handle `ACTION_VIEW` intent for image/* content URIs (open viewer for a single external item). Test: intent parsing.
  * Note: `ExternalImageScreen` shows only the zoomable image: the file need not be in the index, so it has no info, share or delete.

## 7. Update docs (TODO 3.7)

- [x] 7.1 Update docs – ARCHITECTURE.adoc (viewer, delete flow) and README match code.

## Definition of done

Open image from grid, swipe, pinch/double-tap zoom large images without OOM, view info, share 1..n images, delete 1..n images to the system trash (with undo) with grid updating; tests for every function; CI green.
