# Design: Apply the delivered design (TODO 10.0)

## Context

Follows Phases 1–3: the folder list, the folder grid with selection, the viewer and the access screens exist with placeholder values. Since Phase 1 all colours, typography, shapes and spacing come from `NextGalleryTheme` in `:core:ui`, and feature modules never hard-code visual values (D22), so the design could be applied mostly in one module. DESIGN.adoc holds the values, the wording and the states of each screen; it is the reference for this change and for every later screen.

## Decisions

### D22: Visual design

**Gap:** Not specified

**Decision:** Delivered by Claude Design: DESIGN.adoc (colours, type, shapes, dimensions, wording and states per screen), based on the Cloudsync design system shared with NextAlarm. Task 10.0 applied it to the existing screens before Phase 4; later phases build from it. All colours, typography, shapes and spacing come from `NextGalleryTheme` in `:core:ui`; feature modules never hard-code visual values, so the design can be dropped in without touching features. The launcher icon is delivered: "stacked frames" in the shared Cloudsync colours, with a monochrome layer for themed icons.

### D34: Localisation and colours

**Gap:** Not specified (was O13)

**Decision:** English only; strings are still kept in resources. The colour concept comes from Claude Design (D22). The user picks the accent colour in Appearance from five accents defined by the design (blue, the default, teal, plum, moss, coral), each with its own light and dark values (DESIGN.adoc). No dynamic colour.

### D49: Long-press in local views (was an open question)

**Gap:** Not specified

**Decision:** In Folders and Timeline a long-press starts the selection, as in Material 3 galleries; the Select action in the top bar does the same. Only the remote browser has a context menu (D47).

### D50: Editor tools

**Gap:** DESIGN.adoc left out Rotate and percentages

**Decision:** The editor keeps all four tools of the README: Rotate, Crop, Scale and Draw. The scale dialog offers a percentage as well as width and height.

### D51: Grid columns

**Gap:** DESIGN.adoc mixed a minimum cell size with a fixed choice

**Decision:** Grids show a fixed number of columns: 3 by default, with 3, 4 or 5 in Appearance. There is no automatic setting. The count also applies in landscape and on large screens, where cells get larger.

### One scheme per accent and mode

`NextGalleryTheme` builds a light and a dark colour scheme for each accent from the fixed neutral roles and the accent's four values. Material components that fill with `secondaryContainer` by default would show the warning colour, so the chosen segment of a segmented button, the chosen aspect chip in Crop and the pen-width slider's track use the accent's `primaryContainer` instead.

### Always-dark viewer theme

The viewer and the editor wrap their content in `NextGalleryViewerTheme`, a dark scheme built from the always-dark colours, whatever the theme mode. The images stand out on black, and the editor's colours must not shift with the theme.

### Column count as a theme token

`gridColumns` replaces `mediaCellMinSize` in `NextGalleryTheme.dimensions`, so every image grid reads the same value and the Appearance setting of Phase 4 only has to pass it to the theme.
