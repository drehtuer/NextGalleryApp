# Phase 2 – Folder view with thumbnail grid and fast scroll

## Why

Phase 1 indexed the images but only showed their number on a debug screen. This phase makes Folders the default start screen: it lists the folders and shows a paged thumbnail grid per folder with a draggable scrollbar, so that folders with 10 000 and more images can be browsed without delay.

## What Changes

- Folder list: a grid of folder covers (the newest image) with the folder name and image count; it replaces the debug count of Phase 1.
- Folder grid: thumbnails of one folder, newest first, loaded page by page from the index, with placeholders so that the total count is known from the start (D5).
- Thumbnails come from the system thumbnail cache through one shared image loader, with a decode of the original as fallback.
- A draggable fast scrollbar without a label on the folder grid, which jumps straight to any position.
- Shared grid components (grid, thumbnail cell, fast scrollbar, selection bar) that later phases reuse.
- One app-wide selection of local images (D33): long-press, tap to change, select all, clear; the selection bar shows the total count.
- The Folders tab is a nested navigation graph, so it stays selected inside a folder.
- The performance check (TODO 2.6) is still open; it moves to the active change `fast-scroll-performance`.

## Capabilities

### New Capabilities

- `folder-browsing`: the folder list, the thumbnail grid of a folder, its states, columns and fast scrollbar.
- `local-selection`: the app-wide selection of local images: starting, changing, selecting all and clearing it, and the selection bar.

### Modified Capabilities

None.

## Impact

- `:core:database`: folder query (grouped by bucket, count, newest image as cover) and paging queries per bucket; no new table, so the Room schema stays at version 1.
- `:core:data`: `FolderRepository`, paged folder items in `MediaRepository`, `SelectionRepository`; `:core:common`: `ScrollbarMath`.
- `:core:ui`: `MediaGrid`, `ThumbnailCell`, `FastScrollbar`, `SelectionTopBar`, the thumbnail keyer and fetcher.
- `:app`: the Coil `ImageLoader` module and the navigation wiring of `:feature:folders`, which this phase fills.
- Dependencies: Paging 3 (with Room's paging support) and Coil 3.
- Docs: ARCHITECTURE.adoc (paging, thumbnail pipeline) and README.
