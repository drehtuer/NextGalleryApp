# Design: Open photos from camera apps

## Context

The main activity accepts `ACTION_VIEW` with an `image/*` content URI and shows the image without the navigation graph.

## Decisions

### D65: Review requests from camera apps

**Gap:** Camera apps open the last photo with a review action, which was neither declared nor accepted.

**Decision:** `MediaStore.ACTION_REVIEW` and `com.android.camera.action.REVIEW` are treated exactly like `ACTION_VIEW`, with the same limits: `image/*` content URIs only. The second action is unofficial, but older camera apps still use it. `ACTION_REVIEW_SECURE` is not accepted, because showing photos over the lock screen needs its own rules for what may be seen there. Taking over the package name of Google Photos to reach Pixel Camera is ruled out.

## Risks / Trade-offs

- [Pixel Camera, the camera of the reference device, still opens Google Photos] → Documented as a limit; a check needs another camera app.
