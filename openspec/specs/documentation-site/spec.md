# documentation-site Specification

## Purpose

The project documentation published as a website on GitHub Pages, so it can be read outside the repository and matches the latest release (D58).

## Requirements

### Requirement: Site published for each release

When a GitHub release is published, `README.adoc` and the documents in `docs/` SHALL be built into a website and deployed to GitHub Pages at <https://drehtuer.github.io/NextGalleryApp/>, so the site describes the latest release rather than `main` (D58).

#### Scenario: Publishing a release by hand

- **WHEN** a maintainer publishes a GitHub release
- **THEN** the site is rebuilt from the released commit and deployed

#### Scenario: Change merged to main

- **WHEN** a documentation change is merged to `main` without a release
- **THEN** the published site stays as it was

### Requirement: Site deployed after an automated release

The release workflow SHALL deploy the site itself after publishing a release, because a release published by a workflow starts no other workflow (D58, D61).

#### Scenario: Release from a tag

- **WHEN** the release workflow publishes a release for a pushed tag
- **THEN** it then builds and deploys the site for that release

### Requirement: Site can be built by hand

A maintainer SHALL be able to start the site build and deployment by hand from the repository's Actions tab, for a chosen branch or tag.

#### Scenario: Manual run

- **WHEN** a maintainer starts the documentation workflow for a tag
- **THEN** the site is built from that tag and deployed

### Requirement: Documentation sources stay the single source

The documentation SHALL be AsciiDoc (`README.adoc` and the `.adoc` files in `docs/`), read on GitHub where it is. The site SHALL be built from copies of these sources, assembled into the layout the site generator needs, so the documents in the repository stay the single source; the repository root SHALL hold no site files, and the site configuration SHALL live in `.github/pages/` (D58).

#### Scenario: Editing a document

- **WHEN** a maintainer changes a document in `docs/`
- **THEN** the change reaches the site with the next build, with no second copy to edit

#### Scenario: Reading on GitHub

- **WHEN** a reader opens a document in `docs/` on GitHub
- **THEN** GitHub renders it as AsciiDoc, with its diagrams drawn

### Requirement: Start page and links on the site

`README.adoc` SHALL be the site's start page. Cross-references between the documents SHALL lead to the matching pages and anchors of the site, and links to other repository files (such as `LICENSE` or `.devcontainer/`) SHALL point to those files on GitHub at the built commit.

#### Scenario: Opening the site

- **WHEN** a reader opens <https://drehtuer.github.io/NextGalleryApp/>
- **THEN** the README is shown

#### Scenario: Cross-reference to a section

- **WHEN** a reader follows a cross-reference to a section of ARCHITECTURE.adoc on the site
- **THEN** the Architecture page opens at that section

#### Scenario: Link to a repository file

- **WHEN** a reader follows the README's link to `LICENSE` on the site
- **THEN** GitHub shows that file at the commit the site was built from

### Requirement: Diagrams drawn on the site

Mermaid diagrams in `[source,mermaid]` blocks SHALL be drawn as diagrams on the site, as GitHub draws them, rather than shown as source. mermaid.js SHALL be served with the site, at the version pinned in the repository, and only loaded on pages that have a diagram (D58).

#### Scenario: Page with a diagram

- **WHEN** a reader opens a page with a Mermaid diagram
- **THEN** the diagram is drawn with the mermaid.js served by the site

#### Scenario: Page without a diagram

- **WHEN** a reader opens a page without a diagram
- **THEN** mermaid.js is not loaded

### Requirement: One deployment at a time

Only one site deployment SHALL run at a time; a deployment already running SHALL be finished rather than cancelled.

#### Scenario: Two releases close together

- **WHEN** a second deployment starts while the first is running
- **THEN** the second waits until the first has finished

### Requirement: Deployments from release tags

The repository's Pages source SHALL be "GitHub Actions", and the `github-pages` environment MUST allow deployments from the release tags as well as from `main` (D58).

#### Scenario: Deploying for a release tag

- **WHEN** the site is deployed for the release tag `v0.1.1`
- **THEN** the `github-pages` environment accepts the deployment

### Requirement: Pull requests build the site

A pull request that changes `README.adoc`, `docs/`, the site configuration or the documentation workflow SHALL build the site without deploying it, so a broken document fails there and not in a release (D58).

#### Scenario: Pull request changing a document

- **WHEN** a pull request changes a document in `docs/`
- **THEN** the site is built for it
- **AND** nothing is deployed

#### Scenario: Pull request without documentation changes

- **WHEN** a pull request changes only app code
- **THEN** the site is not built for it

### Requirement: Warnings fail the site build

Any warning of the site build, such as a cross-reference to a missing page or anchor, or a broken table, MUST fail the build.

#### Scenario: Broken cross-reference

- **WHEN** a document cross-references a page or anchor that does not exist
- **THEN** the site build fails and names the reference

### Requirement: Security policy stays Markdown

The security policy SHALL stay Markdown as `docs/SECURITY.md`, because GitHub only recognises a security policy by that name, and the site SHALL include it as a page as it is. It SHALL therefore use only the Markdown that AsciiDoc shares: `#` headings, `-` lists, bold, inline code and `<URL>` links, and no Markdown tables or `[text](url)` links (D58).

#### Scenario: Security policy on GitHub

- **WHEN** a reader opens the repository's Security tab
- **THEN** GitHub shows `docs/SECURITY.md` as the security policy

#### Scenario: Security policy on the site

- **WHEN** a reader opens the security page of the site
- **THEN** the policy is shown with its headings, lists and links formatted
- **AND** links from other documents to it lead to that page

### Requirement: Site can be built locally

A maintainer SHALL be able to build the site locally in the devcontainer with the same script the workflow uses, with the site generator and mermaid.js at the versions pinned in the repository; the result is written to `build/site/`.

#### Scenario: Local build

- **GIVEN** the devcontainer with the pinned packages installed
- **WHEN** the maintainer runs the site build script
- **THEN** the site is written to `build/site/`, with the same warnings failing it as in CI

### Requirement: Every document in the navigation

The site's navigation SHALL list the start page first and then the documents in a fixed order; a document in `docs/` that is not in that order SHALL still be added at the end, so a new document is never left out.

#### Scenario: New document

- **WHEN** a maintainer adds a new AsciiDoc document to `docs/`
- **THEN** it appears at the end of the site's navigation without further configuration

### Requirement: Site loads nothing from third parties

The published pages SHALL load their styles, scripts and diagrams from the site itself and reference no third-party host.

#### Scenario: Reading a page

- **WHEN** a reader opens any page of the site
- **THEN** the browser loads its styles and scripts only from the site's own address

### Requirement: Changelog stays the source of the release notes

`docs/CHANGELOG.adoc` SHALL stay the source of the release notes: the release workflow SHALL turn the version's section into Markdown for GitHub, carrying over headings, lists, inline code and absolute `https://...[text]` links (D58, D61).

#### Scenario: Release notes of an AsciiDoc section

- **WHEN** a release is published for a version whose changelog section has headings, lists, inline code and a link
- **THEN** GitHub shows the release notes with that formatting and a working link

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
