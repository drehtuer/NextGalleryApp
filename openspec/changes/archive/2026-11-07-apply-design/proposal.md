# Apply the delivered design (TODO 10.0)

## Why

Until now `NextGalleryTheme` held placeholder values. Claude Design delivered the visual design in DESIGN.adoc (D22), and it was applied to the existing screens before Phase 4, so that the later phases build their screens from the final values instead of reworking them.

## What Changes

- Replace the placeholder theme tokens with the values in DESIGN.adoc: five accents (blue, teal, plum, moss, coral) in light and dark, the fixed neutral roles, the always-dark viewer colours, the type scale, the shapes and the new dimension tokens.
- Keep the viewer, the editor and an image opened from another app black in every theme.
- Show a fixed number of grid columns, 3 by default (D51), instead of a minimum cell size.
- Change the existing screens where DESIGN.adoc changes the layout: the selection ring and check, the new wording and states, the new icons and the Select action in the folder grid's top bar.
- Record the decisions on long-press in local views (D49) and the editor tools (D50), which DESIGN.adoc raised.
- The settings icon, Appearance and About come with Phase 4; the upload action and badges with Phase 9.

## Capabilities

### New Capabilities

- `appearance`: theme, accent colours, dark mode, type, grid columns and the visual rules every screen follows.

### Modified Capabilities

None.

## Impact

- Modules: `:core:ui` (`NextGalleryTheme`, `NextGalleryViewerTheme`, the dimension tokens, the icons as vector drawables) and the screens of `:feature:folders`, `:feature:viewer` and `:app`.
- No new dependencies: the system font is used, no font files ship.
- Tests: Compose tests for the theme per accent and mode.
- `versionName` was already set, so the build is unchanged.
