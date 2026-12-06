# Delta for media-access

## ADDED Requirements

### Requirement: Photo location access is optional

The app SHALL ask for photo location access (`ACCESS_MEDIA_LOCATION`) only from the map, and SHALL work without it: the app then reads no photo locations, keeps all other features, and the map asks for the permission with a card.

#### Scenario: Photo locations not allowed

- **GIVEN** media access is granted but `ACCESS_MEDIA_LOCATION` is not
- **WHEN** the user browses folders, the timeline and the viewer
- **THEN** everything works as with the permission
- **AND** no image has a location on the map

#### Scenario: Asked from the map

- **WHEN** the user taps "Allow" on the map's photo location card
- **THEN** Android's prompt for photo location access appears
