# Plan review of #601 (backlog move 37), 2026-12-14, before the baseline

Blockers raised: 1
Owner forks: 2

A `Plan` agent read the plan against #601, #598, the knowledge flow-retune issue's text in `findings.md` and the code. Each finding was probed before it was folded in or declined.

## Findings and verdicts

1. **Blocker, owner fork (decision 2).** Option 2b breaks `default_parent`: its grad spec refuses a minimal config with another flow spec. Probed: `R/lnk_gradient_parent.R:138-145` stops on a differing `acc` or `flow` spec. Folded: decision 2b now says so, which makes 2a the clear recommendation.
2. **Gap, owner fork (decision 1).** Two options were missing: (d) no bundle, filled wet per FWA line joined to a `default_minimal` build, since a line's filled value does not depend on scope; (e) `default_tuned`'s whole model on the minimal cuts. Probed: `.lnk_discharge_sql()` documents scope-independence (`R/lnk_discharge.R:44-47`). Folded as options d and e, each marked as a re-plan where it replaces the batch's files.
3. **Gap.** Option a's wording: `q-wet-fill` is accurate to its definition; option a logs coverage 0 of 0; option c's reach was understated. Folded.
4. **Gap.** Tests did not pin whether the fill applies, the provenance path or the pipeline keys. Folded into the tests checkbox.
5. **Gap.** Docs missed: RUNBOOK's fill-bundle list, thin-bundle list and `cut-min` row; `.lnk_discharge_fill()`'s roxygen. Folded.
6. **Gap.** No NEWS or CLAUDE.md status step. Folded.
7. **Gap.** The proof named no driver, environment, scratch library, serial order or clean-tree commit, and loaded wet inline. Folded, with wet's load now an ask to the operator.
8. **Gap.** `mad_m3s` is not persisted, so tier counts come from `.lnk_discharge_sql()` joined to the build; "logged fill matches" proves nothing. Folded; habitat on filled edge-1250 lines added as the acceptance under option b.
9. **Gap.** The comparison with `default_mad_389` predates #583 and #553. Folded: quoted for the unaffected species only, labelled.
10. **Acceptance.** Wrong `pretest_inputs.csv` rows and a redundant unmapped-file step. Folded: the step is replaced by a decided-at-the-gate line.
11. **Ordering.** The owed provincial run should follow move 38 and ride move 17's run, and borrow gate history. Folded into the owed item.
12. **Assumption.** How knowledge reads the build (database or PUBLISH) was unsaid; the run date of `fresh_default_minimal`. Folded (the run id is named, not a date).
13. **Scope.** One PR holds for a, b, d; c and e re-plan. Agreed, and d is now also marked re-plan, since it replaces the batch's files.

## Files the plan names

planning/active/task_plan.md
inst/extdata/configs/default_minimal/config.yaml
inst/extdata/configs/default_minimal/README.md
inst/extdata/configs/default_parent/config.yaml
inst/extdata/configs/default_mad/config.yaml
inst/extdata/configs/default_mad/README.md
inst/extdata/configs/default_mad/parameters_habitat_method.csv
inst/extdata/configs/default/parameters_habitat_method.csv
inst/extdata/vocabulary.csv
R/lnk_discharge.R
R/lnk_gradient_parent.R
R/lnk_vocabulary.R
R/lnk_config.R
R/lnk_scenario_export.R
R/lnk_pipeline_prepare.R
R/lnk_log.R
R/lnk_habitat_validate.R
data-raw/habitat_variants_build.R
data-raw/habitat_variants_score.R
data-raw/pretest.R
data-raw/pretest_inputs.csv
data-raw/wsg_run_one.R
data-raw/discharge_wet_load.R
data-raw/habitat_publish.R
data-raw/logs/minimal_breaks_415/run.sh
data-raw/logs/default_mad_389/km.R
data-raw/logs/default_mad_389/control_coverage.csv
tests/testthat/test-lnk_config.R
tests/testthat/test-lnk_vocabulary.R
tests/testthat/test-lnk_discharge.R
tests/testthat/test-pretest.R
RUNBOOK.md
NEWS.md
CLAUDE.md
research/minimal_network.md
