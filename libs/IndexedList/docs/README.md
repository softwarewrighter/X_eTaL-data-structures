# IndexedList

Singly linked lists as parallel arrays. A cell is an index: it has a
value and a link to the next cell, and cells that are no longer used
go on a free list to be reused. It is also SICP's list, with `c_ons`,
`c_ar`, `c_dr` and `n_ull?`.

```
"il:" u_se< "IndexedList"
```

Put each library's `src/` directory on `XETAL_PATH` (`just path`
prints them; see the [README](../../../README.md)); `il:` is the
recommended alias.

## The idea

A list has four parts: (values, links, head, free).

- Cell c holds `c s_elect values`.
- A cell on the list links to the next cell on it, or 0 at the end.
  `head` is the first cell, 0 for the empty list.
- A free cell's link is `-1 - m`, where m is the next free cell (0 at
  the end of the free list), and `free` is the first free cell. The
  sign of a link says whether its cell is in use.

Every cell is on the list or on the free list, never both and never
neither. `il:c_dr`, `il:r_emoveAfter` and `il:r_emove` put the cell
they unlink on the free list; `il:c_ons` and `il:i_nsertAfter` take a
cell from it before they make the arrays longer. Values are scalars of
one kind, numbers or characters.

```
      l := il:f_romVector 10 20 30
      l
(10 20 30, 2 3 0, 1, 0)
      il:c_dr l
(10 20 30, -1 3 0, 2, 1)
      5 il:c_ons il:c_dr l
(5 20 30, 2 3 0, 1, 0)
```

`il:c_dr` moved the head to cell 2 and freed cell 1 (its link became
`-1 - 0`); `il:c_ons` then reused cell 1 for 5.

### Why not nested pairs

SICP builds a list from pairs: `cons x l` is a pair of an item and a
list. In X_eTaL a pair is a tuple and can be boxed, but a list of any
length would then have a type that contains itself, and X_eTaL's types
are finite:

```
u:c_ons := { x l -> e_nclose (x, l) }
u:f_romVec := { v -> 0 = t_ally v ? 0; (f_irst v) u:c_ons u:f_romVec 1 d_rop v }
u:f_romVec 1 2 3
```

```
error[type-mismatch]: expected a number, found Box (a, b)
```

That is X_eTaL working as designed: it keeps to scalars, arrays and
tuples. So this library keeps SICP's interface (`c_ons`, `c_ar`,
`c_dr`, `n_ull?`) and changes the representation to index links in
arrays, whose types are finite. A request for recursive types was
filed and withdrawn (DS1 in
[`docs/xetal-asks.md`](../../../docs/xetal-asks.md)).

### Following the links all at once

Listing the values in order means following the links. One link at a
time is a loop of n steps, and on today's X_eTaL every step reads a
whole array (ask DS4), so a walk is O(n^2). Instead `il:t_oVector`,
`il:c_ells`, `il:f_ind`, `il:r_everse` and `il:r_emove` rank the cells
by pointer jumping (Wyllie's list ranking). Each round, every cell adds
its successor's distance to its own and takes its successor's
successor, so a list of n cells is ranked in about log2 n rounds of
whole-array selections. Sorting the cells by their distance from the
end gives the list order. Because no cell is unaccounted for, the
cells in use are exactly the list.

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `il:e_mpty x` | `a -> (a, Int, Int, Int)` | the empty list whose values are like x (`il:e_mpty 0`, `il:e_mpty " "`) |
| `il:f_romVector v` | `a -> (a, Int, Int, Int)` | the list of v's items in order, in cells 1 to the length |
| `x il:c_ons l` | `a -> L -> L` | l with x in front |
| `il:c_ar l` | `L -> a` | the first value |
| `il:c_dr l` | `L -> L` | l without its first value, that cell freed |
| `il:n_ull? l` | `L -> b` | whether l is empty |
| `il:h_ead l` | `L -> Int` | the first cell, 0 when empty |
| `c il:n_ext l` | `Int -> L -> Int` | the cell after cell c, 0 at the end |
| `c il:v_alue l` | `Int -> L -> a` | cell c's value |
| `il:c_ells l` | `L -> Int` | the cells in use, in list order |
| `x il:f_ind l` | `Eq a => a -> L -> Int` | the first cell holding x, 0 when none does |
| `(c, x) il:i_nsertAfter l` | `(Int, a) -> L -> L` | l with x in a new cell right after cell c |
| `c il:r_emoveAfter l` | `Int -> L -> L` | l without the cell after cell c, that cell freed |
| `c il:r_emove l` | `Int -> L -> L` | l without cell c (its predecessor found by ranking), that cell freed |
| `il:r_everse l` | `L -> L` | the list in the opposite order: every link turned around, no value moved |
| `il:t_oVector l` | `L -> a` | the values in list order |
| `il:l_ength l` | `L -> Int` | how many values |
| `il:c_apacity l` | `L -> Int` | how many cells, in use or free |
| `il:v_alid? l` | `L -> Int` | the invariant (below) |

L is `(a, Int, Int, Int)` and b is `Truthy b`; `../tests/types.rgt`
pins the exact types.

Errors: `il:c_ar` and `il:c_dr` of the empty list stop with
`error[empty-list]`. `il:n_ext`, `il:v_alue`, `il:i_nsertAfter`,
`il:r_emoveAfter` and `il:r_emove` stop with `error[not-a-cell]` when c
is outside the arrays or is a free cell. `il:r_emoveAfter` of the last
cell stops with `error[at-end]`.

`il:v_alid? l` holds when:

- values and links have one length, and every link is in range;
- every link goes to a cell of its own kind (in use or free);
- head and free are 0 or the first cell of their chain;
- neither chain has a cycle, and each reaches every cell of its kind
  from its first cell.

## Examples

From `../tests/basics.xtl`:

```
      e := 3 il:c_ons 2 il:c_ons 1 il:c_ons il:e_mpty 0
      il:c_ells e
3 2 1
      i := (2, 99) il:i_nsertAfter e
      i
(1 2 3 99, 0 4 2 1, 3, 0)
      il:t_oVector i
3 2 99 1
      il:t_oVector 2 il:r_emoveAfter i
3 2 1
      99 il:f_ind i
4
      il:t_oVector il:r_everse i
1 99 2 3
      il:t_oVector il:r_everse il:f_romVector "linked"
deknil
```

## Laws

`../tests/laws.xtl` applies 200 operations (`c_ons`, `c_dr`,
`i_nsertAfter`, `r_emoveAfter`, `r_emove`, in a fixed mix) to a list
and to a native vector side by side, and checks:

- After every operation the list's values equal the vector, and
  `il:v_alid?` holds.
- Freed cells are reused: the list ends with fewer cells than
  operations.
- `c_ar` of `c_ons`; `c_dr` of `c_ons`; `t_oVector` of `f_romVector`.
- `il:r_everse` reverses the values, twice gives them back, and moves
  no value.
- `il:l_ength`, `il:f_ind`, and `il:v_alue` and `il:n_ext` along the
  cells.
- `il:v_alid?` refuses a cycle, two links to one cell, and a cell that
  is neither in use nor free.

## Compared with a native vector

A native vector is the plain way to keep a sequence in X_eTaL, and on
today's runtime it is also the faster one. Measured on the pinned
X_eTaL (bcdd353, `xetal run` natively, an Apple Silicon Mac); the
times include starting xetal, about 0.15 s.

| Work | IndexedList | Native vector |
| ---- | ----------- | ------------- |
| 4000 times put an item in front (`c_ons`; `x c_at v`) | 0.41 s | 0.18 s |
| 16000 times put an item in front | 3.56 s | 1.26 s |
| 4000 inserts in the middle of 1000 items (`i_nsertAfter`; take, join, drop) | 1.08 s | 0.43 s |
| 16000 inserts in the middle | 5.32 s | 3.81 s |
| `c_dr` until empty, from 4000 | 0.24 s | |
| `c_dr` until empty, from 16000 | 2.41 s | |
| `il:t_oVector` of 16000 cells | 0.21 s | |
| `il:t_oVector` of 128000 cells | 0.53 s | |
| `il:t_oVector` of 1024000 cells | 2.81 s | |

On a machine with pointers, a linked list puts an item in front or
after a known cell in O(1), where a vector moves O(n) items. Here
every one-cell change still costs O(n). `a_mend` copies its array
(ask DS3) and reading one link reads the whole array (ask DS4), so n
changes take O(n^2), and the list's few `a_mend`s and reads cost more
than the vector's one copy. The list's operations are already the
O(1) ones. Once DS3 and DS4 land, `c_ons`, `c_dr`, `i_nsertAfter` and
`r_emoveAfter` cost O(1), with no change here, and the vector's insert
in the middle stays O(n). Whole-list work (`t_oVector`, `r_everse`,
`f_ind`) costs O(n log n) by ranking and does not wait for either.

## Demos

- [`demos/lru.xtl`](../demos/lru.xtl): a least-recently-used order of
  three cached pages. A page asked for again moves to the front
  (`r_emove`, then `c_ons`); a new page goes in front, and the last
  leaves when there are more than three. Four cells serve twelve
  requests.
- [`demos/typing.xtl`](../demos/typing.xtl): a line edited one
  character a cell: a deleted comma, two typed letters and a capital,
  each by relinking cells, with freed cells reused.

## Provenance

Written for X_eTaL-data-structures. The interface is from SICP
(Abelson and Sussman, section 2.2.1, sequences from pairs), and
linked lists in index arrays with a free list are from Knuth (The Art
of Computer Programming, volume 1, section 2.2.3). List ranking by
pointer jumping is Wyllie's (1979). No code or text was copied.
