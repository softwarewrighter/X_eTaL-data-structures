# Rational

Exact rational numbers as a pair of Int arrays (numerators,
denominators) in lowest terms: one number and a batch are the same
representation, and arithmetic works on a whole batch at once.

```
"ra:" u_se< "Rational"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Rational.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, laws, measured costs, provenance |
| [`demos/`](demos/) | programs that use it: `egyptian.xtl`, Egyptian fractions by the greedy method; `continued.xtl`, continued fractions and their convergents |
| [`tests/`](tests/) | reg-rs baselines: the test programs (`basics.xtl`, `laws.xtl`, two error cases), the pinned export types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo Rational         # run its demos
just run Rational          # run its test programs
just test-lib Rational     # check every baseline
```
