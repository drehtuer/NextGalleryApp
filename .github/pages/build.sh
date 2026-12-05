#!/usr/bin/env bash
# Builds the documentation site (D58) from README.adoc and docs/*.adoc into build/site/.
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

# The navigation: the start page, then the current state, the design documents, the plan and the rest. A page that is
# not listed here is still added at the end, so a new document is never left out.
order=(index STATUS ARCHITECTURE DESIGN DESIGN_DECISIONS TODO CHANGELOG SECURITY DESIGN_HANDOVER)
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
} > "$module/nav.adoc"

"$antora" --fetch --log-failure-level=warn "$pages/antora-playbook.yml"
echo "Documentation site written to build/site/"
