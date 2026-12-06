# Prefix

Prefix sums and difference arrays. A prefix table answers the sum of
any run of items with one subtraction, and a difference array applies
a whole batch of updates to runs of items with one running sum. They
are the plain answer to range queries, and the one that the Fenwick
and segment trees improve on.

```
"px:" u_se< "Prefix"
```

Put each library's `src/` directory on `XETAL_PATH` (`just path`
prints them; see the [README](../../../README.md)); `px:` is the
recommended alias.

## The idea

The prefix table of items v (Ints or Floats) is the vector p, one
longer than v, whose item k + 1 is the sum of v's first k items: it
starts with 0 and ends with the total. The sum of the items i to j is
then `((j + 1) s_elect p) - i s_elect p`, the same work for a run of
one item or of all of them, and a batch of runs is two selections and
a subtraction.

```
      p := px:m_ake 3 1 4 1 5 9 2 6
      p
0 3 4 8 9 14 23 25 31
      (2 1 3, 4 0 8) px:s_um p
6 0 27
```

Positions count items from 1, and the run from i to j holds the items
i to j. The run from i to i - 1 is empty and sums to 0, so `(1, k)`
is the first k items for every k from 0.

A difference array goes the other way. Adding x to the items i to j
is, in differences, x at position i and -x at position j + 1;
updates to many runs are many such pairs, and the running sum of all
of them is what each item gains. `px:a_ddRanges` gathers a batch of
updates into one difference array (sorting the positions, so that
several updates at one position add up) and takes one running sum.

```
      (1 3 2, 4 5 2, 10 100 1000) px:a_ddRanges 0 0 0 0 0 0
10 1010 110 110 100 0
```

A prefix table of items that are never negative never decreases, so it
can be searched: `x px:s_earch p` is the first k at which the running
total reaches x, which picks an item in proportion to its weight (the
`weighted` demo).

### Running sums by doubling

X_eTaL's scan, `'+ s_\`, gives running sums, but on Floats it takes
O(n^2) on today's X_eTaL: 56 s for 16000 items (ask DS5 in
[`docs/xetal-asks.md`](../../../docs/xetal-asks.md)). This library
computes running sums by doubling instead (Hillis and Steele): each
round adds to every item the one d places before it, for d = 1, 2, 4,
..., so n items take about log2 n rounds of whole-array additions.
Floats added this way round differently from adding left to right
(the additions form a tree), by an amount the laws allow for. Ints
are exact either way; doubling is about twice as slow as `'+ s_\` on
them, and one code path serves both.

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `px:m_ake v` | `Num a => a -> a` | the prefix table of the items v: 0, then the running sums |
| `px:i_tems p` | `Num a => a -> a` | the items back from a table |
| `px:l_ength p` | `a -> Int` | how many items the table covers |
| `px:t_otal p` | `a -> a` | the sum of all the items |
| `k px:p_refix p` | `Int -> a -> a` | the sums of the first k items, for each k (0 to the length) |
| `(i, j) px:s_um p` | `Num a => (Int, Int) -> a -> a` | the sums of the items i to j, for each pair; 0 for an empty run |
| `x px:s_earch p` | `Ord a => a -> a -> Int` | for items never negative: the least k whose prefix sum reaches x, for each x (0 when x <= 0, the length + 1 when the total is below x) |
| `px:d_ifferences v` | `Num a => a -> a` | each item minus the one before it (the first as it is) |
| `px:f_romDifferences d` | `Num a => a -> a` | the items whose differences are d: the running sums |
| `(i, j, x) px:a_ddRanges v` | `Num a => (Int, Int, a) -> a -> a` | v with x added to the items i to j, for every triple at once |
| `px:v_alid? p` | `Num a => a -> Int` | whether p is a prefix table: at least one item, the first 0 |

In `s_um` and `a_ddRanges` a single i, j or x pairs with every item
of the others. `../tests/types.rgt` pins the exact types.

Errors: `px:s_um`, `px:p_refix` and `px:a_ddRanges` stop with
`error[bad-range]` when a run is not within the items (it must have
1 <= i <= j + 1 and j at most the length).

## Examples

From `../tests/basics.xtl`:

```
      v := 3 1 4 1 5 9 2 6
      p := px:m_ake v
      0 3 8 px:p_refix p
0 8 31
      (0 1 3 4 31 32 99 -1) px:s_earch p
0 1 1 2 8 9 9 0
      px:d_ifferences v
3 -2 3 -3 4 4 -7 4
      (2, 3, 1.5) px:a_ddRanges 1.0 1.0 1.0 1.0
1.0 2.5 2.5 1.0
      (1 4, 3 3, 1) px:a_ddRanges 0 0 0 0
1 1 1 0
      (1 2, 3) px:s_um px:m_ake 0.5 0.25 0.125
0.875 0.375
```

## Laws

`../tests/laws.xtl` checks, on 60 items (some negative) and 200 runs:

- `px:i_tems` undoes `px:m_ake`, and `px:d_ifferences` and
  `px:f_romDifferences` undo each other.
- `px:s_um` equals adding each run's items directly, and a run's sum
  splits at any point inside it.
- `px:p_refix` and `px:t_otal` are runs from 1; every empty run sums
  to 0.
- `px:a_ddRanges` equals adding each update to its run directly, in
  any order of the updates, split into two batches, or one update
  first and then the rest.
- `px:s_earch` equals counting, for each target, the prefix sums below
  it.
- On Floats, `px:s_um` and `px:a_ddRanges` agree with adding directly,
  to rounding.
- Every table made is valid.

## Costs

Measured on the pinned X_eTaL (bcdd353, `xetal run` natively, an
Apple Silicon Mac), best of two; the times include starting xetal,
about 0.1 s, and making the data.

Whole batches, n items and n runs, updates or targets:

| Work | n = 16000 | n = 128000 | n = 1024000 |
| ---- | --------- | ---------- | ----------- |
| `px:m_ake` (Ints) | 0.12 s | 0.20 s | 1.09 s |
| `(i, j) px:s_um p`, n runs | 0.12 s | 0.23 s | 1.66 s |
| `(i, j, x) px:a_ddRanges v`, n updates | 0.13 s | 0.52 s | 4.72 s |
| `x px:s_earch p`, n targets | 0.21 s | 1.05 s | 10.73 s |

`px:m_ake` of 16000 Floats takes 0.11 s; `'+ s_\` of the same takes
56.22 s (ask DS5).

One at a time against the batch, on 16000 items:

| Work | 1000 times | 4000 times |
| ---- | ---------- | ---------- |
| a run's sum by `px:s_um` (the table made once) | 0.20 s | 0.52 s |
| a run's sum by adding its items (`'+ r_/` of a `d_rop`) | 0.83 s | 2.85 s |
| a run update by `px:a_ddRanges`, one at a time | 2.47 s | 8.48 s |
| a run update added directly (`v + k >= i`) | 0.61 s | 2.19 s |
| the same updates as one batch to `px:a_ddRanges` | 0.08 s | 0.08 s |

A range sum is O(1) work once the table is made, and the loop of
single sums is mostly the loop. Range updates are the other way
round: one update costs O(n) however it is done, since every item
after it may change, and `px:a_ddRanges` of one update (added
directly, after its checks) is slower than writing the addition out.
Its point is the batch: 4000 updates in one call cost about what one
pass over the items costs, against 2.19 s added one by one. When
updates and queries interleave, so that neither can be batched, the
Fenwick and segment trees answer both in O(log n) steps.

`px:s_earch` is a binary search of all the targets at once, about
log2 n rounds of whole-array selections, so it costs O((n + m) log n)
for m targets.

## Demos

- [`demos/bookings.xtl`](../demos/bookings.xtl): a small hotel's two
  weeks. Twelve bookings, each a run of nights, become the rooms
  taken each night in one `px:a_ddRanges`, and a prefix table of the
  nightly prices gives every stay's cost in one `px:s_um`; the room
  nights and the takings check out both ways.
- [`demos/weighted.xtl`](../demos/weighted.xtl): choosing among five
  items in proportion to their weights with `px:s_earch`. Twenty
  evenly spread targets pick each item as often as its share of the
  weight, and an item of weight 0 is never picked.

## Provenance

Written for X_eTaL-data-structures. Prefix sums and difference arrays
are folklore of array programming and competitive programming; the
parallel scan by doubling is Hillis and Steele's (Data Parallel
Algorithms, 1986). No code or text was copied.
