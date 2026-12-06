# Asks for X_eTaL

What the data structures need from X_eTaL and do not have yet, and
bugs they uncovered. This repository does not change X_eTaL: each ask
is filed here (and taken to `../X_eTaL`), the library uses the
workaround noted below or waits, and the workaround is removed when
the ask lands in the known-good commit (`XETAL_COMMIT`, now bcdd353).

Each entry: status (open, filed, landed, dropped), kind (bug or
speed), which libraries need it, why, a minimal repro, and the
workaround in use.

## Policy: X_eTaL stays scalars, arrays and tuples

Decided with the user, 2026-11-28 (`docs/research2.pdf`, "Keeping
X_eTaL Simple", archival; X_eTaL-algorithms holds the same policy and
its contract C10): X_eTaL's data is scalars, homogeneous arrays and
fixed-shape tuples, with functions and inferred static types. This
repository asks X_eTaL for **runtime and implementation improvements
and bug fixes only**, never for new kinds of data or types. Every
structure here is built from what the core has:

- Linked structures (lists, trees, graphs, tries) are index-based:
  parallel arrays of values and next or child indices, 1-origin, 0 for
  none, in a tuple (a binary tree is `(values, left, right, root)`); a
  recursive algorithm takes the arrays and a node index. A recursive
  algorithm does not need a recursive type: the type stays finite, the
  depth is unlimited but for memory.
- Flat structures (heaps, Fenwick and segment trees, rings) are one
  vector with index arithmetic; graphs are CSR arrays, edge lists or
  matrices.
- Keyed items (a priority queue's entries) are a tuple of a key vector
  and an item vector, never a record.
- Choices (a red-black node's color) are small Int codes.
- Structural invariants (indices in range, no cycle, ordering,
  balance) are checked by each library's `v_alid?` and its laws tests,
  not by the type checker.
- Named access, where it helps reading, comes from libraries and
  macros (X_eTaL-libraries' Tags), which expand to ordinary tuples.

Not asked for, by this policy (with what is used instead):

| Not asked | Instead |
| --------- | ------- |
| Recursive types (a SICP cons list of nested pairs, a tree of nested nodes) | index arrays (IndexedList, BinaryTree); a native vector for lists; SICP's procedural pairs as a lesson, where their types stay finite |
| Records, structs | tuples, with Tags where names help |
| Sum types, algebraic data types | Int codes, guarded by `v_alid?` |
| Nominal tag types | exported constructors and selectors as the only way in (contract C2 with X_eTaL-algorithms); to be weighed only if mixing structurally equal tuples causes real bugs |
| Native collection handles (Rust extensions) | X_eTaL arrays and tuples; not a prerequisite for anything here |
| Generic dispatch, inheritance, dynamic types | one explicit library per representation; generic code by inferred parametric types, as now |

## The asks

| # | Status | Kind | Ask | Libraries | Workaround |
| - | ------ | ---- | --- | --------- | ---------- |
| DS3 | open, a priority; one ask with X_eTaL-algorithms' X1 (the same text in both files, below) | speed | Reuse an array's storage when nothing else holds it, for `a_mend` and for extending by `c_at`: today each copies the whole array, so a push or one amend is O(n) and a structure built by n of them O(n^2). A runtime optimization, not a language change: values stay immutable, aliases and old versions are unchanged | Stack (every push), Queue, Deque, Ring, Heap, UnionFind, Fenwick, IndexedList | batch operations where an algorithm allows (`st:p_ushAll`: one copy for many items); each page states the measured cost |
| DS4 | open (X_eTaL-algorithms cites it, not filed twice) | speed (bug?) | Reading one item costs the whole array: `i s_elect v` and `f_irst v` on a stored vector (built by `a_mend`, `c_at`, `g_rade`, arithmetic, ...) take time proportional to its length (only range-like vectors such as `r_ange n` do not), so every O(log n) or O(1) read in a loop is O(n) | Heap (two key reads a level of a pop), UnionFind (a read a step up a path), GraphCSR (each `n_eighbors` reads the offsets and selects from the targets), IndexedList (each link followed reads the links), and every library that reads in a loop | none found: reading through a view is slower; batch reads into one vector selection where an algorithm allows; each page states the measured cost |
| DS5 | open | speed | A scan of Floats takes O(n^2): `'+ s_\ f_loat r_ange n` takes 0.73 s at n = 2000 and 56 s at 16000 (Ints: 0.18 s at 16000), apparently every running sum computed as its own reduce (reduce folds from the right, and Float addition is not associative) | Prefix (prefix tables and difference arrays of Floats), and every library or algorithm with a running sum of Floats | running sums by doubling (Hillis and Steele, log2 n rounds of whole-array additions; 1024000 Floats in about 1 s); used for Ints too, which scan in O(n) but not much faster |
| DS2 | landed (bee71d5, X_eTaL G3) | feature | Functional update (amend): an array with items at given positions replaced | Ring, Heap, UnionFind, Fenwick, IndexedList | none needed: `a_mend` (pinned bee71d5) |
| DS1 | dropped (2026-11-28, by the policy above) | feature | Recursive types, so a SICP cons list of nested pairs could be built to any depth | (ConsList, no longer planned) | index arrays: IndexedList is the SICP list, with `c_ons`, `c_ar`, `c_dr` over `(values, links, head, free)` |

X_eTaL-algorithms' X2 (self-calls in tail position in constant stack)
is the other runtime priority the research names; this repository
needs it less (recursion 1,000,000 deep runs on bee71d5) and does not
file it twice.

## Details

### DS3 / X1: reuse an array's storage when nothing else holds it (one ask, two repositories)

Filed in both X_eTaL-data-structures (`docs/xetal-asks.md`, DS3) and
X_eTaL-algorithms (`docs/xetal-asks.md`, X1), with the same text, as
one ask: the X_eTaL ledger can take it as a single row with both
numbers. Kind: speed (a runtime change; no syntax, type or semantic
change). Priority: the first of the two runtime asks research2
(section 11) names; X1's sibling X2 (constant-stack tail calls) is
separate.

**What is slow.** On the pinned bee71d5 every `v a_mend (i, x)` and
every `s c_at x` copies the whole array, also when nothing else can
see the old one and also when it rebinds a `!` variable
(`w! := w! a_mend (i, x)`). So one write or one push is O(n), and a
structure or algorithm built from n of them is O(n^2): every
array-backed push, heap sift, union-find link, Fenwick update and
textbook swap is O(n) slower than the operation it teaches. `d_rop`
is already a view (n pops of `-1 d_rop s` grow linearly).

**Benchmarks** (natively, `xetal run`, an Apple Silicon Mac):

Pushes by `c_at`, and the same loop writing by `a_mend` (from
X_eTaL-data-structures):

```
u:f_ill := { (s, k) -> k = 0 ? s; u:f_ill (s c_at k, k - 1) }
t_ally u:f_ill (0 t_ake 0, 32000)
```

| n | loop alone | `c_at` | `a_mend` (`s a_mend (k, k)` into a vector of n) |
| - | ---------- | ------ | ----------------------------------------------- |
| 8,000 | 0.02 s | 0.33 s | 0.41 s |
| 16,000 | 0.05 s | 1.29 s | 1.59 s |
| 32,000 | 0.09 s | 4.97 s | 6.10 s |

n writes by `a_mend` into an n-item array (from X_eTaL-algorithms,
`docs/audit.md` A3, repro `audit/a3-amend.xtl`; a `!` variable
measured the same, 5.9 s at 32,000):

| n | n writes by `a_mend` | the same loop, no writes |
| - | -------------------- | ------------------------ |
| 2,000 | 0.04 s | 0.01 s |
| 8,000 | 0.54 s | 0.02 s |
| 32,000 | 7.9 s | 0.08 s |
| 128,000 | 128 s | 0.32 s |

**What is asked.** Reuse the storage in place when no live reference
can observe the old value (a reference count of one, or a uniqueness
analysis: X_eTaL's choice), for `a_mend` and for extending by `c_at`.

**What must not change** (research2 section 7):

- Value semantics: after `v2 := v1 a_mend (2, 99)`, `v1` is unchanged
  whenever it is still reachable; aliases and old versions see
  nothing. Persistence is the point of both repositories' structures.
- Views hold their buffer: a `d_rop` view shares storage, so a unique
  view is not by itself safe to extend or amend in place (offsets and
  retained slices count).
- Reuse makes a write O(1); an append is amortized O(1) only with
  spare capacity and geometric growth as well.

**Accepted when:**

1. The tables above grow linearly in n: 32,000 pushes by `c_at`, and
   32,000 writes by `a_mend` (on a recursive parameter and on a `!`
   variable), each within a small factor of the loop alone.
2. Persistence still holds: a program that keeps an old version, then
   updates the new one, still sees the old one unchanged (both
   repositories' laws tests do this: Stack, Queue, Deque, Ring laws in
   X_eTaL-data-structures keep earlier versions and check them after
   later operations).
3. Every baseline of both repositories is unchanged at the new pin.

**Workaround until then:** batch where an algorithm allows
(`st:p_ushAll`: one copy for many items); libraries report operation
counts (the textbook complexity) and every page states the measured
cost on the pinned runtime.

### DS4: reading one item costs the whole array

Found measuring Heap, 2026-11-29, on bee71d5 (natively, `xetal run`).
20000 reads of one item of a vector of n Ints, in a recursive loop:

```
p := (r_ange 64000) a_mend (1, 5)
u:r_ec := { (k, t) -> k = 0 ? t; u:r_ec (k - 1, t + 1 s_elect p) }
u:r_ec (20000, 0)
```

| the vector | n | 20000 reads |
| ---------- | - | ----------- |
| `(r_ange n) a_mend (1, 5)` | 16000 | 1.00 s |
| `(r_ange n) a_mend (1, 5)` | 32000 | 1.51 s |
| `(r_ange n) a_mend (1, 5)` | 64000 | 3.16 s |
| `r_ange n` (not amended) | 64000 | 0.07 s |
| `(r_ange n) a_mend (1, 5)`, by `f_irst p` | 64000 | 2.98 s |
| the same, by `f_irst (k + 100) d_rop p` (a view) | 64000 | 9.41 s |
| the same vector passed as an argument and not read | 64000 | 0.11 s |

Measured again 2026-12-01 at bcdd353, building GraphCSR, with the
vector made other ways (the same loop, n = 64000):

| the vector | 20000 reads |
| ---------- | ----------- |
| `r_ange n` | 0.18 s |
| `(r_ange n) s_elect r_ange n` | 0.24 s |
| `1 + r_ange n` | 0.22 s |
| `g_rade r_ange n` | 2.98 s |
| `(1 + 7 * r_ange n) m_od n` | 3.11 s |

So the cost is in the read, it grows with the vector's length (about
45 ns an item at 64000), and it does not depend on where the vector
is held (a global or an argument). It is not particular to `a_mend`
and `c_at`: a `g_rade` result or an arithmetic one (`m_od`) reads as
slowly. Only the vectors that may still be ranges read quickly
(`r_ange`, `1 + r_ange`, a range selected by a range), so it looks as
if a read of one item of any array held as stored items costs its
length (a copy or a conversion on each read?); that is a guess for
X_eTaL to confirm, not a finding. Expected: reading one item by
position is O(1) whatever made the array. It is filed as speed
(possibly a bug) because no semantics change.

Effect here: a heap pop reads two keys a level, O(log n) reads, and
costs four times an insertion (Heap's page: 38.97 s for 16000 pops);
any textbook loop that reads `i s_elect v` (a binary search, a
union-find walk, a Fenwick query) is O(n) a read. Accepted when the
loop above takes about the same time for every vector of the table.
X_eTaL-algorithms' textbook loops read the same way; it cites DS4
rather than filing it again (decided with the user, 2026-12-01). DS3
and X1 became one combined ask only because both repositories had
already filed it independently.

### DS5: a scan of Floats takes O(n^2)

Found building Prefix, 2026-12-05, on bcdd353 (natively, `xetal run`,
starting xetal included):

```
k := r_ange 16000
f_irst -1 t_ake '+ s_\ f_loat k m_od 7
```

| `'+ s_\` of | n | time |
| ------------ | - | ---- |
| Floats | 1000 | 0.30 s |
| Floats | 2000 | 0.73 s |
| Floats | 4000 | 3.97 s |
| Floats | 8000 | 16.30 s |
| Floats | 16000 | 56.22 s |
| Ints | 16000 | 0.18 s |
| Ints | 1024000 | 0.45 s |

Doubling n multiplies the time by about four for Floats, and Ints
stay linear. A guess for X_eTaL to confirm: the reference defines a
scan as every running reduce, and a reduce folds from the right
(`'- r_/ 1 2 3` is 1 - (2 - 3)), so for an operation that is not
associative (Float addition, by rounding) each running result is a
fold of its own, O(n) each; Int addition is associative, so the scan
can accumulate. Expected: a scan of Floats in O(n), for example by
accumulating left to right for `+` and `*` (equal to the right fold up
to rounding) or by a scan whose order is documented as left to right.
Which of those is X_eTaL's choice: the ask is only that a running sum
of Floats not be quadratic.

Workaround: Prefix's running sums are by doubling (Hillis and Steele):
log2 n rounds, each adding to every item the one d places before it,
all whole-array operations; 1024000 Floats in about 1 s. Its rounding
differs from both folds (it adds in a tree), which the laws allow for
(`ch:n_ear`). It is used for Ints too, where it is about twice as slow
as `'+ s_\` (0.88 s against 0.45 s for 1024000) but keeps one code
path for both.

### DS2: amend (landed)

X_eTaL has no indexed assignment (M1), so "this array with item i
replaced" was a select over a catenation:
`((r_ange n) + (n + 1 - r_ange n) * i = r_ange n) s_elect v c_at x`.
X_eTaL G3 (step 149) added `v a_mend (positions, values)`, in the
pinned bee71d5 (`10 20 30 40 a_mend (2 4, 99 98)` is `10 99 30 98`).
It copies the array on the pinned runtime (measured: DS3).

### DS1: recursive types (dropped)

Filed while planning, dropped the same day by the policy above. SICP
builds a list from pairs: `cons x l` is a pair of an item and a list.
A pair is a tuple and can be boxed, but the type of a list of any
length would then contain itself, and X_eTaL's types are finite:

```
u:c_ons := { x l -> e_nclose (x, l) }
u:f_romVec := { v -> 0 = t_ally v ? 0; (f_irst v) u:c_ons u:f_romVec 1 d_rop v }
u:f_romVec 1 2 3
```

```
error[type-mismatch]: expected a number, found Box (a, b)
```

That is the intended behavior, not a defect, and no ask follows from
it. The SICP list keeps its interface and changes its representation:
IndexedList (live) is `(values, links, head, free)`: `c_dr` moves the
head and frees its cell, `c_ons` takes a free cell or adds one, all
finite types (the repro above still fails the same way at bcdd353,
rechecked 2026-12-01); its page shows the
nested-pair form above and says why X_eTaL does not take it. A macro
cannot get round this (it expands to ordinary code, which the same
checker types), and none is used.
