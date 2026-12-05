# Plan review of #480 (move 12), 2026-12-04, before the park

Blockers raised: 2
Owner forks: 5

Reviewer: a Plan agent, read-only, given the plan, the seven member issues, knowledge's `v0.7.0` table and the
link and fresh code the plan names. Each finding below was probed before it was folded or declined.

## Blockers

1. **findings.md misread two table columns** (verified: `river_measure` is `discharge` on 14 rows, `near_river_scope`
   is `both` on BT spawning and CH, CO, ST rearing). Folded: findings corrected; the fill sets `river_measure =
   discharge` and clears `<stage>_river_channel_width_min` (a blank measure is fresh's `model`, which stops
   `frs_params()` for BT spawning and silently keeps `default`'s 15 m for CH).
2. **The variants harness cannot classify a whole config** (verified: `habitat_variants_build.R:252`, `set` may name
   only `*_mad_*` and `*_river_*` cells; one species and one column per row). Folded: Phase 1 adds a bundle variant
   (`equals_bundle=<bundle>`, no column, set or dims) before any ladder retires; Phases 1 to 3 use it.

## Owner forks (written under Open decisions)

3. Network and gradient basis: tuned on `cut-min` segment gradients, run on `cut-full-top-5` (decision 6).
4. CH rearing's near-river scope: published `both`, `default` keeps `wetland_flow` after #364 refused `both` (decision 7).
5. MAD maxima on rule-level floors under decision 2 (c) (decision 8).
6. #342's species: bull trout as titled, since BT spawning moves under every option (decision 9).
7. Batch 18's cost: three bundles with closures (6 to 8 h) against `default_mad` alone plus bundle variants (decision 10).

## Gaps and assumptions folded (mechanism)

8. Option (c) mechanics, confirmed in fresh v0.59.0 (`.frs_rule_size_parts`, `.frs_stage_inherit`,
   `.frs_rule_near_river`): a rule-level `mad:` ANDs with an inherited width test, so the width minimum is cleared;
   the pair still inherits. Folded into Phase 1: `default_tuned`'s own dimensions and rules, the `mad:` on the stream
   and 1050/1150 rules only, tests that break (`test-lnk_config.R:314-329`, `test-lnk_discharge.R:194-216`), the
   validator's `.lnk_hv_stage_min()`, `rearing_ratio_cw` going NULL.
9. Only `fitted` rows fill; an NA exception in a fitted rule clears the pair. Folded into the fill and its test.
10. A discharge-measured pair makes the bundle read discharge in every group. Folded as a stated consequence.
11. The coverage counts cannot be written "at run open from the working streams": the log opens at
    `R/lnk_pipeline_run.R:203`, prepare runs at `:253` (verified). Folded: one counter over FWA lines, #387's edge
    types, groups from `.lnk_discharge_read_each()`, shared by the log and the preflight.
12. `lnk_preflight_discharge()` is called bare by `.lnk_discharge_join()`. Folded: the new argument is optional.
13. `study_area_run.sh --config=` takes only a name. Folded: the fwapg control is a preflight call on a path config.
14. The pre-run gate override is per schema and each schema must exist first. Folded, with `zz480_*` scratch names.
15. `default_mad`'s method list: all 246 rows of the presence table, a test refusing a `cw` fallback. Folded.
16. Shared tokens across `default_mad` and both `default_tuned`s. Folded as a note for research and knowledge.
17. The vignette's `n_gronly` and `readme_figure.R` read the joined layer. Folded into Phase 3.
18. The one-group check needs CH, CO, ST and GR: PARS plus BULK. Folded.
19. The use-rate check needs roles and score files the retirement would delete. Folded: it runs first, on #331's roles.
20. `habitat_variants_score.R` also reads `LNK_KNOWLEDGE_DIR`. Folded.
21. Phase 2's `default_tuned` comparison waits on Phase 1's decisions. Folded: compare against `default` alone if so.
22. Provenance fields are fixed and verified; `default_mad`'s method file needs an entry; `configs/README.md` comes
    from `data-raw/dictionary_readme_build.R`. Folded.

## Declined

None.

## Files the plan names

planning/active/task_plan.md
planning/active/findings.md
planning/active/progress.md
data-raw/thresholds_knowledge_fill.R
tests/testthat/test-thresholds_knowledge_fill.R
inst/extdata/configs/default/parameters_habitat_thresholds.csv
inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv
inst/extdata/configs/default_tuned/parameters_habitat_method.csv
inst/extdata/configs/default_tuned/config.yaml
inst/extdata/configs/default_tuned/README.md
inst/extdata/configs/default_tuned/dimensions.csv
inst/extdata/configs/default_tuned/rules.yaml
inst/extdata/configs/default/dimensions.csv
inst/extdata/configs/default/rules.yaml
inst/extdata/configs/dictionary_dimensions.csv
R/lnk_rules_build.R
R/lnk_habitat_validate.R
R/lnk_discharge.R
R/lnk_pipeline_run.R
R/lnk_scenario_export.R
data-raw/build_rules.R
data-raw/dictionary_readme_build.R
data-raw/habitat_variants_build.R
data-raw/habitat_variants_score.R
data-raw/habitat_score/README.md
data-raw/habitat_score/variants.csv
data-raw/habitat_score/variants_300.csv
data-raw/habitat_score/variants_302.csv
data-raw/habitat_score/variants_305.csv
data-raw/habitat_score/variants_327.csv
data-raw/habitat_score/variants_331.csv
data-raw/habitat_score/variants_331_model.csv
data-raw/habitat_score/variants_364.csv
data-raw/habitat_score/wsg_roles.csv
data-raw/habitat_score/wsg_roles_300.csv
data-raw/habitat_score/wsg_roles_302.csv
data-raw/habitat_score/wsg_roles_327.csv
data-raw/habitat_score/wsg_roles_331.csv
data-raw/habitat_score/wsg_roles_364.csv
data-raw/habitat_validate.R
data-raw/habitat_validate_inputs.R
tests/testthat/test-lnk_config.R
tests/testthat/test-lnk_discharge.R
research/habitat_thresholds.md
research/README.md
NEWS.md
tests/testthat/test-lnk_preflight_discharge.R
tests/testthat/test-lnk_log.R
R/lnk_log.R
R/lnk_persist_init.R
R/lnk_preflight_discharge.R
inst/extdata/configs/default/parameters_habitat_method.csv
inst/extdata/configs/default/overrides/wsg_species_presence.csv
inst/extdata/configs/default_mad/config.yaml
inst/extdata/configs/default_mad/parameters_habitat_method.csv
inst/extdata/configs/default_mad/README.md
inst/extdata/configs/README.md
R/lnk_wsg_resolve.R
R/lnk_vocabulary.R
inst/extdata/vocabulary.csv
data-raw/study_area_wsgs.R
data-raw/study_area_run.sh
data-raw/logs/default_mad_389/README.md
research/habitat_discharge_models.md
RUNBOOK.md
data-raw/wsg_vignette_data.R
data-raw/habitat_diff_segments.R
vignettes/pars-habitat-connectivity.Rmd
inst/vignette-data/pars.gpkg
inst/vignette-data/pars_parity.rds
inst/vignette-data/pars_accessible.rds
data-raw/readme_figure.R
README.md
man/figures/readme-pars.png
