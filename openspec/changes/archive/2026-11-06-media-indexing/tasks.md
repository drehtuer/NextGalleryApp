# Tasks

## 1. `:core:common` (JVM) (TODO 1.1)

- [x] 1.1 `DispatcherProvider` interface + `DefaultDispatcherProvider` (`io`, `default`, `main`). Test: `TestDispatcherProvider` returns injected `StandardTestDispatcher`.
  * Note: Only `io` and `default`; no `main` (ViewModels use `viewModelScope`).
- [x] 1.2 `AppResult<T>` / `runCatchingCancellable {}` helper that rethrows `CancellationException`. Tests: success, failure, cancellation rethrown.
  * Note: Plus `AppError.from(throwable)`.
- [x] 1.3 `Clock` abstraction (`SystemClock` impl) for testable timestamps. Test: returns injected instant.
  * Note: `Clock` also provides the device time zone (`zone()`).
- [x] 1.4 `Debouncer` / `Flow.debounceSignals()` helper. Test with virtual time: bursts collapse to one emission.
  * Note: Not needed: `IndexScheduler` uses kotlinx `debounce` directly; covered by its burst test.

## 2. `:core:model` (JVM) (TODO 1.2)

- [x] 2.1 `MediaId` (value class over `MediaStore._ID`), `MediaItem` (id, contentUri, displayName, relativePath, bucketId, bucketName, mimeType, sizeBytes, width, height, orientation, dateTakenMillis, dateModifiedSeconds, generationModified?, latitude?, longitude?, takenLocalDate).
  * Note: Fields as in ARCHITECTURE.adoc §3.3.
- [x] 2.2 `Folder` (bucketId, name, relativePath, itemCount, coverItem).
- [x] 2.3 `SupportedMimeTypes` (`image/jpeg`, `image/png`, `image/webp`, `image/heic`, `image/heif`, `image/gif`) with `isSupported(mime)` and `isEditable(mime)` (JPEG, PNG only; D29). Tests: each supported/unsupported type, each editable/non-editable type.
  * Note: Includes `isEditable` (D29).
- [x] 2.4 `FolderRule` (path, `Include`/`Exclude`) and `FolderRules.matches(relativePath)`; default excludes (`WhatsApp/Media/.Statuses`, `Android/data`). Tests: include match, exclude wins over include, prefix vs. sibling (`DCIM/Cam` vs `DCIM/Camera`), empty include list = all.
  * Note: `FolderRule` is in `:core:model`; matching is `FolderRuleMatcher` and the defaults are `DefaultFolderRulesProvider`, both in `:core:data` (they need `RelativePaths` from `:core:common`).
  * Note: Replaced by D55.
- [x] 2.5 `MediaAccess` enum (`Full`, `Partial`, `Denied`), `ScannedImage`, `RawExif`, `PlatformConfirmation` (opaque handle).

## 3. `:core:data` (JVM) – ports and indexing logic (TODO 1.3)

- [x] 3.1 Ports: `MediaScanSource` (`fullScan()`, `changesSince(generation)`, `allIds()`, `mediaStoreVersion()`, `noMediaPaths()`), `MediaChangeSource`, `ExifSource`, `MediaPermissionSource`, `MediaIndexStore`, `SyncStateStore`, `WorkScheduler`. Plus hand-written fakes in `testFixtures`.
  * Note: Per-volume API; no `noMediaPaths()` (see next item). Fakes live in the module's tests; they move to `testFixtures` once another module needs them.
- [x] 3.2 `NoMediaMatcher.isHidden(relativePath, noMediaPaths)`. Tests: folder with `.nomedia`, nested subfolder, unrelated sibling.
  * Note: Dropped: MediaStore already hides folders with a `.nomedia` file (D6); confirmed by `MediaStoreScannerTest` on the Pixel 10a.
- [x] 3.3 `ExifDateParser.parse(dateTimeOriginal, offsetTimeOriginal, subSec)`. Tests: plain, with offset, with sub-seconds, malformed → null.
- [x] 3.4 `DateResolver.resolve(dateTaken, exifDate, dateModified, zone): ResolvedDate` (DATE_TAKEN → EXIF → DATE_MODIFIED, local date). Tests: each fallback branch, zone boundary at midnight.
- [x] 3.5 `MediaAccessResolver.resolve(grantedPermissions)` and `requiredPermissions()`. Tests: full, selected only, none.
  * Note: Folded into `DefaultMediaAccessRepository` (`currentAccess()`, `requestedPermissions`).
- [x] 3.6 `MediaIndexer` with `fullScan()` and `incrementalSync()` against fake ports:
- [x] 3.7 full scan: stream scan source, apply `FolderRules` + `NoMediaMatcher`, resolve taken date, upsert in batches, delete rows not seen. Tests: insert new, update changed, delete removed, excluded folder skipped, `.nomedia` skipped.
- [x] 3.8 incremental: `changesSince(lastGeneration)` plus id-diff for deletions; fall back to full scan when the MediaStore version changed. Tests: changed-only upsert, deleted item removed, version change → full scan.
  * Note: Also removes images that moved into an excluded folder.
- [x] 3.9 persist sync state after success. Test: state written only on success.
- [x] 3.10 `IndexRepository.sync(mode): AppResult<IndexStats>` and `observeStatus()`. Tests: success, scan failure → `Failure`.
- [x] 3.11 `IndexScheduler`: `onAppStart()` → `WorkScheduler.enqueueIndex(FULL)` if never indexed, else `INCREMENTAL`; collects `MediaChangeSource` debounced (2 s) → incremental; media access change → full. Tests: first launch → full, later → incremental, burst of changes → one enqueue, access change → full.
- [x] 3.12 `MediaRepository` interface + `DefaultMediaRepository`: `observeIndexedCount()`, `getItem(id)`. Tests per method with fake `MediaIndexStore`.
  * Note: `observeIndexedCount()` was removed in Phase 2, when the folder list replaced the count placeholder.

## 4. `:core:database` (Android adapter) (TODO 1.4)

- [x] 4.1 `MediaEntity` (`media` table; PK `id`; indices on `bucket_id`, `taken_local_date`, `date_modified`, `relative_path`).
  * Note: Also stores `bucket_name`; indices on `(bucket_id, date_taken_ms)`, `date_taken_ms`, `(local_year, local_month, local_day)`, `volume_name`.
- [x] 4.2 `SyncStateEntity` (`sync_state`: last full scan time, last `GENERATION_MODIFIED`, MediaStore version string).
- [x] 4.3 `MediaDao`: `upsertAll`, `deleteByIds`, `deleteNotIn(ids)` (chunked), `getAllIdsWithModified()`, `observeCount()`, `getById()`. Tests (in-memory Room, Robolectric): one per method.
  * Note: `deleteNotIn` is computed in `MediaIndexer`; chunking in `RoomMediaIndexStore`.
- [x] 4.4 `SyncStateDao`: `get()`, `put()`. Tests: default empty, round-trip.
  * Note: Plus `hasAny()`.
- [x] 4.5 `NextGalleryDatabase` (version 1, exported schema in `core/database/schemas`). Test: `MigrationTestHelper` setup ready for future migrations.
  * Note: Schema v1 exported; the Room convention plugin adds the schemas to unit-test assets so `MigrationTestHelper` works under Robolectric.
- [x] 4.6 `RoomMediaIndexStore`, `RoomSyncStateStore` implementing the ports, with entity ↔ model mappers; `DatabaseModule` (Hilt) binding them. Tests: mapper round-trip; each store method delegates to the DAO (Robolectric, in-memory Room).

## 5. `:core:media` (Android adapter) (TODO 1.5)

- [x] 5.1 `MediaStoreQuery`: projection, selection for supported mime types, `IS_PENDING = 0`, `IS_TRASHED = 0`. Test: generated selection/args (Robolectric).
  * Note: Plain JVM test; MediaStore hides pending and trashed rows by default, so no extra conditions.
- [x] 5.2 `CursorMapper.toScannedImage(cursor)`. Test with `MatrixCursor` (Robolectric): all columns, nulls.
- [x] 5.3 `MediaStoreScanner` implementing `MediaScanSource` (batches of 500, `GENERATION_MODIFIED`, `.nomedia` paths from `MediaStore.Files`). Tests: instrumented (local emulator / Pixel 10a) with inserted test images, one per method (ARCHITECTURE.adoc §13.1).
  * Note: Instrumented `MediaStoreScannerTest` passes on the Pixel 10a.
- [x] 5.4 `AndroidExifSource` implementing `ExifSource` (`androidx.exifinterface`, `MediaStore.setRequireOriginal` when `ACCESS_MEDIA_LOCATION` is granted); returns raw tag strings, no parsing. Tests: tag extraction from sample JPEGs in `src/test/resources` (Robolectric); `setRequireOriginal` with/without permission instrumented.
  * Note: Only the date tags for now; GPS and `setRequireOriginal` come in Phase 6. EXIF test writes a real JPEG with Robolectric native graphics.
- [x] 5.5 `MediaStoreChangeObserver` implementing `MediaChangeSource` (`callbackFlow` over `ContentObserver`). Test: register/unregister on collect/cancel (Robolectric).
- [x] 5.6 `AndroidMediaPermissionSource` implementing `MediaPermissionSource`. Test: granted set reflects shadowed permissions (Robolectric).
- [x] 5.7 `MediaModule` (Hilt) binding the adapters.

## 6. `:core:platform` (Android adapter and wiring) (TODO 1.6)

- [x] 6.1 `IndexWorker` (`@HiltWorker`, `CoroutineWorker`): input `mode`, calls `IndexRepository.sync(mode)`, maps `Success` → `success()`, `Failure` → `retry()`. Tests (`TestListenableWorkerBuilder`, Robolectric): success, failure → retry.
  * Note: `PermissionDenied` → `failure()` (retrying cannot help), other failures → `retry()`.
- [x] 6.2 `WorkManagerScheduler` implementing `WorkScheduler`: unique work `index`, `KEEP` for app start, `APPEND_OR_REPLACE` for changes. Tests (`WorkManagerTestInitHelper`): enqueued request has the expected name, policy and input.
  * Note: Every request uses `APPEND_OR_REPLACE`; full scans are expedited.
- [x] 6.3 `DispatchersModule`, `ApplicationScopeModule`, `RepositoryModule` (binds `:core:data` interfaces). WorkManager initialization via `Configuration.Provider` with `HiltWorkerFactory` in `NextGalleryApplication` (remove default initializer in manifest).
  * Note: Implemented as `PlatformModule` and `RepositoryModule`; no application scope needed yet (the change observer runs in `MainViewModel`).

## 7. Permissions UI (TODO 1.7)

- [x] 7.1 `:app` manifest: `READ_MEDIA_IMAGES`, `READ_MEDIA_VISUAL_USER_SELECTED`, `ACCESS_MEDIA_LOCATION`. (`INTERNET` added in Phase 8.)
- [x] 7.2 `:core:ui` `rememberMediaPermissionState()` + `PermissionRationale` composable (explain, request, "select more photos" for partial, open app settings when permanently denied). Compose UI tests: each state renders the correct action.
  * Note: Stateless `MediaAccessRequest` and `LimitedAccessBanner` in `:core:ui` (Compose tests); the permission launcher is wired in `MainActivity` and not unit-tested (Android glue).

## 8. `:core:ui` foundation (TODO 1.8)

- [x] 8.1 `NextGalleryTheme` (Material 3, light/dark) with placeholder colour, typography, shape and spacing tokens; the final values come from Claude Design later (D22). Compose test: renders in light/dark.
  * Note: Spacing and sizes were added in Phase 2 (`NextGalleryTheme.dimensions`).
- [x] 8.2 Common composables: `LoadingIndicator`, `EmptyState`, `ErrorState`. Compose UI test each.

## 9. `:app` shell (TODO 1.9)

- [x] 9.1 Type-safe routes (`@Serializable object FoldersRoute`, ...) in `:app` `navigation/Routes.kt`; `NextGalleryNavHost`.
- [x] 9.2 Bottom navigation bar (Folders, Timeline, Map, Nextcloud) with placeholder screens. Compose UI test: tab switching.
  * Note: Placeholder screens live in `:app` until the features replace them.
- [x] 9.3 `MainViewModel` exposing `MainUiState(mediaAccess, indexedCount)`; calls `IndexScheduler.onAppStart()`. JVM tests: state on permission granted/denied.
  * Note: `AccessRequestFinished` event forces a rebuild after the permission dialog or photo selection closes; the change observer starts once access is granted.
- [x] 9.4 Debug-only screen/log showing indexed count to verify indexing.
  * Note: Replaced in Phase 2: the folder list shows the number of images per folder.

## 10. Update docs (TODO 1.10)

- [x] 10.1 Update docs – ARCHITECTURE.adoc (indexing flow, DB schema v1) and README match code.

## Definition of done

On a device with photos, granting permission fills the `media` table; adding/deleting a photo updates the index within seconds; partial access indexes only selected photos; all new functions have tests; CI green.
