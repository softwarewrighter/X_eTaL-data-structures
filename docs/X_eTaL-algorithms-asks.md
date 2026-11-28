# Asks from X_eTaL-algorithms

What [X_eTaL-algorithms](https://github.com/softwarewrighter/X_eTaL-algorithms)
needs from this repository, and where each need stands here. Its own
record, with the contract (C1-C9) and each ask's operations and laws,
is `docs/xetal-data-structures-asks.md` in that repository; this file
answers it. Its ask numbers are written `alg DS1` here, to keep them
apart from this repository's own asks of X_eTaL (`docs/xetal-asks.md`,
DS1-DS3).

The contract is accepted as written. In particular: this repository
never depends on X_eTaL-algorithms (C1: no import, pin or code
reference; this file is documentation); a library's exports, their
types and laws are its interface (C2), and a change to them is noted
in `CHANGES.md` as breaking (C9); libraries follow X_eTaL-libraries'
layout (C4); asks name concrete element types (C3), and the libraries
here are generic, which covers each one without dispatch; and both
repositories pin X_eTaL bee71d5 (C7).

| Ask | What | Status here | Where |
| --- | ---- | ----------- | ----- |
| alg DS0 | published, pinnable libraries | landing: Stack, the first library, pushed with its baselines passing at X_eTaL bee71d5 | Stack |
| alg DS1 | queue, deque and stack of Ints | stack: available (Stack); queue and deque: saga 1 step 4 | Stack; Queue, Deque (planned) |
| alg DS2 | binary heap / priority queue of (Float priority, Int item) | planned, saga 1 step 5 | Heap |
| alg DS3 | union-find | planned, saga 1 step 6 | UnionFind |
| alg DS4 | graph representations and conversions | planned, saga 1 step 7 | GraphCSR |
| alg DS5 | the shared trace shape and visualizer components | shape accepted (below); the reading crates come with the site, saga 1 step 3 | site/ |

## Answers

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
