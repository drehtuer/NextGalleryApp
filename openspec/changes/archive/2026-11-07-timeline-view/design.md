# Design: Phase 5 – Timeline view (month/day)

## Context

Builds on the paged grids and the app-wide selection of Phase 2 and the viewer of Phase 3. The dates come from the index of Phase 1: each image has a local date resolved as `DATE_TAKEN` → EXIF `DateTimeOriginal` → `DATE_MODIFIED` in the device's time zone (D7), stored in the precomputed `local_year/month/day` columns. The timeline must stay smooth with 10 000 and more images.

## Decisions

### D43: Timeline scrollbar

**Gap:** "Date-labelled fast scroll"

**Decision:** The timeline's fast scrollbar is a **date rail**: next to the thumb it shows the day in the vertical middle of the screen in a large pill, with the day before and after in small labels (format "24 Oct 2026"). It is drawn above the sticky month headers. The folder grid keeps a plain thumb.

### No paging separators

The plan was to insert header separators with `insertSeparators`. It only sees loaded pages, so the row count and the position of every header would change while scrolling, and the date rail could not jump. Instead, `TimelineRepository.observeIndex()` gives a `TimelineIndex` that knows all rows from the day counts (a `GROUP BY` query on the local date columns), and the images are the plain `MediaRepository.pagedItems(MediaSource.Timeline)`, the same list the viewer pages through. The images are ordered by local date first, so each day's images are contiguous and match the day counts. A lookup in the index is a binary search over the days, so the rail's dates do not depend on loaded images. The index is rebuilt only when the number of images of a day changes.

### Index returns dates, the feature formats them

`TimelineIndex` offers `rowAt`, `isHeader`, `monthAt` and `dayRailAt`, which return dates; `:feature:timeline` formats them. `positionForMonth` was left out, because nothing jumps to a month. Month and day names are English, whatever the phone's language, to match the English texts.

### Sticky month, scrolling days

Month headers stick; day headers scroll (DESIGN.adoc). The sticky month is the month of the first visible row, drawn over the grid; the rail's current day is the row in the vertical middle. The rail is a sibling after the grid and the sticky header, so nothing covers it, and its labels are plain text on backgrounds, so photos under them can still be tapped.

### Empty and failed states

The wording of the empty and failed states is new, modelled on the folder screens, because DESIGN.adoc has none for the timeline.

## Risks / Trade-offs

- Timeline fast-scroll still misses the D24 frame targets (D63): the jump when the thumb lands composes a whole screen in one frame. The work on it is in the active change `fast-scroll-performance`.
- The viewer and the selection overview now sit outside the Folders graph, so they are shared by all tabs and the bottom navigation is hidden on both.
