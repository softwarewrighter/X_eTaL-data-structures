# Ring

A fixed-capacity circular buffer (a bounded queue) in one array of a
fixed shape.

```
"rg:" u_se< "Ring"
```

Put each library's `src/` directory on `XETAL_PATH` (`just path`
prints them; see the [README](../../../README.md)); `rg:` is the
recommended alias.

## The idea

A ring is a triple (buffer, head, count). The buffer never changes
shape: the oldest item is at position head (from 1), and the items run
on from there, wrapping round, for count positions. A push writes one
cell (`a_mend`), a pop only moves the head, and the items in order
are one array expression, a rotation:
`count t_ake (head - 1) o_- buffer`. Its memory is fixed, which is
the reason to choose it: hardware FIFOs, the last k readings, a
structure of known shape for an accelerator.

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `rg:n_ew (n, x)` | `(Int, a) -> (a, Int, Int)` | an empty ring of capacity n whose items are like x |
| `rg:i_tems r` | `(a, Int, Int) -> a` | the items, oldest first |
| `x rg:p_ush r` | `a -> (a, Int, Int) -> (a, Int, Int)` | r with x after its newest item |
| `rg:p_op r` | `(a, Int, Int) -> ((a, Int, Int), a)` | the pair (r without its oldest item, the oldest item) |
| `rg:p_eek r` | `(a, Int, Int) -> a` | the oldest item |
| `rg:s_ize r` | `(a, Int, Int) -> Int` | how many items |
| `rg:c_apacity r` | `(a, Int, Int) -> Int` | how many it can hold |
| `rg:e_mpty? r` | `Truthy b => (a, Int, Int) -> b` | whether it holds none |
| `rg:f_ull? r` | `Truthy b => (a, Int, Int) -> b` | whether it holds as many as it can |
| `rg:v_alid? r` | `Truthy b => (a, Int, Int) -> b` | the invariant: capacity at least 1, head a position, count within capacity |

A push onto a full ring is `error[full-ring]`; a pop or peek of an
empty one `error[empty-ring]`; a capacity below 1 `error[bad-capacity]`.

## Examples

From `../tests/basics.xtl`, wrapping round:

```
      r := 3 rg:p_ush 2 rg:p_ush 1 rg:p_ush rg:n_ew (4, 0)
      r
(1 2 3 0, 1, 3)
      (s, x) := rg:p_op r
      t := 5 rg:p_ush 4 rg:p_ush s
      t
(5 2 3 4, 2, 4)
      rg:i_tems t
2 3 4 5
```

## Laws

`../tests/laws.xtl` checks: first in first out across the wrap; the
items are the rotation; sizes; the buffer keeps its shape;
persistence; `rg:v_alid?` after every operation; full and empty.

## Costs

Measured on the pinned X_eTaL (bee71d5, `xetal run` natively, an
Apple Silicon Mac): starting from a queue of n items, n rounds of two
pushes and one pop, for three representations:

| n | one vector (`c_at` to push, `1 d_rop` to pop) | two stacks (Queue, Deque) | ring of capacity n (Ring, `a_mend`) |
| - | --------------------------------------------- | ------------------------- | ----------------------------------- |
| 4000 | 0.61 s | 0.18 s | 0.15 s |
| 8000 | 2.39 s | 0.67 s | 0.56 s |
| 16000 | 9.40 s | 2.57 s | 2.15 s |

All three grow as n^2, because X_eTaL copies an array it extends or
amends (ask DS3 in [`docs/xetal-asks.md`](../../../docs/xetal-asks.md)):
a push copies what it extends. Two stacks are about 3.6 times faster
than one vector because a push copies only the back stack, which
empties every time the front runs out, while a pop is a view
(`d_rop`), not a copy. The amortized constant time of a textbook queue
waits on DS3; pushing many items at once (`p_ushAll`) is one copy.

On the pinned X_eTaL a push copies the whole buffer (`a_mend`), so it
costs the capacity, not one cell; a pop costs nothing but moving the
head. What a ring saves today is memory, not time.

## Demos

- [`demos/readings.xtl`](../demos/readings.xtl): the mean of the last
  three readings of a sensor, the oldest dropped when the ring is full.

## Provenance

Written for X_eTaL-data-structures from the standard circular buffer.
No code was copied.
