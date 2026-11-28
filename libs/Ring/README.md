# Ring

A fixed-capacity circular buffer (a bounded queue) in one array of a fixed shape.

```
"rg:" u_se< "Ring"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Ring.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, laws, measured costs, provenance |
| [`demos/`](demos/) | programs that use it: `readings.xtl`, a moving mean over the last three readings |
| [`tests/`](tests/) | reg-rs baselines: the test programs (`basics.xtl`, `laws.xtl`, three error cases), the pinned export types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo Ring         # run its demos
just run Ring          # run its test programs
just test-lib Ring     # check every baseline
```
