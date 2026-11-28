# Changes

Every commit, newest first, grouped by day. Times are Pacific
(UTC-08:00), as committed.

Categories: `feat` new capability, `fix` a bug or wrong behavior,
`refactor` structure without behavior change, `test` tests only,
`build` build and tooling, `lib` a library or a change to one, `docs`
documentation, `plan` saga planning and reordering, `release`
milestone release, `chore` agentrail bookkeeping (step complete, saga
archive), `vendor` a move of the pinned X_eTaL or X_eTaL-libraries.

## 2026-11-28

- `docs` X_eTaL stays scalars, arrays and tuples (the user's decision, from "Keeping X_eTaL Simple", archived as docs/research2.pdf, as in X_eTaL-algorithms): plan A13; docs/xetal-asks.md gets the policy and the table of what is not asked (recursive types, records, sum types, nominal tags, native handles, dispatch) with what is used instead; DS1 (recursive types) dropped, the nested-pair repro kept as the reason; DS3 restated as a runtime optimization (storage reused only when no live reference, view included, can see it; appends need spare capacity and geometric growth) and written, at the user's request, as one combined ask with X_eTaL-algorithms' X1: the same Details text in both repositories' asks files (committed there as d999708), both benchmarks and the acceptance criteria (linear timings, persistence, every baseline of both unchanged), for the X_eTaL ledger to take as one row. Catalog: ConsList folded into IndexedList (SICP's `c_ons`, `c_ar`, `c_dr` over index arrays), BinaryTree as `(values, left, right, root)`. docs/X_eTaL-algorithms-asks.md answers their revision 86a2832: C10 accepted, their coming DS6 (binary tree in parallel arrays) noted as BinaryTree. CLAUDE.md rule 6; README docs list. Step 8's prompt follows.

- `docs` README links the companion X_eTaL-algorithms: a row in the ecosystem table (its live page coming), a paragraph on how it uses these libraries (pinned, through exports, never the reverse), and a Related Projects section.

- `feat` Site footer as the other X_eTaL live demos': copyright, MIT License, the repository, the cross-reference, the pinned X_eTaL and X_eTaL-libraries commits, and build (host, short sha, UTC timestamp) from site/build.rs (rebuilt when the branch's ref moves, not only HEAD).

- `lib` Queue (`qu:`), Deque (`dq:`) and Ring (`rg:`), answering X_eTaL-algorithms' alg DS1. Queue and Deque are two stacks (a pair, front reversed then back; the deque splits the other side in half when an end runs out); Ring is (buffer, head, count) of fixed shape, pushed by `a_mend`, its items the rotation `count t_ake (head - 1) o_- buffer`. Measured first: two stacks are about 3.6 times faster than one vector (a push copies only the back), all three still O(n^2) by DS3. Types tied by never-run guard lambdas so each pair or triple is one type (`(a, a)`, `(a, Int, Int)`); helpers defined above their first use. Tests: basics, laws (FIFO, LIFO at either deque end, FIFO across the ring's wrap, sizes, persistence, `v_alid?`), seven error cases; demos: round-robin scheduling with a queue of rows, the sliding-window maximum by a monotonic deque checked against X_eTaL-libraries' `w_indows`, a moving mean over a ring; reference pages with the measurements. Right-to-left evaluation caught twice (`h - 1 + c` is `h - (1 + c)`), by the laws. The site lists the three; README, plan and the asks file updated. Baselines created and reviewed.

- `feat` The live site (site/): X_eTaL-libraries' Yew/WASM site adapted (branding, X_eTaL-libraries' sources embedded in the browser store so imports work, its ray-tracing gallery off), every library's demos runnable and editable, its reference, source and types; `?run` in an address runs the named demo on load. Scripts build-pages, publish-pages, pages-inputs, serve-pages, doc-site (xetal doc into pages/doc), browser-check (every demo page in headless Chrome must show its recorded first line, no error; checked to fail without `?run`); recipes pages, doc, publish, serve (8491), serve-pages, browser-check, check-live; the gate runs the site's native tests, its wasm32 check, builds pages/ and runs the browser check. Stack's min-stack prose became a plain comment (it documented no definition: doc-unattached). Published to gh-pages.

- `plan` X_eTaL-algorithms' asks of this repository answered in docs/X_eTaL-algorithms-asks.md (contract C1-C9 accepted; alg DS0 landing with Stack; the stack part of alg DS1 available, with how Stack's names and argument order map to the ask). Saga 1 reordered: after the site, Queue/Deque/Ring (alg DS1), Heap (alg DS2), UnionFind (alg DS3) and GraphCSR (alg DS4) come before IndexedList, Rational and Interval; the site step keeps its shell separable for the shared trace shape (alg DS5).

- `lib` Stack (`st:`): a persistent stack, top at the end of an array, generic over element type and rows (a stack of vectors is a matrix): `e_mpty`, `f_rom`, `i_tems`, `p_ush`, `p_ushAll` (one copy for many), `p_op` (a pair), `p_eek`, `r_est`, `s_ize`, `e_mpty?`, `v_alid?` (rank 1 or more), `error[empty-stack]`; a min-stack as (items, minima) whose invariant `st:m_inValid?` is the scan `'m_in s_\ items`. Tests: basics, eleven laws and the min-stack as Check reports, three error cases, pinned types; demos: balanced brackets, an undo history as a stack of rows; the reference page with measured costs. Measuring found every `c_at` and `a_mend` copies the array (n pushes take O(n^2): 4.97 s for 32000) while `d_rop` is a view (n pops linear: 0.05 s), filed as ask DS3 (update in place when nothing else holds the array). Baselines created and reviewed.

- `docs` README header as X_eTaL-demos': the X_eTaL logo and the live-demo link (images/ copied from X_eTaL-demos, tracked).

- `build` Repository scaffold: X_eTaL pinned at bee71d5 (newer than X_eTaL-libraries' 8c49bd8, for `a_mend`; the ten sibling libraries imported here re-run identically at it) and X_eTaL-libraries at c7e812e; scripts adapted from X_eTaL-libraries (`xt` puts this repository's libraries on `XETAL_PATH` before the sibling's, `libs.py check` refuses a name that would shadow a sibling library), library template, justfile, gate (pinned X_eTaL, every library's reg-rs baselines, spelling, ASCII markdown), CLAUDE.md with the agentrail briefing (AGENTS.md a symlink), README, docs/plan.md (A1-A12, the catalog, the roadmap), docs/xetal-asks.md (DS1 recursive types for a SICP cons list; DS2 amend, landed), the research renamed docs/research.pdf (it was a PDF named .txt), and the foundation saga.

- `docs` Initial empty README (already pushed).
