# Plan

How X_eTaL-data-structures is built: the architecture decisions, the
catalog of structures, and the saga roadmap. The research behind it is
`docs/research.pdf` (a design conversation, archival, NOT normative:
where it and this plan differ, this plan governs), with
`docs/research2.pdf` ("Keeping X_eTaL Simple", archival, the source of
A13).

## Purpose

Data structures implemented in X_eTaL, as reusable `.xtl` libraries
with tests, demos and reference pages, and a live demo on GitHub Pages
that runs them in the browser. The point is not to transcribe C++ or
Java structures but to show what each structure becomes in a typed,
immutable, array-first language: which ideas carry over (a heap is an
indexed vector in any language), which change (a linked list is index
arrays, or a native vector, or a function), and which take another
representation (SICP's list of nested pairs needs a recursive type,
which X_eTaL does not have and will not get: A13; the list keeps its
interface over index arrays).

Three references, each used for ideas only, never copied (A10):

- DSA Studio (dsa-studio-nine.vercel.app): breadth, the topics a DSA
  course covers. It is AGPL-3.0; nothing of it is copied.
- SICP (Abelson and Sussman): abstraction barriers, constructors and
  selectors, multiple representations, procedural data, persistence,
  streams.
- APL and array programming: whole-array formulations (a set as a
  membership mask, a graph as a matrix, a queue as circular indexing).

The sibling repository X_eTaL-algorithms takes the algorithms; this
repository takes the structures and the shared infrastructure
(research section 9.3). It depends on this one, never the reverse; its
asks (queues, a heap, union-find, graph representations, the trace
shape) and their status are `docs/X_eTaL-algorithms-asks.md`, and they
set saga 1's order.

## Architecture decisions

| # | Decision |
| - | -------- |
| A1 | X_eTaL is the implementation language. Each structure is a library, `libs/<Name>/`, laid out exactly as X_eTaL-libraries lays out its libraries: `src/<Name>.xtl` (and `.xtlm` where a macro earns its place), `tests/` (reg-rs baselines: `types.rgt` pins the exports' types, one baseline per test program, `demo-D.rgt` per demo), `docs/README.md` (the reference page), `demos/` and a short `README.md`. The scripts are X_eTaL-libraries' scripts, adapted. |
| A2 | X_eTaL is used only at the commit in `XETAL_COMMIT` (`../X_eTaL/docs/vendoring.md`): `just xetal` clones it into `work/xetal/` and links `bin/xetal`. X_eTaL-libraries is used only at `LIBRARIES_COMMIT`, cloned into `work/libraries/`. Both are moved only at a saga start or when an ask lands, in a commit of their own, with every baseline re-run. Pins at the start: X_eTaL bee71d5 (2026-11-27; newer than X_eTaL-libraries' 8c49bd8 because it has `a_mend`, functional amend, which heaps, rings, union-find and Fenwick trees need; the ten sibling libraries this repository imports were re-run at bee71d5, every baseline identical) and X_eTaL-libraries c7e812e. |
| A3 | Reuse before writing: `scripts/xt` puts this repository's `libs/*/src` on `XETAL_PATH` first, then X_eTaL-libraries'. What exists there is imported, not rewritten (Numbers' `l_cm`, Check's test reports, Sets' vector sets, Graphs' adjacency matrices, Bits). A library here never takes a sibling library's name (`scripts/libs.py check` fails on it), since it would shadow it. |
| A4 | Values are immutable (X_eTaL M1), so every operation returns a new structure and every structure is persistent by construction: undo is keeping the old value. A structure is one array when its parts share a type, and a tuple of arrays when they do not (X_eTaL's adt.md: a tuple is justified for one state of parts of different types). Links are indices, 1-origin, with 0 as the null link. |
| A5 | API conventions, X_eTaL's own: data last, control first (`x st:p_ush s`, like `2 t_ake v`); one or two arguments curried, three or more as a tuple (lang-choices 16); predicates end in `?`; a library exports `v_alid?`, its invariant as a Bool, so tests and demos can check it after every operation; a misuse (pop of an empty stack) stops with an error of the library's own, `[]S_IGNAL` with a code such as `empty-stack`. Generic where the language allows: rank-erased types make most operations work on any element type, and on rows (a stack of vectors is a matrix). |
| A6 | Testing: every library has types, test programs, demos and error cases as reg-rs baselines; laws (algebraic contracts such as `p_op p_ush x s` gives back `(s, x)`) are written as Check reports (`ch:t_est`), one line per law, so a broken law shows in the baseline as a FAIL line, which the test script refuses. Representation-independent contract tests run the same laws against each representation of an abstract type. Rust differential and property tests come with the Rust workspace (saga 4). |
| A7 | Macros only where a function or a guard cannot do the job (X_eTaL-libraries' rule): reading the source text of an argument, checking a notation at compile time, creating named definitions. Never because a library could have one. |
| A8 | The live site: a Yew/WASM app in `site/`, built from X_eTaL-libraries' site (the same engine, `xetal-play`, compiled to WebAssembly), every library's page, source, types and demos runnable and editable in the browser, with X_eTaL-libraries' sources built into its store so imports work. `?run` in an address runs the named demo on load. Checked three ways: the site's native tests run every demo through `xetal-play` against its baseline; the gate loads every demo page in headless Chrome (`scripts/browser-check.sh`); `just check-live` does the same on the published site. `just pages` builds `pages/` (never tracked on main); `just publish` makes it the only commit of the `gh-pages` branch. This repository's port is 8491. |
| A9 | Cost honesty: each library page states each operation's actual cost on the pinned runtime, not the textbook's. Whether `c_at` and `a_mend` copy their array (making an array-backed push O(n)) is measured, not assumed, before a page states a cost; a page says what was measured and what would change it. No claim of O(1), sharing, laziness or tail-call behavior that has not been measured. |
| A10 | Provenance: original implementations and text, written from the documented behavior of each structure; references cited on each page (DSA Studio for scope, SICP for ideas, textbooks by name). MIT, as every X_eTaL repository. |
| A11 | Needed X_eTaL runtime improvements (within A13) and X_eTaL bugs go in `docs/xetal-asks.md` (status, kind, libraries, why, repro, workaround). This repository never changes X_eTaL; a workaround is named in the ask and on the library's page. A structure that cannot be built waits (it is listed as deferred) and implementable ones go first. |
| A13 | X_eTaL stays scalars, homogeneous arrays and fixed-shape tuples, with functions and inferred static types (decided with the user 2026-11-28, `docs/research2.pdf`; X_eTaL-algorithms' contract C10). Every structure is built from those: linked structures as parallel arrays of values and index links in a tuple (A4), flat structures as one vector, graphs as CSR, edge lists or matrices, choices as Int codes, invariants by `v_alid?` and laws, names (where they help) by X_eTaL-libraries' Tags macros. Asks of X_eTaL (A11) are for runtime improvements and bug fixes only, never new kinds of data or types: no recursive types, records, sum types, nominal tags, native handles or dispatch (`docs/xetal-asks.md` lists each with what is used instead). |
| A12 | `CHANGES.md` gets a line for every commit, newest first, grouped by day, Pacific time, with a category, as in X_eTaL and X_eTaL-libraries. |

## Catalog

The research's fifteen modules plus SICP's additions, mapped to
libraries. Status: `planned`, `live` (library, tests, page), `deferred`
(waits on an ask), `sibling` (X_eTaL-libraries has it; imported).

| Module | Structures | Library | Status |
| ------ | ---------- | ------- | ------ |
| Abstractions | rational numbers (SICP 2.1.1) | Rational | live |
| Abstractions | intervals (SICP 2.1.4) | Interval | live |
| Stacks | array-backed, persistent, minimum stack | Stack | live |
| Queues | circular buffer (ring) | Ring | live |
| Queues | two-stack persistent queue, deque | Queue, Deque | live (alg DS1) |
| Lists | singly linked list as index arrays, free list; SICP's `c_ons`, `c_ar`, `c_dr` over it | IndexedList | live |
| Lists | procedural pairs (SICP 2.1.3) | in Abstractions lessons | planned |
| Heaps | binary heap priority queue (d-ary later) | Heap | live (alg DS2) |
| Disjoint sets | union-find, ranked, path compression | UnionFind | live (alg DS3) |
| Range | prefix sums, difference arrays | Prefix | live |
| Range | Fenwick tree | Fenwick | planned |
| Range | segment tree, lazy segment tree, sparse table | SegmentTree | planned |
| Bit structures | bit vector, bitset, Bloom filter | BitSet, Bloom | planned |
| Maps and sets | vector sets, membership masks | Sets | sibling |
| Maps and sets | linear map, hash map (open addressing) | HashMap | planned |
| Trees | binary tree, BST as parallel arrays `(values, left, right, root)` | BinaryTree | planned (alg DS6, to be filed) |
| Trees | AVL, red-black, B-tree | AVL, ... | planned |
| Tries | prefix trie as a transition matrix, radix tree | Trie | planned |
| Graphs | adjacency matrix | Graphs | sibling |
| Graphs | edge list, adjacency list, CSR | GraphCSR | live (alg DS4) |
| Matrices | COO and CSR sparse, banded | Sparse | planned |
| Advanced | LRU cache, skip list, zipper, persistent vector | several | planned |
| SICP | streams, environments, constraint networks | several | planned |

## Roadmap

Each saga is an agentrail saga (`agentrail status`); each step ends
with the gate, docs, a commit to main and a push.

- Saga 1, foundation (done 2026-12-02, archived): repository scaffold (pins, scripts,
  gate, docs; done); Stack (done; measured: every push copies, ask
  DS3); the live site on GitHub Pages (done; moved forward at
  the user's request, so every later library lands on a working page);
  then what X_eTaL-algorithms is blocked on, in its order: Queue, Deque
  and Ring (alg DS1; done: two stacks measured 3.6 times faster than
  one vector, all still O(n^2) by DS3), Heap (alg DS2; done: a read of one item
  measured O(n) too, ask DS4), UnionFind (alg DS3; done:
  n unions O(n^2) by DS3 and DS4, all edges at once by pointer jumping
  0.37 s for 128000), GraphCSR
  (alg DS4; done: built by sorts, 1024000 edges 1.11 s; DS4 found to
  hold for any stored vector); IndexedList (done: SICP's list over
  index arrays, every cell in use or free, list order by pointer
  jumping, 1024000 cells in 2.81 s; one-cell changes O(n) until DS3
  and DS4, a native vector 2 to 3 times faster today), Rational (done:
  batches by the same functions; lowest terms by a whole-array
  Euclid, 5 times faster than the item-by-item one for p_lus of
  1024000: privately at first, from Numbers' g_cd since XL1 landed,
  with a one-pair shortcut asked as XL2), Interval (done:
  bounds as Float arrays, a batch at the speed of a few whole-array
  operations, 8192000 products 5.43 s; the parallel-resistors demo).
- Saga 2, core structures (active, saga `core`, from 2026-12-04):
  the flat structures, each one vector or a few, whose whole-array
  forms suit X_eTaL best. Steps (the saga's numbering is one more: its
  step 1 was Rational's private gcd, done 2026-12-04):
  1. Prefix: prefix sums and difference arrays (range sums and range
     updates by scans), the baseline every range structure is
     measured against. Done 2026-12-05: running sums by doubling,
     since a Float scan is O(n^2) (ask DS5); 1024000 range sums
     1.66 s and range updates 4.72 s as batches; one update at a
     time O(n) each, which is what Fenwick improves on.
  2. Fenwick: a binary indexed tree over one vector (point update,
     prefix query), built in one pass; its one-item updates measured
     against DS3 and DS4, batch updates as one `a_mend`.
  3. SegmentTree: a flat segment tree (1-origin heap layout, as
     Heap) for range sums, minima and maxima, a sparse table for
     static minima (whole-array doubling), the lazy form if the
     measurements make it worth it.
  4. BitSet: sets of 1 to n as Int words (X_eTaL-libraries' Bits for
     the word operations), union, intersection, rank and select.
  5. Bloom: a Bloom filter over a BitSet with k hashes, its measured
     false-positive rate against the formula.
  Each answers what X_eTaL-algorithms asks when its range-query
  sagas file it; each page measures the batch form against one item
  at a time.
- Saga 3, trees and maps: BinaryTree, AVL, Trie, HashMap, LRU.
- Saga 4, Rust: a Cargo workspace with independent Rust reference
  implementations, differential and property tests (proptest) that
  drive the X_eTaL libraries through `xetal-play`, and benchmarks
  (native and WASM, instrumented and not, research section 7). After
  the trees and maps (decided 2026-12-01): reference implementations
  and property tests are worth more with more structures to compare.
- Saga 5, graphs and matrices: edge lists, CSR, sparse matrices.
- Saga 6, abstraction and representation (SICP): one list contract
  over several representations (native array, index arrays, and
  procedural pairs for the part whose types stay finite; A13), contract tests across them, a representation explorer
  on the site, macro notation where it earns its place, persistence
  and sharing measured, streams.
- Saga 7, tracing: a trace protocol, step and replay on the site
  (research section 8), once X_eTaL's debugger crates are assessed.
- Later: X_eTaL-algorithms as its own repository, consuming these
  libraries and the site's shell.

## Decided with the user

- 2026-11-28: X_eTaL-algorithms' asks (alg DS1-DS4: queues, heap,
  union-find, graph representations) go ahead of the SICP libraries
  (IndexedList, Rational, Interval). Yes.
- 2026-11-28: the shared trace shape (alg DS5) starts from
  X_eTaL-algorithms' proposal: a traced function returns `(result,
  states, counts)`, `states` a matrix with one row per step, `counts`
  an Int vector whose meaning the library's page lists. Yes; the site
  (saga 1 step 3) reads it.
- 2026-11-28: X_eTaL stays scalars, arrays and tuples (A13, from
  `docs/research2.pdf`): ask DS1 (recursive types) dropped, the
  ConsList entry folded into IndexedList, DS3 restated as a runtime
  optimization and joined with X_eTaL-algorithms' X1.
- 2026-12-01: trees and maps come before the Rust workspace (they
  are now saga 3, Rust saga 4), and saga 1 is finished first: its
  step 7, GraphCSR, answers X_eTaL-algorithms' alg DS4, which every
  graph algorithm of their saga 3 needs.
- 2026-12-01: ask DS4 (reading one item costs the whole array) is
  filed once, here; X_eTaL-algorithms cites it rather than filing it
  under a number of its own. DS3/X1 is one combined ask only because
  both repositories had filed it independently; a second filing of
  DS4 would be a duplicate for X_eTaL to merge.
- 2026-12-04: a whole-array gcd (was open question 2). Rational keeps
  a private whole-array Euclid for now, and adopting it in Numbers is
  asked of X_eTaL-libraries in the new `docs/xetal-libraries-asks.md`
  (XL1); Rational imports Numbers' `g_cd` again once it lands.
- 2026-12-13: XL1 landed in X_eTaL-libraries ce4d208 (it needs X_eTaL
  b43a534); both pinned, Rational imports Numbers' `g_cd` and keeps
  only a one-pair shortcut, asked as XL2 (one number at a time was
  2.3 times slower without it).

## Open questions for the user

1. Site before breadth: the site was moved into saga 1 (after the
   first library) so that a live page exists early. Keep it there?
