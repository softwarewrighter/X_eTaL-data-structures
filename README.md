# X_eTaL data structures

<img src="images/modern-xetal-logo.jpg" alt="X_eTaL" width="130">

<p align="center">
  <b><a href="https://softwarewrighter.github.io/X_eTaL-data-structures/">The live demo</a></b>
  -- every library's demos, editable and runnable in your browser (WebAssembly)
</p>

Data structures written in
[X_eTaL](https://github.com/softwarewrighter/X_eTaL), the eXperimental
Extensible Typed Array Language: stacks, queues, linked lists, heaps,
trees, tries, graphs and range structures as reusable, tested X_eTaL
libraries, each with a reference page and demos, and a
[live demo](https://softwarewrighter.github.io/X_eTaL-data-structures/)
that runs them in your browser (WebAssembly).

## Start here

**X_eTaL** is an APL-family array language with inferred static types,
immutable values and plain ASCII source drawn as readable typography
(`'+ r_/ v` is a sum). That changes what a data structure is:

- Values never change, so every operation returns a new structure and
  every structure is persistent: undo is keeping the old value.
- There are no pointers, so links are indices: a linked list is a
  vector of values and a vector of next positions, 0 meaning none.
- Arrays are the unit of work, so many structures become whole-array
  expressions: a set is a membership mask, a graph a matrix, a queue
  circular indexing.
- Types are inferred and rank-erased, so one stack works for numbers,
  characters, or rows of a matrix, without generics.

Each library says which ideas carry over unchanged, which change shape
in an array language, and which do not fit yet (and what X_eTaL would
need: [`docs/xetal-asks.md`](docs/xetal-asks.md)). The approach borrows
from three places, for ideas only: the topics of a DSA course, the
abstraction barriers and multiple representations of *Structure and
Interpretation of Computer Programs*, and APL's whole-array thinking.

**The ecosystem**, one question per repository:

| Repository | What it holds | Live |
| ---------- | ------------- | ---- |
| [X_eTaL](https://github.com/softwarewrighter/X_eTaL) | the language: interpreter, REPL, editor, notebook, browser playground | [playground](https://softwarewrighter.github.io/X_eTaL/) |
| [X_eTaL-data-structures](https://github.com/softwarewrighter/X_eTaL-data-structures) (here) | data structures as tested libraries | [data structures](https://softwarewrighter.github.io/X_eTaL-data-structures/) |
| [X_eTaL-algorithms](https://github.com/softwarewrighter/X_eTaL-algorithms) | algorithms (searching, sorting, graphs, dynamic programming), built on these libraries | coming soon |
| [X_eTaL-libraries](https://github.com/softwarewrighter/X_eTaL-libraries) | reusable `.xtl` libraries and `.xtlm` macro libraries | [libraries](https://softwarewrighter.github.io/X_eTaL-libraries/) |
| [X_eTaL-demos](https://github.com/softwarewrighter/X_eTaL-demos) | visual array and scientific programs | [catalog](https://softwarewrighter.github.io/X_eTaL-demos/) |
| [X_eTaL-games](https://github.com/softwarewrighter/X_eTaL-games) | interactive games and puzzles | [games](https://softwarewrighter.github.io/X_eTaL-games/) |
| [X_eTaL-ML](https://github.com/softwarewrighter/X_eTaL-ML) | machine learning in X_eTaL | [catalog](https://softwarewrighter.github.io/X_eTaL-ML/) |

## Libraries

| Library | Alias | What | Status |
| ------- | ----- | ---- | ------ |
| [Stack](libs/Stack/README.md) | `st:` | a persistent stack (any element type, or rows) and a min-stack; demos: balanced brackets, an undo history | live |
| [Queue](libs/Queue/README.md) | `qu:` | a persistent FIFO queue as two stacks; demo: round-robin scheduling | live |
| [Deque](libs/Deque/README.md) | `dq:` | a persistent double-ended queue as two stacks; demo: sliding-window maximum, by deque and as one array expression | live |
| [Ring](libs/Ring/README.md) | `rg:` | a fixed-capacity circular buffer in one array; demo: a moving mean of the last readings | live |
| [IndexedList](libs/IndexedList/README.md) | `il:` | singly linked lists as index arrays with a free list, SICP's `c_ons`, `c_ar`, `c_dr`; list order by pointer jumping; demos: a least-recently-used order, a line edited one character a cell | live |
| [Heap](libs/Heap/README.md) | `pq:` | a binary min-heap priority queue, ties in insertion order; demos: top-k of a stream, merging sorted runs | live |
| [UnionFind](libs/UnionFind/README.md) | `uf:` | disjoint sets: union by rank and path compression, and all edges at once by pointer jumping; demos: connected regions of an image, Kruskal's spanning tree | live |
| [GraphCSR](libs/GraphCSR/README.md) | `gr:` | directed graphs in compressed sparse row form from edge lists, with weights, reverse and the adjacency matrix; demos: degrees by a scan, a road map searched breadth first | live |
| [Rational](libs/Rational/README.md) | `ra:` | exact rational numbers in lowest terms, one number or a whole batch at once, SICP's abstraction barrier; demos: Egyptian fractions, continued fractions | live |
| [Interval](libs/Interval/README.md) | `iv:` | interval arithmetic on Float bounds, one interval or a whole batch at once; demo: resistors in parallel, where equal formulas give different intervals | live |
| [Prefix](libs/Prefix/README.md) | `px:` | prefix sums and difference arrays: range sums by one subtraction, a batch of range updates in one pass, searching a running total; demos: a hotel's bookings, weighted choice | live |

Next: Fenwick and segment trees, bit sets and Bloom filters. The
full catalog, with what is planned, is in [`docs/plan.md`](docs/plan.md).

Libraries here build on
[X_eTaL-libraries](https://github.com/softwarewrighter/X_eTaL-libraries)
(Numbers, Check, Sets, Graphs and others) rather than repeating them.

The companion repository
[X_eTaL-algorithms](https://github.com/softwarewrighter/X_eTaL-algorithms)
takes the algorithms and uses these libraries (queues for breadth-first
search, a heap for Dijkstra, union-find for Kruskal) through their
exported functions, pinned to a commit of this repository; this
repository never depends on it. What it needs from here, and where
each need stands, is
[`docs/X_eTaL-algorithms-asks.md`](docs/X_eTaL-algorithms-asks.md).

## Build

Prerequisites:

- [Rust](https://rustup.rs) (stable) and
  [`just`](https://github.com/casey/just) (`brew install just`)
- [`uv`](https://docs.astral.sh/uv/) for the helper scripts
- for the tests: `reg-rs` (the regression-test CLI); for the gate,
  also `sw-markdown-checker` and Google Chrome (the browser check)
- for the live site: `rustup target add wasm32-unknown-unknown` and
  [trunk](https://trunkrs.dev) (`brew install trunk`)

```bash
just                                  # list the tasks
just xetal                            # build the pinned X_eTaL interpreter
just eval "'+ r_/_2 2 3 r_eshape r_ange 6"    # try it: row sums, 6 15
just libs                             # the libraries and their aliases
just test                             # every library's tests
just gate                             # the pre-commit gate
```

The libraries run a known-good X_eTaL commit, pinned in
`XETAL_COMMIT`, and a known-good X_eTaL-libraries commit, pinned in
`LIBRARIES_COMMIT`, so they do not change under you as those develop.
`just xetal` clones X_eTaL into `work/xetal/` (gitignored), checks the
commit out, builds the CLI and links it as `bin/xetal`; `just
libraries` does the same for X_eTaL-libraries in `work/libraries/`.
The first build takes a few minutes; `XETAL_SOURCE=../X_eTaL just
xetal` clones from a sibling checkout instead of GitHub.

## Using a library

```bash
export XETAL_PATH="$(just path)"      # every library's src/, ours first
```

```
"st:" u_se< "Stack"
s := 3 st:p_ush 2 st:p_ush st:f_rom 1
```

Each library is a directory, `libs/<Name>/`:

| Path | What it is |
| ---- | ---------- |
| `src/<Name>.xtl` | the library |
| `docs/README.md` | its reference: every function, its type, examples, measured costs, provenance |
| `demos/` | programs that use it |
| `tests/` | reg-rs baselines: test programs, the pinned export types, the demos |

```bash
just run NAME [PROG]                  # a library's test programs
just demo NAME [PROG]                 # its demos
just types NAME                       # its exports and their types
just test-lib NAME                    # its baselines
just new-lib Name al: "what it is"    # start a library from templates/Library
just bless NAME                       # accept new output as its baselines (review the diff)
```

## The live site

```bash
just serve            # the site at http://127.0.0.1:8491/, rebuilt on change
just pages            # build the whole site into pages/
just browser-check    # every demo page run in headless Chrome
just publish          # publish pages/ (the gh-pages branch)
just check-live       # the published pages, in headless Chrome
just serve-pages      # preview pages/ at http://127.0.0.1:8491/X_eTaL-data-structures/
```

The site (`site/`, a Yew app adapted from X_eTaL-libraries') runs the
real thing: the pinned X_eTaL engine (its `xetal-play` crate, the same
parser, type checker and evaluator as the `xetal` CLI) compiled to
WebAssembly, with every library here and every X_eTaL-libraries
library they import built in, so a demo's `u_se<` works in the
browser. Each library has its demos (editable and runnable), its
reference page, its source and its types. Adding `?run` to an address
runs the demo it names on load:
`https://softwarewrighter.github.io/X_eTaL-data-structures/?run#Stack/brackets`.
`pages/` is never tracked on `main`: `just publish` makes it the only
commit of the `gh-pages` branch, which GitHub Pages serves;
`pages/doc/` is the cross-reference (`xetal doc`) of every library and
demo.

## Documentation

- [`docs/plan.md`](docs/plan.md) -- architecture decisions, the
  catalog, the roadmap
- [`docs/xetal-asks.md`](docs/xetal-asks.md) -- features and fixes the
  data structures need from X_eTaL
- [`docs/xetal-libraries-asks.md`](docs/xetal-libraries-asks.md) --
  what they need from X_eTaL-libraries
- [`docs/X_eTaL-algorithms-asks.md`](docs/X_eTaL-algorithms-asks.md) --
  what [X_eTaL-algorithms](https://github.com/softwarewrighter/X_eTaL-algorithms),
  which builds on these libraries, needs from them
- `docs/research.pdf` -- the archival design conversation behind the
  plan
- `docs/research2.pdf` -- "Keeping X_eTaL Simple", archival: why
  every structure here is built from scalars, arrays and tuples
- [`CHANGES.md`](CHANGES.md) -- every commit, by day
- [`CLAUDE.md`](CLAUDE.md) (also `AGENTS.md`) -- the agent workflow
  (agentrail sagas) and rules

## Development

Development is tracked with agentrail sagas, as in X_eTaL:
`agentrail status` shows the current step, `agentrail next` its
instructions. Every step ends with the gate passing, docs updated, a
commit to `main` and a push.

## Related Projects

- [X_eTaL](https://github.com/softwarewrighter/X_eTaL) -- the language
  ([try it live](https://softwarewrighter.github.io/X_eTaL/))
- [X_eTaL-algorithms](https://github.com/softwarewrighter/X_eTaL-algorithms)
  -- the companion repository: algorithms built on these data
  structures
- [X_eTaL-libraries](https://github.com/softwarewrighter/X_eTaL-libraries)
  -- the general libraries these build on
  ([live](https://softwarewrighter.github.io/X_eTaL-libraries/))

## Links

- Blog: [Software Wrighter Lab](https://software-wrighter-lab.github.io/)
- Discord: [Join the community](https://discord.com/invite/Ctzk5uHggZ)
- YouTube: [Software Wrighter](https://www.youtube.com/@SoftwareWrighter)

## Copyright

Copyright (c) 2026 Michael A Wright

## License

MIT. See [`LICENSE`](LICENSE) and [`COPYRIGHT`](COPYRIGHT).
