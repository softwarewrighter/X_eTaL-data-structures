# Deque

A persistent double-ended queue, pushed and popped at both ends, kept as two stacks.

```
"dq:" u_se< "Deque"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Deque.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, laws, measured costs, provenance |
| [`demos/`](demos/) | programs that use it: `window-max.xtl`, the largest item of every window, by a monotonic deque and as one array expression |
| [`tests/`](tests/) | reg-rs baselines: the test programs (`basics.xtl`, `laws.xtl`, two error cases), the pinned export types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo Deque         # run its demos
just run Deque          # run its test programs
just test-lib Deque     # check every baseline
```
