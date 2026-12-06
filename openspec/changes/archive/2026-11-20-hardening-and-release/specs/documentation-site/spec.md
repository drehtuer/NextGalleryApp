# Delta for documentation-site

## Purpose

The project documentation published as a website on GitHub Pages, so it can be read outside the repository and matches the latest release (D58).

## ADDED Requirements

### Requirement: Site published for each release

When a GitHub release is published, `README.md` and the documents in `docs/` SHALL be built into a website and deployed to GitHub Pages at <https://drehtuer.github.io/NextGalleryApp/>, so the site describes the latest release rather than `main` (D58).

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

The site SHALL be built from copies of `README.md` and `docs/`, so the Markdown documents in the repository stay the single source; the repository root SHALL hold no site files, and the site configuration SHALL live in `.github/pages/` (D58).

#### Scenario: Editing a document

- **WHEN** a maintainer changes a document in `docs/`
- **THEN** the change reaches the site with the next build, with no second copy to edit

### Requirement: Start page and links on the site

`README.md` SHALL be the site's start page. Links between the documents SHALL lead to the matching pages of the site, and links to other repository files (such as `LICENSE` or `.devcontainer/`) SHALL point to those files on GitHub at the built commit.

#### Scenario: Opening the site

- **WHEN** a reader opens <https://drehtuer.github.io/NextGalleryApp/>
- **THEN** the README is shown

#### Scenario: Link to a repository file

- **WHEN** a reader follows the README's link to `LICENSE` on the site
- **THEN** GitHub shows that file at the commit the site was built from

### Requirement: Diagrams drawn on the site

Mermaid diagrams in the documents SHALL be drawn as diagrams on the site, as GitHub draws them, rather than shown as source; mermaid.js SHALL be loaded in the browser from jsDelivr (D58).

#### Scenario: Page with a diagram

- **WHEN** a reader opens a page with a Mermaid diagram
- **THEN** the diagram is drawn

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
