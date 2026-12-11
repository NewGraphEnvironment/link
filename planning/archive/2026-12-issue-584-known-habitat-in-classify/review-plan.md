# Plan review — #584, backlog move 34 (2026-12-06)

Blockers raised: 1
Owner forks: 1

Run synchronously before the baseline, by a Plan agent reading the plan, the three issues, link's code and fresh's source at v0.60.1. Each finding was probed or reasoned against the code before folding; the probes are noted.

## Findings and verdicts

- **B1 (Blocker), folded.** `attr<-` on NULL errors, and `.lnk_habitat_gate_overlay()` returns NULL for the `bcfishpass` bundle (overlay off). Probed: `attr(x, "a") <- 1` on `x <- NULL` raises in R. The helper now returns NULL before setting it (1c, Decided).
- **G1 (Gap), folded.** A comment in `default/config.yaml` moves `config_hash` for five bundles; under option (a) the file is not touched.
- **G2 (Gap), folded.** The "no `user_habitat_classification`" refusal cannot live in `.lnk_config_pipeline_check()`, which never sees `files`; it moves to `lnk_config()`.
- **G3 (Gap), folded.** `range_mode` forced and validated on the gate's first line; roxygen example; mock test through the helper.
- **G4 (Gap), folded.** Preflight test edits named (count 4 to 3; the mismatch test rewritten on `.frs_habitat_models`), plus `R/lnk_rules_build.R:631`.
- **G5 (Gap), folded.** Every `fresh/R/frs_habitat.R:` cite in `dictionary_parameters_fresh.csv`, `species_code`'s included; README via `data-raw/dictionary_readme_build.R`.
- **G6 (Gap), folded.** The gate paragraph is RUNBOOK §3. Probed: `RUNBOOK.md:496-498`.
- **G7 (Gap), folded.** A `species:` code with no `cluster_rearing` is dropped silently by fresh; connect stops on it.
- **O1 (Ordering), folded.** `working_<wsg>` is recreated by each run and shared by bundles. Probed: `R/lnk_pipeline_run.R:226` (`lnk_pipeline_setup(..., overwrite = TRUE)`). The count runs after each build.
- **O2 (Ordering), folded.** The 1d comparison conflates pin and code: bisect by building main on the new pin; every scratch bundle names its schema.
- **A1 (Assumption), folded.** The persist primary keys are the province-wide evidence for the pin; MORR and BABL confirm.
- **A2 (Assumption), folded.** `known = NULL` equivalence holds by construction; the build proves 0.58.0 against the new pin.
- **A3 (Assumption), folded.** The trigger changes nothing under a bundle that applies the overlay (known spawning is already `spawning`); the trigger arm is predicted identical and open decision 1 reframed.
- **A4 (Assumption), folded.** BABL's number is confounded by connectivity and the gate; categories added, km from union ranges.
- **A5 (Assumption), folded.** Diff the reference's MORR ST known rows against link's copy.
- **A6 (Assumption), folded.** No BT rows in the shipped known table. Probed: the CSV's species are CH, CM, CO, PK, SK, ST, WCT.
- **S1 (Scope), folded.** One PR; the owed note to fresh also names the test-time `.frs_range_pred()` read.
- **C1 (Acceptance), folded.** The `bcfishpass` header requires the suite ADMS, BULK, BABL, ELKR. Probed: `inst/extdata/configs/bcfishpass/config.yaml:3-6`. Added to 1a and 1e.
- **C2, C3 (Acceptance), folded.** Named comparison columns; the gate fixture gains -1, NA and a two-line straddle.
- **Q10 (owner fork), written under `## Open decisions`.** `default`'s range rule alone, with whether `default_extrabreaks` and `default_rearbreaks` follow.
- **Out of scope, owed as an issue.** `pretest_inputs.csv` maps fresh's `inst/extdata/crossings.csv` to `none` though link reads it.

## Files the plan names

DESCRIPTION
NEWS.md
CLAUDE.md
RUNBOOK.md
R/lnk_preflight_fresh.R
R/lnk_config.R
R/lnk_pipeline_classify.R
R/lnk_pipeline_connect.R
R/lnk_habitat_gate.R
R/lnk_rules_build.R
R/lnk_pipeline_prepare.R
R/lnk_pipeline_run.R
R/lnk_vocabulary.R
R/lnk_log.R
R/lnk_persist_init.R
R/lnk_persist_write.R
man/lnk_preflight_fresh.Rd
man/lnk_config.Rd
man/lnk_pipeline_classify.Rd
man/lnk_pipeline_connect.Rd
man/lnk_habitat_gate.Rd
tests/testthat/test-lnk_preflight_fresh.R
tests/testthat/test-lnk_config.R
tests/testthat/test-lnk_pipeline_classify.R
tests/testthat/test-lnk_pipeline_connect.R
tests/testthat/test-lnk_habitat_gate.R
tests/testthat/test-dictionaries.R
inst/extdata/configs/bcfishpass/config.yaml
inst/extdata/configs/default/config.yaml
inst/extdata/configs/bcfishpass/parameters_fresh.csv
inst/extdata/configs/bcfishpass/overrides/user_habitat_classification.csv
inst/extdata/configs/dictionary_parameters_fresh.csv
inst/extdata/configs/README.md
data-raw/dictionary_readme_build.R
data-raw/pretest_inputs.csv
data-raw/pretest.R
data-raw/wsg_run_one.R
data-raw/barriers_seed.R
data-raw/wsg_recompute_one.R
data-raw/habitat_variants_build.R
data-raw/compare_adms.R
data-raw/recompute_readers_check.R
data-raw/logs/known_habitat_573/
research/bcfishpass_comparison.md
research/dimensions_audit.md
