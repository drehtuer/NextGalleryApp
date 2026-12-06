# Delta for timeline

## Purpose

The Timeline tab: all indexed images in date order, grouped by day under month headers, with the date rail as its fast scrollbar, its empty and failed states, and opening and selecting images from it.

## ADDED Requirements

### Requirement: All images by date

The Timeline tab SHALL show all indexed images, newest first, ordered by their local date and then by their time taken, where the local date is resolved from `DATE_TAKEN`, then EXIF `DateTimeOriginal`, then `DATE_MODIFIED`, in the device's time zone. (D7)

#### Scenario: Images from several folders

- **GIVEN** images from "Camera" and "WhatsApp Images" taken on different days
- **WHEN** the user opens the Timeline tab
- **THEN** the images of both folders are shown together, newest first

#### Scenario: Image dated from EXIF

- **GIVEN** an image without `DATE_TAKEN` whose EXIF `DateTimeOriginal` is 16 March 2024
- **WHEN** the user opens the Timeline tab
- **THEN** the image is shown under the day 16 March 2024

### Requirement: Grouping by day and month

The timeline SHALL group the images by day under month headers: a month header such as "March 2024" before the first day of each month, and a day header such as "Saturday 16 March" before the images of each day. Month and day names SHALL be English, whatever the phone's language.

#### Scenario: Two days in one month

- **GIVEN** images taken on 16 and 14 March 2024
- **WHEN** the user opens the Timeline tab
- **THEN** the grid shows "March 2024", then "Saturday 16 March" with its images, then "Thursday 14 March" with its images

### Requirement: Today's header

The day header of the current day SHALL read "Today · " followed by the day, such as "Today · Friday 6 November", and SHALL move on to the new day when the date changes and the screen is shown again.

#### Scenario: Photo taken today

- **GIVEN** today is Friday 6 November and a photo was taken today
- **WHEN** the user opens the Timeline tab
- **THEN** its day header reads "Today · Friday 6 November"

#### Scenario: Next day

- **GIVEN** the Timeline tab showed "Today · Friday 6 November" yesterday
- **WHEN** the user returns to the tab on 7 November
- **THEN** that header reads "Friday 6 November"

### Requirement: Sticky month header

The month header of the first visible row SHALL stay at the top of the timeline while the images scroll; day headers SHALL scroll with the grid.

#### Scenario: Scrolling within a month

- **GIVEN** the timeline shows images of March 2024
- **WHEN** the user scrolls down through several days of March
- **THEN** "March 2024" stays at the top while the day headers scroll away

#### Scenario: Month boundary

- **WHEN** the user scrolls from the last day of March 2024 to the first images of February 2024
- **THEN** the header at the top changes to "February 2024"

### Requirement: Timeline grid

The timeline SHALL show its images as square thumbnails with the same gap, the same number of columns from the Appearance settings and the same thumbnail behaviour as the folder grid; headers SHALL span the full width.

#### Scenario: Columns follow the setting

- **GIVEN** the user chose 4 columns in Appearance
- **WHEN** the user opens the Timeline tab
- **THEN** each day's images are shown 4 per row under a full-width day header

### Requirement: Date rail

The timeline SHALL have a date rail on its right edge instead of a plain scrollbar: a track from top to bottom, a thumb at the scroll position, and next to the thumb three right-aligned labels: the day above, the current day (the day in the vertical middle of the screen) larger in a pill, and the day below, each in the format "24 Oct 2026". (D43)

#### Scenario: Rail labels

- **GIVEN** the day in the middle of the screen is 24 October 2026, with images on 25 and 23 October above and below it
- **WHEN** the timeline is shown
- **THEN** the rail shows "25 Oct 2026", "24 Oct 2026" in the pill, and "23 Oct 2026"

### Requirement: Date rail at the ends

At the start or end of the timeline, the date rail SHALL leave out the missing neighbouring day. (D43)

#### Scenario: Newest day

- **GIVEN** the day in the middle of the screen is the newest day with images
- **WHEN** the timeline is shown
- **THEN** the rail shows no label above the current day

### Requirement: Date rail above the headers

The date rail SHALL be drawn above the sticky month header so that no header covers it, and photos under its labels SHALL still respond to taps. (D43)

#### Scenario: Header under the rail

- **WHEN** the sticky month header is at the top of the screen and the thumb is at the top of the track
- **THEN** the thumb and its labels are drawn over the header

#### Scenario: Tap under a label

- **WHEN** the user taps a photo partly covered by a rail label
- **THEN** the viewer opens on that photo

### Requirement: Dragging the date rail

Dragging the thumb SHALL jump to the matching position in the whole timeline, also in timelines with 10 000 and more images. While the thumb is dragged fast, the photos SHALL stay where they are and the labels SHALL show the days at the thumb; the grid SHALL jump there when the drag slows down, when the thumb rests for a moment, or when the finger lets go. (D43, D63)

#### Scenario: Drag to an older year

- **GIVEN** a timeline with 10 000 images over ten years
- **WHEN** the user drags the thumb quickly towards the bottom of the track
- **THEN** the labels show the days at the thumb while the photos stay
- **AND** when the finger lets go the grid shows the images of the day in the pill

### Requirement: Timeline empty state

A timeline without images SHALL show "No photos to show" with the detail "You choose which folders NextGallery shows. Add folders in Settings to see their photos here, sorted by date."

#### Scenario: No images

- **GIVEN** the index holds no images
- **WHEN** the user opens the Timeline tab
- **THEN** it shows "No photos to show" and the detail text

### Requirement: Timeline loading and failure

The timeline SHALL show placeholder cells while it loads. If its images cannot be loaded, it SHALL show "Couldn't load the timeline" with the detail "Android didn't return its images. Try again; if it keeps failing, restart the phone." and a "Try again" button that loads them again.

#### Scenario: Loading fails

- **WHEN** loading the timeline's images fails
- **THEN** the tab shows "Couldn't load the timeline" with a "Try again" button
- **AND** tapping "Try again" loads the images again

### Requirement: Opening the viewer from the timeline

A tap on a timeline image, when the user is not selecting, SHALL open the viewer on that image, and the viewer SHALL swipe through the whole timeline in the same order.

#### Scenario: Swipe across folders

- **GIVEN** the newest image is in "Camera" and the next one in "WhatsApp Images"
- **WHEN** the user taps the newest image in the timeline and swipes to the left
- **THEN** the viewer shows the image from "WhatsApp Images"

### Requirement: Selecting in the timeline

The timeline SHALL offer the same app-wide selection as the folder grid, with long-press, the Select action and the selection bar. Select all SHALL add all images of the timeline, and the selection overview opened from the timeline SHALL grey out no image, because the timeline can show every image. (D33, D49)

#### Scenario: Selection shared with the folders

- **GIVEN** 2 images in "Camera" are selected in the Folders tab
- **WHEN** the user switches to the Timeline tab
- **THEN** the selection bar shows "2 selected" and the two images are marked

#### Scenario: Overview from the timeline

- **GIVEN** images from three folders are selected
- **WHEN** the user opens the selection overview from the timeline
- **THEN** no image is greyed out
