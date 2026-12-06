# Delta for licensing

## ADDED Requirements

### Requirement: Build refuses a proprietary library

The build of the app MUST fail as soon as a proprietary library, such as Google Play services or Firebase, gets into the app, directly or through another library. (D28)

#### Scenario: Proprietary library pulled in by another library

- **GIVEN** a new dependency that brings a Google Play services library with it
- **WHEN** the app is built
- **THEN** the build fails and names the proprietary library

### Requirement: Build refuses a licence outside the allowed list

The build of the app MUST fail when a library that ships in the app has a licence other than Apache-2.0, MIT, BSD-2-Clause or BSD-3-Clause. Another GPL-3.0-compatible licence, such as LGPL, is added to the list by hand after checking it. (D27)

#### Scenario: Library under a licence not on the list

- **GIVEN** a new shipped library whose POM file names a licence that is not on the allowed list
- **WHEN** the app is built
- **THEN** the build fails and names the library and its licence
