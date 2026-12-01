# Plan review — #531 (backlog move 19), 2026-11-29

Blockers raised: 2
Owner forks: 0

A Plan agent read the plan against #531, #527, #522, #525 and the code at `67e164ae`. Each finding below was probed before it was folded; the verdict says what changed.

## Blocker

1. **The driver does not lose the recompute's error text.** `message()` goes to stderr; `recompute_one()` sends `>log 2>&1` (`study_area_run.sh:792-797`), the early scheduler calls the same function (`study_area_recompute.sh:198`, probed), and the finish phase concatenates the job logs. So the unheld refusal would appear in the log, and #527's "no text" is most likely a view keeping only `[wsg_recompute_one]` lines. **Folded:** Phase 1 asks #527 for the job logs and tests the cause by computing line-rule deps against the 17 groups, with modelling only as a fallback; Phase 2 puts the reason on the prefixed line.
2. **The exact-list check cannot reuse the dependency map before spend as placed** (`recompute_deps.R` starts after bucket resolution and is awaited at `:2150`), and it must subtract groups the schema already holds or it refuses move 17's re-runs. **Folded** into Phase 4, with `--preflight-only` covered.

## Gap

- `--keep-working` must cross ssh (`remote_leg_cmd`, `study_area_remote.sh:102`, probed) and join the `--recompute-only` refusal list. **Folded** (Phase 5).
- The success-path drop in `lnk_pipeline_run()` runs before the log closes (`:426-433`, probed). **Folded:** `wsg_run_one.R` drops after the run returns.
- `lnk_pipeline_setup()` has no run id. **Folded:** stamp in `lnk_pipeline_run()`.
- Lister patterns were wrong (`w<digits>*` is not made by anything; `zz_test`, `zz_lnk_`, `lnk_test_`, `test465`, `test270`, `score<n>_` are, probed by grep). **Folded**, with a test against the name sites and log-table fallback for scratch persist schemas.
- A post-condition failure is a plain `stop()`; class cannot label it. **Folded:** its own `tryCatch` in the script.
- Phase 3's class was too broad. **Folded:** only for a non-empty link side, no `species =` narrowing; inherits `error`.
- Finish-phase tests belong in `test-study_area_finish.R`; the notes test only confirmed existing behaviour. **Folded.**

## Ordering

- Transitive line rule needs a ceiling and fallback before measuring. **Folded** (40 groups; one level with a written override; else split).
- Closure mode goes in `study_area_wsgs.R` or an opt-in argument, not `lnk_wsg_resolve()`'s default. **Folded.** Variants-base case named as deferred.
- Say on #527 now that the job can set the override. **Folded** into Phase 1.

## Assumption

- `wsg_vignette_data.R` does not read a working schema (probed: only message text at `:78`). **Folded:** three research scripts.
- `pretest_inputs.csv` rows for `lnk_wsg_deps.R` and `lnk_working_schemas.R` depend on reachability. **Folded.**
- A drop inside `lnk_pipeline_run()` would land in the gate's minutes. **Folded:** printed outside the clock.

## Scope

- Proposed a split (PR 1: Phases 1-3 plus the exact-list check; #522 closure mode and #525 as their own issues). **Declined in part:** kept in one PR because the batch's one run proves all three and #525 is small once the drop sits in `wsg_run_one.R`; closure mode splits under the umbrella's rule if Phase 4's ceiling trips. Recorded under "Decided at the gate".

## Acceptance

- Phase 6's negative runs on a 17-group list like #527's, and the PR says scheduled runs publish only once the external job changes. **Folded.**
- RUNBOOK §8d and `study_area_run.sh:1767-1768` still call the closure "not a correctness lever" (probed). **Folded** into Phase 4.

## Files the plan names

planning/active/task_plan.md
planning/active/findings.md
RUNBOOK.md
NEWS.md
CLAUDE.md
data-raw/wsg_recompute_one.R
data-raw/study_area_run.sh
data-raw/study_area_finish.sh
data-raw/study_area_remote.sh
data-raw/study_area_compare.R
data-raw/study_area_wsgs.R
data-raw/study_area_buckets.R
data-raw/study_area_recompute.sh
data-raw/recompute_deps.R
data-raw/wsg_run_one.R
data-raw/wsg_compare.R
data-raw/habitat_variants_build.R
data-raw/pretest_inputs.csv
data-raw/breaks_diff.R
data-raw/crossings_parity.R
data-raw/exp_gradient_extra_breaks.R
data-raw/wsg_vignette_data.R
data-raw/logs/study_area_531/
R/lnk_pipeline_run.R
R/lnk_pipeline_setup.R
R/lnk_compare_mapping_code.R
R/lnk_compare_run.R
R/lnk_wsg_downstream_check.R
R/lnk_wsg_deps.R
R/lnk_wsg_resolve.R
R/lnk_working_schemas.R
tests/testthat/test-driver_config.R
tests/testthat/test-study_area_finish.R
tests/testthat/test-study_area_remote.R
tests/testthat/test-pretest.R
