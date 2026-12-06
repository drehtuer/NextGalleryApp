# Design: Phase 10 – Hardening & release

## Context

Phase 10 depends on phases 1–9: every feature exists, so this phase measures and tightens what is there rather than adding screens. Task 10.0 (the delivered visual design) was done before Phase 4 and is in the change apply-design. The reference device is the Pixel 10a with Android 17; benchmarks and the Baseline Profile need a real device with photos and an unlocked screen, so they are not part of CI. The build runs in the shared build image (D38), locally and in CI. Releases go to GitHub only; F-Droid stays the later option (D28).

## Decisions

### D24: Performance targets

**Gap:** "Fast" without numbers (was O14)

**Decision:** 50 000 images on the Pixel 10a: no dropped frames when scrolling or fast-scrolling at the display's refresh rate, warm start under 1 s to the first grid.

### D61: Releases

**Gap:** D28 deferred a release pipeline until distribution

**Decision:** Releases are published on GitHub, which partly replaces D28: the signed APK can be downloaded there, and F-Droid stays the later option. Pushing a tag `vMAJOR.MINOR.PATCH` runs `.github/workflows/release.yml`. It builds `:app:assembleRelease` in the build image (D38) with `-PversionTag` set to the tag, signs with a key from the `release` environment (secrets `RELEASE_KEYSTORE_BASE64` and `RELEASE_KEYSTORE_PASSWORD`; `RELEASE_KEY_ALIAS` and `RELEASE_KEY_PASSWORD` are optional and default to the keystore's only key and the keystore password; only tags starting with `v` may use the environment), and verifies the signature with `apksigner`. The repository has immutable releases on, so assets cannot be added after publishing and the tag cannot be moved. The workflow therefore attaches everything to a draft first: `NextGallery-<version>.apk`, R8's `NextGallery-<version>-mapping.txt` and `SHA256SUMS`. The release notes are the version's section in CHANGELOG.adoc, and the run stops if that section is missing. Publishing is the last step, after which `pages.yml` is called, because a release published with `GITHUB_TOKEN` starts no other workflow. APK names: `NextGallery-<version>.apk` for release (`-unsigned` added without a key), `NextGallery-debug-<version>-<UTC timestamp>.apk` for debug, written to `app/build/outputs/nextgallery/<variant>/` by a task that runs after `assemble<Variant>`. AGP 9 no longer lets a build rename its own output.

### D63: Performance on the Pixel 10a (TODO 10.1)

**Gap:** D24 set the targets; nothing was measured

**Decision:** Measured on 2026-11-20 with 50 423 images: 50 000 generated 1024 × 768 JPEGs (45 000 in one folder, 5 × 1 000 in subfolders, dates over ten years, GPS on every fifth) and 423 WhatsApp photos. **Indexing** (`benchmarkRelease`): after adding the 50 000, the folder pass had them all in the list within 31 s; the location pass, which opens every JPEG, then took the rest of 369 s when it read one file at a time. It now reads four at once (`LocationBackfill`), and the whole sync took 77 s. A full sync that reads no file (after removing a folder) took 16 s. The app peaked at 230 to 250 MB PSS. The batch size (500) and Room transactions were not changed, because the folder pass is not what takes the time. **Macrobenchmark** (`GalleryBenchmarks`, 5 iterations, compiled with the Baseline Profile): cold start to first frame median 188 ms (184 to 204); without the profile 187 ms, so the profile brings no measurable gain at this size, and it is kept for larger libraries and later code. Folder grid scroll through the 45 000 folder: frame time P50 3.7 ms, P99 9.8 ms, no frame over its deadline (P99 overrun −3.4 ms). Viewer swipe: P99 overrun −1.7 ms. **Timeline fast-scroll misses D24**: P95 overrun +1.3 ms, P99 +13.1 ms. Limiting thumbnail decoding to four at once changed nothing (P99 +15.2 ms) and was dropped. A composition trace (runtime-tracing, 5 drags) showed why: no single cell is expensive (about 0.1 ms), but every drag step jumped more than a screen, so the grid composed and inserted a whole screen of new cells in each frame. **Change**: the grid no longer follows a fast thumb (`ScrollbarDrag`, also for the folder grid). A step of more than a quarter screen per drag event waits; the grid jumps once the steps get small again near the destination, the thumb rests for 80 ms, or the drag ends, and the date labels follow the thumb meanwhile. With it, the frames during the drag stay short and P90 overrun went from −3.9 to −5.7 ms, while P95 and P99 stayed (+1.3, +14.2 ms). The late frames left are: the landing jump (one screen composed in one frame, 14 to 34 ms at 60 Hz), a few frames dropped by the GPU or display with little app work, and a frame right after opening the tab, because the benchmark starts dragging at once. In the traced landing frame, each cell's `items[i]` (which also sends Paging a hint) took about 0.2 ms, but reading the cells with `peek` and sending one hint per screen did not shorten the landing on the device (median 25.3 ms against 26.1 ms over 10 drags each, P99 overrun 12 to 16 ms either way), so it was not kept. Open: the landing is measuring and placing a screen of new cells' nodes in one frame; to reach D24 a cell needs fewer nodes, or the landing has to be spread over several frames. The profile in `app/src/release/generated/baselineProfiles/` was generated with `BaselineProfileGenerator` on the Pixel 10a with Camera and WhatsApp folders added; `baseline-prof.txt` and `startup-prof.txt` hold the same rules, as the plugin writes them for `includeInStartupProfile`.

### Documentation site, first form (later D58)

D58 as it stood when the site was first deployed with 0.1.1 (2026-11-08); the change asciidoc-documentation replaced it with the AsciiDoc and Antora form, which is the current D58. Its text then: `README.md` and `docs/` are published as a GitHub Pages site (<https://drehtuer.github.io/NextGalleryApp/>) by `.github/workflows/pages.yml`. It runs when a GitHub release is published, so the site describes the latest release rather than `main`; it can also be run by hand. The site is built with GitHub's own Jekyll (`actions/jekyll-build-pages`, theme Primer) from a copy of `README.md` and `docs/`, so the Markdown stays the single source and the repository root holds no site files; the config lives in `.github/pages/`. Mermaid is rendered in the browser with mermaid.js from jsDelivr. The `github-pages` environment must allow deployments from release tags (tags starting with `v`).

### Network clients built on first use

The StrictMode log on the Pixel 10a showed that opening a folder built the Nextcloud HTTP clients on the main thread through the upload badges (over 300 ms, also when signed out). The clients are now built on their first request: `NextcloudModule` in `:core:platform` hands them a `Lazy<NextcloudHttpModule>`, as `ImageLoaderModule` does for the remote Coil loader. What StrictMode still reports is left as it is: osmdroid's setup when the map opens (a `MapView` must be created on the main thread), DataStore checking for its file, and an input stream Telephoto leaves open (`UriImageSource`).

### Version from the Git tag

`-PversionTag=v1.2.3` wins, then the nearest tag in the Git history that starts with `v` and a digit; a build where Git fails or finds no tag gets `v0.1.0`. `v1.2.3` gives version name 1.2.3 and version code 1002003 (major × 1 000 000 + minor × 1 000 + patch). Tags without the leading `v`, pre-release suffixes, `v0.0.0` and codes above Android's limit are refused.

### Licence and dependency checks in the build

The AboutLibraries Gradle plugin reads the POM files of what ships and fails the build on a licence outside `Apache-2.0`, `MIT`, `BSD-2-Clause` and `BSD-3-Clause`; only its data ships, not its runtime library. The application convention plugin fails the build if a proprietary group such as `com.google.android.gms` or `com.google.firebase` reaches a shipped classpath. Of the 150 shipped libraries, 149 are Apache-2.0 and one BSD-3-Clause.

## Risks / Trade-offs

- Timeline fast-scroll still misses D24 (D63): the grid now waits while the thumb moves fast, but the jump when it lands composes a whole screen in one frame (14 to 34 ms at 60 Hz). The other D24 targets are met. The remaining work is in the change fast-scroll-performance.
- The benchmark journeys (`Journeys.kt`) assume a populated folder list, but cannot drive the system folder picker. Add a folder with photos by hand before running them, and keep app data between runs; a build step that clears app data makes them fail with "Is a folder with photos added in Settings?". They open the first folder in the list (sorted by name), so for D24 that has to be the large one.
- The Baseline Profile brings no measurable start-up gain at 50 000 images (188 ms with it, 187 ms without); it is kept for larger libraries and later code.
- R8 can break things that no build notices (reflection in Navigation routes, Room, WorkManager, Tink, osmdroid, resource shrinking). The screens opened on `benchmarkRelease`, but signing in, the remote viewer and the upload hand-off still need a server; these checks are in the change verify-on-device.
- Map markers, crop handles and the pen canvas cannot be used with TalkBack (osmdroid overlays are not exposed to it). A photo's place can be read in the viewer's details and all photos are in the other views; rotating and scaling use ordinary buttons and fields.
- At 200 % font scaling the timeline rail's labels cover more of the headers, as it floats over the grid by design.
- The lint check `HardcodedText` only sees XML; Kotlin sources were searched by hand for user text and counts built by hand.
- Privacy was confirmed by reading the code and the APK, not by watching the traffic on the wire.
- Releases are immutable once published, so a mistake needs a new version. The Gradle wrapper retries the distribution download 5 times, starting with a 5 s back-off, because GitHub's release storage answered with HTTP 504 for an hour on 2026-11-08 and failed the v0.1.1 release build three times; `./gradlew wrapper` resets these values, so set them again after a wrapper update.
