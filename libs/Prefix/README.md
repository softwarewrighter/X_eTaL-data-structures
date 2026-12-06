# Prefix

Prefix sums and difference arrays: the sum of any run of items by one subtraction, and a batch of updates to runs of items applied all at once.

```
"px:" u_se< "Prefix"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Prefix.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, measured costs, provenance |
| [`demos/`](demos/) | programs that use it: `bookings.xtl`, a hotel's rooms taken each night and the cost of each stay; `weighted.xtl`, choosing items in proportion to their weights |
| [`tests/`](tests/) | reg-rs baselines: the test programs (`basics.xtl`, `laws.xtl`, two error cases), the pinned export types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo Prefix        # run its demos
just run Prefix         # run its test programs
just test-lib Prefix    # check every baseline
```
