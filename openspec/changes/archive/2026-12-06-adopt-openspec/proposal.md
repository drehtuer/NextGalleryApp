# Plan with OpenSpec

## Why

The plan lived in `docs/TODO.adoc` and the design decisions in one large table in `docs/DESIGN_DECISIONS.adoc`. Neither said what the app does as a whole, a decision was hard to tie to the work that made it, and every change had to keep three documents in step by hand. OpenSpec keeps each piece of work together (proposal, specs, design, tasks) and keeps the specs current when a change is archived.

## What Changes

- Every finished phase and section of `docs/TODO.adoc` becomes an archived OpenSpec change, with its done tasks and their notes in `tasks.md`.
- Every design decision (D1–D63) moves, with its full text, into the `design.md` of one of those changes, as `### Dnn: <topic>`. The numbers stay, so the references in code and docs keep working.
- The open TODO items become the active changes `verify-on-device`, `fast-scroll-performance`, `fdroid-distribution` and `timeline-density-levels`.
- The delta specs of the archived changes build `openspec/specs/`: one spec per capability, describing what the app does now.
- `docs/TODO.adoc` and `docs/DESIGN_DECISIONS.adoc` are deleted; README, ARCHITECTURE, STATUS, DESIGN, SECURITY and the Claude rules point to `openspec/` instead.
- The documentation site shows the specs, the changes and a list of all design decisions.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `documentation-site`: the site also shows the OpenSpec specs, changes and design decisions.

## Impact

- `openspec/` (config, specs, changes), `docs/`, `README.adoc`, `.claude/CLAUDE.adoc`, `.github/pages/build.sh`, `.github/workflows/pages.yml`, `sonar-project.properties`.
- No app code changes.
