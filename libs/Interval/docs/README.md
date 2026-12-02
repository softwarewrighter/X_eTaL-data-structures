# Interval

Interval arithmetic: each number is known only to lie between a low
and a high bound. An interval is a pair of Float arrays, lows and
highs, so one interval and a batch of intervals are the same
representation, and the arithmetic works on a whole batch at once.

```
"iv:" u_se< "Interval"
```

Put each library's `src/` directory on `XETAL_PATH` (`just path`
prints them; see the [README](../../../README.md)); `iv:` is the
recommended alias.

## The idea

An interval is two parts (l, h) of one shape: item i is every number x
with `(i s_elect l) <= x <= i s_elect h`. An operation on intervals
gives the interval that holds every result of the operation on
numbers taken from them: a sum runs from the sum of the lows to the
sum of the highs, and a product from the least to the greatest of the
four products of the bounds. As in SICP (section 2.1.4), only
`iv:m_ake` and the selectors `iv:l_ow` and `iv:h_igh` know the
representation.

```
      a := 1 iv:m_ake 2
      b := -1 iv:m_ake 3
      iv:s_how a iv:t_imes b
[-2.0, 6.0]
      iv:s_how a iv:m_inus a
[-1.0, 1.0]
      iv:s_how iv:w_ithPercent (6.8, 10)
[6.12, 7.4799999999999995]
```

`a - a` is not `[0, 0]`: the arithmetic cannot know that both
operands are the same number, so it allows them to differ (the
dependency problem). The demo shows what follows from that.

The bounds are Floats computed with ordinary rounding, as the 7.48
above shows; there is no outward rounding, so a bound can be off by a
rounding error. Interval arithmetic for proofs would round lows down
and highs up, which X_eTaL does not offer (and this library does not
need).

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `lo iv:m_ake hi` | `Num a, Num b => a -> b -> I` | the intervals from lo to hi, item by item (Ints or Floats) |
| `iv:p_oint x` | `Num a => a -> I` | the intervals holding just x |
| `iv:w_ithPercent (c, p)` | `(Num a, Num b) => (a, b) -> I` | center c, tolerance p percent of c either way |
| `iv:l_ow i` | `I -> Float` | the low bounds |
| `iv:h_igh i` | `I -> Float` | the high bounds |
| `iv:c_enter i` | `I -> Float` | the midpoints |
| `iv:w_idth i` | `I -> Float` | half the distance between the bounds (SICP's width) |
| `iv:p_ercent i` | `I -> Float` | the width as a percent of the center |
| `a iv:p_lus b` | `I -> I -> I` | the sums |
| `a iv:m_inus b` | `I -> I -> I` | the differences a - b |
| `a iv:t_imes b` | `I -> I -> I` | the products |
| `a iv:o_ver b` | `I -> I -> I` | the quotients a / b |
| `x iv:c_ontains? i` | `Truthy a => Float -> I -> a` | whether each number lies in its interval |
| `iv:s_how i` | `I -> Char` | the text, `[1.5, 2.0]`; a batch's items separated by spaces |
| `iv:v_alid? i` | `I -> Int` | the invariant: parts of one shape, each low at most its high |

I is `(Float, Float)`; `../tests/types.rgt` pins the exact types. A
single interval pairs with every item of a batch, as `1 + v` does.

`iv:m_ake` with a low bound above its high bound stops with
`error[bad-interval]`. `iv:o_ver` by an interval holding 0 stops with
`error[spans-zero]`: the quotient would be unbounded.

## Examples

From `../tests/basics.xtl`:

```
      c := ((r_ange 5) - 1) iv:m_ake r_ange 5
      iv:s_how c iv:t_imes 1 iv:m_ake 2
[0.0, 2.0] [1.0, 4.0] [2.0, 6.0] [3.0, 8.0] [4.0, 10.0]
      2.5 iv:c_ontains? c
0 0 1 0 0
      iv:s_how (2 iv:m_ake 4) iv:o_ver -2 iv:m_ake -1
[-4.0, -1.0]
```

## Laws

`../tests/laws.xtl` uses batches of 40 sample intervals, some
negative and some holding 0, and checks:

- For numbers x in a and y in b (the bounds, a point a third of the
  way, the center), `x + y`, `x - y`, `x * y` and `x / y` lie in
  `a + b`, `a - b`, `a * b` and `a / b` (b not holding 0 for the
  quotient).
- The bounds are reached: those of `a + b` and `a * b` are exact
  results at the bounds of a and b, so the intervals are no wider
  than they must be.
- Widths add under `p_lus` and `m_inus`.
- `p_lus` and `t_imes` commute.
- `a - a` holds 0 but is twice as wide as a.
- Every result is valid.

## Costs

Measured on the pinned X_eTaL (bcdd353, `xetal run` natively, an
Apple Silicon Mac). The times include starting xetal, about 0.15 s,
and making the batches.

| Work | Time |
| ---- | ---- |
| `a iv:t_imes b`, batches of 128000 | 0.28 s |
| `a iv:t_imes b`, batches of 1024000 | 0.91 s |
| `a iv:t_imes b`, batches of 8192000 | 5.43 s |
| `iv:s_how` of a batch of 1000 | 0.29 s |
| `iv:s_how` of a batch of 4000 | 2.91 s |

The arithmetic is a few whole-array operations, linear in the batch.
`iv:s_how` is for reading: it joins the items' texts one at a time,
reading one item of each part a step, which is O(n^2) on today's
X_eTaL (ask DS4 in [`docs/xetal-asks.md`](../../../docs/xetal-asks.md)).

## Demos

- [`demos/resistors.xtl`](../demos/resistors.xtl): two resistors in
  parallel, 6.8 ohms within 10 percent and 4.7 ohms within 5 percent.
  The combined resistance is `r1 r2 / (r1 + r2)` and also
  `1 / (1/r1 + 1/r2)`. Equal formulas for numbers, but the first names
  each resistor twice, and interval arithmetic lets the two
  occurrences differ: it gives [2.20, 3.49], 22.6 percent. The second
  names each once and gives [2.58, 2.97], 7.1 percent, the true range,
  which the demo checks at the corners. A batch then computes the
  exact formula for five tolerances at once.

## Provenance

Written for X_eTaL-data-structures. The design is SICP's (Abelson and
Sussman, section 2.1.4, an extended exercise on interval arithmetic,
and its exercises 2.14 to 2.16 on equal formulas); interval
arithmetic itself is Moore's (Interval Analysis, 1966). The demo's
resistors and its text are this library's own. No code or text was
copied.
