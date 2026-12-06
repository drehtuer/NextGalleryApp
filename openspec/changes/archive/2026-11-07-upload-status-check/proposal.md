# Phase 9 – Upload status check and hand-off to the Nextcloud app

## Why

The goal of this phase is to show a per-thumbnail "on Nextcloud" badge and hand images that are not uploaded yet to the Nextcloud Android app (D31). Users need to see which local photos are already on their server, and to upload the rest without the app building its own upload queue next to the one the Nextcloud app already has.

## What Changes

- A background check compares each indexed local folder with `<remoteRoot>/<folder relative path>` on the server: same name and size means uploaded, and server checksums confirm a match when the server provides them (D13). It runs every 6 hours with a network, after a sign-in or a new remote root, and on returning from the Nextcloud app after a hand-off (D31).
- The results are cached in Room; the folder grid and the timeline show an upload badge on each thumbnail from that cache while signed in, without waiting on the network.
- An "Upload" action in the viewer, the selection bar and the selection overview hands the images that are not on the server yet to the Nextcloud app (`com.nextcloud.client`) with an explicit share intent (D31). It is dimmed with an install hint when that app is missing and hidden when signed out (D35).
- Changing the remote root ("Upload status folder", from Phase 8) now requests a check.

## Capabilities

### New Capabilities

- `upload-status`: the upload status check, the badges in the folder grid and the timeline, the remote root setting and the Upload action that hands images to the Nextcloud app.

### Modified Capabilities

None.

## Impact

- New code in `:core:model` (`UploadState`), `:core:data` (matcher, checksums, status and hand-off repositories), `:core:database`, `:core:platform` (`UploadStateSyncWorker`, Nextcloud app lookup, content source), `:core:ui` (`UploadBadge`, upload action) and the folder, timeline and viewer features.
- Data: Room schema version 3 adds the `upload_state` table (`MIGRATION_2_3`), removed with its image through a foreign key and wiped on logout.
- Manifest: a `<queries>` entry for `com.nextcloud.client`; WorkManager runs a periodic job with a network constraint. No new permission.
- No upload code, queue or foreground service in the app (D31).
