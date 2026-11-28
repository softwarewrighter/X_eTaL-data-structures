# Deque

A persistent double-ended queue, pushed and popped at both ends, kept
as two stacks.

```
"dq:" u_se< "Deque"
```

Put each library's `src/` directory on `XETAL_PATH` (`just path`
prints them; see the [README](../../../README.md)); `dq:` is the
recommended alias.

## The idea

A deque is a pair (front, back): the items in order are the front
reversed, then the back, so each end of the deque is the end of an
array, where a push appends and a pop is a view. When the side being
popped is empty, the other side is split in half and its half nearest
that end is moved over, so popping one end repeatedly costs one split
per halving, not one per pop. Persistent and generic, as Queue.

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `dq:e_mpty x` | `a -> (a, a)` | an empty deque whose items are like x's items |
| `dq:f_rom v` | `a -> (a, a)` | the deque of the items of v, the first at the front |
| `dq:i_tems d` | `(a, a) -> a` | the items, front first |
| `x dq:p_ushFront d` | `a -> (a, a) -> (a, a)` | d with x at the front |
| `x dq:p_ushBack d` | `a -> (a, a) -> (a, a)` | d with x at the back |
| `dq:p_opFront d` | `(a, a) -> ((a, a), a)` | the pair (d without its front item, the front item) |
| `dq:p_opBack d` | `(a, a) -> ((a, a), a)` | the pair (d without its back item, the back item) |
| `dq:p_eekFront d` | `(a, a) -> a` | the front item |
| `dq:p_eekBack d` | `(a, a) -> a` | the back item |
| `dq:s_ize d` | `(a, a) -> Int` | how many items |
| `dq:e_mpty? d` | `Truthy b => (a, a) -> b` | whether it holds none |
| `dq:v_alid? d` | `Truthy b => (a, a) -> b` | the invariant: both sides arrays of rank 1 or more, items of one shape |

Pops and peeks of an empty deque stop with `error[empty-deque]`,
naming the operation.

## Examples

From `../tests/basics.xtl`:

```
      d := 0 dq:p_ushFront 4 dq:p_ushBack dq:f_rom 1 2 3
      dq:i_tems d
0 1 2 3 4
      dq:p_eekBack d
4
```

## Laws

`../tests/laws.xtl` checks: pushed at the back and popped at the
front, items come out first in first out, and pushed and popped at
the back, last in first out; the same from the front; pops at both
ends; sizes; persistence; `dq:v_alid?` after every operation; a deque
of one item has it at both ends.

## Costs

The same representation as Queue, measured there:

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

## Demos

- [`demos/window-max.xtl`](../demos/window-max.xtl): the largest item
  of every window of k, by the one-pass monotonic deque (positions
  whose items decrease from front to back), and by one array
  expression, every window at once (X_eTaL-libraries' Lists): the two
  agree. The deque does O(n) work; the array expression O(nk), but in
  whole-array steps.

## Provenance

Written for X_eTaL-data-structures from the standard two-stack deque;
the sliding-window maximum is the well-known monotonic-deque
algorithm. No code was copied.
