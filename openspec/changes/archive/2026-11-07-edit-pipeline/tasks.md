# Tasks

## 1. Model (`:core:model`) (TODO 7.1)

- [x] 1.1 `EditOperation` sealed interface: `Rotate(quarterTurns)`, `Crop(normalizedRect)`, `Scale(targetWidth, targetHeight)`, `PenStroke(points, colorArgb, widthPx-normalized)`.
  * Note: In the package `core.model.edit`, with `ImageSize`, `NormalizedPoint`, `NormalizedRect`, `Matrix3` and `PreviewImage`.
- [x] 1.2 `EditHistory` (immutable list + cursor): `push`, `undo`, `redo`, `canUndo`, `canRedo`, `operations`. Tests per function, push after undo truncates redo.
- [x] 1.3 `AspectRatio` (`Free`, `Square`, `R4_3`, `R16_9`, `Original`) + `CropMath.constrain(rect, ratio, bounds)`. Tests per ratio.
  * Note: Also `CropMath.handleAt` and `drag` for the crop frame. 4:3 and 16:9 follow the image, so an upright image gets 3:4 and 9:16.
- [x] 1.4 `ScaleMath.fromPercent()` / `fromTargetWidth()` / `fromTargetHeight()` keeping aspect. Tests.
- [x] 1.5 `GeometryMapper`: maps pen/crop coordinates through prior rotate/crop/scale so ops compose. Tests per op order.
  * Note: Coordinates of an operation are relative to the image just before it, so a point is mapped through the operations that follow it.

## 2. Rendering (TODO 7.2)

- [x] 2.1 `EditGeometry.steps(ops, sourceSize): RenderPlan` in `:core:data` (output size, 3×3 matrices, crop rects, stroke paths in pixels, orientation bake-in). JVM tests: one per op type + combinations.
  * Note: All operations flatten into one matrix from source to output, whose size also does the clipping, so there are no crop rects and only the two bitmaps of D30. `ImageDecoder` delivers upright pixels, so the plan starts from the upright size and the bake-in is done by the decoder (tested in `BitmapImageRendererTest`).
- [x] 2.2 `MemoryBudget.check(sourceSize, outputSize, availableBytes): Fits | Refused(requiredBytes, availableBytes)` in `:core:data` (D30). JVM tests: fits, exactly at the limit, too large → refused with both numbers.
- [x] 2.3 On the Pixel 10a, check that the memory estimate respects Android 17's per-app memory limit, not only `availMem` (D40); adjust `ActivityManagerMemoryInfo` if needed.
  * Note: Checked on 2026-11-07: `adb shell am memory-limiter status` reports `disabled` on the Pixel 10a, so `availMem` is the right measure for now. Check again if a later Android update enables the limiter; Android offers no public API for its value.
- [x] 2.4 `MemoryInfoSource` port; `ActivityManagerMemoryInfo` in `:core:platform` (`ActivityManager.MemoryInfo.availMem` minus safety margin). Test (Robolectric): value from shadowed `MemoryInfo`, margin subtracted.
  * Note: The margin is the system's low-memory threshold plus 200 MB.
- [x] 2.5 `sampleSizeFor(source, maxSide)` in `:core:data`. JVM tests.
- [x] 2.6 `ImageRenderer` port; `BitmapImageRenderer` adapter in `:core:media` (`ImageDecoder` decode, apply `RenderPlan` via `Matrix`/`Canvas`/`Path`, return `PreviewImage` handle). Tests (Robolectric, native graphics): applies a matrix, a crop and a stroke on a small bitmap.
  * Note: An `OutOfMemoryError` becomes the same refusal as the check before it. A scaled-down save decodes only as many pixels as the output needs.
- [x] 2.7 Encoding in `BitmapImageRenderer`: JPEG (quality 95) and PNG, keeping the source format (D29). Tests per format (Robolectric).
- [x] 2.8 `ExifPolicy.forOutput(sourceTags, newWidth, newHeight)` in `:core:data` (which tags to copy, orientation normal, new dimensions; JVM tests) and `ExifWriter` in `:core:media` applying it (Robolectric fixture test).
  * Note: `ExifWriter` is the port, `AndroidExifWriter` the adapter. Reading through `setRequireOriginal` keeps the location; on-device check below.

## 3. Saving (`:core:data` + `:core:media`) (TODO 7.3)

- [x] 3.1 `CopyNamer.nameFor(displayName, existingNames)` in `:core:data` (e.g. `IMG_1234_edited.jpg`, numbered on collision). JVM tests.
- [x] 3.2 `MediaWriteSink` port; `MediaStoreWriter` adapter: `insertPending(displayName, relativePath, mime)`, `requestOverwrite(contentUri): PlatformConfirmation` (`createWriteRequest`), `publish()`, `cleanupPending()`. Tests (Robolectric): insert sets `IS_PENDING`, publish clears it; overwrite request built for the URI.
  * Note: Robolectric tests run against a stand-in provider; `MediaStoreWriterTest` is the instrumented test against the real one, on entries it inserted itself. `cleanupPending` runs on app start.
- [x] 3.3 `EditRepository.save(sourceId, ops, mode = NewCopy|Overwrite): SaveOutcome` → triggers incremental index. Tests per mode/outcome.
  * Note: Overwriting continues in `commitOverwrite` after the confirmation. It keeps a temporary backup and puts it back if writing fails. The index syncs inline, so the viewer can open the copy right away.

## 4. `:feature:editor` (TODO 7.4)

- [x] 4.1 `EditorRoute(mediaId)`; `EditorViewModel` → `EditorUiState(previewBitmap, activeTool, history, cropRect, penColor, penWidth, saving)`; events per tool, `Undo`, `Redo`, `Save(mode)`, `Discard`. A refused scale or save (`InsufficientMemory`) leaves the image unchanged and shows a message with the required and available memory (D30, with the numbers). Tests per event, including both refusal cases; preview re-render runs on `Default` dispatcher.
  * Note: The dispatcher is in `DefaultEditRepository` and tested there. The design has no apply button for a crop: it is applied on leaving the tool, on another action and on saving.
- [x] 4.2 `EditorScreen` with tool bar; `RotateTool`, `CropOverlay` (handles + aspect chips), `ScaleDialog` (percent / width / height), `PenCanvas` (pointer input, color & width pickers). Compose UI tests per tool.
- [x] 4.3 Unsaved-changes dialog on back; save mode dialog (new copy default, overwrite). Compose tests.
  * Note: The save mode is the menu of DESIGN.adoc, not a dialog, with "Save as copy" first.
- [x] 4.4 Viewer "Edit" button shown only for editable formats (JPEG, PNG; D29) → `EditorRoute` in `:app`; after save, viewer navigates to the new copy. Test.
  * Note: After an overwrite it returns to the same image, with Coil's memory cache cleared.

## 5. Update docs (TODO 7.5)

- [x] 5.1 ARCHITECTURE.adoc (edit pipeline) and README match code.

## Definition of done

All four tools work with undo/redo; saved copies appear in the gallery with correct orientation, dimensions and preserved EXIF; overwrite goes through system confirmation; scales and saves that exceed available memory are refused with an explanatory message (D30), never an OOM; Edit is offered only for JPEG and PNG; tests for every function; CI green.
