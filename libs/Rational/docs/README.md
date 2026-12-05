# Rational

Exact rational numbers as a pair of Int arrays, numerators and
denominators, in lowest terms. One number and a batch of numbers are
the same representation, and arithmetic works on a whole batch at
once.

```
"ra:" u_se< "Rational"
```

Put each library's `src/` directory on `XETAL_PATH` (`just path`
prints them; see the [README](../../../README.md)); `ra:` is the
recommended alias. Rational imports X_eTaL-libraries' Numbers for the
least common multiple; its greatest common divisor is a private
whole-array copy (below, Costs).

## The idea

A rational is two parts (n, d) of one shape: item i is the number
`(i s_elect n) / i s_elect d`. Every result is in lowest terms, with
the sign in the numerator and the denominator positive (0 is 0/1), so
each number has exactly one form and two numbers are equal exactly
when their parts are.

This is SICP's abstraction barrier (section 2.1.1): only `ra:m_ake`
and the selectors `ra:n_umer` and `ra:d_enom` know the
representation, and the arithmetic goes through them. In X_eTaL the
barrier costs nothing for batches: because the parts are arrays,
`a ra:p_lus b` adds whole batches item by item, and a single number
pairs with every item, as `1 + v` does.

```
      ra:s_how (1 ra:m_ake 2) ra:p_lus 1 ra:m_ake 3
5/6
      b := 1 ra:m_ake r_ange 6
      ra:s_how b
1 1/2 1/3 1/4 1/5 1/6
      ra:s_how b ra:p_lus 1 ra:m_ake 2
3/2 1 5/6 3/4 7/10 2/3
      ra:s_how ra:t_otal b
49/20
```

Numerators and denominators are X_eTaL's 64-bit Ints, so a result, or
the product of two denominators on the way to one, past about 9.2e18
stops with `error[integer-overflow]`: the harmonic sum
1 + 1/2 + ... + 1/40 fits, and the one to 1/50 does not. Big whole
numbers are X_eTaL-libraries' ask X6, on X_eTaL's wish list.

## Functions

| Function | Type | What |
| -------- | ---- | ---- |
| `n ra:m_ake d` | `Int -> Int -> R` | the rationals n/d, item by item, in lowest terms |
| `ra:i_nteger n` | `Int -> R` | the whole numbers n as rationals, n/1 |
| `ra:n_umer r` | `R -> Int` | the numerators (the sign is here) |
| `ra:d_enom r` | `R -> Int` | the denominators, all positive |
| `a ra:p_lus b` | `R -> R -> R` | the sums |
| `a ra:m_inus b` | `R -> R -> R` | the differences a - b |
| `a ra:t_imes b` | `R -> R -> R` | the products |
| `a ra:o_ver b` | `R -> R -> R` | the quotients a / b |
| `ra:n_egative r` | `R -> R` | the negatives |
| `ra:t_otal r` | `R -> R` | the sum of every item, one rational (0 for an empty batch) |
| `a ra:s_ame? b` | `Truthy a => R -> R -> a` | whether the numbers are equal, item by item |
| `a ra:c_ompare b` | `R -> R -> Int` | -1, 0 or 1 as a is below, equal to or above b |
| `a ra:l_ess? b` | `Truthy a => R -> R -> a` | whether a is below b |
| `ra:s_how r` | `R -> Char` | the text: `3/4`, or `3` for a whole number; a batch's items separated by spaces |
| `ra:t_oFloat r` | `R -> Float` | the nearest Floats, for printing and plotting |
| `ra:v_alid? r` | `R -> Int` | the invariant: parts of one shape, denominators positive, lowest terms |

R is `(Int, Int)`; `../tests/types.rgt` pins the exact types.

Arithmetic and comparing never use Floats: `ra:c_ompare`
cross-multiplies, which is exact because denominators are positive.
`ra:t_otal` puts every numerator over the least common multiple of the
distinct denominators and adds them at once.

`ra:m_ake` with a denominator of 0, and `ra:o_ver` by 0, stop with
`error[zero-denominator]`, naming the function.

## Examples

From `../tests/basics.xtl`:

```
      ra:s_how 6 ra:m_ake -8
-3/4
      ra:s_how 0 ra:m_ake -5
0
      (1 ra:m_ake 2) ra:c_ompare b
-1 0 1 1 1 1
      ra:s_how (r_ange 6) ra:m_ake 4
1/4 1/2 3/4 1 5/4 3/2
      ra:t_oFloat 1 ra:m_ake 8
0.125
```

## Laws

`../tests/laws.xtl` checks, on batches of 60 sample numbers:

- `p_lus` and `t_imes` commute and associate, and `t_imes`
  distributes over `p_lus`.
- 0 and 1 are identities; `a - a` and `a + -a` are 0; `a - b` is
  `a + -b`; for b not 0, `(a / b) * b` is a and `b / b` is 1.
- Lowest terms are unique: `k n / k d` makes the same parts as `n / d`.
- Every result is valid: lowest terms, sign in the numerator.
- `c_ompare` agrees with comparing Floats and with the sign of
  `a - b`.
- `t_otal` equals adding the items one at a time.

## Costs

Measured on the pinned X_eTaL (bcdd353, `xetal run` natively, an
Apple Silicon Mac). The times include starting xetal, about 0.15 s,
and making the batches.

| Work | Time |
| ---- | ---- |
| `a ra:p_lus b`, batches of 16000 | 0.17 s |
| `a ra:p_lus b`, batches of 128000 | 0.56 s |
| `a ra:p_lus b`, batches of 1024000 | 4.01 s |
| `ra:t_otal` of 16000 | 0.14 s |
| `ra:t_otal` of 128000 | 0.22 s |
| `ra:t_otal` of 1024000 | 1.13 s |
| 16000 single numbers added one at a time | 0.87 s |
| `ra:s_how` of a batch of 4000 | 1.04 s |

Most of the time goes to lowest terms, a gcd for every result.
X_eTaL-libraries' Numbers `g_cd` runs Euclid's algorithm one pair at a
time (`e_ach` of a recursive function), so Rational keeps a private
copy that runs it on the whole arrays: each round, every unfinished
pair takes one step and the finished ones drop out, so a round costs
the pairs still going. With Numbers' `g_cd`, `ra:p_lus` of 1024000
took 20.75 s and `ra:t_otal` of 1024000 3.52 s. Adopting the
whole-array form in Numbers is ask XL1
([`docs/xetal-libraries-asks.md`](../../../docs/xetal-libraries-asks.md));
when it lands, Rational imports it again. A single number uses
Euclid's plain recursion, which is faster for one pair, but its shape
handling makes one-at-a-time work about a third slower than with
Numbers' `g_cd` (0.87 s against 0.67 s for 16000). `ra:s_how` is for
reading: it joins the items' texts one at a time, reading one item a
step, which is O(n^2) on today's X_eTaL (ask DS4).

## Demos

- [`demos/egyptian.xtl`](../demos/egyptian.xtl): Egyptian fractions,
  sums of distinct unit fractions, by the greedy method: take the
  largest 1/k that fits and repeat on the rest. 4/13 is
  1/4 + 1/18 + 1/468, checked exactly. (5/121 by this method needs a
  denominator beyond 64-bit Ints and stops with an overflow.)
- [`demos/continued.xtl`](../demos/continued.xtl): continued
  fractions: the terms of 355/113 are Euclid's quotients 3 7 16, its
  convergents 3, 22/7 and 355/113; 89/55's convergents are ratios of
  Fibonacci numbers.

## Provenance

Written for X_eTaL-data-structures. The design is SICP's (Abelson and
Sussman, section 2.1.1, rational numbers behind constructors and
selectors); Egyptian fractions by the greedy method are Fibonacci's
(Liber Abaci, 1202); continued fractions as in Hardy and Wright,
chapter 10. No code or text was copied.
