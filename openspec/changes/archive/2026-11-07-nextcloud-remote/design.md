# Design: Phase 8 – Nextcloud login and built-in remote viewer

## Context

The phase builds on the viewer of Phase 3 (pager, zoom, info sheet) and on the settings of Phase 4 (settings root, DataStore). `:core:nextcloud` is a pure JVM module (D25), so it has no manifest; the permissions go into the `:app` manifest. The platform findings for API 37 that this phase has to respect, local network access (D39) and Certificate Transparency (D40), are recorded in the change `repository-build-setup`. Uploading is not part of this phase: it stays with the Nextcloud app (D31, change `upload-status-check`).

## Decisions

### D11: Credential storage

**Gap:** "Keystore-encrypted storage" (`EncryptedSharedPreferences` is deprecated)

**Decision:** DataStore encrypted with Tink AEAD, with the key held in the Android Keystore.

### D14: Nextcloud accounts

**Gap:** Not specified

**Decision:** One account in v1.

### D19: Transport security

**Gap:** Not specified

**Decision:** HTTPS only (cleartext disallowed via `network_security_config.xml`; cleartext allowed in debug builds only).

### D32: Untrusted server certificates

**Gap:** Not specified (was O9)

**Decision:** System CAs and user-installed CAs are trusted. If the server presents any other certificate (self-signed, unknown CA, hostname mismatch), the app shows a warning dialog with the certificate details (subject, issuer, validity, SHA-256 fingerprint). If the user accepts, the certificate is pinned for that host and trusted from then on; if it later changes, the dialog appears again with a "certificate changed" warning. Accepted certificates can be reviewed and removed in settings. The Login Flow v2 page opens in the browser, which shows its own certificate warning.

### D35: Logged-out state

**Gap:** Not specified (was O16)

**Decision:** Logout revokes the app password on the server (best effort) and wipes the local credentials, remote listing cache and remote previews. While logged out there is no access to the Nextcloud storage at all: the Nextcloud tab shows a hint that a login is required (with a button to log in), and upload badges and the Upload action are hidden.

### D36: Relationship to the Nextcloud app

**Gap:** Not specified

**Decision:** General rule: NextGalleryApp does not offer another way to do something the official Nextcloud Android app already does; it hands off to that app instead (as for uploads, D31). The deliberate exceptions are the built-in remote browser and viewer, because viewing server images inside the gallery is a core feature, and moving and deleting server images (D46).

### D37: Remote image caching

**Gap:** Not specified (was O8)

**Decision:** Opened remote originals and previews go into a separate size-limited disk cache for remote images (500 MB, LRU) only. There is no "make available offline" option, because the Nextcloud app already offers one (D36).

### D46: Moving and deleting on the server

**Gap:** Not specified; D31/D36 kept the remote side read-only

**Decision:** The remote browser may **move** images to another server folder (WebDAV `MOVE` with `Overwrite: F`) and **delete** them (WebDAV `DELETE`, which puts them in the Nextcloud trash bin if the server has it on; otherwise see D56). This is a deliberate second exception to D36, requested by the project owner: reorganising server photos must not need a second app. Uploading stays with the Nextcloud app (D31). Name conflicts ask per file: keep both (the moved file gets a " (2)" suffix), replace, or skip, with "do the same for the rest". Undo moves the images back, or restores them from the trash bin (only offered when they went there, D56). Folders where the account lacks write permission (`oc:permissions` without `C`/`K`) are disabled as targets. Moving and deleting need a connection; offline they are disabled with a hint.

### D47: Remote context menu and selection

**Gap:** Not specified

**Decision:** In the remote browser a long-press on an image opens a context menu with Move to folder..., Share and Delete (no Properties: the viewer's details cover it). Images are selected with the Select action in the top bar; while a selection exists, a long-press adds that image and the menu acts on the whole selection. The remote selection is separate from the app-wide local selection (D33), lives in memory, and is cleared when leaving the remote browser.

### D48: Sharing server images

**Gap:** D47 offers Share, but server images have no local file to share

**Decision:** Share downloads the images to a temporary folder in the app's cache, then opens the normal Android share sheet through a `FileProvider` limited to that folder, with read grants only. The images are not added to the gallery, and the temporary files are removed at the next share and when the app starts.

### D54: How the login reaches the browser and notices success

**Gap:** D39 opened the login page in a Custom Tab and polled throughout, ending the login on any network error

**Decision:** The login page opens in the default browser with a plain `ACTION_VIEW`. The app checks at once when it returns to the foreground and every 2 s while there, never in the background, where Android may freeze it and cut its network. Network failures and 5xx answers only postpone to the next check. The login expires 20 minutes after its start. The pending login is kept in `SavedStateHandle`, so a system kill while the user is in the browser does not lose it.

### The user id comes from the OCS API

The architecture planned a PROPFIND to fetch the user id. The app-password login needs the user id before the account is stored, so it is read from `ocs/v2.php/cloud/user` instead; `OcsClient` holds that call and the revoke call and puts the credentials on the request itself.

### Credentials only through a network interceptor

`AuthInterceptor` is a network interceptor and adds the credentials only for the account's scheme, host and port. Because it runs again for each redirect, credentials can't follow a redirect to another host. Requests that change something on the server use a client that follows no redirects.

### The remote image cache key is set per request

Coil applies keyers after mapping to the URL, so the cache key (file id, etag and size) is set on each request (`remoteImageCacheKey`). The remote loader has its own 500 MB disk cache (D37), so logging out can wipe it without touching local thumbnails.

## Risks / Trade-offs

- Previews being downloaded during logout can still reach the image cache afterwards; a running move batch is not tied to one account; if the process dies right after logout, the password is not revoked on the server.
- Undo after Replace moves the image back, but the replaced file stays in the Nextcloud trash bin. Restoring from the trash bin has only run against MockWebServer and still has to be checked on a real server.
- Offline, sharing is refused for all images, also those in the image cache: the JVM repository can't see Coil's cache.
- Telephoto itself is not exercised in a JVM test; the real remote viewer page needs a device and a server.
- Android's own XML parser and the Keystore path are only covered by the instrumented `MultistatusParserDeviceTest` and `KeystoreSecretCipherTest`.
- How VPN/Tailscale addresses, `.local` names and a blocked local connection behave, and whether an accepted self-signed certificate works with Certificate Transparency on (D40), is only known after the on-device checks in the change `verify-on-device`.
