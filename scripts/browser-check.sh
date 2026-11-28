#!/usr/bin/env bash
# Load every library demo's page (or the named ones, Library/demo) in
# headless Chrome with ?run, served as GitHub Pages serves pages/ (or,
# with XETAL_PAGES_URL, from the live site), so its WebAssembly runs
# the demo's X_eTaL; each page must show the first line its reg-rs
# baseline recorded (text only a successful run produces) and no
# X_eTaL error. A private Chrome profile per page; only this script's
# own server and Chrome are stopped.
#   scripts/browser-check.sh [Library/demo...]
#   XETAL_PAGES_URL=https://softwarewrighter.github.io/X_eTaL-data-structures scripts/browser-check.sh
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
chrome="${CHROME:-/Applications/Google Chrome.app/Contents/MacOS/Google Chrome}"
[ -x "$chrome" ] || { echo "browser-check: no Chrome at $chrome (set CHROME)" >&2; exit 1; }
live="${XETAL_PAGES_URL:-}"
[ -n "$live" ] || [ -f "$root/pages/index.html" ] || { echo "browser-check: no pages/ (just pages)" >&2; exit 1; }
pages=("$@")
if [ ${#pages[@]} -eq 0 ]; then
  for d in "$root"/libs/*/demos/*.xtl; do
    lib="$(basename "$(dirname "$(dirname "$d")")")"; pages+=("$lib/$(basename "$d" .xtl)")
  done
fi
tmp="$(mktemp -d)"
server=""
cleanup() { [ -z "$server" ] || { kill "$server" 2>/dev/null || true; wait "$server" 2>/dev/null || true; }; rm -rf "$tmp"; }
trap cleanup EXIT
if [ -n "$live" ]; then
  base="${live%/}/"
else
  port="$(uv run python3 -c 'import socket; s=socket.socket(); s.bind(("127.0.0.1", 0)); print(s.getsockname()[1])')"
  mkdir -p "$tmp/site"; ln -s "$root/pages" "$tmp/site/X_eTaL-data-structures"
  uv run python3 -m http.server "$port" --bind 127.0.0.1 --directory "$tmp/site" >/dev/null 2>&1 &
  server=$!
  for _ in $(seq 1 50); do curl -s -o /dev/null "http://127.0.0.1:$port/" && break; sleep 0.1; done
  base="http://127.0.0.1:$port/X_eTaL-data-structures/"
fi
fail=0
for p in "${pages[@]}"; do
  lib="${p%%/*}"; demo="${p#*/}"
  want="$(grep -v '^drawn ' "$root/libs/$lib/tests/demo-$demo.out" | grep -m1 -v '^[[:space:]]*$' || true)"
  want="$(printf '%s' "$want" | sed -e 's/&/\&amp;/g' -e 's/</\&lt;/g' -e 's/>/\&gt;/g')"
  rm -rf "$tmp/profile" "$tmp/dom"
  "$chrome" --headless=new --disable-gpu --no-first-run --no-default-browser-check \
    --user-data-dir="$tmp/profile" --virtual-time-budget=8000 --dump-dom \
    "${base}?run#$lib/$demo" >"$tmp/dom" 2>/dev/null || true
  out="$(tr '\n' '\001' < "$tmp/dom" | grep -o '<pre class="out">[^<]*' | tr '\001' '\n' || true)"
  if grep -q 'class="err"' "$tmp/dom"; then
    echo "FAIL: $p: the page shows an X_eTaL error"; fail=1
  elif [ -n "$want" ] && printf '%s' "$out" | grep -qF -- "$want"; then
    echo "ok: browser $p"
  else
    echo "FAIL: $p: no output line '$want' (X_eTaL did not run?)"; fail=1
  fi
done
[ "$fail" = 0 ] && echo "browser-check: ok (${#pages[@]} pages at $base)"
exit "$fail"
