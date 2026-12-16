# Plan review for #622 (Plan agent, 2026-12-15)

Blockers raised: 0
Owner forks: 1

Verdicts (each probed against the code before folding):

- **Gap 1** (upper-case `species_resident` through the two mapping-code functions turns `""` into a bogus `ACCESS;...`): confirmed at `R/lnk_pipeline_mapping_code.R:202-213`. Folded as a documented limit: species arguments stay lower case, no test passes upper case.
- **Gap 2** (a presence table with an upper-case column stops answering `TRUE`): confirmed (`R/utils.R:187-189` keeps names). Folded: `tolower` on both sides.
- **Gap 3** (the `groups` gap is not filed as an issue): the owner decides, as `## Open decisions` 1 in `task_plan.md`; a draft is in `findings.md`.
- **Ordering**: only the upper-case and mixed assertions fail on the unfolded function; the `character(0)`, `NA` and `NULL` assertions are pins. Folded into the test checkboxes.
- **Roxygen**: `present`/`absent` bullets and the `.lnk_presence_fn` comment worded for `lnk_presence` objects only. Folded.
- **Fold over refuse**: agreed.

## Files the plan names

R/lnk_presence.R
R/lnk_pipeline_mapping_code.R
R/lnk_mapping_code.R
tests/testthat/test-lnk_presence.R
tests/testthat/test-lnk_pipeline_mapping_code.R
man/lnk_presence.Rd
man/lnk_pipeline_mapping_code.Rd
man/lnk_mapping_code.Rd
