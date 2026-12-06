# Tasks

## 1. Model (`:core:model`) (TODO 8.1)

- [x] 1.1 `NextcloudAccount(serverUrl, loginName, userId, appPassword)` (password never logged; `toString` redacted). Test: redaction.
- [x] 1.2 `RemoteItem(path, name, isDirectory, size, mime, etag, lastModified, fileId, checksums?)`.
  * Note: Also `permissions`, `hasPreview` and `childCount` (`nc:contained-file-count`, for the folder rows' counts; servers that don't send it show no count).

## 2. Credentials (TODO 8.2)

- [x] 2.1 `SecretCipher` port and `AccountStore` in `:core:data` (DataStore-core + `SecretCipher`): `observeAccount()`, `save()`, `clear()`. JVM tests per function with a fake cipher; undecryptable data → null.
- [x] 2.2 `KeystoreSecretCipher` in `:core:platform`: Tink `AndroidKeysetManager` with Android Keystore master key (`android-keystore://nextgallery_master`). Test: encrypt/decrypt round-trip, instrumented (Robolectric has no `AndroidKeyStore`).
  * Note: `KeystoreSecretCipherTest` passes on the Pixel 10a (2026-11-20).

## 3. `:core:nextcloud` client (TODO 8.3)

- [x] 3.1 `:app` manifest: `INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_LOCAL_NETWORK` (D39). (`:core:nextcloud` is a JVM module and has no manifest.)
- [x] 3.2 Request `ACCESS_LOCAL_NETWORK` at the start of the login with an explanation; map blocked LAN connections to a clear `AppError` instead of a timeout. Tests: permission state → request shown; blocked connection → error.
  * Open part moved to the change verify-on-device.
- [x] 3.3 XML parsing on the XmlPullParser API: `compileOnly` dependency, provided by Android at runtime; kxml2 on the JVM test classpath.
- [x] 3.4 `NextcloudHttpModule`: base `OkHttpClient` (timeouts, user agent), `AuthInterceptor` (Basic auth from account, OCS-APIRequest header). Test with MockWebServer: header present.
  * Note: Network interceptor, for the account's scheme, host and port only; tests cover redirects to another host and plain http being refused. `OcsClient` holds the user-id and revoke calls: the app-password login needs the user id before the account is stored, so the architecture's "PROPFIND to fetch userId" became `ocs/v2.php/cloud/user`.
- [x] 3.5 `LoginFlowV2Client`: `start(serverUrl)` → `{loginUrl, pollEndpoint, token}`; `poll()` until 200 or timeout. Tests (MockWebServer): start, 404 pending, success, expiry.
- [x] 3.6 `ServerUrlNormalizer` (add https, strip `/index.php`, trailing slash). Tests per case.
- [x] 3.7 `PropfindRequestBuilder` (depth 1, props: resourcetype, getcontentlength, getcontenttype, getetag, getlastmodified, oc:fileid, oc:checksums, oc:permissions). Test: XML body.
- [x] 3.8 `MultistatusParser` (XmlPullParser) → `List<RemoteItem>`. Tests with fixture XML: files, folders, missing props, URL-encoded names.
- [x] 3.9 `WebDavClient`: `list(path)`, `download(path, sink)`, and (D46) `move(from, to, overwrite = false)`, `createFolder(path)`, `delete(path)`; trash-bin `restore(item)`. Uploading stays with the Nextcloud app (D31). Tests (MockWebServer) per method incl. 401/404, 412 on an existing target, 403 on a read-only folder.
- [x] 3.10 `PinningTrustManager` + `HostnameVerifier` (D32): platform trust first, then pinned SHA-256 per host, else `UntrustedCertificateException(chain)`. JVM tests with `okhttp-tls` `HeldCertificate`: CA-signed accepted, unknown self-signed rejected, pinned accepted, pinned but changed rejected with `changedFromPinned`, pinned with hostname mismatch accepted.
  * Note: Tested with real TLS handshakes against MockWebServer, also: expired CA-signed, CA-signed hostname mismatch (dialog, D32), pin of another host, removed pin, nothing sent to the server after a rejection.
- [x] 3.11 `CertificateInfoMapper`. Test: fields and fingerprint of a fixture certificate.
- [x] 3.12 `RemotePathMapper`: `davUrl(account, path)` (`/remote.php/dav/files/<userId>/…`, segment encoding), `previewUrl(fileId, size)` (`/index.php/core/preview?fileId=…&x=…&y=…&a=1`). Tests.

## 4. Coil integration (`:core:ui` / `:app`) (TODO 8.4)

- [x] 4.1 Separate authenticated Coil `ImageLoader` (or `OkHttpNetworkFetcherFactory` with auth client) qualified `@RemoteImageLoader`; disk-cache key by fileId+etag+size. Tests: keyer.
  * Note: Coil applies keyers after mapping to the URL, so the key is set on each request (`remoteImageCacheKey`). Own disk cache of 500 MB (D37), which logging out can wipe separately; `LocalRemoteImageLoader` hands the loader to the screens.

## 5. Repository (`:core:data`) (TODO 8.5)

- [x] 5.1 `NextcloudAccountRepository`: `login(serverUrl): Flow<LoginState>` (Started(loginUrl) → Polling → Success/Failed), `logout()` (revoke via `DELETE /ocs/v2.php/core/apppassword` best effort, clear store, remote cache and upload states; D35). Tests per state.
  * Note: Upload states came with Phase 9, in `RemoteDataWiper`.
- [x] 5.2 Logged-out guard: every remote call returns `AppError.NotLoggedIn` without network access. Test.
- [x] 5.3 `TrustedCertificateRepository` + `TrustedCertificateStore` port (DataStore): `accept(info)`, `remove(host)`, `observe()`. JVM tests per function.
- [x] 5.4 `RemoteBrowseRepository.list(path): Flow<RemoteListing>` (Room `remote_cache` per path, so offline browsing shows what was loaded before; filter supported image mimes + folders). Tests.
- [x] 5.5 `RemoteShareRepository.prepare(items)` (D48): downloads to a temporary cache folder with progress, returns a `ShareSpec`; `FileProvider` limited to that folder; old files removed at the next share and at app start. Tests: progress, failure, offline, cleanup; Robolectric: URIs and read grants.
  * Note: Offline, sharing is refused for all images, also those in the image cache: the JVM repository can't see Coil's cache. Read grants are set by the existing `ShareIntentFactory`, which has its test.
- [x] 5.6 `RemoteFileOperations` (D46): `move(items, targetFolder, conflictPolicy)` → per-item result (moved, renamed, replaced, skipped, failed), `undoMove`, `delete(items)` / `undoDelete` via the trash bin, `canWrite(folder)` from `oc:permissions`, `nextFreeName("IMG_1.jpg")` → "IMG_1 (2).jpg". Tests per function and per conflict policy.
  * Note: `RemoteMoveFlow` holds the per-file questions. Replace refuses to overwrite a folder. Undo after Replace moves the image back, but the replaced file stays in the Nextcloud trash bin. Restoring has only run against MockWebServer: check it on a real server.

## 6. `:feature:remote` and settings (TODO 8.6)

- [x] 6.1 `NextcloudSettingsViewModel` / `NextcloudSettingsScreen` in `:feature:settings`: server URL input, "Sign in" opens the default browser with `loginUrl` (D54), shows polling/progress, account info, logout, remote root folder picker (used in Phase 9). Tests per event; Compose tests per state.
  * Note: This is where the signed-out form of DESIGN.adoc lives; the tab shows the same texts with a button that opens it (D35). It also opens again with the server filled in after a 401.
- [x] 6.2 `RemoteBrowserViewModel` (current path, listing, breadcrumbs, `LoginRequired` state) / `RemoteBrowserScreen` (folder list + thumbnail grid with previews, pull-to-refresh, offline/error state; login-required hint with a login button, D35). Tests per event; Compose tests.
  * Note: Path changes stay in one route, with Up and breadcrumbs; the selection survives changing folders.
- [x] 6.3 Remote selection and context menu (D47): Select action, selection bar (Select all, Move), long-press menu (Move to folder..., Share, Delete) for one image or the whole selection. ViewModel tests per event; Compose test: long-press opens the menu.
- [x] 6.4 Move sheet (D46): folder picker with breadcrumbs, read-only folders disabled, "New folder", "Move here" disabled in the source folder; conflict dialog (keep both, replace, skip, apply to all); snackbars with Undo; offline hint. Tests per event; Compose tests per state.
- [x] 6.5 `CertificateWarningDialog` in `:core:ui` and the accept-and-retry flow in the login and remote ViewModels (D32). Tests: untrusted → dialog effect, accept → pinned and retried, cancel → error state; Compose test: details shown.
- [x] 6.6 `TrustedCertificatesScreen` in `:feature:settings` (list, remove). Tests.
- [x] 6.7 `RemoteViewerViewModel` / `RemoteViewerScreen`: pager over folder's images, Telephoto zoom loading full image via authenticated loader (download to cache), info sheet from `RemoteItem`. Tests.
  * Note: Telephoto itself is not exercised in a JVM test (`pageContent` is replaced); the real page needs a device and a server.
- [x] 6.8 Nextcloud tab and settings entries wired in `:app`.

## 7. Update docs (TODO 8.7)

- [x] 7.1 ARCHITECTURE.adoc (Nextcloud client, credential storage), README (login, permissions: INTERNET) match code.

## 8. Security review (TODO 8.8)

- [x] 8.1 Logout local first and not cancellable; results of a call whose account left are dropped; a new login wipes unless provably the same user; replace-all never hits an image of the same move, undo goes backwards; `undoDelete` only falls back on the path if a file id is unknown; `safeFileName` and `isValidName` handle control characters; unused app passwords are revoked; login responses are tied to the entered server; responses are limited; a DOCTYPE fails the parse; Keystore failures read as logged out and the clear text keyset is refused.
  * Note: Android's own XML parser and the Keystore path are only covered by the instrumented `MultistatusParserDeviceTest` and `KeystoreSecretCipherTest`; run by the coordinator.

## Definition of done

User signs in via browser without entering password in-app; app password stored encrypted; remote folders browse with server previews; full image opens only on view; logout revokes the app password and leaves no remote access, with a login hint shown; a self-signed server can be used after accepting the warning; tests for every function; CI green.
