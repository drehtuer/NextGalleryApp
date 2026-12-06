# Tasks

## 1. Performance check of the folder grid (TODO 2.6)

- [ ] 1.1 Performance check – Macrobenchmark smoke (or manual profiling) scrolling 10k items; no dropped-frame regressions noted in DESIGN_DECISIONS.adoc if any trade-offs made.
  * Note: Scrolling a 45 000-image folder grid meets D24 (D63); dragging the folder scrollbar has not been measured.
- [ ] 1.2 Measure dragging the folder scrollbar through the 45 000-image folder on the Pixel 10a and record the result against D24 in this change's design.md.
- [ ] 1.3 Check on the device: drag the fast scrollbar through a large folder → it jumps without visible delay (2.6: 10k+ images, no dropped frames). This is the entry of the same name in the "To verify on the device" list of `docs/STATUS.adoc`.

## 2. Timeline fast-scroll against D24 (TODO 10.1)

- [ ] 2.1 `:benchmark` (`com.android.test`) module with Macrobenchmark: cold start, folder grid scroll, timeline fast-scroll, viewer swipe. Run on the Pixel 10a against the D24 targets.
  * Note: Run on 2026-11-20 with 50 423 images (D63). The folder list is found by its cards now, because a short list does not scroll. Cold start, folder grid and viewer meet D24; timeline fast-scroll does not (P99 overrun +13 ms), which keeps this open. Profiled with composition tracing: the grid now waits while the thumb moves fast; the landing jump is still one long frame (D63).
  * Done so far: the module, the four benchmarks and the run of 2026-11-20; the grid waits during a fast drag.
- [ ] 2.2 Make the landing jump fit into a frame: give a grid cell fewer nodes, or spread the landing over several frames (D63). Reading the cells with `peek` and sending one hint per screen did not help and is not an option.
- [ ] 2.3 Run the benchmarks again on the Pixel 10a with the 50 423-image library (the large folder first in the list, app data kept, see the benchmark journeys in the design of hardening-and-release) and record the result against D24. This is the "second benchmark run once timeline fast-scroll is improved (D63)" of the Phase 10 entry in the "To verify on the device" list of `docs/STATUS.adoc`.
- [ ] 2.4 Once D24 is met, remove "Timeline fast-scroll still misses D24" from the known workarounds in `docs/STATUS.adoc` and update the Phase 10 row there.
