# Timeline density levels (Day, Month, Year)

## Why

The timeline (Phase 5) always groups images by day under month headers. In a large library, a coarser view by month or year would let the user find a period faster, as many galleries do with a pinch gesture. TODO 5.2 listed this as an optional item, and it was left open. This change is optional and not planned yet; it records the open item so it is not lost.

## What Changes

- A grouping granularity for the timeline with three levels: Day (today's layout), Month and Year.
- A pinch gesture on the timeline that changes between the levels: pinching in goes to a coarser level, spreading out to a finer one.
- A setting that turns the feature on; while it is off, the timeline keeps the day layout and ignores pinches.
- Each level needs its own layout (headers, thumbnail size and rail labels), built from the same day counts as today's timeline index.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `timeline`: adds the Day, Month and Year levels, the pinch gesture to change them, and the setting that enables them.

## Impact

- `:core:model`: a granularity enum (`Day`, `Month`, `Year`) and a new field in `UserSettings`.
- `:core:data`: `TimelineIndex` per level (rows and rail labels per month or year); `SettingsRepository` for the setting.
- `:feature:timeline`: the layout per level and the pinch gesture; `TimelineUiState` gets the granularity back.
- `:feature:settings`: the switch for the setting (Appearance is the likely place).
- No schema change: the levels use the existing `local_year/month/day` columns.
- Docs: ARCHITECTURE.adoc (timeline index per level), DESIGN.adoc (layout and wording of the levels) and README.
