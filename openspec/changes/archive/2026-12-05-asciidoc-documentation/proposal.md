# Documentation in AsciiDoc, site built with Antora

## Why

The documentation was Markdown and the site was built with GitHub's Jekyll, which shows Mermaid only through a script from jsDelivr and lets a broken link reach the published site unnoticed. Following ansible-drehtuer, the documentation becomes AsciiDoc and the site is built with Antora, with a build on pull requests that fails on a broken cross-reference (TODO 10.4, D58). Done on 2026-12-05 (PR #66).

## What Changes

- `README.md` and the Markdown files in `docs/` converted to `README.adoc` and AsciiDoc files in `docs/` with kramdoc; Mermaid blocks are `[source,mermaid]`, the form GitHub draws; inline code with AsciiDoc markup characters is made literal; links between documents are `xref:` with the explicit anchors; code comments refer to the `.adoc` files.
- Markdown stays only where a tool requires it: `docs/SECURITY.md` (GitHub only recognises a security policy by that name), `.claude/CLAUDE.md` (which imports the new `.claude/CLAUDE.adoc`) and `.github/pull_request_template.md`. The site includes `docs/SECURITY.md` as it is, so it drops its table and its `[text](url)` links.
- The site is built with Antora (`.github/pages/build.sh`, `antora-playbook.yml`, Antora 3.2.3 and mermaid.js pinned in `.github/pages/package-lock.json`) in the build image (D38) instead of Jekyll. The script assembles Antora's layout under `build/antora/` from copies of the sources; `README.adoc` becomes the start page.
- mermaid.js is served with the site instead of from jsDelivr, and only loaded on pages with a diagram; the Antora UI's files are copied into the site, so the pages reference no third party.
- `pages.yml` also runs on pull requests that change the documentation: it builds the site without deploying it, and any Antora warning fails the build.
- `release.yml` takes the release notes from the AsciiDoc changelog section and turns its headings, lists, inline code and links into Markdown.
- Renovate groups the npm minor and patch updates of the site's packages (D59).

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `documentation-site`: the sources are AsciiDoc, the site is built with Antora, diagrams are drawn by a mermaid.js served with the site, and links between documents are cross-references; added: builds on pull requests, warnings failing the build, the security policy kept as Markdown, a local build, a generated navigation and the AsciiDoc changelog as the source of the release notes.

## Impact

- All documentation: `README.adoc`, the AsciiDoc files in `docs/`, `docs/SECURITY.md`, `.claude/CLAUDE.adoc` (writing rules for AsciiDoc), `docs/CHANGELOG.adoc`.
- `.github/pages/`: Jekyll's site config and its `head-custom.html` include replaced by `antora-playbook.yml`, `build.sh`, `package.json`, `package-lock.json` and `ui/partials/`.
- `.github/workflows/pages.yml` (pull request trigger, build image container, Antora), `.github/workflows/release.yml` (AsciiDoc to Markdown release notes), `renovate.json5` (npm group).
- Local builds of the site need Node.js, which the devcontainer has; README.adoc ("Documentation site") gives the commands.
- No change to the app.
