# Tasks

## 1. Move the plan and the decisions

- [x] 1.1 Archive one change per finished TODO phase or section, in the order they were done, with their done tasks and notes, and set each archive folder's date to the day the phase was finished; verify with `openspec list` (no stray active changes) and `openspec validate --all --strict`.
- [x] 1.2 Move D1–D63 into the `design.md` files, each exactly once; verify that `grep -rhoE '^### D[0-9]+:' openspec | sort -u | wc -l` counts every decision.
- [x] 1.3 Create the active changes `verify-on-device`, `fast-scroll-performance`, `fdroid-distribution` and `timeline-density-levels` for the open TODO items.
- [x] 1.4 Delete `docs/TODO.adoc` and `docs/DESIGN_DECISIONS.adoc`, and point README, ARCHITECTURE, STATUS, DESIGN, DESIGN_HANDOVER, SECURITY and sonar-project.properties to `openspec/`; verify that `git grep -e TODO.adoc -e DESIGN_DECISIONS` finds only historical mentions.

## 2. Rules and documentation site

- [x] 2.1 Fill `openspec/config.yaml` with the project context and rules from the old TODO conventions, and add the OpenSpec rules to `.claude/CLAUDE.adoc`.
- [x] 2.2 Include the specs, the changes and a generated list of design decisions in the site (`.github/pages/build.sh`), and build the site on pull requests that change `openspec/`; verify that the site builds without warnings.
- [x] 2.3 Add the change to the Unreleased section of `docs/CHANGELOG.adoc`.
