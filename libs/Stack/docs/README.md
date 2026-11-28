# Stack

A persistent stack, last in first out, its top at the end of an array;
and a min-stack that also knows its least item.

```
"st:" u_se< "Stack"
```

Put each library's `src/` directory on `XETAL_PATH` (`just path`
prints them; see the [README](../../../README.md)); `st:` is the
recommended alias.

## The idea

In a language with pointers a stack is a linked list or a growable
buffer that changes in place. X_eTaL's values never change, so a stack
here is an array, bottom first, and every operation gives a new array:
`x st:p_ush s` is `s c_at x`. Two things follow for free:

- Persistence: the old stack is still there after a push, so undo is
  keeping the old value (the `undo` demo keeps a history this way).
- Genericity: X_eTaL's types are rank-erased, so the same functions
  work for numbers, characters, boxes, and rows: a stack of vectors is
  a matrix, one row per item, with no generics in the library.

Only these functions know the representation (SICP's abstraction
barrier): `st:f_rom` and `st:i_tems` are the identity today, and
exist so a program never depends on that.

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `st:e_mpty x` | `a -> a` | an empty stack whose items are like x's items (an empty array needs a sample of its kind) |
| `st:f_rom v` | `Any a => a -> a` | the stack of the items of v, the last on top |
| `st:i_tems s` | `Any a => a -> a` | the items, bottom first |
| `x st:p_ush s` | `a -> a -> a` | s with x on top |
| `v st:p_ushAll s` | `a -> a -> a` | s with each item of v pushed in order, in one copy |
| `st:p_op s` | `a -> (a, a)` | the pair (s without its top, the top) |
| `st:p_eek s` | `a -> a` | the top |
| `st:r_est s` | `a -> a` | s without its top |
| `st:s_ize s` | `a -> Int` | how many items |
| `st:e_mpty? s` | `Truthy b => a -> b` | whether it holds none |
| `st:v_alid? s` | `Truthy b => a -> b` | the invariant: an array of rank 1 or more |

`st:p_op`, `st:p_eek` and `st:r_est` of an empty stack stop with
`error[empty-stack]`, naming the operation.

### Min-stack

A min-stack is a pair (items, minima): item k of the minima is the
least of the first k items, so the least item is on top of the minima
and is still right after a pop. Its invariant is one array expression:
the minima are the running minimum, `'m_in s_\ items`. The min-stack
keeps that scan up to date one push at a time, the incremental form
of a whole-array computation; `st:m_inFrom` builds it whole.

| Function | Type | What |
| -------- | ---- | ---- |
| `st:m_inEmpty x` | `a -> (a, a)` | an empty min-stack whose items are like x's |
| `st:m_inFrom v` | `Num a => a -> (a, a)` | the min-stack of the items of v (one scan) |
| `x st:m_inPush m` | `Num a => a -> (a, a) -> (a, a)` | m with x on top |
| `st:m_inPop m` | `(a, b) -> ((a, b), a)` | the pair (m without its top, the top) |
| `st:m_inPeek m` | `Any b => (a, b) -> a` | the top item |
| `st:m_inimum m` | `Any a => (a, b) -> b` | the least item |
| `st:m_inItems m` | `(Any a, Any b) => (a, b) -> a` | the items, bottom first |
| `st:m_inValid? m` | `(Num a, Truthy b) => (a, a) -> b` | the invariant: minima match the running minimum |

The min-stack is for numbers (`m_in` is numeric).

## Examples

From `../tests/basics.xtl`:

```
      s := 30 st:p_ush 20 st:p_ush st:f_rom 10
      st:i_tems s
10 20 30
      st:p_op s
(10 20, 30)
      st:i_tems 40 50 st:p_ushAll s
10 20 30 40 50
      st:p_op "xyz"
(xy, z)
      r := 7 8 9 st:p_ush 4 5 6 st:p_ush st:e_mpty 1 3 r_eshape 0
      st:p_eek r
7 8 9
```

From `../tests/minstack.xtl`:

```
      m := 2 st:m_inPush 1 st:m_inPush 4 st:m_inPush 3 st:m_inPush st:m_inEmpty 0
      m
(3 4 1 2, 3 3 1 1)
      st:m_inimum m
1
```

## Laws

`../tests/laws.xtl` checks, on sample stacks: a pop after a push gives
back the item and the stack; a peek is the last push; a push adds one
to the size; the empty stack has size 0; `st:v_alid?` after every
operation; persistence (an old stack is
unchanged by later pushes); `p_ushAll` is pushes in order; pops come
out in reverse. `../tests/minstack.xtl` checks the min-stack invariant
after pushes and after pops.

## Costs

Measured on the pinned X_eTaL (bee71d5, `xetal run` natively, an
Apple Silicon Mac), n pushes in a recursive loop starting from an
empty stack, and n pops in a loop starting from `r_ange n`, against
the same loop doing neither:

| n | loop alone | n pushes (`c_at`) | n pops (`d_rop`) |
| - | ---------- | ----------------- | ---------------- |
| 2000 | 0.01 s | 0.03 s | |
| 4000 | 0.02 s | 0.09 s | |
| 8000 | 0.02 s | 0.33 s | 0.02 s |
| 16000 | 0.05 s | 1.29 s | 0.03 s |
| 32000 | 0.09 s | 4.97 s | 0.05 s |

Pops are cheap: n pops grow linearly (about 1.5 microseconds each), as
`d_rop` gives a view of the array rather than a copy. Pushes are not:
doubling n quadruples the time, so each push copies the whole stack, a
push is O(n) (about 10 ns an item copied) and n pushes O(n^2), not the
O(1) of a textbook stack. What would
change it is an update in place when nothing else holds the old array
(ask DS3 in [`docs/xetal-asks.md`](../../../docs/xetal-asks.md)); the
array-first answer available today is to push many items at once,
`v st:p_ushAll s`, one copy for all of them.

## Demos

- [`demos/brackets.xtl`](../demos/brackets.xtl): balanced brackets,
  each opener pushed and popped by its closer.
- [`demos/undo.xtl`](../demos/undo.xtl): an undo history as a stack of
  rows; each edit pushes the old setting, undo pops it back.

## Provenance

Written for X_eTaL-data-structures from the standard definition of a
stack (any data structures text) and SICP's abstraction barriers
(section 2.1); the min-stack is the well-known auxiliary-minimum
construction. No code was copied.
