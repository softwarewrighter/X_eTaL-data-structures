# Heap

A binary min-heap priority queue: items with priorities, the item of
least priority taken first, ties taken in insertion order.

```
"pq:" u_se< "Heap"
```

Put each library's `src/` directory on `XETAL_PATH` (`just path`
prints them; see the [README](../../../README.md)); `pq:` is the
recommended alias.

## The idea

A heap is four parts: (priorities, items, sequence numbers, next
sequence number). The three vectors have one length and are laid out
as the textbook's implicit binary tree: position i has children 2i and
2i + 1 and parent `i d_iv 2`. An item's key is its priority, then its
sequence number (the order it came in), so no two keys tie and equal
priorities leave first in, first out, which makes traces repeatable.
Every parent's key is below its children's: the heap property,
checked by `pq:v_alid?`.

Everything is scalars, arrays and tuples: no node objects, no
pointers. An insertion appends the item and moves it up the path of
its ancestors (index arithmetic: `i`, `i d_iv 2`, ...); a removal
moves the last item to the root and down the path of smaller
children. Each path is found first, by reading, and then rewritten by
one `a_mend` per vector with every moved item at once.

Priorities may be of any ordered type and items of any type (the
types below are generic); X_eTaL-algorithms' use is Float priorities
and Int items. For a max-heap, negate the priorities.

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `pq:e_mpty (q, y)` | `(a, b) -> (a, b, Int, Int)` | an empty heap whose priorities are like q and items like y: `pq:e_mpty (0.0, 0)` |
| `pq:f_romPairs (ps, xs)` | `Ord a => (a, b) -> (a, b, Int, Int)` | the heap of items xs with priorities ps, ties in the order given |
| `(q, y) pq:i_nsert h` | `Ord a => (a, b) -> (a, b, Int, Int) -> (a, b, Int, Int)` | h with item y of priority q |
| `pq:p_opMin h` | `Ord a => (a, b, Int, Int) -> ((a, b, Int, Int), a, b)` | the triple (the rest, priority, item) for the least priority, the oldest of those tied |
| `pq:p_eekMin h` | `(a, b, Int, Int) -> (a, b)` | the pair (priority, item) `pq:p_opMin` would take |
| `pq:s_ize h` | `Any b => (a, b, Int, Int) -> Int` | how many items |
| `pq:e_mpty? h` | `(Any b, Truthy c) => (a, b, Int, Int) -> c` | whether it holds none |
| `pq:i_tems h` | `Ord a => (a, b, Int, Int) -> (a, b)` | the pair (priorities, items) in the order `pq:p_opMin` takes them |
| `pq:v_alid? h` | `(Ord a, Truthy c) => (a, b, Int, Int) -> c` | the invariant: parts of one length, the heap property, sequence numbers distinct and below the next |

A pop or peek of an empty heap is `error[empty-heap]`;
`pq:f_romPairs` of vectors of different lengths `error[bad-pairs]`.

The data-last order of X_eTaL's built-ins (plan A5) puts the entry
first: `(q, y) pq:i_nsert h`, like `x st:p_ush s`. Decrease-key is
not offered; re-insert and skip stale pops (lazy deletion), as
X_eTaL-algorithms' Dijkstra plans to.

## Examples

From `../tests/basics.xtl`:

```
      e := pq:e_mpty (0.0, 0)
      h := (2.5, 30) pq:i_nsert (1.0, 10) pq:i_nsert (4.0, 40) pq:i_nsert (1.0, 11) pq:i_nsert e
      h
(1.0 2.5 1.0 4.0, 11 30 10 40, 1 4 3 2, 5)
      (h2, p, x) := pq:p_opMin h
      x
11
      pq:i_tems pq:f_romPairs (3.0 1.0 2.0 1.0, 7 8 9 6)
(1.0 1.0 2.0 3.0, 8 6 9 7)
```

(11 leaves before 10: both have priority 1.0 and 11 came first.)

## Laws

`../tests/laws.xtl` checks, on sixty items with many tied priorities:
popping every item gives nondecreasing priorities; the popped items
are the inserted ones; ties leave in insertion order (the items popped
are `g_rade` of the priorities, a stable grade); `pq:v_alid?` after
every insertion and every pop; `pq:f_romPairs` agrees with inserting
one by one; `pq:i_tems` is the pop order; sizes; persistence (the heap
popped from still pops the same); peek is the next pop; `pq:v_alid?`
refuses a parent above its child.

## Building from vectors

The textbook builds a heap from n items by Floyd's heapify, O(n)
comparisons by sifting each parent down from the last. Here
`pq:f_romPairs` sorts instead, with one stable `g_rade`: a sorted
vector is a heap, and ties come out in the order given. It takes
O(n log n) comparisons but no write per step, and is the fastest way
on today's X_eTaL (below): 0.01 s for 16000 items, where heapify's n/2
sifts would each copy the vectors. The result is the same kind of
heap, so the interface does not change if Floyd's form replaces it
once writes are cheap.

## Costs

Measured on the pinned X_eTaL (bee71d5, `xetal run` natively, an
Apple Silicon Mac): n insertions into an empty heap, n pops from a
full one, and for comparison a sorted vector (an insertion catenates
around its place, a pop is `1 d_rop`) and a one-vector heap whose
insertion swaps one level at a time with `a_mend`:

| n | n insertions | n pops | `f_romPairs` | sorted vector, n in then n out | swap-per-level insertions, one vector |
| - | ------------ | ------ | ------------ | ------------------------------ | -------------------------------------- |
| 4000 | 0.72 s | 2.79 s | 0.01 s | 1.07 s | 0.42 s |
| 8000 | 2.45 s | 10.00 s | 0.01 s | 4.23 s | 1.92 s |
| 16000 | 9.43 s | 38.97 s | 0.01 s | 18.34 s | 5.80 s |

Everything grows as n^2, for two reasons in the runtime, not in the
algorithm:

- a write copies: `c_at` and `a_mend` copy the whole vector (ask DS3
  in [`docs/xetal-asks.md`](../../../docs/xetal-asks.md)), so an
  insertion costs a few copies of three vectors;
- a read copies too: reading one item (`i s_elect v`, `f_irst v`) of
  a vector built by `a_mend` or `c_at` costs time proportional to its
  length (ask DS4), and a pop reads two keys a level, O(log n) reads.
  That is why pops cost more than insertions.

So on bee71d5 a sorted vector is faster than this heap for a run of
insertions then pops, and `pq:f_romPairs` is the fast way to load
many items. The heap is the textbook structure, O(log n) reads and
one write per operation; when DS3 and DS4 land it gets the textbook's
costs with no change here. A first version found a pop's path with
whole-array operations (every parent's smaller child at once): 26.92 s
for 16000 pops, but O(n) by construction even after DS4, so the
textbook path was kept.

## Demos

- [`demos/topk.xtl`](../demos/topk.xtl): the three largest readings
  of a stream, in a heap of at most three; checked against sorting.
- [`demos/merge.xtl`](../demos/merge.xtl): merging sorted runs (one
  vector and where each run starts) by a heap of run heads; checked
  against sorting.

## Provenance

Written for X_eTaL-data-structures from the standard binary heap
(implicit tree in a vector, sift up and down) and Floyd's heapify as
described in the textbooks (Cormen et al., chapter 6). No code was
copied.
