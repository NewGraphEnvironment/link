# Plan review — #583 (backlog move 33), 2026-12-05

Blockers raised: 0
Owner forks: 0

One synchronous Plan review of `task_plan.md` against #583, #580 and the code. Each finding probed
before folding; the plan's two open decisions predate the review (it sharpened both, raised none).

1. **Gap — decision 1 left out link's evidence against 0.0549.** Probed: `research/habitat_thresholds.md`
   row "GR rear (in sample, PARS) | added | 367 | 0 | 48 | 0.00 | unused: against the gradient
   loosening". Folded: decision 1 now states it beside the catch-rate evidence.
2. **Ordering — tests red between Phase 1 and Phase 2.** Probed: `test-lnk_config.R`'s
   default-vs-tuned diff list would gain `GR,spawn_channel_width_min,3,4` until the fill runs.
   Folded: `default` and `default_tuned` change in one commit (Phase 1).
3. **Scope — cheaper correct route for the build.** Probed: `habitat_variants_build.R`'s
   `bundle_cfg()` takes `lnk_config(equals_bundle)`, and `lnk_config()` accepts a directory path
   (`R/lnk_config.R`). Folded: route (c), base on the branch plus a scratch `default_before`
   bundle and `default_mad` as variants; two closure builds only as the fallback.
4. **Assumption — `mad` bundles' GR rearing moves under either answer to decision 2.** Agreed
   (gradient is read under `mad`). Folded: `default_mad` is always a variant; #480's PARS numbers
   cited for comparison.
5. **Scope — NATR adds little.** Agreed (same species as PARS, same drainage). Folded: the second
   group is a GR group outside the Peace, picked by closure cost.
6. **Assumption — decision 2 argued from flows that are not MAD.** Agreed. Folded: argued from
   link's retired observed floor (0.96) and called a kept placeholder.
7. **Gap — docs list missed statements.** Probed by grep. Folded: test title, `config.yaml`
   `source:` and stale `path:`, `habitat_discharge.md` column header and paragraph,
   `habitat_thresholds.md`'s #480 tables, the vignette's re-cache (owed).
8. **Acceptance — rules check.** Probed: GR `rear_wetland` `no`, `rear_wetland_flow` `free`.
   Folded: the exact `lnk_rules_build(to = tempfile())` check and the full reason.
9. **Acceptance — docs grep not runnable.** Folded: the exact `git grep` and its allowed hits.
10. **Acceptance — band trace had no residual rule.** Folded: every segment outside the band
    listed and named.
11. **Assumption — `config_hash` reason in the issue body.** Agreed; noted in `findings.md`
    (the conclusion holds).

## Files the plan names

inst/extdata/configs/default/parameters_habitat_thresholds.csv
inst/extdata/configs/default/config.yaml
inst/extdata/configs/default/README.md
inst/extdata/configs/default/dimensions.csv
inst/extdata/configs/default/rules.yaml
inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv
inst/extdata/configs/default_tuned/config.yaml
inst/extdata/configs/default_tuned/README.md
inst/extdata/configs/default_tuned/rules.yaml
inst/extdata/configs/default_mad/README.md
inst/extdata/parameters_habitat_rules.yaml
data-raw/thresholds_knowledge_fill.R
data-raw/query_width_mad_equivalent.R
data-raw/habitat_variants_build.R
data-raw/study_area_wsgs.R
data-raw/wsg_vignette_data.R
R/lnk_config.R
R/lnk_rules_build.R
R/lnk_vocabulary.R
R/lnk_log.R
tests/testthat/test-lnk_config.R
README.md
research/habitat_thresholds.md
research/habitat_discharge.md
vignettes/pars-habitat-connectivity.Rmd
NEWS.md
CLAUDE.md
