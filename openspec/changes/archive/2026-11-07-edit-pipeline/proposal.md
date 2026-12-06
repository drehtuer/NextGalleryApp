# Phase 7 – Editor: rotate, crop, scale, pen

## Why

Phase 7 adds a non-destructive edit pipeline with undo/redo, saving a new copy or overwriting with EXIF preserved. Editing full-resolution photos on a phone can run out of memory, and an overwrite can destroy the original, so the editor must refuse what does not fit and must never endanger an image.

## What Changes

- The viewer offers Edit for JPEG and PNG images only (D29).
- New black editor with Rotate, Crop (Free, Original, 1:1, 4:3, 16:9), Scale (percent, width, height) and Draw (six colours, width 1–64 px), with undo and redo (D12).
- Edits are a list of operations; the preview renders on an image of at most 2048 px, the save at full resolution with the same geometry (D12).
- "Save as copy" writes `IMG_1234_edited.jpg` (numbered on collision) in the same folder and opens it; "Overwrite original" asks the system first and keeps a backup until the write succeeded.
- Saves keep the source format (JPEG quality 95, PNG lossless) and the EXIF data, with the orientation reset to normal and the new dimensions (D12, D29).
- A scale or save that does not fit in the available memory is refused with the required and available memory (D30); an out-of-memory error during rendering becomes the same refusal.
- Closing with unsaved changes asks first.

## Capabilities

### New Capabilities

- `image-editor`: the Edit action, the editor's tools, undo and redo, saving as a copy or over the original, output format and EXIF, the memory guard and save failures.

### Modified Capabilities

None.

## Impact

- Modules: edit model in `:core:model` (package `core.model.edit`); geometry, memory budget, EXIF policy, copy naming and the edit repository in `:core:data`; rendering, encoding, EXIF writing and MediaStore writes in `:core:media`; the memory source in `:core:platform`; new `:feature:editor`; the viewer's Edit button and the editor route in `:feature:viewer` and `:app`.
- Dependencies: `androidx.exifinterface` (already used for reading).
- Permissions: none new. Overwriting goes through the system's write confirmation; a copy reads the original with `ACCESS_MEDIA_LOCATION` when granted, so that it keeps the location.
- Data: no Room schema change; the index syncs inline after a save. Pending MediaStore entries left by a crash are removed on app start.
