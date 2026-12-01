# GraphCSR

Directed graphs on the vertices 1 to n in compressed sparse row (CSR)
form, built from edge lists. Each vertex's successors and edge weights
are one slice of two vectors.

```
"gr:" u_se< "GraphCSR"
```

Put each library's `src/` directory on `XETAL_PATH` (`just path`
prints them; see the [README](../../../README.md)); `gr:` is the
recommended alias. GraphCSR imports X_eTaL-libraries' Graphs for the
adjacency matrix.

## The idea

A graph has three parts: (offsets, targets, weights).

- `targets` and `weights` hold every edge's head and weight, grouped
  by tail vertex, tails ascending.
- `offsets` has n + 1 items, from 0 to the edge count. Vertex v's
  edges are positions `(v s_elect offsets) + 1` to
  `(v + 1) s_elect offsets`.

Within a group the edges keep the order they were given in (a stable
sort by tail), which is the stated order of `gr:n_eighbors`. Parallel
edges and loops are allowed. An undirected graph is both directions
of every edge: `gr:f_romWeighted (n, a c_at b, b c_at a, w c_at w)`.

Building is whole-array work: one stable `g_rade` of the tails puts
the edges in order. The offsets come from one more sort, with no loop:

1. Merge the tails with the queries 1 to n + 1. A query sorts before
   the tails equal to it.
2. Each query's rank less its own number is how many tails are below
   it.

The offsets are also the running sum of the out-degrees:
`0 c_at '+ s_\ gr:o_utDegrees g`. Everything is Int and Float vectors
in a tuple.

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `gr:f_romWeighted (n, from, to, w)` | `(Int, Int, Int, Float) -> (Int, Int, Float)` | the graph with an edge from each `from` to the matching `to`, weight `w` |
| `gr:f_romEdges (n, from, to)` | `(Int, Int, Int) -> (Int, Int, Float)` | the same, every weight 1.0 |
| `gr:r_everse g` | `(Int, Int, Float) -> (Int, Int, Float)` | every edge turned around, same weights |
| `gr:o_rder g` | `(Int, Int, Float) -> Int` | how many vertices |
| `gr:s_ize g` | `(Int, Int, Float) -> Int` | how many edges |
| `v gr:n_eighbors g` | `Int -> (Int, Int, Float) -> Int` | v's successors, in the order their edges were given |
| `v gr:w_eights g` | `Int -> (Int, Int, Float) -> Float` | the weights of those edges, in the same order |
| `gr:o_utDegrees g` | `(Int, Int, Float) -> Int` | how many edges leave each vertex |
| `gr:c_sr g` | `(Int, Int, Float) -> (Int, Int)` | the pair (offsets, targets) |
| `gr:e_dges g` | `(Int, Int, Float) -> (Int, Int, Float)` | the triple (from, to, weights), grouped by tail, each group in the order given |
| `gr:m_atrix g` | `(Int, Int, Float) -> Int` | the n by n adjacency matrix, 1 where there is an edge (Graphs' `a_djacency` of the same edges) |
| `gr:v_alid? g` | `(Int, Int, Float) -> Int` | the invariant, described below |

`gr:v_alid?` checks that:

- targets and weights have one length;
- the offsets start at 0, never decrease and end at the edge count;
- every target is a vertex.

`gr:n_eighbors` and `gr:w_eights` of a vertex outside 1 to n are
`error[out-of-range]`. `gr:f_romWeighted` and `gr:f_romEdges` report
`error[bad-edges]` in two cases: the vectors have different lengths,
or an edge end is not a vertex.

The data-last order of X_eTaL's built-ins (plan A5) puts the vertex
first: `v gr:n_eighbors g`.

## Examples

From `../tests/basics.xtl`:

```
      g := gr:f_romWeighted (5, 3 1 1 4 3 2, 4 2 3 5 1 3, 2.5 1.0 4.0 1.5 0.5 2.0)
      g
(0 2 3 5 6 6, 2 3 3 4 1 5, 1.0 4.0 2.0 2.5 0.5 1.5)
      3 gr:n_eighbors g
4 1
      3 gr:w_eights g
2.5 0.5
      gr:o_utDegrees g
2 1 2 1 0
      gr:e_dges g
(1 1 2 3 3 4, 2 3 3 4 1 5, 1.0 4.0 2.0 2.5 0.5 1.5)
      gr:m_atrix g
0 1 1 0 0
0 0 1 0 0
1 0 0 1 0
0 0 0 0 1
0 0 0 0 0
```

Vertex 3's edges were given as 3 to 4, then 3 to 1, and keep that
order. Vertex 5 has no edges, so its slice is empty.

## Laws

`../tests/laws.xtl` uses a graph of 30 vertices and 80 edges, with
parallel edges and loops, and checks:

- `gr:e_dges` gives back the edges, stably grouped by tail.
- The matrix is Graphs' `a_djacency` of the same edges, with a 1
  exactly at each edge.
- For every vertex, `gr:n_eighbors` is the CSR slice and is that
  vertex's edges in the order given; `gr:w_eights` matches them.
- The offsets are 0 followed by the running sum of the out-degrees.
- `gr:r_everse` transposes the matrix; reversing twice gives the same
  edges.
- Sizes; `gr:v_alid?` holds for the graph and its reverse, and refuses
  decreasing offsets.

## Costs

Measured on the pinned X_eTaL (bcdd353, `xetal run` natively, an
Apple Silicon Mac). The times include starting xetal, about 0.15 s.

| Work | Time |
| ---- | ---- |
| `gr:f_romEdges` of 16000 edges | 0.15 s |
| `gr:f_romEdges` of 128000 edges | 0.21 s |
| `gr:f_romEdges` of 1024000 edges | 1.11 s |
| `gr:m_atrix`, 1000 vertices, 4000 edges | 0.30 s |
| `gr:n_eighbors` of every vertex, 4000 vertices, 16000 edges | 0.45 s |
| `gr:n_eighbors` of every vertex, 16000 vertices, 64000 edges | 4.24 s |

Building is a few sorts and selections, close to linear. Asking for
one vertex's neighbors should cost its degree, but on today's X_eTaL
it costs the graph's size: reading one item of a stored vector takes
time proportional to that vector's length (ask DS4 in
[`docs/xetal-asks.md`](../../../docs/xetal-asks.md); this library
measured that it holds for any stored vector, not only `a_mend`
results). A loop over every vertex is therefore O(n m). Whole-graph
work that selects with every vertex at once, such as the frontier
search in the roads demo, avoids it. Once DS4 lands, `gr:n_eighbors`
costs the vertex's degree with no change here.

## Demos

- [`demos/degrees.xtl`](../demos/degrees.xtl): out-degrees as
  differences of the offsets, the offsets as their running sum, and
  in-degrees from the reverse graph, checked against Graphs' matrix
  sums.
- [`demos/roads.xtl`](../demos/roads.xtl): a road map of seven towns
  with lengths. It lists a town's roads, finds the nearest town, and
  counts hops from town 1 by a breadth-first search over the edge
  list, a whole frontier at a step. The counts agree with Graphs'
  `l_evels` on the adjacency matrix.

## Provenance

Written for X_eTaL-data-structures from the standard compressed sparse
row format (as in sparse-matrix and graph texts, for example Cormen et
al., chapter 22, on adjacency lists). No code was copied.
