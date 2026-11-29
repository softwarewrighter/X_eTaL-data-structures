# Heap

A binary min-heap priority queue: items with priorities, the least
priority taken first, ties taken in insertion order.

```
"pq:" u_se< "Heap"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `Heap.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, laws, measured costs, provenance |
| [`demos/`](demos/) | programs that use it: `topk.xtl`, the three largest readings of a stream; `merge.xtl`, merging sorted runs |
| [`tests/`](tests/) | reg-rs baselines: the test programs (`basics.xtl`, `laws.xtl`, three error cases), the pinned export types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo Heap         # run its demos
just run Heap          # run its test programs
just test-lib Heap     # check every baseline
```
