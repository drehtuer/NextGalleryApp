# Phase 3 – Full-screen viewer, delete, share

## Why

Phase 2 showed thumbnails but nothing could be opened or acted on. This phase adds a swipeable, zoomable viewer with image info, plus delete and share for single images and for the multi-selection, so the app covers the daily tasks of a gallery.

## What Changes

- Full-screen viewer that pages through the same list as the grid it was opened from, with pinch and double-tap zoom on subsampled large images (D9), controls that hide on a tap, and an info sheet with date, size, resolution, location and camera values.
- The viewer moves to a neighbour when its image disappears and closes when none is left.
- Delete moves images to the system trash after the system's confirmation, removes them from the index at once and offers Undo (D10); a permanent delete exists in the data layer but no screen offers it.
- Share hands one or several images to the Android share sheet with read access for the receiving app.
- The selection bar gets Show selection, Share and Delete; the selection overview lists all selected images and greys out those the calling view cannot show (D33).
- "Open with" from other apps (`ACTION_VIEW` of an image content URI) shows that image alone, zoomable.

## Capabilities

### New Capabilities

- `image-viewer`: the full-screen viewer, paging, zoom, controls, the info sheet and images opened from other apps.
- `local-file-actions`: moving local images to the system trash with confirmation and Undo, and sharing them.

### Modified Capabilities

- `local-selection`: adds the selection overview and the multi-select actions (show selection, share, delete) of the selection bar.

## Impact

- `:core:model`: `MediaSource`, `ImageDetails`, `ShareSpec`.
- `:core:data`: `MediaRepository.pagedItems(source)` and `indexOf` (replacing `pagedFolderItems`), `ImageDetailsMapper`, `MediaActionsRepository`, `TrashFlow`, `SelectionRepresentability` and the selection overview.
- `:core:media`: `MediaStoreDeleter` (trash, permanent delete and restore requests); `AndroidExifSource` reads the camera tags.
- `:core:ui`: the confirmation launcher and `ShareIntentFactory`.
- New module `:feature:viewer`; `:feature:folders` gets the selection actions and the overview screen.
- `:app`: the viewer and overview routes and an intent filter for `ACTION_VIEW` of image/* content URIs.
- Dependency: Telephoto (`zoomable-image-coil3`). No new permission: deletes go through the system's confirmation dialog.
- Docs: ARCHITECTURE.adoc (viewer, delete flow) and README.
