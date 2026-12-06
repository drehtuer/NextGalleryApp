# Tasks

## 1. Database (TODO 5.1)

- [x] 1.1 `MediaDao.pagingTimeline(): PagingSource<Int, MediaEntity>` ordered by `taken_local_date DESC, date_taken DESC`. Test.
  * Note: In its own `TimelineDao` as `paging()`, behind the `TimelineStore` port. Uses the existing `local_year/month/day` columns; no schema change. Also `ids()` (select all) and `indexOf(id)` (viewer).
- [x] 1.2 `MediaDao.observeDayCounts(): Flow<List<DayCount>>` (date, count) for headers and scrollbar map. Test.
  * Note: In `TimelineDao`.

## 2. Repository (TODO 5.2)

- [x] 2.1 `TimelineRepository.pagedTimeline(): Flow<PagingData<TimelineEntry>>` inserting `Header(year, month, day)` separators via `insertSeparators`. Tests: separators at day/month/year boundaries.
  * Note: No separators: `insertSeparators` only sees loaded pages, so the row count and the position of every header would change while scrolling, and the date rail could not jump. `TimelineRepository.observeIndex()` gives a `TimelineIndex` that knows all rows from the day counts; the images are the plain `MediaRepository.pagedItems(MediaSource.Timeline)`, the same list the viewer pages through.
- [x] 2.2 `TimelineIndex` built from day counts: `labelForPosition(index): "MMMM yyyy"`, `positionForMonth(yearMonth)`, `dayRailLabels(centerIndex)` → previous, current and next day ("24 Oct 2026"; null at the ends) for the date rail (D43). Tests per function.
  * Note: As `rowAt`, `isHeader`, `monthAt` and `dayRailAt`, which return dates; the feature module formats them. `positionForMonth` is left out, because nothing jumps to a month.
  * Open part moved to the change `timeline-density-levels`: the optional grouping granularity (`Day`, `Month`, `Year`) for pinch-to-change density.

## 3. `:feature:timeline` (TODO 5.3)

- [x] 3.1 `TimelineViewModel` → `TimelineUiState` (paging flow, granularity, app-wide selection count). Tests per event.
  * Note: The paging flow is separate from the state, as in the folder grid; no granularity (see 5.2). The state also has today's date, for "Today · ...".
- [x] 3.2 `TimelineScreen`: `LazyVerticalGrid` with full-span `stickyHeader`-style headers (Compose `LazyGrid` header items + overlay sticky header), date rail (D43: track, thumb, current day large in a pill, neighbouring days small; drawn above the sticky headers), multi-select delete/share. Compose UI tests: headers shown, rail shows the day in the middle of the screen and its neighbours.
  * Note: Month headers stick; day headers scroll (DESIGN.adoc). The wording of the empty and failed states is new, modelled on the folder screens, because DESIGN.adoc has none for the timeline.
- [x] 3.3 Open viewer with `MediaSource.Timeline`. Test.
  * Note: `ViewerRoute(mediaId, bucketId = null)`, and `SelectionOverviewRoute(bucketId = null)` for the overview. Both screens now sit outside the Folders graph, so the bottom navigation is hidden on the overview too.

## 4. Update docs (TODO 5.4)

- [x] 4.1 Update docs – ARCHITECTURE.adoc (timeline date resolution, separators) and README match code.

## Definition of done

Timeline shows correct local dates (EXIF fallback verified), sticky headers, the date rail shows the current day and its neighbours (D43), smooth on 10k+ items; tests for every function; CI green.
