# Asks for X_eTaL-libraries

What the data structures need from
[X_eTaL-libraries](https://github.com/softwarewrighter/X_eTaL-libraries),
the sibling repository this one imports from (plan A3: reuse before
writing). This repository does not change X_eTaL-libraries: each ask
is filed here (and taken to `../X_eTaL-libraries`), the library here
uses the workaround noted below, and the workaround is removed when
the ask lands in the pinned commit (`LIBRARIES_COMMIT`, now c7e812e).

Asks of X_eTaL itself are in [`xetal-asks.md`](xetal-asks.md); what
X_eTaL-algorithms asks of this repository is in
[`X_eTaL-algorithms-asks.md`](X_eTaL-algorithms-asks.md).

Each entry: status (open, filed, landed, dropped), kind (speed, bug
or feature), which libraries here need it, why, a minimal repro, and
the workaround in use.

## The asks

| # | Status | Kind | Ask | Libraries | Workaround |
| - | ------ | ---- | --- | --------- | ---------- |
| XL1 | open | speed | Numbers' `g_cd` (and `l_cm`, which calls it) on whole arrays: Euclid's algorithm on every pair at once, not one pair at a time through `e_ach` | Rational (lowest terms after every operation) | a private copy in Rational (`h:g_cd`, `h:e_uclid`) |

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
