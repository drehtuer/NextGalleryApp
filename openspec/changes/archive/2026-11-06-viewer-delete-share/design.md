# Design: Phase 3 – Full-screen viewer, delete, share

## Context

Builds on Phase 2: the paged grids, the thumbnail loader and the app-wide selection (D33). Android 11 and later let an app change or delete media files of other apps only after the user confirms in a system dialog, so every delete goes through such a confirmation. The editor (Phase 7) later opens from this viewer, and the timeline (Phase 5) and the map (Phase 6) open the same viewer with their own lists.

## Decisions

### D9: Viewer zoom / subsampling

**Gap:** "Subsampling" without a library

**Decision:** Telephoto (`zoomable-image-coil3`), because it is Compose-native and uses Coil 3.

### D10: Delete and overwrite

**Gap:** README promises trash

**Decision:** Delete uses `createTrashRequest` (undoable). A permanent delete through `createDeleteRequest` exists in `MediaActionsRepository`, but no screen offers it yet. Overwriting an original uses `createWriteRequest`. All go through the system confirmation dialog (was O10).

### The viewer pages over the caller's list

The viewer pages through the same paged list as the grid (`MediaSource`), so the pager knows its size from the placeholders, items load per page, and deleted images disappear through Room invalidation. `ViewerRoute` carries `mediaId` and `bucketId` as plain values instead of a serialized `MediaSource`; a null `bucketId` means the timeline (Phase 5). The adjacent pages are composed ahead, so their images load before they are swiped to; full-resolution tiles are decoded for the visible page only.

### One trash flow for all screens

`TrashFlow` holds the steps of a delete (request, system confirmation, Undo) for every screen with a delete action. After the confirmation the rows are removed from Room at once, so the grids update without waiting for the next sync, and the deleted images leave the selection. Undo sends a restore request through the system dialog again; the restored images come back with the next incremental sync, with a new generation.

### Sharing without the data layer in `:core:ui`

`ShareSpec` is in `:core:model`, because `:core:ui` does not depend on `:core:data`. `ShareIntentFactory` in `:core:ui` turns it into `ACTION_SEND` or `ACTION_SEND_MULTIPLE` with `FLAG_GRANT_READ_URI_PERMISSION` and `ClipData`.

### Images from other apps

`ExternalImageScreen` shows only the zoomable image: the file need not be in the index, so it has no info, share or delete, and it needs no media permission.

## Risks / Trade-offs

- Zooming has only been compiled and unit-tested; pinch, double-tap and very large images need the device checks (see `verify-on-device`).
- The delete, trash and restore requests need the real MediaStore, so they are tested on the device (`MediaStoreDeleterTest`) instead of with Robolectric.
- Undo depends on the next sync to bring the images back into the index.
