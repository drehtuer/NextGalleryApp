#!/usr/bin/env bash
# Builds the documentation site (D58) from README.adoc, docs/ and openspec/ into build/site/.
#
# Antora requires its pages in modules/<name>/pages/, so this script first assembles that layout under build/antora/
# from the sources, which stay where they are (see antora-playbook.yml). Two things differ between GitHub and the site,
# and are rewritten in the copies only:
#   - README.adoc becomes the start page index.adoc, so its xrefs into docs/ and the docs' xrefs to ../README.adoc
#     point to pages of the same module.
#   - Links to other repository files (LICENSE, workflows, .devcontainer/) point to GitHub at the built commit.
# A Markdown document in docs/ (SECURITY.md, which GitHub only recognises under that name) is included into a page as
# it is: Asciidoctor reads the Markdown that AsciiDoc shares (# headings, - lists, **bold**, `code`, <URL>), but not
# Markdown tables or [text](url) links, so such a document must do without them. Links to it become xrefs.
# The OpenSpec files (Markdown, as OpenSpec requires) are included the same way: one page per spec, one page per
# change with its proposal, design and tasks, and a generated list of the design decisions (### Dnn: in design.md).
#
# Needs Node.js and the packages from package-lock.json: `npm ci --prefix .github/pages`.
# Warnings fail the build, so a broken cross-reference or table stops it.
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
cd "$root"

pages=.github/pages
antora="$pages/node_modules/.bin/antora"
component=build/antora
module="$component/modules/ROOT"

if [ ! -x "$antora" ]; then
  echo "Antora is not installed; run: npm ci --prefix $pages" >&2
  exit 1
fi

blob="${GITHUB_SERVER_URL:-https://github.com}/${GITHUB_REPOSITORY:-drehtuer/NextGalleryApp}/blob/$(git rev-parse HEAD)"

rm -rf "$component" build/site
mkdir -p "$module/pages" "$module/partials"

cat > "$component/antora.yml" <<'EOF'
name: nextgallery
title: NextGalleryApp
# Versionless: the site describes the latest release only.
version: ~
nav:
  - modules/ROOT/nav.adoc
EOF

# A relative link is a link: macro whose target has no URL scheme.
sed -E \
  -e 's#xref:docs/#xref:#g' \
  -e 's#link:docs/([^][:space:]/:]+)\.md\[#xref:\1.adoc[#g' \
  -e "s#link:([^][:space:]:]+)\\[#link:${blob}/\\1[#g" \
  README.adoc > "$module/pages/index.adoc"

for doc in docs/*.adoc; do
  sed -E \
    -e 's#xref:\.\./README\.adoc#xref:index.adoc#g' \
    -e 's#link:([^][:space:]/:]+)\.md\[#xref:\1.adoc[#g' \
    -e "s#link:\\.\\./([^][:space:]:]+)\\[#link:${blob}/\\1[#g" \
    -e "s#link:([^][:space:]:]+)\\[#link:${blob}/docs/\\1[#g" \
    "$doc" > "$module/pages/$(basename "$doc")"
done

for doc in docs/*.md; do
  name="$(basename "$doc" .md)"
  cp "$doc" "$module/partials/"
  printf 'include::partial$%s.md[]\n' "$name" > "$module/pages/$name.adoc"
done

# OpenSpec. Each Markdown file starts with a level-0 heading, so a change page includes its files one level down.
# Markdown has no attributes, so a {name} in it (the tile URL template {z}/{x}/{y}) is left as it is.
mkdir -p "$module/partials/openspec" "$module/pages/openspec"
specs=()
for spec in openspec/specs/*/spec.md; do
  [ -e "$spec" ] || continue
  name="$(basename "$(dirname "$spec")")"
  specs+=("$name")
  cp "$spec" "$module/partials/openspec/spec-$name.md"
  printf ':attribute-missing: skip\ninclude::partial$openspec/spec-%s.md[]\n' "$name" > "$module/pages/openspec/spec-$name.adoc"
done
# Active changes first, then the archived ones, newest first.
changes=()
for dir in openspec/changes/*/ $(ls -dr openspec/changes/archive/*/ 2>/dev/null); do
  name="$(basename "$dir")"
  [ "$name" != archive ] || continue
  changes+=("$name")
  state=active
  [[ "$dir" != openspec/changes/archive/* ]] || state="archived"
  {
    printf '= Change: %s\n:attribute-missing: skip\n\n' "$name"
    printf '_%s change_, `%s`\n\n' "${state^}" "${dir%/}"
    for file in proposal design tasks; do
      if [ -f "$dir$file.md" ]; then
        cp "$dir$file.md" "$module/partials/openspec/$name-$file.md"
        printf 'include::partial$openspec/%s-%s.md[leveloffset=+1]\n\n' "$name" "$file"
      fi
    done
  } > "$module/pages/openspec/change-$name.adoc"
done
# All design decisions, in number order, each with the change that records it.
shopt -s nullglob
{
  printf '= Design decisions\n\n'
  printf 'Each decision is recorded in the design of the OpenSpec change that made it, as `+### Dnn: <topic>+`.\n\n'
  designs=(openspec/changes/*/design.md openspec/changes/archive/*/design.md)
  grep -H '^### D[0-9]\+:' "${designs[@]}" \
    | sed -E 's#^openspec/changes/(archive/)?([^/]+)/design\.md:\#\#\# D([0-9]+): (.*)$#\3\t\2\t\4#' \
    | sort -n \
    | while IFS=$'\t' read -r number change topic; do
        printf '* *D%s* – %s (xref:openspec/change-%s.adoc[%s])\n' "$number" "$topic" "$change" "$change"
      done
} > "$module/pages/openspec/decisions.adoc"

# The navigation: the start page, then the current state, the design documents and the rest, then OpenSpec. A page
# that is not listed here is still added at the end, so a new document is never left out.
order=(index STATUS ARCHITECTURE DESIGN CHANGELOG SECURITY DESIGN_HANDOVER)
{
  for name in "${order[@]}"; do
    echo "* xref:$name.adoc[]"
  done
  for page in "$module"/pages/*.adoc; do
    name="$(basename "$page" .adoc)"
    if [[ " ${order[*]} " != *" $name "* ]]; then
      echo "* xref:$name.adoc[]"
    fi
  done
  echo "* xref:openspec/decisions.adoc[]"
  echo "* Specifications"
  for name in "${specs[@]}"; do
    echo "** xref:openspec/spec-$name.adoc[$name]"
  done
  echo "* Changes"
  for name in "${changes[@]}"; do
    echo "** xref:openspec/change-$name.adoc[$name]"
  done
} > "$module/nav.adoc"

"$antora" --fetch --log-failure-level=warn "$pages/antora-playbook.yml"
echo "Documentation site written to build/site/"
