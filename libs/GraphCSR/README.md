# GraphCSR

Directed graphs in compressed sparse row form, built from edge lists:
offsets, targets and weights.

```
"gr:" u_se< "GraphCSR"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `GraphCSR.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, laws, measured costs, provenance |
| [`demos/`](demos/) | programs that use it: `degrees.xtl`, degrees from the offsets; `roads.xtl`, a road map and a breadth-first search |
| [`tests/`](tests/) | reg-rs baselines: the test programs (`basics.xtl`, `laws.xtl`, three error cases), the pinned export types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo GraphCSR         # run its demos
just run GraphCSR          # run its test programs
just test-lib GraphCSR     # check every baseline
```
