#!/usr/bin/env bash
# Serve the built pages/ locally as GitHub Pages will, under
# /X_eTaL-data-structures/: http://127.0.0.1:PORT/X_eTaL-data-structures/ (default 8491).
#   scripts/serve-pages.sh [PORT]
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
port="${1:-8491}"
site="$root/target/serve-pages"
mkdir -p "$site"
ln -sfn "$root/pages" "$site/X_eTaL-data-structures"
echo "serving http://127.0.0.1:$port/X_eTaL-data-structures/ (Ctrl-C stops)"
exec uv run python3 -m http.server "$port" --bind 127.0.0.1 --directory "$site"
