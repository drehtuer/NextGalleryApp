# Design: Plan with OpenSpec

## Context

The finished work is history, but OpenSpec builds its specs only from archived changes. So the history is replayed: each phase becomes a change with delta specs, the changes are archived in the order the phases were done, and their archive folders carry the date the phase was finished (from the Git history of `docs/TODO.adoc`). Phase 10.0 (the visual design) was done before Phase 4 and is archived before it.

## Decisions

### D64: Planning with OpenSpec

**Gap:** The plan (`docs/TODO.adoc`) and the decisions (`docs/DESIGN_DECISIONS.adoc`) were separate documents without a description of the app's behaviour as a whole, and had to be kept in step with ARCHITECTURE.adoc by hand.

**Decision:** Work is planned with OpenSpec (schema `spec-driven`), as in the owner's request "Convert the project to use openspec. Move the steps already done, in todo, and the design decisions to openspec." A change holds its proposal, delta specs, design and tasks; archiving it merges the deltas into `openspec/specs/`, which describe the app's behaviour per capability, without class names. The finished TODO phases are archived changes, the open items are active changes. Design decisions keep their numbers: each is a `### Dnn: <topic>` section with **Gap** and **Decision** in the `design.md` of the change that made it, with its text as it stood when it moved, and a new decision takes the next free number. Archived changes are not edited; a later change that revises a decision records a new one that names it. The OpenSpec files are Markdown, because OpenSpec parses them, and the documentation site (D58) includes them as they are: one page per spec, one page per change and a generated list of all decisions. They therefore use only the Markdown that Asciidoctor also reads, like `docs/SECURITY.md`. STATUS.adoc stays the summary of the state and keeps the list of checks on the device; ARCHITECTURE.adoc stays the description of the code.

## Risks / Trade-offs

- [The specs were written after the fact from the docs and the code, not test by test] → They describe the app as documented on 2026-12-06; a change that finds a gap fixes it through a delta.
- [Decisions are spread over many `design.md` files] → `grep -rn '### D55:' openspec/` finds one, and the site lists them all.
