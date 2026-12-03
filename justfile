# X_eTaL-data-structures tasks. Recipes call scripts/*.sh, which hold
# the logic and work without just too. `just` alone lists the recipes.

set positional-arguments

# List the recipes
default:
    @just --list

# Get and build xetal at the known-good commit (XETAL_COMMIT): work/xetal, bin/xetal
xetal:
    scripts/xetal.sh

# Move XETAL_COMMIT to a committed ref of ../X_eTaL (default HEAD) and build it; then gate and commit on its own
bump ref="HEAD":
    scripts/bump-xetal.sh "$1"

# Get X_eTaL-libraries at LIBRARIES_COMMIT into work/libraries; prints its XETAL_PATH part
libraries:
    scripts/libraries.sh

# Pin a committed ref of ../X_eTaL-libraries (default HEAD) in LIBRARIES_COMMIT; commit it on its own
libraries-pin ref="HEAD":
    scripts/libraries-pin.sh "$1"

# The known-good X_eTaL: XETAL_COMMIT and the binary's version
xetal-version: xetal
    @cat XETAL_COMMIT
    @bin/xetal --version | grep Commit

# Evaluate an expression, every library (ours, then X_eTaL-libraries') on XETAL_PATH: just eval "'+ r_/ 1 2 3"
eval expr:
    @scripts/xt eval --ascii -e "$1"

# Check the known-good X_eTaL: the CLI builds, answers and imports a standard library
check-xetal:
    scripts/check-xetal.sh

# The libraries: name, recommended alias, what it is
libs:
    @scripts/libs.py table | column -t -s "$(printf '\t')"

# The directories to put on XETAL_PATH: export XETAL_PATH="$(just path)"
path:
    @scripts/libs.py path

# Start a library from templates/Library: just new-lib Stack st: "a stack"
new-lib name alias summary:
    scripts/new-lib.sh "$1" "$2" "$3"

# Run a library's test programs (or one): just run Stack basics
run name prog="":
    @scripts/run-lib.sh "$1" ${2:+"$2"}

# Run a library's demos (or one): just demo Stack brackets
demo name prog="":
    @scripts/run-lib.sh --demos "$1" ${2:+"$2"}

# A demo as a notebook, each statement then its output: just show Stack brackets
show name prog="":
    @scripts/run-lib.sh --echo --demos "$1" ${2:+"$2"}

# The exported names and their types: just types Stack
types name:
    @scripts/xt type "libs/$1/src/$1.xtl"

# Test every library with reg-rs: pinned types, test programs, demos
test:
    scripts/test-libs.sh

# Test one library: just test-lib Stack
test-lib name:
    scripts/test-libs.sh "$1"

# Create missing baselines and accept new output for one library (review the diff!)
bless name:
    XETAL_BLESS=1 scripts/test-libs.sh "$1"

# Build the live site into pages/ (not tracked; the gate builds it too)
pages:
    scripts/build-pages.sh

# Build only the cross-reference site (xetal doc) into pages/doc
doc:
    scripts/doc-site.sh

# Publish pages/ as the gh-pages branch's only commit (the live site); needs a clean work tree
publish:
    scripts/publish-pages.sh

# Serve the live site, rebuilt on change: http://127.0.0.1:8491/ (8491 is this repo's port)
serve port="8491": xetal libraries
    cd site && trunk serve --port {{port}} --address 127.0.0.1

# Serve the built pages/ as GitHub Pages will: http://127.0.0.1:8491/X_eTaL-data-structures/
serve-pages port="8491":
    scripts/serve-pages.sh "$1"

# Run every demo's built page in headless Chrome (?run): it must show its recorded output
browser-check *pages:
    scripts/browser-check.sh "$@"

# The same against the published site (after just publish; GitHub Pages takes a minute)
check-live *pages:
    XETAL_PAGES_URL=https://softwarewrighter.github.io/X_eTaL-data-structures scripts/browser-check.sh "$@"

# American spellings only: every tracked file we own, British forms flagged
spelling:
    @scripts/check-spelling.py

# The full pre-commit gate
gate:
    scripts/gate.sh

# Show the agentrail saga state and the current step
status:
    agentrail status

# Open the plan
plan:
    @cat docs/plan.md

# The never-deferred checks: no build warning and clippy -D warnings, every Cargo workspace or those under the directories named (docs/toolchain.md)
warnings *dirs:
    scripts/check-warnings.sh {{dirs}}

# After rustup update: move rust-toolchain.toml to the new stable (or VERSION) and run the warning check
toolchain-bump *version:
    scripts/toolchain-bump.sh {{version}}
