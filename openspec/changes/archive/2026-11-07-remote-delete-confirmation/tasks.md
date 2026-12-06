# Tasks

## 1. Trash bin capability in the OCS client

- [x] 1.1 `OcsClient.isTrashBinEnabled` reads `files.undelete` from `ocs/v2.php/cloud/capabilities`, with the size limit and error mapping of the other OCS calls.

## 2. Trash bin check in the file operations

- [x] 2.1 `RemoteFileOperations.isTrashBinEnabled`: unknown counts as off; a known answer is kept per account for the session.

## 3. Delete confirmation in the remote browser

- [x] 3.1 Remote browser: with the trash bin on, delete and Undo as before; otherwise the "Delete permanently?" dialog, then a message without Undo. The dialog closes when the account changes.
  * Open part moved to the change verify-on-device.

## 4. Licence texts (D57)

- [x] 4.1 D57: the licence list without full texts is enough; the known issue is gone from STATUS.adoc.

## 5. Update docs

- [x] 5.1 Update docs.

## Definition of done

The TODO section has no definition of done; its goal: a delete on the server that cannot be undone is never done without asking.
