# Delta for remote-browser

## Purpose

Browsing and viewing the images on the user's Nextcloud inside the gallery: the Nextcloud tab with folders and server previews, the remote viewer, the caches for listings and images, the remote selection, the context menu and sharing server images.

## ADDED Requirements

### Requirement: Browse server folders

While signed in, the Nextcloud tab SHALL show the current server folder with breadcrumbs as 32 dp chips (the current one bold on `primaryContainer`), the subfolders as rows with their item counts, then a grid of the folder's images. The top bar SHALL offer Select and Refresh; Up and the breadcrumbs SHALL go to parent folders.

#### Scenario: Opening a folder

- **WHEN** the user taps a folder row
- **THEN** the tab shows that folder, with a breadcrumb for each level

#### Scenario: Going back with a breadcrumb

- **WHEN** the user taps a breadcrumb of a parent folder
- **THEN** the tab shows that folder

#### Scenario: Server without folder counts

- **WHEN** the server does not report how many items a folder contains
- **THEN** the folder row shows no count

### Requirement: Only folders and supported images listed

The remote browser SHALL list folders and images of the supported types (JPEG, PNG, WebP, HEIC, HEIF, GIF) and leave out all other files.

#### Scenario: Folder with videos and documents

- **WHEN** a server folder contains images, videos and PDF files
- **THEN** only its images and subfolders are shown

### Requirement: Server previews in the grid

The grid SHALL show thumbnails from the server's preview API; an original SHALL only be downloaded when the image is opened in the viewer. (D36)

#### Scenario: Scrolling a server folder

- **WHEN** the user scrolls through a server folder
- **THEN** the thumbnails are loaded as server previews and no original is downloaded

### Requirement: Last loaded listing shown at once

The app SHALL keep the last listing of each server folder and show it at once when the folder is opened, then refresh it from the server; pull-to-refresh and Refresh SHALL reload it.

#### Scenario: Opening a folder loaded before

- **GIVEN** the user opened a server folder before
- **WHEN** the user opens it again
- **THEN** the last loaded listing is shown at once and replaced by the server's answer when it arrives

#### Scenario: Pull to refresh

- **WHEN** the user pulls down on the folder
- **THEN** the listing is loaded again from the server

### Requirement: Offline and unreachable banners

Without a network the browser SHALL show the `secondaryContainer` banner "You're offline. Showing what was loaded before." over the last loaded listing, with thumbnails at 60 %. With a network but no answer from the server, the same banner SHALL say "Can't reach your server. Showing what was loaded before."

#### Scenario: Browsing offline

- **GIVEN** the user opened a folder before
- **WHEN** the user opens it without a network
- **THEN** the folder shows what was loaded before with the banner "You're offline. Showing what was loaded before."

#### Scenario: Server down

- **WHEN** the phone has a network but the server times out
- **THEN** the banner says "Can't reach your server. Showing what was loaded before."

### Requirement: Empty and failed folders

The browser SHALL show "Nothing here" / "This folder has no images or subfolders." for an empty folder, and "Couldn't load this folder" with the error when a folder that was never loaded cannot be read.

#### Scenario: Empty server folder

- **WHEN** the user opens a server folder without images or subfolders
- **THEN** the tab shows "Nothing here" and "This folder has no images or subfolders."

#### Scenario: Folder that fails to load

- **GIVEN** a folder was never loaded before
- **WHEN** loading it fails
- **THEN** the tab shows "Couldn't load this folder"

### Requirement: Remote viewer

Tapping a server image SHALL open the viewer on it, swiping through the images of that folder, with pinch and double-tap zoom. The viewer SHALL show a large server preview first and download the original only for the image on screen, with a progress bar and "Loading full image · 2.4 of 6.1 MB", or "Loading full image · 2.4 MB" when the server sends no size.

#### Scenario: Opening a server image

- **WHEN** the user taps a server image
- **THEN** the viewer shows its preview at once and then the original with the loading progress

#### Scenario: Swiping

- **WHEN** the user swipes to the next image
- **THEN** only the original of the image now on screen is downloaded

#### Scenario: Original fails

- **WHEN** the original cannot be loaded
- **THEN** a bar at the bottom says "The full image couldn't be loaded." with a "Try again" text button

### Requirement: Remote image details

The remote viewer's details SHALL show the image's name, date, size, type and folder from the server listing; missing values are left out.

#### Scenario: Opening the details

- **WHEN** the user opens the details of a server image
- **THEN** the sheet shows Name, Date, Size, Type and Folder

### Requirement: Separate cache for remote images

The app SHALL keep remote previews and opened originals only in a separate disk cache of 500 MB (least recently used first), keyed by file, version and size, so a changed server file is loaded again. Originals SHALL never be added to the gallery, and there SHALL be no "make available offline" option. (D37)

#### Scenario: Server image changed

- **GIVEN** a preview of an image is in the cache
- **WHEN** the image changes on the server
- **THEN** the next listing loads the new preview

#### Scenario: Opened original

- **WHEN** the user opens a server image full screen
- **THEN** the original does not appear in the local folders or the timeline

### Requirement: Remote selection

The Select action SHALL start a remote selection; tapping an image then selects or deselects it, and the selection bar offers Select all and Move. The remote selection SHALL be separate from the app-wide local selection, kept in memory, kept while changing folders and cleared when leaving the remote browser. (D47)

#### Scenario: Selecting across server folders

- **GIVEN** the user selected images in one server folder
- **WHEN** the user opens another server folder and selects more
- **THEN** the selection holds the images of both folders

#### Scenario: Leaving the remote browser

- **WHEN** the user leaves the Nextcloud tab
- **THEN** the remote selection is cleared
- **AND** the local selection is unchanged

### Requirement: Context menu on server images

A long-press on a server image SHALL open a menu at the touch point with the file name as header and "Move to folder...", "Share" and "Delete" (in `error`), without a Properties entry. While images are selected, a long-press SHALL add the image to the selection and open the same menu for the whole selection, headed "3 selected images". (D47)

#### Scenario: Long-press without a selection

- **WHEN** the user long-presses a server image
- **THEN** a menu with the file name, "Move to folder...", "Share" and "Delete" opens

#### Scenario: Long-press with a selection

- **GIVEN** two server images are selected
- **WHEN** the user long-presses a third image
- **THEN** the image is added to the selection and the menu header reads "3 selected images"

### Requirement: Share server images

Share SHALL download the images to a temporary folder in the app's cache, showing a progress bar and "Downloading 2 of 3...", then open the Android share sheet with read access limited to those files. The images SHALL NOT be added to the gallery, and the temporary files SHALL be removed at the next share and when the app starts. (D48)

#### Scenario: Sharing three server images

- **WHEN** the user shares three server images
- **THEN** the app shows "Downloading 1 of 3...", "Downloading 2 of 3..." and so on, then the share sheet with the three images

#### Scenario: Temporary files removed

- **GIVEN** the user shared server images before
- **WHEN** the app starts again
- **THEN** the temporary files of that share are gone

### Requirement: Sharing needs a connection

Without a network, sharing server images SHALL be refused with "You're offline. Sharing needs a connection to your server.", also for images whose previews or originals are in the image cache. (D48)

#### Scenario: Sharing offline

- **WHEN** the user shares a server image without a network
- **THEN** the app shows "You're offline. Sharing needs a connection to your server." and opens no share sheet

### Requirement: No duplicate of the Nextcloud app

The remote browser SHALL NOT offer to upload files or to make server files available offline; those stay with the Nextcloud app. (D36)

#### Scenario: Menus of the remote browser

- **WHEN** the user looks through the remote browser's top bar, selection bar and context menu
- **THEN** none of them offers an upload or an offline option
