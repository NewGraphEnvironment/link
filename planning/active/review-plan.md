# Plan review — Backlog move 17: Province-wide builds at the new tokens (#502)

Blockers raised: 1
Owner forks: 4

One reviewer read the plan, the issues and the drivers, and queried the database read-only (2026-12-30). Each finding was checked against the code or the database before it was folded. The four owner forks are changes to decisions already on the list (1, 2, 3 and 5); no new question was raised.

| finding | verdict |
|---|---|
| Blocker: the packer uses a built-in list of 96 groups when it is given none | true (`study_area_buckets.R:217`); all 246 groups are given, and the lists are totalled before launch |
| Ordering: the partial run, or a second minimal run, is refused by the gate's record | true (`pretest_since_covers()`); the gate runs again first with no `--since` |
| Ordering: the two flow schemas are renamed too early | true: `default_tuned_parent` reads `fresh_default_minimal_mad`; each is renamed just before its own gate |
| Ordering: the five-group flow comparison mixes a primitives reload with the flow | true; two like scratch builds either side of the reload |
| Gap: nothing says to leave the worktree alone during a run | true; a section of its own |
| Gap: a failed group modelled again at a later commit breaks the pair guard | true (`streams_parent_rows_why()` wants one commit a side); from the run's own commit |
| Gap: `check.sh` cannot pass on a dispatcher-only run | true (no consolidate state file is written); the audit is read from the run's own log |
| Gap: the old-flow build names no command | folded: `wsg_run_one.R` with the gate's environment |
| Gap: no way back if the reload fails | folded |
| Gap: the PARS step names files that do not exist separately | true; the files are named |
| Decision 1: "nothing is run" was not enforced, and the renames not said | folded, with the total cost under decision 2 |
| Decision 2: the review builds cannot be made again after it | folded |
| Decision 3: "no map or product reads it" is wrong | true, the Parsnip article reads one group; reworded |
| Decision 5: publishing can stop the review set from being rebuilt | true (`RUNBOOK.md` §6d); reworded |
| Scope: the tuned rebuild has no issue; #389's last box; move 11 is moot | folded |
| Acceptance: name KOTL; drop the exclusion of KTSU and OKAN | folded; their November minutes are 2.55 and 4.39 |

The reviewer verified as true: the order of the runs, the seeded logs, `--since` beside a borrowed history, the gate on a parent bundle, and that no view or function reads the flow table by name.

To watch at run time: a new publish of the river flow between the reload and a launch stops the cloud machines at prep.

## Files the plan names

data-raw/study_area_run.sh
data-raw/study_area_buckets.R
data-raw/study_area_wsgs.R
data-raw/study_area_verify.sql
data-raw/pretest_run.sh
data-raw/pretest_pick.R
data-raw/pretest.R
data-raw/pretest_check.R
data-raw/pretest_verdict.R
data-raw/pretest_inputs.csv
data-raw/streams_parent_build.R
data-raw/streams_parent.R
data-raw/snapshot_bcfp.sh
data-raw/cypher_prep.sh
data-raw/discharge_wet_load.R
data-raw/wsg_run_one.R
data-raw/recompute_audit.R
data-raw/recompute_readers.R
data-raw/recompute_readers_check.R
data-raw/host_speeds_calibrate.R
data-raw/build_minutes_append.R
data-raw/query_habitat_thresholds_mad.R
data-raw/wsg_vignette_data.R
data-raw/habitat_publish.R
data-raw/logs/rehearsal_418/check.sh
data-raw/logs/provincial_246/verify_extra.sql
data-raw/logs/default_run_454/launch.sh
data-raw/logs/tuned_parent_540/proof.R
data-raw/logs/host_speeds.tsv
data-raw/logs/build_minutes.csv
R/lnk_gradient_parent.R
R/lnk_streams_parent.R
R/lnk_discharge.R
R/lnk_persist_init.R
R/lnk_log.R
R/lnk_stamp.R
inst/extdata/vocabulary.csv
inst/extdata/configs/default/config.yaml
inst/extdata/configs/default/parameters_habitat_thresholds.csv
inst/extdata/configs/default_minimal/config.yaml
inst/extdata/configs/default_parent/config.yaml
inst/extdata/configs/default_mad/config.yaml
inst/extdata/configs/default_minimal_mad/config.yaml
vignettes/pars-habitat-connectivity.Rmd
research/study_area_run.md
research/minimal_network.md
research/habitat_discharge.md
research/barrier_rules.md
research/habitat_baselines.md
README.md
RUNBOOK.md
CLAUDE.md
