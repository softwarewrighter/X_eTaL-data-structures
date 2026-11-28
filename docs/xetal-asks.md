# Asks for X_eTaL

Features the data structures need that X_eTaL does not have yet, and
bugs they uncovered. This repository does not change X_eTaL: each ask
is filed here (and taken to `../X_eTaL`), the library uses the
workaround noted below or waits, and the workaround is removed when
the ask lands in the known-good commit (`XETAL_COMMIT`, now bee71d5).

Each entry: status (open, filed, landed, dropped), kind (feature, bug
or speed), which libraries need it, why, a minimal repro, and the
workaround in use.

| # | Status | Kind | Ask | Libraries | Workaround |
| - | ------ | ---- | --- | --------- | ---------- |
| DS1 | open | feature | Recursive types (or the records and choices of X_eTaL's adt.md): a value whose type contains itself, so a SICP cons list or a tree of nodes can be built to any depth | ConsList (deferred), later BinaryTree's nested form | index arrays (IndexedList, BinaryTree as parallel arrays) or a native vector; the nested-pair list waits |
| DS3 | open | speed | Update in place when nothing else holds the array: `s c_at x` and `a_mend` copy the whole array every time, so a push or one amend is O(n) and a structure built by n of them O(n^2) | Stack (every push), Ring, Heap, UnionFind, Fenwick, IndexedList | batch operations where an algorithm allows (`st:p_ushAll`: one copy for many items); each page states the measured cost |
| DS2 | landed (bee71d5, X_eTaL G3) | feature | Functional update (amend): an array with items at given positions replaced | Ring, Heap, UnionFind, Fenwick, IndexedList | none needed: `a_mend` (pinned bee71d5) |

## Details

### DS1: recursive types

SICP builds a list from pairs: `cons x l` is a pair of an item and a
list. In X_eTaL a pair is a tuple, and a tuple can be boxed, so one
cons cell is `e_nclose (x, l)`. But the type of a list then contains
itself (a box of an item and a list), and X_eTaL's types are finite,
so a function that builds a list of any length does not type-check:

```
u:c_ons := { x l -> e_nclose (x, l) }
u:f_romVec := { v -> 0 = t_ally v ? 0; (f_irst v) u:c_ons u:f_romVec 1 d_rop v }
u:f_romVec 1 2 3
```

```
error[type-mismatch]: expected a number, found Box (a, b)
```

A fixed depth works (`e_nclose (10, e_nclose (20, 0))`), any depth
does not. This is X_eTaL's adt.md territory (records and choices,
array first), not a request for any particular design; this
repository will use whatever lands. Until then the list is taught by
index arrays (`IndexedList`) and as a native vector, and the page
says why the SICP form is missing. Found writing the plan's probes,
2026-11-28.

### DS3: update in place

Values are immutable (M1), but an array no one else holds could be
updated in place without anyone seeing it (Rust's `Rc::make_mut`,
Koka's and Lean's reuse of uniquely referenced values, APL
interpreters' reference counts). Today every `c_at` and `a_mend`
copies (`d_rop` does not: n pops of `-1 d_rop s` grow linearly, 0.05 s
for 32000, so it gives a view). Measured on bee71d5 (natively, `xetal run`), n
pushes in a recursive loop:

```
u:f_ill := { (s, k) -> k = 0 ? s; u:f_ill (s c_at k, k - 1) }
t_ally u:f_ill (0 t_ake 0, 32000)
```

| n | loop alone | `c_at` | `a_mend` (same loop, `s a_mend (k, k)`) |
| - | ---------- | ------ | ---------------------------------------- |
| 8000 | 0.02 s | 0.33 s | 0.41 s |
| 16000 | 0.05 s | 1.29 s | 1.59 s |
| 32000 | 0.09 s | 4.97 s | 6.10 s |

Doubling n quadruples the time: a copy per operation, about 10 ns an
item. Every array-backed structure here inherits it (a push, a pop,
a heap sift, a union-find link, a Fenwick update). Workaround: batch
where the algorithm allows (`st:p_ushAll`), and state the cost on each
page (plan A9). Found measuring Stack, 2026-11-28.

### DS2: amend (landed)

X_eTaL has no indexed assignment (M1), so "this array with item i
replaced" was a select over a catenation:
`((r_ange n) + (n + 1 - r_ange n) * i = r_ange n) s_elect v c_at x`.
X_eTaL G3 (step 149) added `v a_mend (positions, values)`, in the
pinned bee71d5 (`10 20 30 40 a_mend (2 4, 99 98)` is `10 99 30 98`).
It copies the array on the pinned runtime (measured: DS3).
