#!/usr/bin/env bash
# The pre-commit gate: the known-good X_eTaL (scripts/check-xetal.sh),
# every library's reg-rs baselines (scripts/test-libs.sh: pinned types,
# test programs, demos), the live site (site/: its native tests, which
# run every demo through xetal-play as the browser does, its wasm32
# build, pages/ built fresh with pages/doc, and every demo page run in
# headless Chrome; XETAL_BROWSER=0 skips Chrome), American spellings,
# then ASCII-only markdown for the docs we own.
#   scripts/gate.sh
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
"$root/scripts/check-xetal.sh"
"$root/scripts/libraries.sh" >/dev/null
echo "ok: X_eTaL-libraries $(cut -c1-7 LIBRARIES_COMMIT)"
"$root/scripts/test-libs.sh"
# The live site: native tests (every demo through xetal-play as recorded), the wasm32 build checks.
(cd "$root/site" && cargo test -q >/dev/null 2>&1 && cargo check -q --target wasm32-unknown-unknown) \
  || { (cd "$root/site" && cargo test -q); echo "FAIL: site"; exit 1; }
echo "ok: site"
# The site built fresh into pages/ (not tracked; just publish publishes it).
"$root/scripts/build-pages.sh" >/dev/null 2>&1 || { "$root/scripts/build-pages.sh"; exit 1; }
[ -f "$root/pages/doc/index.html" ] || { echo "FAIL: pages/doc/index.html missing (scripts/doc-site.sh)" >&2; exit 1; }
echo "ok: pages (and pages/doc)"
if [ "${XETAL_BROWSER:-1}" != 0 ]; then
  "$root/scripts/browser-check.sh" | tail -1
fi
# American spellings only (and the checker checks itself first).
"$root/scripts/check-spelling.py" --self-test
"$root/scripts/check-spelling.py"
md=(README.md CHANGES.md docs/plan.md docs/xetal-asks.md docs/X_eTaL-algorithms-asks.md)
for f in libs/*/README.md libs/*/docs/*.md; do [ -e "$f" ] && md+=("$f"); done
for f in "${md[@]}"; do sw-markdown-checker -f "$f" >/dev/null || { sw-markdown-checker -f "$f"; exit 1; }; done
echo "ok: markdown (${#md[@]} files)"
echo "gate: ok"
