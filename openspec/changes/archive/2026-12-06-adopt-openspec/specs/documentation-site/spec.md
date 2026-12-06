# Delta for documentation-site

## ADDED Requirements

### Requirement: OpenSpec specs and changes on the site

The site SHALL show every spec in `openspec/specs/` as its own page and every OpenSpec change, active and archived, as a page with its proposal, design and tasks, all included from the Markdown files as they are. The navigation SHALL list the specs, then the changes, active ones first and archived ones newest first. (D64)

#### Scenario: Reading a spec on the site

- **WHEN** a reader opens the Specifications section of the site
- **THEN** each capability in `openspec/specs/` has a page with its purpose, requirements and scenarios

#### Scenario: A change is archived

- **GIVEN** an active change that is archived with `openspec archive`
- **WHEN** the site is built again
- **THEN** the change is listed among the archived changes, and the spec pages show its merged requirements

### Requirement: List of design decisions on the site

The site SHALL have a page that lists every design decision (a `### Dnn:` heading in a change's `design.md`) in number order, with its topic and a link to the page of the change that records it. (D64)

#### Scenario: Looking up a decision

- **WHEN** a reader looks for D55 on the design decisions page
- **THEN** the entry gives its topic and links to the page of the change that made it

#### Scenario: A new decision

- **GIVEN** a change whose `design.md` adds `### D65: <topic>`
- **WHEN** the site is built
- **THEN** D65 appears in the list after D64

### Requirement: OpenSpec changes build the site on pull requests

A pull request that changes a file in `openspec/` SHALL build the site without deploying it, like one that changes the documentation, so Markdown that Asciidoctor cannot read fails there. (D64)

#### Scenario: Broken heading levels in a change

- **GIVEN** a pull request whose `design.md` jumps from a `##` to a `####` heading
- **WHEN** the pull request's checks run
- **THEN** the site build reports the warning and fails
