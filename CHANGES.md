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

- `docs` README header as X_eTaL-demos': the X_eTaL logo and the live-demo link (images/ copied from X_eTaL-demos, tracked).

- `build` Repository scaffold: X_eTaL pinned at bee71d5 (newer than X_eTaL-libraries' 8c49bd8, for `a_mend`; the ten sibling libraries imported here re-run identically at it) and X_eTaL-libraries at c7e812e; scripts adapted from X_eTaL-libraries (`xt` puts this repository's libraries on `XETAL_PATH` before the sibling's, `libs.py check` refuses a name that would shadow a sibling library), library template, justfile, gate (pinned X_eTaL, every library's reg-rs baselines, spelling, ASCII markdown), CLAUDE.md with the agentrail briefing (AGENTS.md a symlink), README, docs/plan.md (A1-A12, the catalog, the roadmap), docs/xetal-asks.md (DS1 recursive types for a SICP cons list; DS2 amend, landed), the research renamed docs/research.pdf (it was a PDF named .txt), and the foundation saga.

- `docs` Initial empty README (already pushed).
