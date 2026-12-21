## Outcome

Backlog move 45 (#644), batch 60: #636 (BABL under `default` took about two hours) and #616 (KOTL's `default` build took about five times longer with kokanee modelled). The cost was not a part of fresh's lake-adjacent spawning statement in `.frs_connected_waterbody()`, which kokanee take under `default`: each part run alone into a temp table took seconds. The cost was the plan. PostgreSQL estimated the statement's upstream set at one row, so it ran the inlined `valid_clusters` (the cluster aggregate and the lake tests) again for every row of `clustered`. The fix is fresh's: NewGraphEnvironment/fresh#382, PR fresh#383, `valid_clusters AS MATERIALIZED`, released as fresh v0.61.3, which link now pins. The habitat is identical before and after. The pre-run gate gained an input, `lake_vertices`, that picks groups for a change to this step. What was learned: time a slow statement's parts on their own before rewriting any of them. A trace at a step's entry (`capture_entry.R`) captures the statement and its input, so the statement can be re-run without a two-hour build.

## Measurement

- Captured at entry under fresh v0.60.1, the statement took 21 to 146 min in KOTL, SHUL and BABL. On BABL's kokanee snapshot its parts took 1.5 s, 0.1 s and 6.3 s, and the statement with `MATERIALIZED` took 7.8 s and kept the same 177 segments.
- Link's connect phase fell from 27 to 148 min to 0.2 to 2.8 min in the five group and bundle cases measured, with identical final habitat.
- Whole `default` builds, v0.60.1 against the fix: BABL 135.94 to 6.99 min and KOTL 27.07 to 6.05 min. Both are inside twice their minutes before kokanee returned (13.8 and 9.6). The persisted tables are equal by digest (27 table-group pairs).
- The 11 other groups that the 2026-12-16 provincial run lost built in 2.76 to 8.77 min under its 60 min bound.
- KOTL's share (#616): the statement took 21.05 of the 27.07 min build, which is S / (24.7 − 4.8) = 1.06 of the 19.9 extra minutes #616 asked about, so it accounts for all of them.
- The plan's first idea, a part-by-part rewrite, was dropped once Phase 1 showed that no part was over budget.
- fresh v0.61.3 equals the tested commit `9c47113c` in `R/` and `inst/extdata/`, so Phase 4 was not repeated at the tag.
- The link suite against v0.61.3: 1,784 tests, 0 failed. `devtools::check()`: 0 errors and 0 warnings.

## Evidence

`data-raw/logs/kokanee_connect_636/` (its README indexes it); the plans in `data-raw/logs/kokanee_connect_636/plans/`. Review: `review-round*.md` and `review-verdict.md` here (six rounds, ended by enumeration).

## Owed

- The pre-run gate before the next provincial run of every bundle (`DESCRIPTION`, the pin, `pretest_inputs.csv` and a new `data-raw/pretest/` query changed); move 17's provincial `default` runs wait on it.
- fresh's release into each host's shared library and a re-prep.
- Drop `zz644_before`, `zz644_after`, the `zz644w_*` schemas, the scratch libraries and the fresh worktree, on the owner's word.
- Mark #636 and #616 done by hand once the PR merges if the merge does not close them.

Closed by: the pull request for branch 644-backlog-move-45-the-kokanee-spawning-ste
