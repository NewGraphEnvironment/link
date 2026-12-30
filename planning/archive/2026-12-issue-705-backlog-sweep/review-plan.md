# Plan review of #705's sweep, 2026-12-29

Blockers raised: 1
Owner forks: 0

One Plan review (read-only), run before the baseline. Each finding was checked against the code before folding. It raised no question this pass must put to the owner: the one it names as the owner's (whether the province-wide builds wait through more reading) is now asked in move 53's own gate.

1. **Blocker, folded.** At 15 % the PARS vignette stops its own build. Confirmed in its `tuned-load` chunk. Batch 72 now carries the vignette, its data script, its two cached files, the README figure and PARS as a measured group.
2. **Gap, folded.** Closing an umbrella frees no move, so a no, or a wait, would have left move 17 blocked. Batch 72 says what each answer does.
3. **Gap, folded.** Batch 73 said an earlier build's recompute rows might be gone. A publish never deletes them. Confirmed in `data-raw/habitat_publish.R`.
4. **Acceptance, folded.** Batch 72 had no closing sentence.
5. **Gap, folded.** `RUNBOOK.md` compares the two size models in PARS at the old value, so it joins batch 72's files. That makes a fourth clash, with move 25.
6. **Ordering, folded.** PR #702 conflicts with main, so nothing says it goes first.
7. **Gap, met by the park.** The resume block is written when the plan is parked.
8. **Assumption, folded.** The register holds bull trout's three rearing rows and no spawning row, so they are checked apart. Confirmed in the register.
9. **Assumption, folded.** Batch 73 keeps #689's caution on the smaller builds.
10. **Scope, folded.** The gate's question is written for the owner.

Checked by the review with no change: the counts, the edit script's anchors and its refusal of a second run, the hand edits' old texts, and the public-text rule. It did not re-check the database claims.

## Files the plan names

planning/backlog.md
inst/extdata/configs/default/parameters_habitat_thresholds.csv
inst/extdata/configs/default/config.yaml
data-raw/thresholds_knowledge_fill.R
data-raw/wsg_vignette_data.R
data-raw/readme_figure.R
data-raw/habitat_publish.R
data-raw/recompute_schedule_sim.R
data-raw/snapshot_bcfp.sh
vignettes/pars-habitat-connectivity.Rmd
tests/testthat/test-lnk_config.R
R/lnk_pipeline_access.R
R/lnk_scenario_export.R
research/recompute_cost.md
research/study_area_run.md
research/habitat_baselines.md
research/habitat_thresholds.md
research/habitat_scoring.md
research/barrier_rules.md
research/species_presence.md
research/provincial_run_runbook.md
README.md
RUNBOOK.md
CLAUDE.md
