# Delta for timeline

## ADDED Requirements

### Requirement: Density levels setting

The app SHALL offer a setting that turns the timeline's density levels on. It SHALL be off by default; while it is off, the timeline SHALL group by day and SHALL ignore pinch gestures.

#### Scenario: Default

- **GIVEN** the user has not changed the setting
- **WHEN** the user pinches on the timeline
- **THEN** the timeline keeps its day grouping

### Requirement: Day, Month and Year levels

With the setting on, the timeline SHALL show one of three levels: Day (images grouped by day under month headers, as without the setting), Month (images grouped by month under year headers) and Year (images grouped by year). The date rail SHALL label the current group of the level on screen. (D43)

#### Scenario: Month level

- **GIVEN** the setting is on and the timeline is at the Month level
- **WHEN** the user scrolls through 2024
- **THEN** the images are grouped under "March 2024", "February 2024" and so on, below a "2024" header

### Requirement: Pinch to change the level

With the setting on, pinching in on the timeline SHALL change to the next coarser level (Day → Month → Year), and spreading the fingers SHALL change to the next finer level, keeping the date in the middle of the screen in view.

#### Scenario: Pinch in from Day

- **GIVEN** the setting is on and the timeline shows 16 March 2024 at the Day level
- **WHEN** the user pinches in
- **THEN** the timeline changes to the Month level with March 2024 in view

#### Scenario: Spread out from Year

- **GIVEN** the setting is on and the timeline is at the Year level
- **WHEN** the user spreads two fingers apart
- **THEN** the timeline changes to the Month level
