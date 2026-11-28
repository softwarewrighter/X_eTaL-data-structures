#!/usr/bin/env bash
# The pre-commit gate: the known-good X_eTaL (scripts/check-xetal.sh),
# every library's reg-rs baselines (scripts/test-libs.sh: pinned types,
# test programs, demos), American spellings, then ASCII-only markdown
# for the docs we own.
#   scripts/gate.sh
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$root"
"$root/scripts/check-xetal.sh"
"$root/scripts/libraries.sh" >/dev/null
echo "ok: X_eTaL-libraries $(cut -c1-7 LIBRARIES_COMMIT)"
"$root/scripts/test-libs.sh"
# American spellings only (and the checker checks itself first).
"$root/scripts/check-spelling.py" --self-test
"$root/scripts/check-spelling.py"
md=(README.md CHANGES.md docs/plan.md docs/xetal-asks.md docs/X_eTaL-algorithms-asks.md)
for f in libs/*/README.md libs/*/docs/*.md; do [ -e "$f" ] && md+=("$f"); done
for f in "${md[@]}"; do sw-markdown-checker -f "$f" >/dev/null || { sw-markdown-checker -f "$f"; exit 1; }; done
echo "ok: markdown (${#md[@]} files)"
echo "gate: ok"
