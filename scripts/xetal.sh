#!/usr/bin/env bash
# Get xetal (../X_eTaL/docs/vendoring.md): clone X_eTaL into work/xetal
# (gitignored), check out the known-good commit in XETAL_COMMIT, build
# the release binary, and symlink bin/xetal to it. Safe to run again:
# with nothing to do it only confirms the build. Progress goes to
# stderr; the last line (stdout) is the binary's Commit line.
#   scripts/xetal.sh
#   XETAL_SOURCE=../X_eTaL scripts/xetal.sh   # clone from a local checkout
set -euo pipefail
root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
commit="$(tr -d '[:space:]' < "$root/XETAL_COMMIT")"
source="${XETAL_SOURCE:-https://github.com/softwarewrighter/X_eTaL.git}"
clone="$root/work/xetal"

# Already built at the pinned commit: nothing to do.
if [ -x "$root/bin/xetal" ] && [ -z "$(git -C "$clone" status --porcelain --untracked-files=no 2>/dev/null)" ] \
   && [ "$(git -C "$clone" rev-parse HEAD 2>/dev/null)" = "$commit" ] \
   && "$root/bin/xetal" --version | grep -q "Commit: ${commit:0:8}"; then
    "$root/bin/xetal" --version | grep Commit
    exit 0
fi

if [ ! -d "$clone/.git" ]; then
    mkdir -p "$root/work"
    git clone --quiet "$source" "$clone"
fi
if ! git -C "$clone" cat-file -e "$commit^{commit}" 2>/dev/null; then
    git -C "$clone" fetch --quiet origin
fi
# A commit the source holds only on a remote-tracking ref (a local
# ../X_eTaL whose main is behind its origin) is not fetched by name of
# a branch: ask for it by its hash.
if ! git -C "$clone" cat-file -e "$commit^{commit}" 2>/dev/null; then
    git -C "$clone" fetch --quiet origin "$commit"
fi
git -C "$clone" checkout --quiet --detach "$commit"

# This repo's .cargo/config.toml would send the build to ./target:
# keep the clone's binary in the clone's own target/.
(cd "$clone/components/cli" && CARGO_TARGET_DIR="$clone/target" cargo build --quiet --release -p xetal-cli >&2)

mkdir -p "$root/bin"
ln -sfn "../work/xetal/target/release/xetal" "$root/bin/xetal"
"$root/bin/xetal" --version | grep Commit
