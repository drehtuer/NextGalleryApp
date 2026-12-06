# Design: Phase 2 – Folder view with thumbnail grid and fast scroll

## Context

Builds on Phase 1: the Room index of MediaStore images, the app shell with the Folders tab and the media permission flow. The grids query only Room; MediaStore is touched only by the indexer. The grid components in `:core:ui` are shared with the timeline (Phase 5), the map's cluster sheet (Phase 6) and the selection overview (Phase 3), so they must not depend on `:core:data` or on a feature module.

## Decisions

### D5: Grid loading

**Gap:** "Lazy loading" only

**Decision:** Paging 3 backed by Room `PagingSource`.

### D33: Selection across views

**Gap:** Per-screen selection was proposed (was O12)

**Decision:** One app-wide selection of local images. A selected image stays selected when switching between Folders, Timeline and Map, even if the current view cannot show it (e.g. no GPS data on the map, or another folder). The selection bar always shows the total count, and actions apply to the whole selection. A **selection overview** (opened from the selection bar) lists all selected images; images the current view cannot show are greyed out there. The selection lives in memory and is not restored after the process is killed. A virtual folder (D55) can show the images of all its members.

### Paging configuration

Page size 120 (a multiple of common column counts), prefetch distance 2 pages, placeholders on, so the total count is known and the scrollbar thumb maps 1:1 to positions, and a jump threshold of 3 pages, so a scrollbar jump loads the target page directly instead of every page in between. The repository sets the `PagingConfig`; `RoomMediaIndexStore` builds the `Pager`, because entities stay in the adapter. The folder list is a plain grouped query, not a `@DatabaseView`, so the schema stays at version 1.

### Thumbnail pipeline

One Coil 3 `ImageLoader` for the app, crossfade off for grids. Local thumbnails come from `ContentResolver.loadThumbnail` (the system thumbnail cache) at a size bucket (256 or 512 px), with a decode of the original as fallback. The cache key is id, `dateModified` and size, so an edited image gets a new thumbnail. Local thumbnails are kept in the memory cache and the system cache, not again in Coil's disk cache.

### Scrollbar math in `:core:common`

`ScrollbarMath` (fraction ↔ index) is in `:core:common`, not `:core:data` as planned, because `:core:ui` does not depend on `:core:data`. The folder grid shows no label on its scrollbar; the timeline has its own date rail (Phase 5).

### Folders as a nested graph

The folder list and the folder grid form a nested navigation graph, so the Folders tab stays selected inside a folder and keeps its back stack when the user switches tabs.

## Risks / Trade-offs

- Dragging the folder scrollbar through 10 000 and more images has not been measured (TODO 2.6, moved to `fast-scroll-performance`). Plain scrolling of a 45 000-image folder meets D24 (D63).
- The Hilt-backed wiring of the folder screens is covered by the build only; it first runs on a device.
- `SelectionRepository.selectRange` exists, but no gesture uses it yet.
