# Delta for local-selection

## ADDED Requirements

### Requirement: Map context greys out images without a location

The app SHALL grey out, in the selection overview opened from the map, every selected image that has no location, because the map cannot show it; the actions still apply to the whole selection. (D33)

#### Scenario: Overview from the map

- **GIVEN** the selection holds three geotagged images and two images without a location
- **WHEN** the user opens the selection overview from the map
- **THEN** the two images without a location are greyed out
- **AND** sharing from the overview shares all five images
