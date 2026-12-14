Plan review for #609 (backlog move 39), a Plan agent, 2026-12-12, read-only, against `5532336b`.

Blockers raised: 0
Owner forks: 0

Readers of `<working>.crossings` between the load and the crossings step: none (probed by grep over `R/`, `data-raw/`, `tests/`). Every reader runs at or after the union (`R/lnk_crossings_union.R:120`); `crossing_fixes`, `pscis_fixes` and `crossing_assessments_link` stay staged and read.

| Finding | Kind | Verdict |
|---|---|---|
| The added `\dontrun` examples call `lnk_pipeline_prepare()` with no `conn_tunnel`, so `<schema>.dams` is never written and the crossings step's dams verify fails | Gap | Probed (`.lnk_pipeline_prep_dams` short-circuits on NULL `conn_tunnel`). Folded: the examples gain `conn_tunnel = conn`. |
| `data-raw/exp_gradient_extra_breaks.R` runs without the tunnel when `PG_PASS_SHARE` is unset, and would fail at the dams verify | Gap | Folded: the script's header says it needs the tunnel, or it passes `dams_table`. |
| The doc sweep misses `CLAUDE.md` lines 24, 1617, 1701, 1781 and `R/lnk_pipeline_run.R:24` | Gap | Folded as a known list in Phase 1; 1563 (dated) and 935 (still true) stay. |
| `R/lnk_override.R` loses its only caller, so it is unreached, and the plan's "if" should be "expected" | Assumption | Folded: map it `none` once `pretest_reach` confirms. |
| The new `none` reason must not say "read by nothing" without checking `lnk_load_overrides` | Assumption | Folded: the reason says no table reads it; the load check goes in `findings.md`. |
| The map test is a test of the CSV edit and belongs under tests first | Ordering | Folded. |
| `run.sh` and `digest.R` need real changes: one fresh version, a working-schema digest taken before the drop, a schema-name pattern; `digest.R` silently skips a table with no `watershed_group_code` (`crossings_lookup`) and queries a `log` the working schema lacks | Gap | Probed (`digest.R:36,44-47`). Folded: whole-table digest, a skip is a failure, no token query. |
| Counts: BULK 524 modelled fixes, 589 PSCIS status, 0 misc; USKE 85, 0, 14, in both bundles | Assumption | Folded into the group rationale; QUES not needed. |
| "Time one load" needs a script of its own: `run.sh` records load average only | Gap | Folded. |
| The DB test's `crossing_assessments_link` assertion under `bcfishpass` would fail: only `default` declares it | Assumption | Probed (grep over the bundles' `config.yaml`: `default` 3, the rest 0). Folded: the test runs on `default`. |
| The statement that a run with no crossings step now fails at the break is untested | Acceptance | Folded: a DB test red on main. |
| Phase 2 has no named failure condition | Acceptance | Folded: a differing digest or a skipped table stops the batch. |
| NEWS opens at the released 0.108.1, there is no development heading | Assumption | Probed (`grep` of `NEWS.md`). Folded: the branch adds the heading. |
| #605 case (c): a mutant must drop the `on.exit`, since the call also drops at its start; a leak case must create its table on the test's connection | Assumption | Folded. |
| The two batches are one PR | Scope | Agreed; the misc-branch issue is correctly outside. |

Probed by the reviewer: all readers of the table and staging tables, `lnk_override()`'s callers, `pretest_match`'s multi-row handling, the map rows, `test-pretest.R:36,44,297`, the bundles' declarations, row counts per group, `run.sh` and `digest.R` line by line, `crossings_lookup`'s columns, `.lnk_wsg_deps_line()`. Read only: `lnk_pipeline_run.R` outside lines 200-443, `RUNBOOK.md` outside 115-150, `lnk_barrier_rules` bodies. Not probed: that the local fwapg answers, that USKE builds locally, whether `lnk_load_overrides` validates the misc file (now a checkbox).

## Files the plan names
R/lnk_pipeline_load.R
R/lnk_crossings_apply_overrides.R
R/lnk_pipeline_run.R
R/lnk_pipeline_break.R
R/lnk_pipeline_classify.R
R/lnk_pipeline_connect.R
R/lnk_pipeline_crossings.R
R/lnk_crossings_union.R
R/lnk_barriers_unify.R
R/lnk_compare_run.R
R/lnk_override.R
R/lnk_wsg_deps.R
man/lnk_pipeline_load.Rd
man/lnk_pipeline_run.Rd
man/lnk_pipeline_break.Rd
man/lnk_pipeline_classify.Rd
man/lnk_pipeline_connect.Rd
tests/testthat/test-lnk_pipeline_load.R
tests/testthat/test-lnk_wsg_deps.R
tests/testthat/test-pretest.R
data-raw/pretest_inputs.csv
data-raw/pretest.R
data-raw/exp_gradient_extra_breaks.R
data-raw/logs/fresh_pin_564/run.sh
data-raw/logs/fresh_pin_564/digest.R
research/bcfp_table_map.md
CLAUDE.md
RUNBOOK.md
NEWS.md
planning/backlog.md
