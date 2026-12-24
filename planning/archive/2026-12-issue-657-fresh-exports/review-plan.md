# Plan review — #657 (2026-12-23)

Blockers raised: 0
Owner forks: 0

A read-only Plan agent reviewed the drafted plan against the issue, its member and the code. It ran no tests and connected to no database. Claims marked "checked" were re-read in this session before folding.

## Findings

1. **Gap — the empty internals list was underspecified.** A hardcoded `character(0)` cuts the derivation from the formals list, and `test-lnk_preflight_fresh.R` compares `names(list())` (`NULL`) with it. **Folded** (checked): derive with `as.character(names())`, rewrite the assertion.
2. **Acceptance — "fails against a fresh without the exports" could not run as planned.** `load_all()` refuses the old fresh and an environment cannot stand in for a namespace. **Folded** (checked: `NAMESPACE` imports nothing from fresh): run the installed branch link against fresh 0.61.3 from scratch libraries.
3. **Gap — a stale comment in `R/lnk_habitat_gate.R`** ("would pin a fourth fresh internal"). **Folded** (checked).
4. **Gap — `RUNBOOK.md` §8d needs a rewrite, not renaming**, and states the pin. **Folded** (checked).
5. **Gap — `R CMD INSTALL` records no commit sha**, and `pak` would not leave fresh alone in the library. **Folded**: `git archive` of the tag, sha checked (`3ad8dea66737e5de329fa9515d487875cd78a446`, checked).
6. **Gap — no mechanism for "local database only"**, and scripts the tests start run `library(link)`. **Folded** (checked: `tests/testthat/setup.R`, the CI "Install link" step).
7. **Acceptance — the before/after step could pass on empty results.** **Folded**: species sets, `near_present` and an unlisted code named, and a non-empty requirement.
8. **Gap — "fresh's three files" unnamed**, and the existing test asserts only that no reached file is mapped `none`. **Folded**.
9. **Gap — Owed: "0.62.0 or later" should be the tag**, and fresh should be told after the release. **Folded**.

## Confirmed by the review

- No other call site, script, workflow or dictionary reference was found.
- The widened walker stays green: the one value-only reference in `R/` today is `fresh::frs_order_child`, already required.
- No output moves: the pin claim rests on fresh's diff, and the before/after run shows each export equals its internal.

## Files the plan names

DESCRIPTION
NAMESPACE
R/lnk_config.R
R/lnk_discharge.R
R/lnk_persist_write.R
R/lnk_preflight_fresh.R
R/lnk_habitat_gate.R
R/lnk_pipeline_classify.R
man/lnk_preflight_fresh.Rd
inst/extdata/configs/dictionary_species_modelled.csv
inst/extdata/configs/README.md
tests/testthat/setup.R
tests/testthat/test-lnk_preflight_fresh.R
tests/testthat/test-lnk_persist_write.R
tests/testthat/test-lnk_rules_build.R
tests/testthat/test-pretest.R
data-raw/pretest.R
data-raw/pretest_inputs.csv
.github/workflows/R-CMD-check.yaml
RUNBOOK.md
research/habitat_validation.md
