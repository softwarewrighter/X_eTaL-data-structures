# IndexedList

Singly linked lists as parallel arrays: each cell is an index with a
value and a link to the next cell, and a free list of cells to reuse.
It is also SICP's list: `c_ons`, `c_ar`, `c_dr`, `n_ull?`.

```
"il:" u_se< "IndexedList"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `IndexedList.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, laws, measured costs, provenance |
| [`demos/`](demos/) | programs that use it: `lru.xtl`, a least-recently-used order of cached pages; `typing.xtl`, a line edited one character a cell |
| [`tests/`](tests/) | reg-rs baselines: the test programs (`basics.xtl`, `laws.xtl`, four error cases), the pinned export types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo IndexedList         # run its demos
just run IndexedList          # run its test programs
just test-lib IndexedList     # check every baseline
```
