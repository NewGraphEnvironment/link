# Plan review of #688's sweep, 2026-12-27

Blockers raised: 0
Owner forks: 0

One Plan review (read-only), run before the baseline; each finding probed against the code and the issues before folding. It named one owner decision, the `default_minimal_mad` run, as already placed: move 17's plan asks it, and this pass decides nothing about it.

1. **Assumption, folded.** The same reload is open in two other repositories, not three; the third reads the published parts. Confirmed in each body.
2. **Ordering, folded.** The old flow is lost at the drop. Copying the annual pick is now a step before it.
3. **Gap, folded.** An export after the reload takes the new flow for a build made on the old one. Confirmed in `.lnk_export_wet_load()`.
4. **Ordering, folded.** The dispatcher reloads first, workers by hand, cloud hosts at prep. Confirmed in both prep scripts.
5. **Assumption, folded.** The research issue's third point no longer claims the file's co-location notes are stale: they are about crossings and dams.
6. **Acceptance, folded.** #687's count now has a method: segments whose flow crosses a floor, both flow changes together. A mechanism, so decided here and left open to the plan. (Cut from the batch at code-check round 4: the bundles have upper limits too, so move 17's plan defines the count.)
7. **Gap, folded.** The hand edits skip when the new text is already in the body.
8. **Scope, folded.** Batch 25's sentence on move 52 says it merged. A seventh edit.
9. **Gap, folded in part.** `research/minimal_network.md` joins the Touches line. `RUNBOOK.md` does not: its 53.5 minutes is a dated measurement that a new one does not make wrong.
10. **Ordering, folded.** The batch says the reload may be done alone, ahead of the move, and that nothing warns of an old load. #332 gets a comment, since another session holds it.
11. **Gap, folded.** Confirm the manifest reads before the drop.
12. **Gap, folded.** If the `default_minimal_mad` run does not ride, the plan files it.
13. **Gap, folded.** The umbrella block runs again after a later edit to the backlog file.

Checked by the review with no change: the counts and states, the script's refusals, the tick, lane and leak checks, and the first two points of the research issue.

## Files the plan names

planning/backlog.md
data-raw/discharge_wet_load.R
data-raw/worker_prep.sh
data-raw/study_area_run.sh
data-raw/pretest.R
data-raw/pretest_inputs.csv
R/lnk_discharge.R
R/lnk_scenario_export.R
R/lnk_pipeline_access.R
inst/extdata/configs/default_mad/config.yaml
inst/extdata/configs/default_minimal_mad/config.yaml
inst/extdata/configs/default_tuned/config.yaml
research/recompute_cost.md
research/study_area_run.md
research/minimal_network.md
research/habitat_discharge.md
