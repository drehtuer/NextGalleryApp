# folder-browsing Specification

## Purpose

The Folders tab: the list of folders with their cover and image count, and the thumbnail grid of one folder with its states, columns and fast scrollbar.

## Requirements

### Requirement: Folder list

The Folders screen SHALL list every folder that has indexed images as a square cover with the folder name on one line (cut off with an ellipsis) and the image count below it, such as "1,204 images". The cover SHALL be the folder's newest image. A folder without indexed images SHALL not be listed.

#### Scenario: Folder with images is listed

- **GIVEN** the folder "Camera" has 1204 indexed images
- **WHEN** the user opens the Folders tab
- **THEN** the list shows a cover for "Camera" with "1,204 images" below the name
- **AND** the cover is the image of "Camera" with the newest date taken

#### Scenario: Single image

- **GIVEN** the folder "Scans" has one indexed image
- **WHEN** the user opens the Folders tab
- **THEN** its count reads "1 image"

### Requirement: Folder list order and layout

The folder list SHALL sort the folders by name, ignoring case, and show them in two columns on a phone.

#### Scenario: Sorted by name

- **GIVEN** the folders "camera", "Bluetooth" and "WhatsApp Images" have images
- **WHEN** the user opens the Folders tab
- **THEN** they are listed in the order "Bluetooth", "camera", "WhatsApp Images"

### Requirement: Folder list loading

While the folders are being read from the index, the folder list SHALL show flat placeholder blocks in the same layout as the covers.

#### Scenario: Placeholders while loading

- **WHEN** the Folders tab opens and the folders are not read yet
- **THEN** placeholder blocks are shown where the covers will be

### Requirement: Folder list follows the index

The folder list SHALL update by itself when the index changes, without the user reopening the screen.

#### Scenario: New photo changes the count

- **GIVEN** the Folders tab is open and "Camera" shows "1,204 images"
- **WHEN** a new photo in "Camera" has been indexed
- **THEN** the cover of "Camera" shows "1,205 images" and the new photo as its cover

### Requirement: Opening a folder

Tapping a folder SHALL open its thumbnail grid, with a top bar that has a back button, the folder name and a Select action.

#### Scenario: Open a folder

- **WHEN** the user taps the cover of "Camera"
- **THEN** the folder grid of "Camera" opens with "Camera" in the top bar
- **AND** the back button returns to the folder list

### Requirement: Folders tab inside a folder

The Folders tab SHALL stay selected in the bottom navigation while a folder grid is open, and SHALL return to the same folder when the user switches to another tab and back.

#### Scenario: Switching tabs keeps the folder

- **GIVEN** the folder grid of "Camera" is open
- **WHEN** the user switches to the Timeline tab and then back to the Folders tab
- **THEN** the folder grid of "Camera" is shown again

### Requirement: Folder grid content and order

The folder grid SHALL show all indexed images of the folder, newest first by date taken, as square thumbnails without rounding, separated by a 2 dp gap.

#### Scenario: Newest first

- **GIVEN** a folder with images taken on 1 March, 5 March and 3 March
- **WHEN** the user opens the folder
- **THEN** the grid shows the image of 5 March first, then 3 March, then 1 March

### Requirement: Grid columns

The folder grid SHALL use the number of columns chosen in the Appearance settings (3, 4 or 5; 3 by default), also in landscape. (D51)

#### Scenario: Default columns

- **GIVEN** the user has not changed the column setting
- **WHEN** the user opens a folder
- **THEN** the grid shows 3 thumbnails per row

#### Scenario: Changed columns

- **GIVEN** the user chose 5 columns in Appearance
- **WHEN** the user opens a folder
- **THEN** the grid shows 5 thumbnails per row

### Requirement: Thumbnails

Each grid cell SHALL show the image's thumbnail at the cell size, in the image's correct orientation, and a placeholder until the thumbnail is loaded. Thumbnails SHALL come from Android's thumbnail cache where possible, and an edited image SHALL get a new thumbnail.

#### Scenario: Thumbnail loads

- **WHEN** a cell scrolls into view
- **THEN** it shows a placeholder until the thumbnail is loaded, then the thumbnail

#### Scenario: Edited image

- **GIVEN** an image whose thumbnail is shown in the grid
- **WHEN** the image file is changed and indexed again
- **THEN** the cell shows a thumbnail of the changed image

### Requirement: Failed thumbnail

A cell whose thumbnail cannot be loaded SHALL show an error-coloured cell with a broken-image icon instead of the thumbnail.

#### Scenario: Unreadable image

- **GIVEN** an indexed image whose file cannot be decoded
- **WHEN** its cell is shown
- **THEN** the cell shows the broken-image icon on the error container colour

### Requirement: Folder grid loading

While the first images of a folder are loading, the folder grid SHALL show placeholder cells.

#### Scenario: Placeholder cells

- **WHEN** the user opens a folder and its images are not loaded yet
- **THEN** the grid shows placeholder cells

### Requirement: Empty folder

A folder grid without images SHALL show "This folder is empty" with the detail "Its images were moved or deleted."

#### Scenario: All images gone

- **GIVEN** the folder grid of "Scans" is open
- **WHEN** all its images are deleted
- **THEN** the grid shows "This folder is empty" and "Its images were moved or deleted."

### Requirement: Folder load failure

If the images of a folder cannot be loaded, the folder grid SHALL show a warning icon, "Couldn't load this folder", the detail "Android didn't return its images. Try again; if it keeps failing, restart the phone." and a "Try again" button that loads the folder again.

#### Scenario: Loading fails

- **WHEN** loading the images of the open folder fails
- **THEN** the grid shows "Couldn't load this folder" with a "Try again" button
- **AND** tapping "Try again" loads the folder again

### Requirement: Folder grid follows the index

An open folder grid SHALL update by itself when the index changes: deleted images disappear and new images appear in their place by date.

#### Scenario: Image deleted by another app

- **GIVEN** the folder grid of "Camera" is open
- **WHEN** another app deletes an image of "Camera" and the index is synced
- **THEN** the image disappears from the grid without the user reopening it

### Requirement: Fast scrollbar

The folder grid SHALL have a fast scrollbar without a label on its right edge, whose thumb position stands for the position in the whole folder, also before all images are loaded. Dragging the thumb SHALL jump to the matching position without loading the images in between, also in folders with 10 000 and more images. (D5)

#### Scenario: Drag to the middle

- **GIVEN** a folder with 10 000 images
- **WHEN** the user drags the scrollbar thumb to the middle of the track
- **THEN** the grid shows the images around position 5 000
- **AND** the images there load without the images before them being loaded first

#### Scenario: Thumb follows scrolling

- **WHEN** the user scrolls the grid by swiping
- **THEN** the thumb moves to the matching position on the track

### Requirement: Fast scrollbar drag pacing

While the scrollbar thumb is dragged fast, the folder grid SHALL keep its images where they are and jump to the thumb's position when the drag slows down, when the thumb rests for a moment, or when the finger lets go. (D63)

#### Scenario: Fast drag

- **WHEN** the user drags the thumb quickly from the top to the bottom of the track and lets go
- **THEN** the grid does not redraw at each step of the drag
- **AND** it shows the images at the thumb's final position once the finger lets go

### Requirement: Virtual folders in Settings

The app SHALL show in Settings > Folders a section "Virtual folders" with the text "A virtual folder shows the photos of several folders together, for example Camera, WhatsApp and Signal. It appears in the folder list once it has photos." Each virtual folder is a row with its name, its image count (also "0 images") and a "Delete" text button; tapping the row opens the editor. (D55)

#### Scenario: Virtual folder without images

- **GIVEN** a virtual folder "Phone" whose members have no images
- **WHEN** the user opens Settings > Folders
- **THEN** "Phone" is listed with "0 images"

### Requirement: Creating a virtual folder

The app SHALL open the editor "New virtual folder" when the user taps "Create virtual folder". It has a "Name" field and, under "Show photos from", a checkbox row with name and path for each folder that is shown now. "Save" is enabled only with a name and at least one checked folder; Back leaves the editor without saving. (D55)

#### Scenario: Saving a new virtual folder

- **WHEN** the user enters "Chats", checks the WhatsApp and Signal folders and taps "Save"
- **THEN** "Chats" is listed under "Virtual folders" with the images of both folders counted

#### Scenario: Save without a member

- **GIVEN** the editor has a name but no checked folder
- **WHEN** the editor is shown
- **THEN** "Save" is disabled

#### Scenario: Leaving without saving

- **WHEN** the user changes the name in the editor and goes back
- **THEN** nothing is saved

### Requirement: Creating needs folders with photos

The app SHALL disable "Create virtual folder" while no folder has photos, and say in a note "Virtual folders combine folders that have photos, so you need one of those first." (D55)

#### Scenario: No folder with photos

- **GIVEN** no added folder has indexed images
- **WHEN** the user opens Settings > Folders
- **THEN** "Create virtual folder" is disabled and the note is shown

### Requirement: Editing a virtual folder

The app SHALL open the editor titled "Edit virtual folder" with the stored name and members when the user taps a virtual folder's row, and replace the virtual folder on "Save". (D55)

#### Scenario: Adding a member

- **GIVEN** the virtual folder "Chats" has the WhatsApp folder as its member
- **WHEN** the user taps its row, checks the Signal folder and taps "Save"
- **THEN** "Chats" shows the images of both folders

### Requirement: Deleting a virtual folder

The app SHALL delete a virtual folder when the user taps its "Delete" button. Deleting it MUST NOT change, move or delete any image or folder. (D55)

#### Scenario: Deleting "Chats"

- **WHEN** the user taps "Delete" on "Chats"
- **THEN** "Chats" is gone from Settings and the folder list, and its members' folders and images are unchanged

### Requirement: Virtual folders are views

The app SHALL keep a virtual folder only as a name and a list of member folders in its settings; creating or changing one MUST NOT move or copy any file and starts no re-index. (D55)

#### Scenario: Creating a virtual folder

- **WHEN** the user saves a new virtual folder
- **THEN** no file or folder is created on the phone

### Requirement: Virtual folders in the folder list

The app SHALL list the virtual folders that have images first in the folder list, each with a stacked-folder icon before its name (content description "Virtual folder"), followed by the real folders. Their cover and image count follow the index live. A virtual folder without images is only listed in Settings. (D55)

#### Scenario: Order in the folder list

- **GIVEN** a virtual folder "Chats" with images and the real folders Camera and Screenshots
- **WHEN** the user opens the Folders tab
- **THEN** "Chats" comes first with the stacked-folder icon, then the real folders

#### Scenario: Members lose their images

- **GIVEN** a virtual folder "Chats" is in the folder list
- **WHEN** all images of its members are deleted
- **THEN** "Chats" disappears from the folder list but stays in Settings

### Requirement: Grid of a virtual folder

The app SHALL open a grid titled with the virtual folder's name when the user taps it, showing the images of all its members together, newest first, as in a real folder. (D55)

#### Scenario: Images in date order

- **GIVEN** "Chats" has the members WhatsApp and Signal
- **WHEN** the user opens "Chats"
- **THEN** the images of both folders are shown together, ordered by date with the newest first

### Requirement: Viewer from a virtual folder

The app SHALL let the viewer opened from a virtual folder swipe through all images of that virtual folder. (D55)

#### Scenario: Swiping across members

- **GIVEN** the user opened an image of the WhatsApp member from "Chats"
- **WHEN** the user swipes on
- **THEN** the viewer also shows the images of the Signal member, in the grid's order

### Requirement: Selection in a virtual folder

The app SHALL select all images of all members when the user taps select all in a virtual folder, and grey out in the selection overview opened from it only the selected images of folders that are not its members. (D33, D55)

#### Scenario: Select all

- **WHEN** the user taps select all in "Chats"
- **THEN** all images of WhatsApp and Signal are selected

#### Scenario: Overview from a virtual folder

- **GIVEN** images of Signal and of Camera are selected
- **WHEN** the user opens the selection overview from "Chats"
- **THEN** the Camera images are greyed out and the Signal images are not

### Requirement: Members that are not indexed

The app SHALL ignore a member folder that is not indexed, for example because its added folder was removed, and keep it as a member, so that its images come back when its folder is added again. (D55)

#### Scenario: Folder removed and added again

- **GIVEN** "Chats" has the member WhatsApp
- **WHEN** the user removes the WhatsApp folder and adds it again
- **THEN** "Chats" shows the WhatsApp images again after the re-index

### Requirement: Saved copy opens in its real folder

The app SHALL open a copy saved in the editor from an image of a virtual folder in the real folder the copy was saved to. (D55)

#### Scenario: Save as copy from a virtual folder

- **GIVEN** the user opened an image of the WhatsApp member from "Chats" in the editor
- **WHEN** the user saves a copy
- **THEN** the viewer opens the copy in the WhatsApp folder
