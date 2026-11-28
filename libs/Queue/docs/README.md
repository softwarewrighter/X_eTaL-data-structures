# Queue

A persistent first-in first-out queue, kept as two stacks.

```
"qu:" u_se< "Queue"
```

Put each library's `src/` directory on `XETAL_PATH` (`just path`
prints them; see the [README](../../../README.md)); `qu:` is the
recommended alias.

## The idea

A queue is a pair (front, back). Items are pushed onto the end of the
back; they are popped from the end of the front, which holds the
oldest items reversed. When the front runs out, the back is reversed
into it. This is the classic functional queue (two lists), and in
X_eTaL it is faster than a single vector: a push copies only the array
it extends, the back, which empties at every reversal, and a pop is a
view of the front (see Costs). Like every structure here it is
persistent (old queues are unchanged) and generic: numbers,
characters, or rows (a queue of vectors is a pair of matrices).

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `qu:e_mpty x` | `a -> (a, a)` | an empty queue whose items are like x's items |
| `qu:f_rom v` | `a -> (a, a)` | the queue of the items of v, the first at the front |
| `qu:i_tems q` | `(a, a) -> a` | the items, front first |
| `x qu:p_ush q` | `a -> (a, a) -> (a, a)` | q with x at the back |
| `v qu:p_ushAll q` | `a -> (a, a) -> (a, a)` | q with the items of v pushed in order, in one copy |
| `qu:p_op q` | `(a, a) -> ((a, a), a)` | the pair (q without its front item, the front item) |
| `qu:p_eek q` | `(a, a) -> a` | the front item |
| `qu:s_ize q` | `(a, a) -> Int` | how many items |
| `qu:e_mpty? q` | `Truthy b => (a, a) -> b` | whether it holds none |
| `qu:v_alid? q` | `Truthy b => (a, a) -> b` | the invariant: both sides arrays of rank 1 or more, items of one shape |

`qu:p_op` and `qu:p_eek` of an empty queue stop with
`error[empty-queue]`, naming the operation.

## Examples

From `../tests/basics.xtl`:

```
      q := 30 qu:p_ush 20 qu:p_ush qu:f_rom 10
      qu:i_tems q
10 20 30
      qu:p_eek q
10
      (r, front) := qu:p_op q
      qu:i_tems r
20 30
```

## Laws

`../tests/laws.xtl` checks: pops come out in push order (FIFO); the
items equal the pushes; a peek after a push onto an empty queue is the
item; a push adds one, a pop takes one; pushes after pops keep the
order (across a reversal); persistence; `qu:v_alid?` after every
operation; `qu:f_rom` agrees with pushes.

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

## Demos

- [`demos/scheduler.xtl`](../demos/scheduler.xtl): round-robin
  scheduling; each task, a row (id, time needed), runs for one slice
  and goes to the back until it is done.

## Provenance

Written for X_eTaL-data-structures from the standard two-list
functional queue (described in Okasaki's *Purely Functional Data
Structures* and many texts). No code was copied.
