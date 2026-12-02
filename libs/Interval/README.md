# Interval

Interval arithmetic: numbers known only between a low and a high
bound, as a pair of Float arrays (lows, highs), one interval or a
whole batch at once.

```
"iv:" u_se< "Interval"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Interval.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, laws, measured costs, provenance |
| [`demos/`](demos/) | a program that uses it: `resistors.xtl`, two resistors in parallel and why equal formulas give different intervals |
| [`tests/`](tests/) | reg-rs baselines: the test programs (`basics.xtl`, `laws.xtl`, two error cases), the pinned export types (`types.rgt`) and the demo (`demo-resistors.rgt`) |

```bash
just demo Interval         # run its demo
just run Interval          # run its test programs
just test-lib Interval     # check every baseline
```
