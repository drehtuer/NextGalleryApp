# Design: Phase 7 – Editor: rotate, crop, scale, pen

## Context

The editor is opened from the Phase 3 viewer and uses its system request helpers (`PlatformConfirmation` for the write confirmation). The geometry, the memory budget, the EXIF policy and the copy naming are pure Kotlin in `:core:data`; `ImageDecoder`, `Bitmap`, `Canvas` and MediaStore stay in the adapters, and rendered images cross the ports as an opaque `PreviewImage`. The editor is always black and keeps all four tools of the README (D50, recorded in the apply-design change); its look and wording come from DESIGN.adoc.

## Decisions

### D12: Editor model

**Gap:** Not specified

**Decision:** Non-destructive: a list of `EditOperation` with undo/redo. The preview renders on a downsampled bitmap; saving renders at full resolution. EXIF is copied, orientation is reset to normal and dimensions are updated.

### D29: Editing formats

**Gap:** Not specified (was O11)

**Decision:** The editor supports JPEG and PNG, and saves in the source format (JPEG quality 95, PNG lossless). Other formats (HEIC/HEIF, WebP, GIF) can be viewed, shared and deleted, but the Edit action is not offered for them in v1.

### D30: Editor memory limit

**Gap:** Not specified (was O17)

**Decision:** The app never degrades quality silently and never risks an out-of-memory crash. Before applying a scale and before rendering a full-resolution save (new copy or overwrite), it estimates the memory needed (source and output bitmaps at 4 bytes per pixel) and compares it with the memory currently available. If it does not fit, the operation is refused and the user is told why, e.g. "This image needs about 480 MB of memory, but only 300 MB are available." Bitmap pixels live in native memory, so "available" comes from `ActivityManager.MemoryInfo` (minus a safety margin), not from the Java heap size.

### One render plan, two bitmaps

`EditGeometry` flattens all operations into one `RenderPlan`: the output size, one 3×3 matrix from source to output pixels, and the strokes in output pixels. The output size does the clipping, because every later crop lies inside the earlier ones, so there are no crop rectangles and an edit needs exactly the two bitmaps of D30; scaling down and up again loses nothing. The preview uses the same plan fitted to 2048 px, so preview and save have the same geometry. `ImageDecoder` delivers upright pixels, so the plan starts from the upright size and the EXIF orientation is baked in by the decoder.

### Coordinates relative to the image before the operation

Each operation's coordinates are relative to the image just before it, so a point is mapped through the operations that follow it (`GeometryMapper`). The pen width is stored as a fraction of the longer side, so a stroke looks on the saved image as it did on the screen.

### Crop without an apply button

The design has no apply button for a crop: the frame lives in the UI state and is applied on leaving the Crop tool, on any other action and on saving; undo first resets the frame. 4:3 and 16:9 follow the image, so an upright image gets 3:4 and 9:16.

### Saving never endangers an image

Rendering, encoding and EXIF happen in temporary files in the cache. A new copy stays a pending, hidden MediaStore entry until it is complete and is removed if anything fails; leftovers are cleaned up on app start. An overwrite first copies the original to a temporary backup and puts it back if writing fails; if that fails too, the backup is saved as a new image. The index syncs inline after a save, so the viewer can open the copy at once; an overwritten image keeps its URI, so the route clears Coil's memory cache.

### Available memory

`availableBytes` is `ActivityManager.MemoryInfo.availMem` minus the system's low-memory threshold and a 200 MB margin, and at most half of the RAM, because Android 17 limits each app but has no API to read the limit (D40). An `OutOfMemoryError` during rendering becomes the same refusal as the check before it. A scaled-down save decodes only as many pixels as the output needs.

## Risks / Trade-offs

- Overwriting an image is not atomic, because MediaStore has no atomic replace: if the process dies during the short write, the image can be incomplete. Failures inside the process restore the original from a backup.
- If photo location access is denied, GPS is lost from a saved image.
- The editor's history does not survive process death.
- Crop handles and the pen canvas only follow gestures and cannot be used with TalkBack; Rotate and Scale use ordinary buttons and fields.
- A wide-gamut colour space is kept, but an Ultra HDR gain map is dropped.
- Android 17's per-app memory limiter was `disabled` on the Pixel 10a when checked on 2026-11-07 (`adb shell am memory-limiter status`), so `availMem` is the right measure for now. Check again if a later Android update enables the limiter; Android offers no public API for its value.
