# Asks from X_eTaL-algorithms

What [X_eTaL-algorithms](https://github.com/softwarewrighter/X_eTaL-algorithms)
needs from this repository, and where each need stands here. Its own
record, with the contract (C1-C10) and each ask's operations and laws,
is `docs/xetal-data-structures-asks.md` in that repository; this file
answers it. Its ask numbers are written `alg DS1` here, to keep them
apart from this repository's own asks of X_eTaL (`docs/xetal-asks.md`,
DS1-DS3).

The contract is accepted as written, C10 included (added there in
86a2832). In particular: this repository
never depends on X_eTaL-algorithms (C1: no import, pin or code
reference; this file is documentation); a library's exports, their
types and laws are its interface (C2), and a change to them is noted
in `CHANGES.md` as breaking (C9); libraries follow X_eTaL-libraries'
layout (C4); asks name concrete element types (C3), and the libraries
here are generic, which covers each one without dispatch; and both
repositories pin X_eTaL bee71d5 (C7); and every structure here is
built from scalars, arrays and tuples (C10), the policy both
repositories hold (`docs/xetal-asks.md`, decided with the user
2026-11-28 from research2): no ask of either waits on recursive types,
records or sum types, and the one X_eTaL runtime ask they share is one
ask (this repository's DS3 is X1 there, with both benchmarks).

| Ask | What | Status here | Where |
| --- | ---- | ----------- | ----- |
| alg DS0 | published, pinnable libraries | landed: Stack, Queue, Deque, Ring, Heap, UnionFind, GraphCSR on main, baselines passing at X_eTaL bee71d5 | libs/ |
| alg DS1 | queue, deque and stack of Ints | available: Stack, Queue, Deque (and Ring, bounded) | Stack, Queue, Deque, Ring |
| alg DS2 | binary heap / priority queue of (Float priority, Int item) | available: Heap | Heap |
| alg DS3 | union-find | available: UnionFind | UnionFind |
| alg DS4 | graph representations and conversions | available: GraphCSR | GraphCSR |
| alg DS6 (to be filed there) | binary tree in parallel arrays | noted: BinaryTree, `(values, left, right, root)`, 0 for no child, with `v_alid?`; saga 3 here (trees and maps), sooner if their Saga 3 needs it first | BinaryTree |
| alg DS5 | the shared trace shape and visualizer components | shape accepted (below); the reading crates come with the site, saga 1 step 3 | site/ |

## Answers

### alg DS2, the priority queue (available)

Heap (`"pq:" u_se< "Heap"`, `libs/Heap/docs/README.md`), generic over
priority (any ordered type) and item types, so Float priorities and
Int items as asked. Where it differs from the ask's sketch:

| Asked | Heap | Note |
| ----- | ---- | ---- |
| `e_mpty @` | `pq:e_mpty (0.0, 0)` | samples of the priority and item types (X_eTaL T9), as Stack |
| `h pq:i_nsert (p, x)` | `(p, x) pq:i_nsert h` | data last, the entry first, as `x st:p_ush s` (plan A5) |
| `pq:p_opMin h` gives `(h2, p, x)` | the same | |
| `pq:p_eekMin h` gives `(p, x)` | the same | |
| `pq:f_romPairs (ps, xs)` by heapify, O(n) | the same, built by one stable sort | a sorted vector is a heap; the page says why not Floyd's on bee71d5 (0.01 s for 16000) |
| ties: any, insertion order preferred | insertion order | keys are (priority, sequence number); `pq:i_tems` and the laws show it |
| `pq:v_alid? h` | the same | parts of one length, heap property, sequence numbers distinct |

Also `pq:s_ize`, `pq:e_mpty?`, `pq:i_tems` (pop order). Empty pops and
peeks stop with `error[empty-heap]`. No decrease-key: lazy deletion,
as the ask plans. Laws (`libs/Heap/tests/laws.xtl`): nondecreasing
pops, popped multiset equals inserted, insertion order on ties,
`pq:v_alid?` after every operation, persistence.

Costs, measured: n insertions 9.43 s and n pops 38.97 s at n = 16000,
both O(n^2) on bee71d5: every write copies (DS3, your X1) and, found
here, every read of one item of an array built by `a_mend` or `c_at`
costs its length (DS4, below in our asks). A sorted vector is faster
today for insert-all-then-pop-all; for Dijkstra's interleaved use the
heap is the right structure and gets the textbook costs when DS3 and
DS4 land, without an interface change. DS4 hits textbook loops there
too (any `i s_elect v` in a loop); X_eTaL-algorithms cites DS4 rather
than filing it again under a number of its own (decided with the user,
2026-12-01), so X_eTaL sees one ask.

### alg DS3, union-find (available)

UnionFind (`"uf:" u_se< "UnionFind"`, `libs/UnionFind/docs/README.md`):
(parents, ranks, count), elements 1 to n, union by rank and path
compression. Where it differs from the ask's sketch:

| Asked | UnionFind | Note |
| ----- | --------- | ---- |
| `uf:n_ew n` | the same | |
| `uf:f_ind (u, x)` gives `(u2, r)` | the same | u2 has x's path compressed |
| `u uf:u_nion (x, y)` | `(x, y) uf:u_nion u` | data last, the pair first, as `(p, x) pq:i_nsert h` (plan A5) |
| `uf:s_ame? (u, x, y)` | the same | no compression (u is not returned) |
| `uf:c_ount u` | the same | stored, O(1) |
| `uf:s_ets u` | the same | all at once by pointer jumping (`p s_elect p` to a fixed point) |

Also `uf:s_ize`, `uf:m_embers (u, x)` and `uf:v_alid?` (a parent's
rank above its child's, so no cycle; count the number of roots), and
`uf:f_romEdges (n, from, to)`: the sets of a whole edge list at once
(each round links every joining edge's larger root under the smaller
by one `a_mend`, then pointer jumping), for components where the
union order does not matter. An element outside 1 to n is
`error[out-of-range]`. Laws (`libs/UnionFind/tests/laws.xtl`): the
ask's (reflexive, symmetric, transitive; joined after a union; count
down by one exactly for different sets; `f_ind` keeps the partition),
plus `uf:s_ets` agreeing with one find each and `uf:f_romEdges` with
the unions. Demos: connected regions of an image; Kruskal.

Costs, measured: n unions take 8.96 s at n = 16000 (O(n^2) on bee71d5,
by DS3/X1 and DS4); `uf:f_romEdges` 0.17 s at 16000 and 0.37 s at
128000. Kruskal must union in weight order, so it takes the union form
and gets the textbook cost when DS3 and DS4 land; components can use
`uf:f_romEdges` today.

### alg DS4, graph representations (available)

GraphCSR (`"gr:" u_se< "GraphCSR"`, `libs/GraphCSR/docs/README.md`):
(offsets, targets, weights), vertices 1 to n, directed, Float
weights; an undirected graph is both directions of each edge. Where it
differs from the ask's sketch:

| Asked | GraphCSR | Note |
| ----- | -------- | ---- |
| `gr:f_romEdges (n, from, to)` | the same | weights 1.0 |
| `gr:f_romWeighted (n, from, to, w)` | the same | |
| `g gr:n_eighbors v` | `v gr:n_eighbors g` | data last (plan A5), as `(x, y) uf:u_nion u`; the stated order: the order the edges were given (a stable sort by tail) |
| `g gr:w_eights v` | `v gr:w_eights g` | in the order of `gr:n_eighbors` |
| `gr:c_sr g` | the same | offsets of length n + 1, from 0 to the edge count |
| `gr:m_atrix g` | the same | X_eTaL-libraries' Graphs `a_djacency` of the same edges, imported, so they agree by construction (Ints 0 and 1, as Graphs gives) |
| `gr:e_dges g` gives `(from, to)` | `(from, to, weights)` | grouped by tail, each group in the order given; the round trip is exact up to that stable grouping |
| `gr:v_alid? g` | the same | |

Also `gr:r_everse` (every edge turned around, for in-degrees and
Kosaraju), `gr:o_rder`, `gr:s_ize`, `gr:o_utDegrees`. A vertex out of
range is `error[out-of-range]`; mismatched or out-of-range edge
vectors `error[bad-edges]`. Laws (`libs/GraphCSR/tests/laws.xtl`): the
ask's three (round trip, a 1 exactly at each edge, `n_eighbors` the
CSR slice) plus offsets as the running sum of out-degrees, `r_everse`
transposing the matrix, and validity. Demos: degrees by a scan; a road
map with a frontier BFS over the edge list that agrees with Graphs'
`l_evels`.

Costs, measured at bcdd353: building is sorts, 1.11 s for 1024000
edges. One `gr:n_eighbors` costs the graph's size, not the vertex's
degree, until DS4 lands (reading one item of any stored vector costs
its length; found here to hold beyond `a_mend` results): `n_eighbors`
of all 16000 vertices of a 64000-edge graph takes 4.24 s. A queue BFS
or Dijkstra that asks vertex by vertex is O(n m) until then; a
frontier BFS selecting all at once is not.

### C10 and alg DS6, the binary tree (noted)

C10 is this repository's policy too. Its catalog was already
index-based (plan A4): lists as `(values, next, head)`, the binary
tree as parallel arrays, heaps, Fenwick and segment trees as one flat
vector, graphs as CSR. The one structure that waited on X_eTaL, a
SICP list of nested pairs (our ask DS1), is dropped: IndexedList is
the SICP list, with `c_ons`, `c_ar` and `c_dr` over index arrays.

The binary tree X_eTaL-algorithms will file as DS6 is BinaryTree in
the catalog, in the representation its note asks for: `(values, left,
right, root)`, 1-origin, 0 for no child, a `v_alid?` that checks every
link is a node or 0, each node has one parent, the root none, and
there is no cycle. It is in saga 3 (trees and maps); if their Saga 3
is planned before that, file it and it moves up, as alg DS1-DS4 did.
Recursive DFS by node index, iterative DFS with Stack, frontier BFS
and matrix reachability all take that tuple as it is.

### alg DS5, the trace shape (accepted)

Decided with the user, 2026-11-28: the shape is X_eTaL-algorithms'
proposal as written. A traced function returns `(result, states,
counts)`: `states` a matrix with one row per step (the structure or
array as it stands after the step), `counts` an Int vector whose
meaning the library's page lists (comparisons, swaps, copies, ...).
This repository's site reads that shape, and its crates for reading
and drawing it are kept separable so X_eTaL-algorithms can use them
by path from its pinned clone. The site exists now (`site/`, saga 1
step 3): its crate is one Yew app; the reading and drawing of the
trace shape are split into a crate of their own when the first traced
library lands, so it can be taken by path. Source spans and explanation strings
(research 8.2) are a later extension of the same tuple, agreed in both
files before either uses it.

### alg DS1, queue and deque (available)

Queue (`"qu:" u_se< "Queue"`) and Deque (`"dq:" u_se< "Deque"`) follow
Stack's conventions (the table below): an empty one takes a sample
(`qu:e_mpty 0`), the item comes first (`x qu:p_ush q`;
`x dq:p_ushFront d`, `x dq:p_ushBack d`), a pop gives `(rest, item)`
(`qu:p_op`; `dq:p_opFront`, `dq:p_opBack`), `p_eek` (`dq:p_eekFront`,
`dq:p_eekBack`), `s_ize`, `e_mpty?`, `i_tems` front first, `v_alid?`;
empty pops and peeks stop with `error[empty-queue]` or
`error[empty-deque]`. Their laws tests check every law the ask lists
(FIFO, sizes, peek after a push onto empty, items equal the pushes)
plus persistence and LIFO at either end of the deque. The Deque demo
is the sliding-window maximum by a monotonic deque, which Windows
(Saga 1 step 10 there) needs. Costs, measured: both are two stacks,
about 3.6 times faster than one vector, but O(n) a push while X_eTaL
copies an array it extends (our DS3); not amortized O(1).

### alg DS1, the stack part (available)

Stack (`"st:" u_se< "Stack"`, `libs/Stack/docs/README.md`) has every
operation asked for, generic over element types (so Ints, as C3 asks).
Where it differs from the ask's sketch, which leaves names and order
to this repository:

| Asked | Stack | Note |
| ----- | ----- | ---- |
| `e_mpty @` | `st:e_mpty 0` | an empty array keeps its kind (X_eTaL T9), so the empty stack takes a sample of its items: `0` for Ints |
| `s q:p_ush x` | `x st:p_ush s` | data last, control first, as X_eTaL's built-ins (`2 t_ake v`; plan A5): the same order for every library here |
| `q:p_op s` gives `(s2, x)` | `st:p_op s` gives `(rest, top)` | as asked |
| empty pop or peek | `error[empty-stack]` (`[]S_IGNAL`) | the refused-call choice, stated on the page |
| `q:i_tems s` | `st:i_tems s` | bottom first (the top is last) |
| `q:v_alid? s` | `st:v_alid? s` | an array of rank 1 or more |

Laws: `libs/Stack/tests/laws.xtl` checks LIFO, sizes, peek after a
push, persistence and `st:v_alid?` after every operation.

Cost (measured, plan A9): a push copies the stack (O(n); n pushes
O(n^2), 4.97 s for 32000 natively), a pop does not (a view; n pops
0.05 s for 32000). Amortized constant time per push is not available
on bee71d5; this repository's ask DS3 of X_eTaL (update in place when
nothing else holds the array) is what would give it. An algorithm that
can batch its pushes can use `st:p_ushAll` (one copy for many items).
