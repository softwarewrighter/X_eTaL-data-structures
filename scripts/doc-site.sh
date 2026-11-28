#!/usr/bin/env bash
# Build the cross-reference site (xetal doc --out) into pages/doc: every
# library and macro library in libs/, and every demo, so each name shows
# whose it is (l: a library's export, h: a helper, u: a demo's own) and
# every call links to its definition, across files (X_eTaL-libraries'
# libraries a demo imports are found on XETAL_PATH by scripts/xt). Run
# by scripts/build-pages.sh (just pages) and by `just doc`.
#   scripts/doc-site.sh             # into pages/doc
#   XETAL_DOC_OUT=DIR scripts/doc-site.sh
set -euo pipefail
shopt -s nullglob
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
out="${XETAL_DOC_OUT:-pages/doc}"
rm -rf "$out"
files=(libs/*/src/*.xtl libs/*/src/*.xtlm libs/*/demos/*.xtl)
scripts/xt doc --out "$out" "${files[@]}" > /dev/null
echo "doc: $(find "$out" -name '*.html' | wc -l | tr -d ' ') pages in $out"
