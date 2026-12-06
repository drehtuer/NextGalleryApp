# Delete confirmation without trash bin (D56) and licence texts (D57)

## Why

The goal: a delete on the server that cannot be undone is never done without asking. Phase 8 (D46) assumed every Nextcloud server has the trash bin, but it is an app the admin can turn off, and then WebDAV `DELETE` is permanent and Undo cannot work. Separately, the About screen lists the libraries' licences without their full texts, which needed a decision (D57).

## What Changes

- Before deleting server images, the app reads the server's capabilities to learn whether the trash bin is on (`files.undelete`); unknown counts as off, and a known answer is kept in memory per account for the session (D56).
- With the trash bin on, Delete works as before: no dialog, a snackbar with Undo that restores from the trash bin.
- With the trash bin off or unknown, a "Delete permanently?" dialog asks first, and after deleting a snackbar without Undo confirms it. The dialog closes when the account changes.
- D57: the generated licence list without full licence texts is enough; the known issue is removed from STATUS.adoc.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `remote-file-operations`: Delete checks the trash bin first and asks before a permanent delete; Undo is only offered when the images went to the trash bin.
- `about`: the licence list shows no full licence texts (D57).

## Impact

- `:core:nextcloud` (`OcsClient.isTrashBinEnabled`, with the 1 MiB limit and error mapping of the other OCS calls), `:core:data` (`RemoteFileOperations.isTrashBinEnabled`, `TrashBinCheck`), `:feature:remote` (confirmation dialog, `RemoteActionsController`).
- One more request to the server, `GET ocs/v2.php/cloud/capabilities`, at the first delete of a session. No new permission, dependency or stored data.
- Docs: ARCHITECTURE.adoc §5.9, DESIGN.adoc, STATUS.adoc.
