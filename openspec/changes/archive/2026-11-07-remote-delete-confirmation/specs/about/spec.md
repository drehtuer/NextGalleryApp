# Delta for about

## ADDED Requirements

### Requirement: Licence list without full licence texts

The open-source licences list in About SHALL show each library with its version and licence names, and the app SHALL NOT show or bundle the full licence texts. (D57)

#### Scenario: Opening the licence list

- **WHEN** the user opens "Open-source licences" in About & licences
- **THEN** each library is listed with its version and licence names
- **AND** no full licence text is shown
