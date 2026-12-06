# Tasks

## 1. Database (TODO 2.1)

- [x] 1.1 `FolderDao.observeFolders(): Flow<List<FolderRow>>` (GROUP BY bucket, count, newest item as cover). Test: grouping, count, cover selection.
  * Note: A plain query; no `@DatabaseView`, so the schema stays at version 1.
- [x] 1.2 `MediaDao.pagingByBucket(bucketId): PagingSource<Int, MediaEntity>` ordered by taken date desc. Test: `PagingSource.load` ordering and page size.
- [x] 1.3 `MediaDao.countByBucket(bucketId)`. Test.
  * Note: Not needed: paging placeholders provide the count. Added `idsInBucket(bucketId)` for "select all" instead.

## 2. Repository (TODO 2.2)

- [x] 2.1 `FolderRepository.observeFolders(): Flow<List<Folder>>`. Test with Turbine.
  * Note: Plus `observeFolder(bucketId)` for the grid title.
- [x] 2.2 `MediaRepository.pagedFolderItems(bucketId): Flow<PagingData<MediaItem>>` (`Pager`, page size ~ 120, `enablePlaceholders = true` for fast scroll). Test with `asSnapshot()`.
  * Note: The repository sets the `PagingConfig` (with a jump threshold for the scrollbar); `RoomMediaIndexStore` builds the `Pager`, because entities stay in the adapter. Plus `folderItemIds(bucketId)`.

## 3. Thumbnails (`:core:ui` + `:app`) (TODO 2.3)

- [x] 3.1 `ImageLoaderModule` providing a singleton Coil 3 `ImageLoader` (memory cache %, disk cache dir/size, `crossfade` off for grids). Test: config values.
- [x] 3.2 `MediaThumbnailKeyer`/fetcher using `ContentResolver.loadThumbnail(uri, size)` with fallback decode. Tests: keyer output stable per (id, dateModified, size) (JVM); `loadThumbnail` at the requested size (instrumented).
  * Note: Instrumented `MediaThumbnailFetcherTest` passes on the Pixel 10a.
- [x] 3.3 `ThumbnailCell` composable (fixed aspect, placeholder, content description, selection overlay slot, badge slot for Phase 9, greyed-out state). Compose UI test: placeholder, selected state, greyed-out state.

## 4. Shared grid components (`:core:ui`) (TODO 2.4)

- [x] 4.1 `MediaGrid` (`LazyVerticalGrid`, adaptive columns, stable keys, `LazyPagingItems`). Compose test: renders N items, keys stable.
- [x] 4.2 `ScrollbarMath.indexForFraction()` / `fractionForIndex()` in `:core:data` (JVM tests), and the `FastScrollbar` composable (draggable thumb, optional `label: (index) → String?` bubble). Compose test: drag scrolls grid.
  * Note: `ScrollbarMath` is in `:core:common`, because `:core:ui` does not depend on `:core:data`. The folder grid shows no label; the timeline has its own date rail (Phase 5).
- [x] 4.3 `SelectionRepository` in `:core:data` – app-wide in-memory selection (D33): `observe()`, toggle, range, select all, clear (JVM tests per function); `SelectionTopBar` in `:core:ui` (total count, actions slot). Unit tests per function; Compose test: long-press enters selection.
  * Note: No gesture uses `selectRange` yet.

## 5. `:feature:folders` (TODO 2.5)

- [x] 5.1 `FolderListViewModel` → `StateFlow<FolderListUiState>` (Loading/Empty/Content). Tests with Turbine: each state.
- [x] 5.2 `FolderListScreen` (grid of folder covers with name/count). Compose UI test: click emits `onFolderClick(bucketId)`.
- [x] 5.3 `FolderGridViewModel` (route passed via Hilt assisted injection, see ARCHITECTURE.adoc §7), exposes `PagingData` + app-wide selection state. JVM tests: selection events go to `SelectionRepository`, paging flow wired to the route's bucket.
- [x] 5.4 `FolderGridScreen` (MediaGrid + FastScrollbar + SelectionTopBar). Compose UI test: item click → `onOpenViewer(mediaId, source)`.
  * Note: The click becomes `FolderGridEffect.OpenViewer(mediaId)`; `source` comes with `MediaSource` in Phase 3, and until then `:app` ignores the effect.
- [x] 5.5 Navigation entry points `folderListScreen()` / `folderGridScreen()` as `NavGraphBuilder` extensions; wired in `:app`.
  * Note: As a nested graph, so the Folders tab stays selected inside a folder. The Hilt-backed wiring is covered by the build only; it runs for the first time on a device.

## 6. Update docs (TODO 2.7)

- [x] 6.1 Update docs – ARCHITECTURE.adoc (paging, thumbnail pipeline) and README match code.
  * Note: The performance check (TODO 2.6) is open and moved to the change `fast-scroll-performance`.

## Definition of done

Folders is the start screen; opening a folder shows a smoothly scrolling grid; scrollbar drag jumps through 10k+ images; tests for every new function; CI green.
