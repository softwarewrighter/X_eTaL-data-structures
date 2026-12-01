# UnionFind

Disjoint sets of the elements 1 to n: merge two sets with a union, ask
which set an element is in with a find. A parent vector with ranks,
path compression and union by rank, and an array formulation that
merges every edge of a graph at once by pointer jumping.

```
"uf:" u_se< "UnionFind"
```

Put each library's `src/` directory on `XETAL_PATH` (`just path`
prints them; see the [README](../../../README.md)); `uf:` is the
recommended alias.

## The idea

A structure has three parts: (parents, ranks, count). Element i's
parent is `i s_elect parents`. A root is its own parent and stands for
its set, and count is how many sets (roots) there are. A find walks up
the parent links to the root. A union links one root under the other.
Every operation is index arithmetic on two Int vectors, with no node
objects and no pointers.

Two textbook refinements keep the trees shallow:

- **Union by rank.** A rank bounds a root's height. The root of lower
  rank goes under the other. When the ranks are equal, y's root goes
  under x's and x's rank grows by one.
- **Path compression.** A find links every element on its path
  straight to the root. The structure is a value, so `uf:f_ind`
  returns the compressed structure along with the root:
  `(u2, r) := uf:f_ind (u, x)`.

A parent's rank is always above its child's, so the links have no
cycle; `uf:v_alid?` checks that.

**The array formulation.** `uf:f_romEdges (n, from, to)` builds the
same partition from a graph's edge list without one union at a time.
Each round does two things:

1. For every edge whose ends have different roots, it links the larger
   root under the smaller. One `a_mend` makes all these links.
2. Every element jumps to its grandparent (`p s_elect p`) until
   nothing changes.

The rounds stop when no edge joins two sets. Links always go to a
smaller element, so no cycle can form. The result's trees are flat:
every element's parent is its root, the smallest element of its set.
`uf:s_ets` uses the same pointer jumping to give every element's
representative at once.

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `uf:n_ew n` | `Int -> (Int, Int, Int)` | n singleton sets, the elements 1 to n |
| `uf:f_romEdges (n, from, to)` | `(Int, Int, Int) -> (Int, Int, Int)` | the elements 1 to n with each edge's two ends in one set, all edges at a round |
| `uf:f_ind (u, x)` | `((Int, Int, Int), Int) -> ((Int, Int, Int), Int)` | the pair (u with x's path compressed, x's representative) |
| `(x, y) uf:u_nion u` | `(Int, Int) -> (Int, Int, Int) -> (Int, Int, Int)` | the sets of x and y merged, by rank |
| `uf:s_ame? (u, x, y)` | `Truthy a => ((Int, Int, Int), Int, Int) -> a` | whether x and y are in one set (no compression) |
| `uf:c_ount u` | `(Int, Int, Int) -> Int` | how many sets |
| `uf:s_ize u` | `(Int, Int, Int) -> Int` | how many elements |
| `uf:s_ets u` | `(Int, Int, Int) -> Int` | each element's representative, an Int vector, by pointer jumping |
| `uf:m_embers (u, x)` | `((Int, Int, Int), Int) -> Int` | the elements in x's set, ascending |
| `uf:v_alid? u` | `(Int, Int, Int) -> Int` | the invariant, described below |

`uf:v_alid?` checks that:

- the parents and ranks have one length;
- every parent is an element, and no rank is negative;
- each parent's rank is above its child's;
- the count is the number of roots.

An element that is not 1 to n is `error[out-of-range]`, in
`uf:f_ind`, `uf:u_nion`, `uf:s_ame?` and `uf:m_embers`.
`uf:f_romEdges` reports `error[bad-edges]` in two cases: the edge
vectors have different lengths, or an edge end is not an element.

The data-last order of X_eTaL's built-ins (plan A5) puts the pair
first: `(x, y) uf:u_nion u`, like `(q, y) pq:i_nsert h`.

## Examples

From `../tests/basics.xtl`:

```
      u := uf:n_ew 8
      u2 := (2, 4) uf:u_nion (3, 4) uf:u_nion (1, 2) uf:u_nion u
      u2
(1 1 1 3 5 6 7 8, 2 0 1 0 0 0 0 0, 5)
      uf:s_ets u2
1 1 1 1 5 6 7 8
      uf:m_embers (u2, 4)
1 2 3 4
      (u4, r) := uf:f_ind (u2, 4)
      u4
(1 1 1 1 5 6 7 8, 2 0 1 0 0 0 0 0, 5)
      uf:f_romEdges (8, 2 5 7 3, 6 2 8 6)
(1 2 2 4 2 2 7 7, 0 1 0 0 0 0 1 0, 4)
```

In `u2`, 1 and 3 are roots of rank 1 after the first two unions. The
third union puts 3 under 1, and 1's rank becomes 2. Element 4 still
points at 3 until a find compresses its path.

## Laws

`../tests/laws.xtl` makes 30 unions of 40 elements, some of them
inside one set already, and checks:

- After every union:
  - the structure is valid;
  - its two elements are in one set;
  - `uf:c_ount` dropped by one if they were in different sets, and is
    unchanged otherwise;
  - an `uf:f_ind` leaves the partition unchanged.
- The count is the number of distinct representatives.
- `uf:s_ets` agrees with finding each element one at a time.
- `uf:s_ame?` is reflexive (every element), symmetric (every pair) and
  transitive (over sampled triples).
- `uf:f_romEdges` of the same edges gives the same partition and
  count, and is valid.
- Persistence: the structure the unions began from is unchanged.
- `uf:v_alid?` refuses a cycle.

## Costs

Measured on X_eTaL bee71d5 (`xetal run` natively, an Apple Silicon
Mac) and rechecked at the pinned bcdd353, within 10% (8000 unions
2.29 s, 16000 unions 8.36 s, `uf:f_romEdges` of 128000 0.31 s). Each row merges n pseudo-random edges over n
elements, either one `uf:u_nion` at a time or with one
`uf:f_romEdges`. The times include starting xetal, about 0.15 s.

| n | n unions | `uf:f_romEdges` |
| - | -------- | --------------- |
| 2000 | 0.32 s | 0.15 s |
| 4000 | 0.83 s | 0.15 s |
| 8000 | 2.55 s | 0.16 s |
| 16000 | 8.96 s | 0.17 s |
| 128000 | | 0.37 s |

The textbook says a union is almost O(1), amortized (inverse
Ackermann). Here n unions grow as n^2, for two runtime reasons that
the asks in [`docs/xetal-asks.md`](../../../docs/xetal-asks.md)
cover:

- **A write copies (DS3).** A union's link and each compressing find
  `a_mend` the parent vector, and each `a_mend` copies all of it.
- **A read costs the vector's length (DS4).** Each step up a path,
  `x s_elect p`, reads one item of a vector made by `a_mend`.

The array formulation does O(n) work a round in whole-vector
operations and needs few rounds, so it is the fast way to build sets
from many edges on today's X_eTaL. Once DS3 and DS4 land, the union
form gets the textbook's costs with no change here.

## Demos

- [`demos/pixels.xtl`](../demos/pixels.xtl): the connected regions of
  a small image. Lit neighbors are edges, and `uf:f_romEdges` finds
  the regions. The same edges merged one union at a time give the
  same regions.
- [`demos/kruskal.xtl`](../demos/kruskal.xtl): Kruskal's minimum
  spanning tree. It takes edges lightest first and keeps those whose
  ends are in different sets.

## Provenance

Written for X_eTaL-data-structures from:

- the standard disjoint-set forest, with union by rank and path
  compression (Cormen et al., chapter 21, "Data Structures for
  Disjoint Sets");
- pointer jumping, the parallel connected-components technique.

No code was copied.
