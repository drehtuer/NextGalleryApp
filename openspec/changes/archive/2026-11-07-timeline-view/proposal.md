# Phase 5 – Timeline view (month/day)

## Why

The folders show images by where they are stored, but users mostly look for photos by when they were taken. This phase adds the Timeline tab: all indexed images grouped by month and day, with sticky month headers and a date-labelled fast scroll, the date rail (D43), so the user always sees which day they are looking at.

## What Changes

- Timeline tab with all indexed images, newest first, grouped by local day under month headers; month headers stick to the top, day headers scroll ("Today · Friday 6 November" for today).
- A date rail on the right instead of a plain scrollbar (D43): track, thumb, the day in the middle of the screen large in a pill and the days before and after small; drawn above the sticky month header.
- The layout (headers and rail dates) is computed from the number of images per day, not from paging separators, so the rail can jump anywhere.
- Tapping an image opens the viewer on the whole timeline; selecting works as in the folders, and the selection overview opened from the timeline greys out nothing.
- New empty and failed states for the timeline, modelled on the folder screens.
- The optional grouping granularity of TODO 5.2 (Day, Month, Year with pinch to change density) is not done; it moves to the active change `timeline-density-levels`.

## Capabilities

### New Capabilities

- `timeline`: the Timeline tab: date order and grouping, month and day headers, the date rail, its states, and opening and selecting images from it.

### Modified Capabilities

None.

## Impact

- `:core:database`: a `TimelineDao` (paging, day counts, ids, position of an image) behind the `TimelineStore` port; it uses the existing `local_year/month/day` columns, so there is no schema change.
- `:core:data`: `TimelineRepository` and `TimelineIndex`; `MediaSource.Timeline` for the viewer and `ViewContext.Timeline` for the selection overview.
- `:feature:timeline`: `TimelineViewModel`, `TimelineScreen`, `DateRail`.
- `:app`: the viewer and the selection overview move out of the Folders graph into the root graph, so the timeline can open them; the bottom navigation is hidden on the overview too.
- Docs: ARCHITECTURE.adoc (timeline date resolution, separators) and README.
