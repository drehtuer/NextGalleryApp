# Delta for folder-browsing

## ADDED Requirements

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
