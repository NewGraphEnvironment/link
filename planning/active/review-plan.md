# Plan review of #682's sweep, 2026-12-26

Blockers raised: 0
Owner forks: 0

One Plan review (read-only), run before the baseline; each finding checked against the issues and the code before folding.

1. **Gap (safety), folded.** Batch 71's tests need a stub `docker`: `test-state_clean.R` stubs `ssh` and not `docker`, so a stub `ssh` that runs its command would run real drops on a host with the container. The reload test needs a copy of the script in a temporary tree, since `snapshot_bcfp.sh` puts its own directories first on `PATH`. Both confirmed; both now in the batch and the umbrella.
2. **Gap, folded.** Batch 70 left open how a run meant to be offline is kept off a local database, with no done-when for it. It is now left as it is, and says why: names made per run remove the harm #676 reports.
3. **Scope, folded.** "Every live test uses it" went past the Touches line. Now every live test that holds a fixed name; names already made per run may stay.
4. **Gap, folded.** Batch 34's Touches missed `R/lnk_vocabulary.R` and five test files that read `blocks_species` or pin `barrier_kinds`. Confirmed in each; the lane pairs do not change.
5. **Assumption, folded.** #577 waits on a lifecycle exclusion for its tiles as well as the operator's word. Confirmed in its body and `RUNBOOK.md`.
6. **Assumption, folded.** The `default_mad` build can be exported without #681, by a planner setting. The Order row and the #502 edit now say so.
7. **Ordering, folded.** Batch 71 before move 17's host steps is useful and not a wait.
8. **Ordering, folded.** Nothing held `fresh_default_tuned` for batch 69's proof. The report now asks for the drop to wait.
9. **Acceptance, folded.** Batch 69's export at default settings had no time bound. Now under 60 s, the limit #681 used.
10. **Wording, folded.** The sixth file beyond #676's table, and the published `default` in the #577 edit.
11. The 0 closures, all 23 placements, the seventeen test files of batch 70, the old strings, the patch and the public text: checked by the review, no change.

After the folds the patch was rebuilt, and the coverage, tick, lane and public-text checks were run again on it: only #682 unplaced, every open move ticks, the same three lane pairs, the scan clean.

## Files the plan names

planning/backlog.md
R/lnk_scenario_export.R
R/lnk_discharge.R
R/lnk_barriers_unify.R
R/lnk_barriers_views.R
R/lnk_vocabulary.R
tests/testthat/setup.R
tests/testthat/test-lnk_scenario_export.R
tests/testthat/test-state_clean.R
data-raw/state_clean.sh
data-raw/study_area_remote.sh
data-raw/pretest_inputs.csv
RUNBOOK.md
CLAUDE.md
DESCRIPTION
