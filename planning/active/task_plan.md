# Task: Backlog move 49: fresh's exports in place of the three internals (#657)

**If we do it:** link calls fresh through its exported, documented functions alone. **If we never do:** link keeps taking three fresh internals with `getFromNamespace()`, held in place by a contract test in fresh and a list in link's preflight.

One batch (64), one member (#654), one pull request.

## Decided at the gate

No pane gate: drafted for the coordinator's plan gate. The issue says there is nothing for the owner to decide. The calls below are mechanism, made in planning (2026-12-23).

- **The internals check stays, with an empty list.** `.lnk_fresh_required_internal_formals()` returns `list()`, and `.lnk_fresh_required_internal()` returns `as.character(names(<that list>))`: still derived, so a name added to the list reaches the check, and `character(0)` when empty (review). So `lnk_preflight_fresh()` keeps its signature and its guard still fails a `getFromNamespace()` call on fresh that comes back unpinned.
- **The preflight's call-site walker is widened.** `.lnk_fresh_callsites()` records `fresh::x` only where it is the head of a call, so `vapply(x, fresh::frs_sql_num, "")` is invisible to it: a probe returned `character(0)` for that form and `frs_sql_num` for a direct call. It will record every `::` and `:::` reference, or the required list could drop `frs_sql_num` with the suite green.
- **The pin is fresh v0.62.0, the issue's tag,** although v0.63.0 and v0.63.1 are out. From link's current pin (v0.61.3) to v0.62.0, fresh's `R/` gains three exports and changes one roxygen comment; `DESCRIPTION` changes only its version and date.
- **The build uses a scratch R library holding fresh 0.62.0 alone.** The shared library is left as it is, since other sessions load from it (CLAUDE.md, "Measure before and after a pin from scratch libraries").
- **The fresh internals read off the run path stay** (the three the member lists, and the `exists()` skip on `.frs_validate_rear_connected` in `test-lnk_rules_build.R`). None has an export.

## Phase 1: batch 64, fresh's exports in place of the three internals (#654)

- [ ] Before building: the backlog's members re-check for batch 64, as /planning-init step 4 gives it
- [ ] Scratch library holding fresh alone: `git archive` of tag `v0.62.0` from the fresh checkout into a scratch directory, then `R CMD INSTALL -l <lib>`. That records no commit sha (review), so check that `v0.62.0^{commit}` is `3ad8dea66737e5de329fa9515d487875cd78a446`, the installed version is 0.62.0 and the three exports exist. Do not use `pak`, which also installs dependencies there. Every R run below sets `R_LIBS` to it
- [ ] Before editing, save from `main`'s code what the three call sites return for every bundle (no database needed; keep the output outside the repo):
  - `.lnk_wsg_model()` over every group of the bundle's method table and one unlisted code
  - `.lnk_near_river_pairs()` for `cw`, `mad` and both
  - `.lnk_near_river_pair_sets()` for `cfg$species` and for each species alone, with `near_present` `FALSE` and `TRUE`, under a fixed schema name
  - stop unless `default` returns rows for both `channel_width` and `discharge`: `identical()` over `NULL` says nothing about `frs_sql_num`
- [ ] `DESCRIPTION`: the `fresh (>=)` floor and the `Remotes:` tag together, to 0.62.0
- [ ] `.lnk_wsg_model()` (`R/lnk_config.R`) calls `fresh::frs_habitat_models(wsg_codes = , params_method = )`. Keep the function's line count, or update the `consumed_by` line numbers in `dictionary_species_modelled.csv` and re-render `configs/README.md`
- [ ] `.lnk_near_river_pairs()` (`R/lnk_discharge.R`) calls `fresh::frs_near_river_specs(params = , species = , models = )`; its roxygen names the export
- [ ] `.lnk_near_river_pair_sets()` (`R/lnk_persist_write.R`) passes `fresh::frs_sql_num` through `vapply(..., "")`; its comment names the export
- [ ] `R/lnk_preflight_fresh.R`: `.lnk_fresh_required()` gains the three names; `.lnk_fresh_required_formals()` gains the arguments of `frs_habitat_models` and `frs_near_river_specs`, with the 0.62.0 note; the internals list is empty and `.lnk_fresh_required_internal()` returns `character(0)`; the walker records value references; the roxygen and comments stop saying link calls three internals; `devtools::document()` for `man/lnk_preflight_fresh.Rd`
- [ ] `R/lnk_habitat_gate.R`: the `.lnk_range_pred()` comment says calling fresh's predicate "would pin a fourth fresh internal"; after this change there are none, so reword it (review)
- [ ] `test-lnk_preflight_fresh.R`:
  - the formals list is empty and `.lnk_fresh_required_internal()` is `character(0)` (the current assertion compares `names()` of the list, which is `NULL`, with it, so rewrite it), and no `getFromNamespace()` call on fresh is found in the namespace
  - a positive control for that empty result: mock a binding neither walker reads, such as `.lnk_fresh_ns`, with a body that calls `getFromNamespace()` on fresh, and the whole-namespace walk finds it
  - the walker finds `fresh::x` passed as a value: mock the same way with a made-up `fresh::frs_made_up` passed as a value (red against `main`'s head-only walker)
  - the older-fresh fake namespace expects the new missing arguments
  - the changed-signature test uses an export's name, so no test depends on an internal fresh may drop
  - the preflight with an empty internals list passes, and the fresh-absent branch still reports
- [ ] `test-lnk_persist_write.R` and `test-lnk_rules_build.R` call the exports; the parser fixture in `test-pretest.R` uses made-up names, keeping each call shape it reads
- [ ] `RUNBOOK.md`: §8d's preflight paragraph is rewritten for an empty list, not only renamed (it describes three positional internals, the exact-formals test, the drift guard and fresh's contract test), with a sentence on the v0.62.0 pin ahead of the pin history (review); §7's two places that name the internals, and `research/habitat_validation.md`, name the exports
- [ ] `NEWS.md` is left to the release

## Owed at the end (reported, done after merge)

- [ ] fresh at tag v0.62.0, as the pin, in each host's shared R library, and each host re-prepped
- [ ] The pre-run gate run again before the next provincial run, since the pin voids its record
- [ ] Once released, tell fresh that link has moved, so it can drop its contract test; its internals stay until every host runs a link that uses the exports

## Validation

- [ ] The three call sites return `identical()` values before and after, for every bundle
- [ ] No `getFromNamespace()` call on fresh is left in `R/` (the whole-namespace walk, and a search of `R/`)
- [ ] `lnk_preflight_fresh()` passes against fresh 0.62.0 with no internals listed
- [ ] After all edits, against a fresh without the exports it fails: install the branch's link into its own scratch library, put fresh 0.61.3 alone in another, and run `link::lnk_preflight_fresh()` with link's library and then 0.61.3's in `R_LIBS` (`load_all()` refuses the old fresh, and a plain environment cannot stand in for its namespace). Expect the version below the floor, the three exports missing, and the arguments of two of them
- [ ] Each new or changed guard in the preflight test goes red with its defect restored
- [ ] Tests pass at the new pin, against the local database only: bypass the user environment file (`R_ENVIRON_USER=/dev/null`) and set the `PG*` variables to the local database `tests/testthat/setup.R` tries first. Install the branch's link into the scratch link library first, as CI does, because scripts the tests start run `library(link)`
- [ ] The pre-run gate's map covers every changed file, and its reach at fresh v0.62.0 (`pretest_reach_fresh_at()`) still holds the three files the pin changes under fresh's `R/`: `frs_habitat.R`, `frs_habitat_predicates.R`, `utils.R`. Check that the reach tests in `test-pretest.R` ran rather than skipped
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
