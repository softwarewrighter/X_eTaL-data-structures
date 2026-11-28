# Stack

A persistent stack, last in first out, its top at the end of an array; and a min-stack that also knows its least item.

```
"st:" u_se< "Stack"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Stack.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, measured costs, provenance |
| [`demos/`](demos/) | programs that use it: `brackets.xtl`, balanced brackets; `undo.xtl`, an undo history as a stack of rows |
| [`tests/`](tests/) | reg-rs baselines: the test programs (`basics.xtl`, `laws.xtl`, `minstack.xtl`, three error cases), the pinned export types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo Stack         # run its demos
just run Stack          # run its test programs
just test-lib Stack     # check every baseline
```
