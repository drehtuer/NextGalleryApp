# Design: Documentation in AsciiDoc, site built with Antora

## Context

The site was first built with GitHub's Jekyll from the Markdown documents and published by `pages.yml` for each release (change hardening-and-release, first form of D58). This change keeps the publishing (on a published release, from `release.yml`, or by hand) and replaces the format and the site generator. The repository's own layout stays: the documents are read on GitHub where they are, and code comments refer to them by those paths.

## Decisions

### D58: Documentation site

**Gap:** Not specified

**Decision:** The documentation is AsciiDoc (`README.adoc` and the `.adoc` files in `docs/`), as in ansible-drehtuer; diagrams are Mermaid in `[source,mermaid]` blocks, the form GitHub draws. `README.adoc` and `docs/` are published as a GitHub Pages site (<https://drehtuer.github.io/NextGalleryApp/>) by `.github/workflows/pages.yml`. It runs when a GitHub release is published, so the site describes the latest release rather than `main`; it can also be run by hand. Pull requests that touch the documentation build the site without deploying it, so a broken cross-reference or table fails there. The site is built with Antora (`.github/pages/build.sh`, Antora and mermaid.js pinned in `.github/pages/package-lock.json`) in the build image (D38), which has Node.js. Antora needs its own directory layout, so the script assembles it under `build/antora/` from copies of the sources: `README.adoc` becomes the start page, and links to other repository files point to GitHub at the built commit. The sources stay where they are and the repository root holds no site files; the config lives in `.github/pages/`. Mermaid is drawn in the browser by mermaid.js, served with the site, and only loaded on pages with a diagram. `docs/CHANGELOG.adoc` stays the source of the release notes; `release.yml` turns the version's section into Markdown (D61). `docs/SECURITY.md` stays Markdown, because GitHub only recognises a security policy by that name. The site includes it as it is, since Asciidoctor reads the Markdown that AsciiDoc shares (headings, lists, bold, inline code, `<URL>` links); it therefore uses no Markdown tables or `[text](url)` links. The `github-pages` environment must allow deployments from release tags (tags starting with `v`).

### Copy the sources into Antora's layout

Antora requires its pages in `modules/<name>/pages/` and a Git repository as content source. Rather than moving the documents to suit the tool (as ansible-drehtuer does), `build.sh` copies them into `build/antora/` and rewrites only the copies: `README.adoc` becomes `index.adoc`, so the documents' cross-references to `../README.adoc` and the README's into `docs/` point to pages of the same module, and relative links to other repository files point to GitHub at the built commit. The playbook reads the worktree (`branches: HEAD`), the only place the generated files exist; they are never committed. There is no "Edit this Page" link, because Antora would point it at the generated directory.

### Navigation built by the script

The navigation lists the start page first, then the current state, the design documents, the plan and the rest in a fixed order. A page not in that list is still added at the end, so a new document is never left out.

### Antora's default UI with small replacements

The site uses Antora's default UI bundle, fetched at build time; its CSS and JS are copied into the site. Supplemental files drop the default UI's demo navbar, add the script that draws the Mermaid diagrams, and serve mermaid.js from `package-lock.json` instead of a CDN.

### Build image for the site

`pages.yml` runs in the pinned Android build image (D38), which has Node.js, not in a separate documentation image, which cannot be pulled anonymously yet. `npm ci` runs with the option that skips install scripts, so no package's install script runs.

## Risks / Trade-offs

- `docs/SECURITY.md` must keep to the Markdown that Asciidoctor also reads (`#` headings, `-` lists, bold, inline code, `<https://...>` links); a table or a `[text](url)` link would show as plain text on the site.
- The Antora UI bundle is fetched from GitLab at build time as a snapshot, so the site's look can change with an upstream update.
- Release notes are converted from AsciiDoc by a few text rules; a changelog section using other AsciiDoc markup than headings, lists, inline code and absolute `https://...[text]` links would show it raw on GitHub.
