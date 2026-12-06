# Design: Phase 9 – Upload status check and hand-off to the Nextcloud app

## Context

The phase depends on the settings of Phase 4 and on the WebDAV client, the account and the remote root setting of Phase 8. The local selection (D33) and the thumbnail cell's badge slot come from Phase 2; the badge icons and the dimmed Upload action follow DESIGN.adoc (task 10.0). Uploading itself is left to the Nextcloud app (D36).

## Decisions

### D13: Remote ↔ local mapping

**Gap:** "Relative path" is undefined

**Decision:** Each indexed local folder (D55) maps to `<remoteRoot>/<folder relative path>`. "Uploaded" means the same name and size exist there; checksums only confirm a match when the server provides them. The remote root should match the target folder the Nextcloud app uploads to (D31). Files the Nextcloud app renamed (e.g. on a name conflict) show as "not uploaded"; an optional checksum-only scan of a remote folder is a later option.

### D31: Uploading

**Gap:** Own upload queue was planned (was O5, O6, O7)

**Decision:** The app does not upload by itself. The "Upload" action hands the selected images to the official **Nextcloud Android app** (`com.nextcloud.client`) with an explicit `ACTION_SEND` / `ACTION_SEND_MULTIPLE` intent. The Nextcloud app chooses the target folder and handles name conflicts, large files (chunking), retries and progress. If the Nextcloud app is not installed, the action is disabled with a hint. NextGalleryApp only checks and shows the upload status (badges), refreshed every 6 hours with a network, after a sign-in or a new remote folder, and on returning from the Nextcloud app after a hand-off.

### Badges through the ids on screen

The DAO has no `observeStatusByBucket`: the timeline needs the ids of the visible images anyway (ARCHITECTURE.adoc §5.2), so the folder grid uses them as well, and the paging query stays as it was. No `deleteForMissingMedia()` either: the foreign key removes a row with its image. `upsertExisting` leaves out images deleted during the check.

### Skip rule and one read per version

A folder is not compared again if the server folder's etag (`remote_folder_etag`) is unchanged and every image has a row for the same remote path, size and modification date. A local image is only read for a name-and-size match that was not compared before, through a function parameter of the matcher, and from its original bytes (`setRequireOriginal`), because the system otherwise blanks the location in the file.

### The hand-off check runs on every resume

`onReturnedFromHandoff()` became `onAppResumed()`, called on every resume: it requests a check only after a hand-off, and also looks for the Nextcloud app again, so an app installed in the meantime works at once. `prepare` returns an `UploadHandoff`, because `:core:ui` carries out the intent.

## Risks / Trade-offs

- An upload still running when you return from the Nextcloud app only shows at the next periodic check, up to 6 hours later.
- Files the Nextcloud app renamed, or uploaded to a folder outside the remote root, stay "not uploaded" (D13).
- If the Nextcloud app lacks `ACCESS_MEDIA_LOCATION`, the system may blank GPS in a handed-off image, so a checksum comparison finds a difference and the image stays "not uploaded". Without `ACCESS_MEDIA_LOCATION` in NextGallery itself, a name-and-size match stays unconfirmed.
- Badges are not shown in the map's cluster sheet, and Upload is not in the map's own selection bar, only in the selection overview it opens.
