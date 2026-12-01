# UnionFind

Disjoint sets: a parent vector with ranks, path compression and union
by rank, and an array formulation by pointer jumping.

```
"uf:" u_se< "UnionFind"
```

| Directory | What |
| --------- | ---- |
| [`src/`](src/) | the library, `UnionFind.xtl` |
| [`docs/`](docs/README.md) | the reference: every function, its type, examples, laws, measured costs, provenance |
| [`demos/`](demos/) | programs that use it: `pixels.xtl`, the connected regions of an image; `kruskal.xtl`, a minimum spanning tree |
| [`tests/`](tests/) | reg-rs baselines: the test programs (`basics.xtl`, `laws.xtl`, four error cases), the pinned export types (`types.rgt`) and the demos (`demo-*.rgt`) |

```bash
just demo UnionFind         # run its demos
just run UnionFind          # run its test programs
just test-lib UnionFind     # check every baseline
```
