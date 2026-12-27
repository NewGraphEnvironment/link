# Plan review: Backlog move 52 (#683), 2026-12-26

Blockers raised: 0
Owner forks: 0

Seventeen findings, each checked against the code before it was folded. None was declined.

| # | Kind | Finding | Checked by | Verdict |
|---|---|---|---|---|
| 1 | Gap | The refusing test's "live" rule misses fixtures handed a connection (band, validate), and the helper files | read: both create fixed schemas and open nothing | folded, Phase 2 |
| 2 | Gap | "A schema named by a plain string" would refuse honest reads of `fresh` and `fresh_default` | grep: the rollup tests name both | folded: refuse a create, drop or write |
| 3 | Acceptance | The logged DDL always shows `provenance.source_artifact` | read: `R/lnk_artifact.R:65` | folded: a written list of shared objects |
| 4 | Acceptance | The two-suites box had an escape clause | text compared with the issue | folded: stays open until both pass |
| 5 | Gap | The missing-statistics copy had no control and no indexes | catalog: each source table has a key and a group index | folded: `INCLUDING ALL` and an `EXPLAIN` of the old SQL |
| 6 | Gap | The whole export refuses a copy whose log names another schema | read: `R/lnk_scenario_export.R:354` | folded: `.lnk_export_rows()` named |
| 7 | Gap | No filled export of two groups in one call | read: no listed test covers it | folded: test (f), and the whole export takes both groups |
| 8 | Gap | Counting R calls does not count database reads; the fixture has one species per group | read: the fixture's log rows | folded: `nextval()` and CO rows |
| 9 | Ordering | Timed exports side by side against "nothing timed under load" | text | folded: timed alone |
| 10 | Ordering | An uncommitted tree skips most of a live test, and the baseline would record it | read: `test-pretest.R:515` | folded: commit first |
| 11 | Gap | Reload tests run the full wipe | read: the default mode's SQL | folded: the harness asserts its stubs |
| 12 | Gap | An existing assertion breaks, and the two reloads need separate trees | read | folded |
| 13 | Assumption | `remote_run()` opens its own log, inside an outer redirect to the same file | tried: the marker was overwritten | folded |
| 14 | Assumption | Batch mode changes behaviour for a host that prompts | read | folded: header comment and `NEWS.md` |
| 15 | Gap | The remote library's header lists who sources it | read | folded |
| 16 | Assumption | "The log shows" named no log | read: the export logs no such thing | folded: the server log, for that session |
| 17 | Scope | The last step's remote counts always print blank | tried: a syntax error in `sh` | kept out of the move; reported at the end |

Found sound: staging keeps the same rows and order; source and group are enough to tell a filled read apart; the
pre-run gate is not voided; `remote_run()` passes piped SQL through and works under `set -euo pipefail`; the list of
files holding fixed names is complete as far as a read shows.

## Files the plan names

```
CLAUDE.md
NEWS.md
RUNBOOK.md
R/lnk_scenario_export.R
R/lnk_discharge.R
R/lnk_artifact.R
data-raw/pretest_inputs.csv
data-raw/state_clean.sh
data-raw/study_area_remote.sh
data-raw/snapshot_bcfp.sh
tests/testthat/setup.R
tests/testthat/helper-export.R
tests/testthat/helper-fwapg.R
tests/testthat/test-lnk_access.R
tests/testthat/test-lnk_aggregate.R
tests/testthat/test-lnk_barrier_overrides.R
tests/testthat/test-lnk_discharge.R
tests/testthat/test-lnk_habitat_gate.R
tests/testthat/test-lnk_habitat_validate.R
tests/testthat/test-lnk_habitat_validate_band.R
tests/testthat/test-lnk_load.R
tests/testthat/test-lnk_persist_init.R
tests/testthat/test-lnk_pipeline_break.R
tests/testthat/test-lnk_pipeline_prepare.R
tests/testthat/test-lnk_pipeline_pscis_build.R
tests/testthat/test-lnk_points_snap.R
tests/testthat/test-lnk_scenario_export.R
tests/testthat/test-lnk_tiles_build.R
tests/testthat/test-lnk_tiles_diff.R
tests/testthat/test-lnk_working_schemas.R
tests/testthat/test-lnk_wsg_downstream_check.R
tests/testthat/test-state_clean.R
```
