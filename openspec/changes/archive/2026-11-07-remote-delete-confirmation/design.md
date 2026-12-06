# Design: Delete confirmation without trash bin (D56) and licence texts (D57)

## Context

The change revises the remote delete of Phase 8 (change `nextcloud-remote`, D46), which deleted to the trash bin and always offered Undo. The capabilities request uses the existing OCS client, which puts the account's credentials on the request itself and follows no redirects. The licence list in About is generated from the dependencies (task 10.5, change `hardening-and-release`).

## Decisions

### D56: Deleting on a server without trash bin

**Gap:** D46 assumed every server has the trash bin, but it is an app the admin can turn off, and then `DELETE` is permanent and Undo cannot work

**Decision:** The owner decides: ask before a permanent delete. Before deleting, `RemoteFileOperations.isTrashBinEnabled()` reads the OCS capabilities (`ocs/v2.php/cloud/capabilities`): the files_trashbin app reports `capabilities.files.undelete = true` (its `Capabilities.php`, registered only while the app is enabled). **On:** as before, no dialog, Undo restores from the trash bin. **Off or unknown** (not reported, `false`, an unreadable or failed answer, or logged out): a dialog "Delete permanently?" with Cancel (filled) and Delete (in `error`), and after deleting a message without Undo. Unknown is treated as off, the safe side. A known answer is kept in memory per signed-in account (server and user id) until the process ends, so only the first delete waits for it; a failed check is not kept. It is not stored on disk. If the admin changes the setting during a session, the app notices only after a restart. The confirmation is dropped when the account changes.

### D57: Licence texts in the app

**Gap:** The About screen lists each library with its version and licence names, but not the full texts; Apache-2.0 asks for a copy of the licence to go with the program

**Decision:** The owner decides that the list is enough: the app does not show or bundle the full licence texts. The generated list stays as it is (task 10.5).

### Where the steps live

`RemoteActionsController` holds the delete steps. `DefaultRemoteFileOperations` is a singleton, and its `TrashBinCheck` keeps a known answer with the server and user id, never the password; a failed check is asked again at the next delete.

## Risks / Trade-offs

- If the admin turns the trash bin off during a session, the app notices only after a restart, so a delete in that session is permanent without the dialog, and its Undo cannot restore the images.
- Deleting with the trash bin on and off has only run against MockWebServer; the checks on a real server are in the change `verify-on-device`.
