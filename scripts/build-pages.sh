#!/usr/bin/env bash
# Build the live demo into pages/ (not tracked; the gate builds it
# too). just publish makes it the gh-pages branch, which GitHub Pages
# serves. The site (site/, a Yew app) embeds every library at build
# time, with the X_eTaL-libraries they import; pages/doc/ is the cross-reference site (scripts/doc-site.sh,
# xetal doc); pages/INPUTS records what it was built from, so a stale
# build is not published.
#   scripts/build-pages.sh
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
base="/X_eTaL-data-structures/"
dist="$root/target/pages-dist"
"$root/scripts/libraries.sh" >/dev/null
"$root/scripts/libs.py" check
(cd "$root/site" && trunk build --release --public-url "$base" --dist "$dist")
mkdir -p "$root/pages"
rsync -a --delete --exclude .nojekyll --exclude INPUTS --exclude doc/ "$dist/" "$root/pages/"
touch "$root/pages/.nojekyll"
"$root/scripts/doc-site.sh"
"$root/scripts/pages-inputs.sh" > "$root/pages/INPUTS"
echo "pages/ built; just publish to publish it."
