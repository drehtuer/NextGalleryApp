# Fast-scroll performance

## Why

D24 asks for no dropped frames when fast-scrolling 50 000 images on the Pixel 10a. The benchmarks of 2026-11-20 (D63) show that the timeline's fast-scroll still misses this target (P95 overrun +1.3 ms, P99 +14.2 ms after the "grid waits during a fast drag" change), and dragging the folder grid's scrollbar has not been measured at all. These two open items of TODO 2.6 and 10.1 keep the Phase 2 and Phase 10 performance checks open.

## What Changes

- Make the landing jump of a fast drag fit into a frame: the grid currently measures and places a whole screen of new cells in one frame (14 to 34 ms at 60 Hz). Per D63 either a cell needs fewer nodes, or the landing has to be spread over several frames.
- Run the Macrobenchmarks again on the Pixel 10a with the 50 423-image library and record the result against D24 (D63).
- Measure dragging the folder grid's scrollbar through a large folder (10k+ images, the 45 000-image test folder) and record the result.
- No change to the specified behaviour: the `performance` requirements (fast-scrolling without dropped frames, the grid waiting during a fast drag) stay as they are; this change makes the app meet them.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

None.

## Impact

- `:core:ui` grid cells and `ScrollbarDrag`, `:feature:timeline`, maybe `:feature:folders`.
- `:benchmark` (`GalleryBenchmarks`, `Journeys.kt`), possibly a new benchmark for the folder scrollbar drag.
- The new measurements are recorded in this change's design.md, next to D63 (in the change hardening-and-release); the known workaround "Timeline fast-scroll still misses D24" in `docs/STATUS.adoc` is removed once the target is met.
