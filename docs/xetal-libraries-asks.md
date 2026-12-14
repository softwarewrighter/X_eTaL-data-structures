# Asks for X_eTaL-libraries

What the data structures need from
[X_eTaL-libraries](https://github.com/softwarewrighter/X_eTaL-libraries),
the sibling repository this one imports from (plan A3: reuse before
writing). This repository does not change X_eTaL-libraries: each ask
is filed here (and taken to `../X_eTaL-libraries`), the library here
uses the workaround noted below, and the workaround is removed when
the ask lands in the pinned commit (`LIBRARIES_COMMIT`, now ce4d208).

Asks of X_eTaL itself are in [`xetal-asks.md`](xetal-asks.md); what
X_eTaL-algorithms asks of this repository is in
[`X_eTaL-algorithms-asks.md`](X_eTaL-algorithms-asks.md).

Each entry: status (open, filed, landed, dropped), kind (speed, bug
or feature), which libraries here need it, why, a minimal repro, and
the workaround in use.

## The asks

| # | Status | Kind | Ask | Libraries | Workaround |
| - | ------ | ---- | --- | --------- | ---------- |
| XL1 | landed (ce4d208) | speed | Numbers' `g_cd` (and `l_cm`, which calls it) on whole arrays: Euclid's algorithm on every pair at once, not one pair at a time through `e_ach` | Rational (lowest terms after every operation) | none: Rational imports it again (its private `h:e_uclid` is gone) |
| XL2 | open | speed | Numbers' `g_cd` on a single pair: Euclid's plain recursion, as before XL1, when the arguments hold one pair | Rational (one number at a time, as its demos work) | a private shortcut in Rational (`h:g_cd` calls `h:p_air` for one pair, else `nu:g_cd`) |

## Details

### XL1: Numbers' g_cd on whole arrays

Decided with the user 2026-12-04: ask for it here, and use a private
copy in Rational until it lands.

Numbers' `a nu:g_cd b` is `a 'h:e_uclid e_ach b`: Euclid's algorithm
by recursion on two numbers, applied to the pairs one at a time. For a
batch that is one interpreted call per Euclid step of every pair.
Rational reduces every result to lowest terms, so its batch arithmetic
spent almost all its time there.

Euclid on whole arrays instead takes one step for every unfinished
pair at once. A round finishes the pairs whose second number is 0
(their gcd is the size of the first), writes them into the result with
one `a_mend`, and keeps only the others, so a round costs the pairs
still going and the number of rounds is the slowest pair's step count:

```
u:e_uclid := { (a, b, g, i) ->
  0 = t_ally i ? g
  z := b = 0
  d := w_here z
  r := w_here 0 = z
  c := r s_elect b
  u:e_uclid (c, (r s_elect a) m_od c, g a_mend (d s_elect i, a_bs d s_elect a), r s_elect i)
}
n := 128000
k := r_ange n
a := (k * 7919) m_od 100003
b := 1 + (k * 104729) m_od 99991
'+ r_/ 0 c_at u:e_uclid (a, b, 0 * a, r_ange n)
```

Measured on X_eTaL bcdd353 (`xetal run` natively, an Apple Silicon
Mac, best of two, starting xetal included):

| Work | `nu:g_cd` (c7e812e) | whole arrays |
| ---- | ------------------- | ------------ |
| 128000 pairs | 3.67 s | 0.65 s |
| 1024000 pairs | | 2.07 s |

For one pair the recursive form is faster (it does no array work), so
the private copy uses it when the batch has one item; Numbers could
do the same.

Rational's whole operations, before and after the private copy (same
measurements, its page has the rest):

| Work | with `nu:g_cd` | private copy |
| ---- | -------------- | ------------ |
| `ra:p_lus` on batches of 1024000 | 20.75 s | 4.01 s |
| `ra:t_otal` of 1024000 | 3.52 s | 1.13 s |
| 16000 single numbers added one at a time | 0.67 s | 0.87 s |

Workaround: `h:g_cd` and `h:e_uclid` in
`libs/Rational/src/Rational.xtl` (with `h:p_air` for one pair). When
Numbers' `g_cd` works on whole arrays in the pinned X_eTaL-libraries,
Rational goes back to importing it and drops the private copy.

Landed in X_eTaL-libraries ce4d208 (pinned 2026-12-13, with X_eTaL
b43a534, which it needs): 128000 pairs take 0.24 s and 1024000 take
1.42 s there. Rational now calls `nu:g_cd` for every batch and
`h:e_uclid` is gone. Measured here on the same inputs, best of three:
`ra:p_lus` on batches of 1024000 takes 3.64 s (3.46 s with the private
copy) and `ra:t_otal` of 1024000 1.11 s (1.00 s). One pair is XL2.

### XL2: Numbers' g_cd on a single pair

Found while taking XL1 (2026-12-13). Numbers' whole-array `g_cd` has
no shortcut for one pair, so code that works on one number at a time
pays the array work on every call. With every gcd through `nu:g_cd`,
16000 single Rational numbers added one at a time took 2.03 s; with
Euclid's plain recursion for a single pair, 0.87 s:

```
"nu:" u_se< "Numbers"
u:l_oop := { (s, i) -> i = 0 ? s; u:l_oop (s + (i * 7919) nu:g_cd 1 + i m_od 97, i - 1) }
u:l_oop (0, 16000)
```

This takes 1.52 s for its 16000 single gcds (X_eTaL b43a534,
X_eTaL-libraries ce4d208, starting xetal included).

Ask: when both arguments hold one pair (`1 = t_ally r_avel a + 0 *
b`), Numbers' `g_cd` uses the recursive form, keeping the shape.

Workaround: Rational's `h:g_cd` does exactly that and otherwise calls
`nu:g_cd`; `h:p_air` is the recursion. Both go when XL2 lands.
