# Queue

A persistent first-in first-out queue, kept as two stacks.

```
"qu:" u_se< "Queue"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Queue.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, laws, measured costs, provenance |
| [`demos/`](demos/) | programs that use it: `scheduler.xtl`, round-robin scheduling with a queue of rows |
| [`tests/`](tests/) | reg-rs baselines: the test programs (`basics.xtl`, `laws.xtl`, two error cases), the pinned export types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo Queue         # run its demos
just run Queue          # run its test programs
just test-lib Queue     # check every baseline
```
