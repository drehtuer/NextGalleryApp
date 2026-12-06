# Phase 8 – Nextcloud login and built-in remote viewer

## Why

Nextcloud is the app's optional server side: the goal of this phase is to sign in with Login Flow v2 and browse and view Nextcloud images via WebDAV and the preview API. Without it, photos on the user's own server can only be seen in another app, and reorganising them needs a second app.

## What Changes

- A sign-in through the default browser with Login Flow v2, so the app never sees the account password; the app password is stored encrypted with a key in the Android Keystore (D11, D54). One account (D14).
- Logout revokes the app password (best effort) and wipes credentials, listing cache, image cache and temporary shares; while logged out there is no remote access and the Nextcloud tab shows a login hint (D35).
- `ACCESS_LOCAL_NETWORK` is requested at the start of the login, and blocked local connections give a clear error (D39).
- HTTPS only (D19); unknown or changed certificates show a warning, accepted ones are pinned per host and can be removed in Settings (D32).
- A remote browser in the Nextcloud tab: breadcrumbs, folder rows with counts, a grid of server previews, pull-to-refresh, an offline banner over the last loaded listing, a session-ended banner.
- A remote viewer that shows the server preview first and loads the original only for the image on screen; a separate 500 MB cache for remote images (D37).
- A remote selection and context menu with Move to folder..., Share and Delete (D47); sharing downloads to a temporary folder first (D48).
- Moving server images to another folder with per-file conflict questions and Undo, and deleting them to the Nextcloud trash bin with Undo (D46).

## Capabilities

### New Capabilities

- `nextcloud-account`: sign-in with Login Flow v2, credential storage, one account, logout and the logged-out state, the session-ended state, local network access.
- `server-trust`: HTTPS only, certificate checks, the certificate warning, pinned certificates and their list in Settings, credentials only for the account's server, limits on server responses.
- `remote-browser`: browsing and viewing server images, the listing and image caches, offline and error states, the remote selection, the context menu and sharing.
- `remote-file-operations`: moving and deleting server images, name conflicts, read-only folders and Undo.

### Modified Capabilities

None.

## Impact

- New JVM module `:core:nextcloud` (OkHttp, XmlPullParser API with kxml2 for JVM tests); new code in `:core:model`, `:core:data`, `:core:platform` (Tink with the Android Keystore), `:core:ui` (authenticated Coil loader, certificate dialog), `:feature:remote` and `:feature:settings`; wiring in `:app`.
- New dependencies: OkHttp, `okhttp-tls` and MockWebServer for tests, Tink, `coil-network-okhttp`, kxml2 (tests only).
- Permissions: `INTERNET`, `ACCESS_NETWORK_STATE`, `ACCESS_LOCAL_NETWORK` (D39).
- Data: Room schema version 2 adds `remote_cache` (`MIGRATION_1_2`); a DataStore file for the encrypted account and one for the accepted certificates; a `remote_image_cache` disk cache; a temporary share folder in the cache with a `FileProvider`.
- `network_security_config.xml` disallows cleartext traffic in release builds.
