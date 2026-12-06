# Phase 6 – Map view

## Why

Phase 6 shows images with GPS as clustered markers on an OpenStreetMap map. Photos only carry coordinates, so the map also needs the location data in the index, a way to read it without slowing down the first index, and offline place names that send no location to a third party.

## What Changes

- The index reads photo locations in a second pass after each sync (JPEG, HEIF and WebP only), keeps them for unchanged files, and reads them again when photo location access is granted later.
- New Map tab: geotagged images as clusters on OpenStreetMap tiles over HTTPS, clustered on a grid fixed to the world, so clusters split on zoom and stay put when the map pans.
- Viewport (D44): opens at the current location at zoom 8 (optional `ACCESS_COARSE_LOCATION`, asked once), otherwise on the largest cluster; zoom 0–19, horizontal world repetition, zoom buttons and a "Show my location" button.
- Place names (D45): an offline reverse lookup in the bundled GeoNames `cities15000` list names clusters ("Near Bolzano and 7 more places") and the location in the viewer's details sheet.
- Cluster sheet: tapping a cluster opens a bottom sheet with a 4-column grid and its own fast scrollbar; images open the viewer, which swipes through that cluster; selecting works as in the other views.
- Cards for missing photo location access ("See where your photos were taken") and for no geotagged images.
- Settings gets a "Map" row for the tile server address (D23), HTTPS only.
- The selection overview opened from the map greys out images without a location; About shows the OpenStreetMap and GeoNames attribution.

## Capabilities

### New Capabilities

- `map`: the Map tab, clusters, viewport and current location, place names, cluster sheet, permission and empty cards, tile source and attribution on the map.

### Modified Capabilities

- `media-index`: photo locations read in a second pass, kept for unchanged files, read again after photo location access is granted.
- `media-access`: photo location access (`ACCESS_MEDIA_LOCATION`) is optional and asked for from the map.
- `local-selection`: the map context greys out selected images without a location.
- `about`: the OpenStreetMap and GeoNames attribution.

## Impact

- Modules: new `:feature:map`; clustering, place lookup and the location pass in `:core:data`; the place list asset and the location provider in `:core:platform`; a location query in `:core:database`; the map route, cluster bounds as a viewer source and the tile server screen in `:app` and `:feature:settings`.
- Dependencies: osmdroid (behind a `MapRenderer` interface; MapLibre stays the fallback). No Play Services.
- Permissions: `ACCESS_COARSE_LOCATION` added (optional); `ACCESS_MEDIA_LOCATION` is now requested; tiles use the existing `INTERNET` permission.
- Data: no Room schema change (the location columns and `exif_scanned` exist since schema v1); new settings for the tile server address and whether the location prompt was shown.
- Assets: `core/platform/src/main/assets/geonames/cities15000.tsv` (34,204 places, CC BY 4.0), built by hand with `core/platform/tools/build-places-asset.sh`.
- Network: tile requests to the OpenStreetMap tile server, or the one set in Settings, only while the map is open.
