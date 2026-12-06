# Tasks

## 1. Model & settings (TODO 9.1)

- [x] 1.1 `UploadState` (`Unknown`, `NotUploaded`, `Uploaded(verifiedByChecksum)`).
- [x] 1.2 `remoteRoot` in settings (should match the Nextcloud app's upload folder); `RemoteTargetResolver.remotePathFor(item, remoteRoot)` = `<remoteRoot>/<local relative path>/<displayName>`. Tests: nesting, trailing slashes, special characters.
  * Note: `remoteRoot` and its setting were already there from Phase 8.

## 2. Database (migration → next version) (TODO 9.2)

- [x] 2.1 `UploadStateEntity` (`upload_state`: media_id PK, remote_path, local_size, remote_etag, checksum_verified, state, checked_at). Migration test.
  * Note: Schema version 3. Also `local_date_modified_s` as in ARCHITECTURE.adoc §4.1, and `remote_folder_etag` for the skip rule of §5.7.
- [x] 2.2 `UploadStateDao`: `upsertAll`, `observeStatusFor(ids)`, `observeStatusByBucket(bucketId)`, `deleteForMissingMedia()`, `clear()`. Tests per method.
  * Note: No `deleteForMissingMedia()`: the foreign key removes the rows. No `observeStatusByBucket`: the timeline needs the visible ids anyway (§5.2), and the folder grid uses them as well. Added what the check reads, and `upsertExisting`, which leaves out images deleted during the check.

## 3. Status check (`:core:data` + `:core:platform`) (TODO 9.3)

- [x] 3.1 `ChecksumCalculator.sha1(InputStream)` / `md5(InputStream)` (streaming, JVM); content opened through the `MediaContentSource` port (`ContentResolverContentSource` adapter, Robolectric test). Tests with fixture bytes.
  * Note: Reads the original with `setRequireOriginal`, because the system otherwise blanks the location in the file, so also an on-device test.
- [x] 3.2 `ChecksumParser.parse("SHA1:… MD5:…")`. Tests.
- [x] 3.3 `UploadStateMatcher.match(localItems, remoteListing)` – path+size match; if remote has `oc:checksums`, confirm via local hash. Tests: match, size mismatch, missing remote, checksum confirm/mismatch.
  * Note: The image is read through a function parameter, and only for a name-and-size match that was not compared before.
- [x] 3.4 `UploadStateRepository.refreshAll()`: one PROPFIND per local folder → matcher → upsert. JVM tests: success, offline → retryable failure, logged out → no-op.
- [x] 3.5 `UploadStateSyncWorker` in `:core:platform` (periodic e.g. 6 h, network constraint; one-shot via `requestUploadStateSync()`), maps the result. Tests (Robolectric): success, retry.

## 4. Hand-off (`:core:data` + `:core:platform`) (TODO 9.4)

- [x] 4.1 `NextcloudAppSource` port; `PackageManagerNextcloudAppSource` + manifest `<queries>` for `com.nextcloud.client`. Test (Robolectric): installed / not installed.
- [x] 4.2 `UploadHandoffRepository.prepare(ids)`: drops `Uploaded` items, returns a `ShareSpec` targeted at `com.nextcloud.client`; `NothingToUpload` when all are uploaded; `NextcloudAppMissing` when not installed. `onReturnedFromHandoff()` → `requestUploadStateSync()`. JVM tests per outcome.
  * Note: As `onAppResumed()`, called on every resume: it requests a check only after a hand-off, and also looks for the Nextcloud app again. Returns `UploadHandoff`, because `:core:ui` carries it out.
- [x] 4.3 `ShareIntentFactory` honours a target package (explicit intent). Robolectric test.

## 5. UI (TODO 9.5)

- [x] 5.1 `UploadBadge` composable in `:core:ui` (icon per `UploadState`, content description). Compose test per state.
- [x] 5.2 Folder grid and timeline ViewModels combine paging items with `observeStatusFor`; badges shown only when logged in. Tests.
  * Note: Through the ids of the images on screen; the paging query stays as it was. No badges in the map's cluster sheet: the task names the folder grid and the timeline.
- [x] 5.3 "Upload" action in viewer, `SelectionTopBar` and selection overview: hand-off of the not-yet-uploaded items; disabled with a hint when the Nextcloud app is missing; hidden when logged out. Tests per case.
  * Note: Dimmed and still tappable, as in DESIGN.adoc. Not in the map's own selection bar, but in the selection overview it opens.
- [x] 5.4 Settings: remote root. Tests.
  * Note: Done in Phase 8; changing it now requests a check.

## 6. Update docs (TODO 9.6)

- [x] 6.1 ARCHITECTURE.adoc (upload-state algorithm, hand-off) and README "How already uploaded is determined" match code.

## Definition of done

Badges reflect server state without blocking the grid; selected images that are not on the server open in the Nextcloud app's upload screen; badges update after returning; already-present files are not handed over again; tests for every function; CI green.
