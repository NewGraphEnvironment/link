# Findings — Backlog move 49: fresh's exports in place of the three internals (#657)

## Issue context

**If we do it:** link calls fresh through its exported, documented functions alone. **If we never do:** link keeps taking three fresh internals with `getFromNamespace()`, held in place by a contract test in fresh and a list in link's preflight.

The batch and its order are in `planning/backlog.md`, move 49. fresh v0.62.0 (2026-12-23) exports `frs_habitat_models()`, `frs_near_river_specs()` and `frs_sql_num()`, so nothing is waited on. Run `/planning-init <this issue>` to plan it: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 49, and places it nowhere in `planning/backlog.md`.

## Batch 64: fresh's exports in place of the three internals

**Why here:** one pin bump and three call sites. fresh keeps the internals until link has moved, so nothing breaks until then; once this is merged and released, fresh drops its contract test and decides for each internal whether it folds into its export.

**Touches:** `DESCRIPTION`, `R/lnk_config.R`, `R/lnk_discharge.R`, `R/lnk_persist_write.R`, `R/lnk_preflight_fresh.R`, `man/lnk_preflight_fresh.Rd`, `inst/extdata/configs/dictionary_species_modelled.csv`, `inst/extdata/configs/README.md`, `tests/testthat/test-lnk_preflight_fresh.R`, `tests/testthat/test-lnk_persist_write.R`, `tests/testthat/test-lnk_rules_build.R`, `tests/testthat/test-pretest.R`, `RUNBOOK.md`, `research/habitat_validation.md`

**Decided at the gate:** nothing to decide. No output moves from the exports: each returns the internal's own value; the plan reads that release's other changes under fresh's `R/` before saying so of the pin. The pin voids the pre-run gate's record, so this merges before move 17's gate or after its runs; it is not a wait.

**Done when:** no `getFromNamespace()` call on fresh is left in `R/`; the preflight passes with no internals listed and still fails on a fresh without the exports; the suite passes at the new pin.

| issue | title |
|---|---|
| #654 | Call fresh's exports in place of the three internals taken with getFromNamespace() |


## Member #654

**If we do it:** link calls fresh through its exported, documented functions alone. **If we never do:** link keeps taking three fresh internals with `getFromNamespace()`, held in place by a contract test in fresh and a list in link's preflight rather than by fresh's API.

## Why

A fresh change gives each of the three internals an exported form with the same arguments in the same order. fresh keeps the internals until link has moved, so nothing breaks while this waits.

| link call site | takes now | calls instead |
|---|---|---|
| `.lnk_wsg_model()`, `R/lnk_config.R` | `.frs_habitat_models` | `fresh::frs_habitat_models(wsg_codes = , params_method = )` |
| `.lnk_near_river_pairs()`, `R/lnk_discharge.R` | `.frs_near_river_specs` | `fresh::frs_near_river_specs(params = , species = , models = )` |
| `.lnk_near_river_pair_sets()`, `R/lnk_persist_write.R` | `.frs_sql_num` | `fresh::frs_sql_num()`, still through `vapply(..., "")` |

`fresh::frs_sql_num()` rather than a copy in link: the persist delete matches a near_river pair by the number fresh stored, which fresh wrote with this formatter (10 significant digits). A copy that drifted would leave old rows behind with no error.

## What to change

- [ ] The three call sites, with the arguments of the first two named. link's list of internals pins argument order; its check on exports (`.lnk_fresh_missing_formals()`) tests only that an argument exists, so a call by position would lose that protection.
- [ ] `.lnk_fresh_required()` gains the three names, and `.lnk_fresh_required_formals()` the arguments of the first two.
- [ ] `.lnk_fresh_required_internal_formals()` loses all three. **An empty list stops every run as the preflight stands:** `.lnk_fresh_required_internal()` is `names()` of it, `names(list())` is `NULL`, and `stopifnot(is.character(required_internal))` refuses `NULL`. Return `character(0)` there, or take the internals check out.
- [ ] The `fresh (>=)` floor and the `Remotes:` tag, together (a test requires them equal), at the first fresh release with the exports: **fresh 0.62.0, tag `v0.62.0` (released 2026-12-23), which carries the exports.**
- [ ] Tests: `test-lnk_preflight_fresh.R` expects three internals and at least one `getFromNamespace()` call on fresh, and one test uses `.frs_habitat_models` as its example; `test-lnk_persist_write.R`, `test-lnk_rules_build.R` and `test-pretest.R` (line 628, `fresh:::.frs_sql_num(1)`) each call an internal directly.
- [ ] `RUNBOOK.md`'s section on the preflight, and the comments that name the internals.

## Other fresh internals link reads, off the run path

None is in link's list or fresh's contract test, so a rename in fresh would be found only when the test or script runs. They have no export, and this issue need not settle them:

- `.frs_range_pred`: `tests/testthat/test-lnk_habitat_gate.R:170`, comparing link's own copy of the predicate text with fresh's
- `.frs_state`: `tests/testthat/test-lnk_db_conn.R:25`
- `.frs_rule_to_sql`: `data-raw/query_habitat_thresholds_mad.R:164`

## What does not change

Each export returns the internal's own value, so no build output moves. The exports refuse only input link does not pass: a size model other than `cw` or `mad`, and anything but one number that is not missing.

Relates to the fresh change that added the exports.


## Planning, 2026-12-23

In the two bodies above, references to another repository's issues are replaced by words.

- fresh v0.61.3...v0.62.0 under `R/`: `frs_habitat.R` changes one roxygen comment, `frs_habitat_predicates.R` adds `frs_near_river_specs()`, `utils.R` adds `frs_sql_num()` and `frs_habitat_models()`. Each export returns the internal's own value. `frs_near_river_specs()` refuses a model other than `cw` or `mad`; `frs_sql_num()` refuses a missing or non-numeric value, a list of more than one and a 64-bit integer, and allows infinite.
- `.lnk_fresh_callsites()` sees a fresh function only as the head of a call. `.lnk_fresh_internal_calls_in()` covers `getFromNamespace()`, and `pretest_ns_calls()` in `data-raw/pretest.R` already reads value references, so the gate's reach does not change.
- With an empty internals list only `is.character(required_internal)` fails, because `names(list())` is `NULL`; the other argument checks pass.
- The member's file list also names `test-pretest.R`: its call to an internal is a fixture that is parsed and never run.
