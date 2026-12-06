# Design: Phase 6 – Map view

## Context

The map builds on Phase 1 (location columns and the `exif_scanned` flag in the index since schema v1, `ACCESS_MEDIA_LOCATION` in the manifest) and Phase 3 (the viewer pages over a `MediaSource`). It was built after Phase 8, so the `INTERNET` permission and HTTPS-only traffic (D19) already existed. Clustering and place lookup are pure Kotlin in `:core:data`, so they are tested with plain JUnit; the map library sits behind an interface.

## Decisions

### D23: Map library and tiles

**Gap:** osmdroid named; tile source not specified (was O2, O3)

**Decision:** OpenStreetMap via osmdroid behind a `MapRenderer` interface (MapLibre stays the fallback if osmdroid causes problems). Default tile source is the OSM tile server with a proper User-Agent; the tile URL is configurable in settings.

### D44: Map viewport

**Gap:** Not specified

**Decision:** The map opens centred on the user's current location at zoom 8. The location comes from the platform `LocationManager` (no Play Services) and needs `ACCESS_COARSE_LOCATION`, asked for the first time the map opens; without it the map opens on the area with the most geotagged images. Zoom is unrestricted within what the tile server offers: 0 (whole globe) to 19 (OpenStreetMap's maximum), and the world repeats horizontally. One finger drags; two fingers pinch to zoom and drag to move; zoom buttons and a "my location" button are always shown.

### D45: Place names

**Gap:** Not specified

**Decision:** Photos only carry coordinates, so cluster titles and the location in the details sheet come from an **offline reverse lookup**: the GeoNames list of places with more than 15,000 inhabitants (`cities15000`, CC BY 4.0, roughly 1–2 MB) ships with the app, and the nearest place within 30 km gives "near `<town>`". A merged cluster is named after its largest place with a town: "near Bolzano and 7 more places". Without a town within 30 km, the cluster shows only its image count and the sheet shows the coordinates. No dates are used, because a cluster mixes dates. Rejected: Android's `Geocoder` (uses Google services, sends locations to Google) and the Nominatim service (online only, sends locations to a third party). The GeoNames attribution is shown in About. The project owner confirmed that the CC BY 4.0 data is fine with the app's GPL licence (D27).

### Locations in a second indexing pass

Reading GPS means reading EXIF from every file, which is the slow part of indexing. So the main sync commits what the grids need first, and `LocationBackfill` reads locations afterwards for rows with `exif_scanned = false` (200 at a time, four files at once). An interrupted pass continues at the next sync. Without `ACCESS_MEDIA_LOCATION` the pass does nothing and the rows stay unscanned; a grant queues a sync, which ends with the pass (`IndexScheduler.onPhotoLocationsAllowed`).

### Clustering on a grid fixed to the world

`GridClusterer` puts images into square cells of a grid fixed to the world (Web Mercator), so a cluster only changes with the zoom, not when the map pans. It filters by viewport itself, because a cluster needs every image of its cell; that is why the location query has no bounds. Clusters are computed on the `Default` dispatcher from an `(id, lat, lon)` projection, debounced on viewport changes.

### A cluster travels as its bounds

The viewer and the cluster sheet get a cluster as `MediaSource.Map(bounds)`: the smallest rectangle around a cluster's images holds exactly those images, because they all come from one grid cell. So no list of ids has to be passed around in a route.

### Place lookup returns data, not wording

`PlaceNamer` returns `ClusterTitle(place, morePlaces)`; the wording ("Near Bolzano and 7 more places") is in `:feature:map`. The bundled extract keeps name, country, latitude, longitude and population (to find the largest place), is read once on first use into a grid of one-degree cells, and the app build downloads nothing.

## Risks / Trade-offs

- Map markers are drawn by osmdroid on a `View` and are not exposed to TalkBack; a photo's place can still be read in the viewer's details, and all photos are reachable from the other tabs.
- osmdroid's setup runs on the main thread when the map opens (a `MapView` must be created there); StrictMode reports it in debug builds.
- With 10,000 evenly spread test points at zoom 8 the markers overlap a lot; whether the cluster size looks right needs real photos.
- The place list is about 34,000 rows in the APK; without the file the app shows coordinates only.
- Tile servers see which map areas the user looks at; the tile server setting says so.
