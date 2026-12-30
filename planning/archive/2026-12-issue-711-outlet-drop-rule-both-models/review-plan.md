# Plan review: #711

Blockers raised: 2
Owner forks: 0

Reviewed 2026-12-29 before the baseline, by a reader who had not written the plan. Each claim was probed before it was folded. Nothing was declined.

1. **Blocker: "no downstream check is overridden" is false for both closure runs.** Confirmed: the recompute gives a group the line rule added an override note when it reads groups outside the run, and earlier runs of MSKE, USKE, LNAR, NASR and UNAR carry it. Folded into Phase 3's verify box: the claim is held for BULK, MORR, KISP, KLUM and LSKE.
2. **Blocker: an `init` step copied from #700 would alter the schema `fresh`.** Confirmed: `default`'s own schema is `fresh`. Folded into Phase 3's chain script: `init` sets `zz711_<config>` and refuses any other name.
3. **Ordering: the library is needed in Phase 1.** Confirmed: `load_all()` stops with the installed fresh. Moved.
4. **Gap: #630's `measure.R` assumes the scenario modelled every group it holds.** Confirmed in its checks of the groups held and the expected set. Folded into Phase 4.
5. **Gap: two of the layer's columns need the persisted `streams`.** Confirmed from the columns of `pscis`. Folded into Phase 2.
6. **Gap: our own field assessments decide first and the layer had no guard for them.** Confirmed: the file holds a header alone today. Folded: the builder refuses when it has rows, and `decided_by` has a value for a remediated crossing with a drop.
7. **Gap: assessments link places on no stream would be missing without a word.** Confirmed: 216 inside BULK, 133 of them with a drop, and 2 inside MORR. Folded: the contract and the evidence say so; the points stay out, since no build counts them.
8. **Gap: the builds replace two working schemas another build kept.** Confirmed, and both have copies of the same row counts. Folded as a check before the first run.
9. **Gap: RUNBOOK §7 says the tuned scenario cannot be seeded.** Confirmed. Folded into Phase 6.
10. **Scope: the plan allowed one reload of the inputs.** Folded: none is reloaded.
11. **Scope: the layer's builder need not be exported.** Folded: internal.
12. **Acceptance: the seeding test cannot run the script for an accepted pair.** Confirmed: it connects straight after its comparison. Folded into Phase 1.
13. **Acceptance: Phase 5 did not say where it builds from.** Confirmed: only the evidence folder is left out of the clean-tree check. Folded, with the four config and schema pairs written out.
14. **Assumption, holds:** segments are equal between `default` and `default_tuned`. No change.

It also checked and found right: the seven groups a two-group run needs, seeded groups beside an exact run, seeding between the two scenario bundles (read, not run), scratch schemas in the export, table and verifier, and that a new prefix cannot reach the 2026-12-19 one.

## Files the plan names

inst/extdata/configs/default_xing/config.yaml
inst/extdata/configs/default_xing/parameters_barrier_rules.csv
inst/extdata/configs/default_xing/README.md
inst/extdata/configs/default_tuned_xing/config.yaml
inst/extdata/configs/default_tuned_xing/parameters_barrier_rules.csv
inst/extdata/configs/default_tuned_xing/README.md
inst/extdata/configs/default/config.yaml
inst/extdata/configs/default/parameters_barrier_rules.csv
inst/extdata/configs/default/overrides/user_pscis_barrier_status.csv
inst/extdata/configs/default/overrides/crossing_assessments_link.csv
inst/extdata/configs/default_tuned/config.yaml
inst/extdata/crossing_layer_v1.yaml
inst/extdata/tiles_habitat_v2.yaml
inst/extdata/rollup_habitat_v1.yaml
tests/testthat/test-lnk_config.R
tests/testthat/test-lnk_vocabulary.R
tests/testthat/test-driver_config.R
tests/testthat/test-pretest.R
tests/testthat/test-schema_names.R
tests/testthat/test-lnk_crossing_layer.R
R/lnk_crossing_layer.R
R/lnk_barrier_rules.R
R/lnk_pipeline_crossings.R
R/lnk_pipeline_run.R
R/lnk_persist_init.R
R/lnk_wsg_deps.R
R/lnk_wsg_downstream_check.R
R/lnk_artifact.R
R/lnk_review_build.R
R/lnk_scenario_export.R
R/lnk_scenario_rollup.R
R/lnk_tiles_build.R
R/lnk_rollup_wsg.R
DESCRIPTION
data-raw/pretest_inputs.csv
data-raw/barriers_seed.R
data-raw/study_area_run.sh
data-raw/study_area_verify.sql
data-raw/habitat_publish.R
data-raw/habitat_crossings_publish.R
data-raw/logs/crossing_rule_711
data-raw/logs/crossing_rule_630/measure.R
data-raw/logs/crossing_rule_630/check_tiles.R
data-raw/logs/crossing_rule_630/measure/crossings.csv
data-raw/logs/tiles_rollup_631/check.R
data-raw/logs/elk_review_700/run.sh
research/barrier_rules.md
RUNBOOK.md
CLAUDE.md
NEWS.md
