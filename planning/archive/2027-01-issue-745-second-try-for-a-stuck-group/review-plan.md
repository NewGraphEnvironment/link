# Plan review for #745

Blockers raised: 2
Owner forks: 0
Second review blockers: 1
Second review owner forks: 0

Reviewed 2027-01-02 against the issue and the code at b9bcb58b, before the baseline commit. The reviewer read
the draft in which the second try came after the leg's other groups.

| finding | verdict |
|---|---|
| Blocker: the proof runs stop before dispatch; EUCH's recompute check reads 23 groups an empty schema lacks | Confirmed in `study_area_lines.sh` and a committed dependency map. Folded: the run carries a stated reason |
| Blocker: showing the `:1` tests fail on the old code would build a real group beside a live build | Confirmed: the old check is an exact match. Folded: no test before Phase 4 may reach the pipeline |
| Gap: no way to make the downstream check time out | Folded: a stub, and one function for both paths |
| Gap: an empty `--head=` must run nothing | Folded |
| Gap: "killed by a signal" covered two different cases | Folded: two tests |
| Gap: the `pgrep` advice in `study_area_hosts.sh` would miss the loop | Confirmed at the line. Folded |
| Gap: two outcomes missing (second try fails otherwise; second try not run) | Folded in Phases 2 and 3 |
| Gap: a complete run can teach a stall to the host speeds | Folded: the hint prints the skip |
| Gap: bash 3.2 refuses an empty array under `set -u` | Confirmed by a probe. A try at once needs no list; the normal case is tested there anyway |
| Assumption: the hook leaves an open log row | Wrong in the draft, confirmed in `wsg_run_one.R`. Folded: the lock case shows the rows |
| Assumption: "later is quieter" is unproved | Agreed, and the record points the other way. The second try now comes at once |
| Scope: the "before" run repeats committed evidence | Folded: cited instead |
| Scope: the early-recompute test repeats one that exists | Folded: kept as a pin on the query, which the existing test stubs |
| Acceptance: `:1` cannot show two pids | Folded: shown by the run stuck on both tries |
| Acceptance: the bucket order did not test when the second try comes | Folded: the stalled group is now first |
| Acceptance: the half-written state was simulated | Folded: a real timeout under a held lock |
| Acceptance: two tests cannot fail on the old code | Folded: called pins, each broken once |

## Second review

A fresh reader, on the amended plan, not told what the first one found.

| finding | verdict |
|---|---|
| Blocker: as a separate process, the dispatcher's loop outlives a killed driver and goes on building | Confirmed by a probe. Folded: the leg sources the function; a kill test |
| Gap: bash reads a running script from disk as it goes | Folded: one function, called on the last line |
| Gap: what must stay in `wsg_run_one.R` for the gate and two tests | Confirmed in `pretest_entries()`. Folded |
| Gap: the `--skip` hint would name the dispatcher `local`, which the calibrator refuses | Confirmed. Folded |
| Gap: the persist proof names no environment, and needs a run uid | Folded |
| Gap: a parent table cannot pair builds from either side of this merge | Confirmed in `streams_parent_code_why()`. Folded: NEWS and the note owed to #502 |
| Ordering: the retries must be read before the host-speed hint | Folded |
| Ordering: database tests would write beside a live build | Confirmed in `skip_if_no_db()`. Folded: held for Phase 4's window |
| Assumption: the run's own consolidate can outlast the bound | Confirmed in the consolidate logs. Folded into decision 1, which stands |
| Assumption: a consolidate running is not a writer open | Agreed. Findings say so and give the single writes |
| Scope: one pin exists already | Folded: the existing test gains a second pid |
| Acceptance: the persist proof passed even with no second try | Confirmed by reading: the rows were identical beforehand. Folded: marked first, half-written state shown |
| Acceptance: no test of stopping the run | Folded |
| Acceptance: the second driver proof would name earlier rows, not "no rows" | Folded |

## Files the plan names

data-raw/wsg_run_one.R
data-raw/study_area_run.sh
data-raw/study_area_remote.sh
data-raw/study_area_finish.sh
data-raw/study_area_hosts.sh
data-raw/study_area_recompute.sh
data-raw/study_area_lines.sh
data-raw/study_area_verify.sql
data-raw/state_clean.sh
data-raw/pretest.R
data-raw/pretest_inputs.csv
data-raw/pretest_run.sh
data-raw/wsg_stall_sample.R
data-raw/host_speeds_calibrate.R
data-raw/streams_parent.R
data-raw/README.md
R/lnk_persist_write.R
R/lnk_pipeline_run.R
R/utils.R
RUNBOOK.md
NEWS.md
tests/testthat/test-lnk_pipeline_prepare.R
tests/testthat/test-study_area_finish.R
tests/testthat/test-study_area_remote.R
tests/testthat/test-study_area_recompute.R
tests/testthat/test-pretest.R
tests/testthat/test-state_clean.R
tests/testthat/setup.R
