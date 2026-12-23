# Open photos from camera apps

## Why

Camera apps ask for a gallery with a "review" request when the user taps the thumbnail of the last photo. NextGallery only answers "view" requests, so those camera apps do not offer it.

## What Changes

- NextGallery answers both review requests for an image: the official `android.provider.action.REVIEW` and the older, unofficial `com.android.camera.action.REVIEW`.
- The photo opens like any image from another app: alone and zoomable.

Not included: Pixel Camera, which reportedly opens Google Photos by its package name, so no other app can answer; videos; swiping to other photos; review from the lock screen.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `image-viewer`: images opened from other apps include photos a camera app asks to review.

## Impact

- `:app`: the intent filter of the main activity and the check of the incoming intent.
- `docs/ARCHITECTURE.adoc`, `docs/STATUS.adoc`, `docs/CHANGELOG.adoc`.
