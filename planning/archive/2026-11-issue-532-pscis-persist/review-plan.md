# Plan review for #532 (move 20, #529), 2026-11-29

Blockers raised: 4
Owner forks: 3

A Plan agent read the plan against #529, #532 and the code, and ran read-only catalog queries on the local fwapg. Each finding was probed (the `holder_from` gate in `study_area_verify.sql:86-95`, the variants harness's `lnk_persist_write()` at `habitat_variants_build.R:953` on kept working schemas, ATNA built in `fresh_default`) and folded into `task_plan.md`.

## Blocker / Acceptance

- **A1. A version gate at the release version judges no proof group.** Proof builds log 0.95.1 (the bump lands at merge). Folded: `-v pscis_from=` like `holder_from`, default 0.96.0, proof passes 0.0.0; the PR body says the merge must tag 0.96.0.
- **A2. "`stream_crossing_id` repeats within a group" can never fire** under the recommended key. Folded: replaced by "one assessment placed in two judged groups", with its negative case.
- **A3. "Barrier with no placement row" catches only lost rows.** Folded: added an equality check of the placement's line, blue line and measure against its barrier's; non-barrier assessments are named as unchecked.
- **A4. Phase 4 could not pass the verify script** (no `run_uid` on a standalone run, no recompute, dirty tree, `expected_n`). Folded: `LNK_RUN_UID`, `wsg_recompute_one.R` per group, a committed clean tree, `expected_n=3`; the negative harness copies `pscis`.

## Gap

- **G1. The variants harness fails on bases built before this release** (no `match_source`). Folded: the persist projects `NULL::text` for a missing column; RUNBOOK §7 says so.
- **G2. A source without the table leaves stale destination rows** beside a replaced `barriers`. Folded as a RUNBOOK caveat (unreachable in a driver run).
- **G3. Both proof builds share `working_<wsg>`.** Folded: one build at a time, same order, persisted-against-working compared right after each branch build.
- **G4. Exported roxygen, the no-lock init test and the consolidate fixture** were missing. Folded into Phase 2.
- **G5. `lnk_persist_init()` owed on persist schemas consolidated outside a driver run.** Folded into the owed list.
- **G6. Block placement beside `barriers`, with a group filter on the INSERT.** Folded.

## Assumption (confirmed, no change)

- S1 the working types match the proposed DDL; S2 `stream_crossing_id` is unique within a group on every path; S4 `SELECT *, 'snap'` is safe for every reader; S6 the digest method is sound.
- S3 xref placements can land outside their CSV row's group (QUES 17103605, 17103760 in ALBN; BELA 203322 in ATNA). Folded as a RUNBOOK line.
- S5 an existing foreign-shaped `pscis` would be reused by `CREATE TABLE IF NOT EXISTS`. None exists; not guarded.

## Scope

- C1 ADMS and BULK miss the both-ids xref row and the cross-group placement. Folded: ATNA added, plus a synthetic both-ids row in the live test.
- C2 the pretest map needs no new row. C3 no token or `config_hash` moves; the export lists its tables explicitly (Open decision 3).

## Open decisions

All three are owner forks (the table's shape; `run_uid` per row; the export), left in `task_plan.md` with recommendations. The review found no stored-data fork hidden among the plan's mechanism decisions.

## Files the plan names

R/lnk_pipeline_pscis_build.R
R/lnk_persist_init.R
R/lnk_persist_write.R
R/lnk_crossings_union.R
R/lnk_barriers_unify.R
R/lnk_crossings_apply_overrides.R
R/lnk_pipeline_run.R
R/lnk_downstream.R
man/lnk_persist_init.Rd
man/lnk_persist_write.Rd
data-raw/schema_consolidate.R
data-raw/study_area_hosts.sh
data-raw/study_area_verify.sql
data-raw/study_area_verify_negative.sh
data-raw/habitat_variants_build.R
data-raw/wsg_run_one.R
data-raw/wsg_recompute_one.R
data-raw/study_area_run.sh
data-raw/pretest_inputs.csv
data-raw/logs/snap_tie_478/compare_builds.R
inst/extdata/configs/default/overrides/pscis_modelledcrossings_streams_xref.csv
tests/testthat/test-lnk_pipeline_pscis_build.R
tests/testthat/test-lnk_persist_init.R
tests/testthat/test-lnk_persist_write.R
tests/testthat/test-schema_consolidate.R
tests/testthat/test-study_area_hosts.R
RUNBOOK.md
NEWS.md
CLAUDE.md
