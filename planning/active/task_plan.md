# Task: Backlog move 41: Upper-case species codes in `lnk_presence()` (#622)

**If we do it:** a caller that passes upper-case species codes to `lnk_presence()$is_present()` gets an answer or an error, never a silent `FALSE`. **If we never do:** a script that writes `is_present("BT")` reads every species as absent and goes on, as one evidence script did during move 29.

Move 41 of `planning/backlog.md`, one batch (batch 55, member #615): `lnk_presence()`'s `is_present(sp)` is `sp %in% present`, where `present` holds the presence table's lower-case column names, so `is_present("BT")` returns `FALSE` with no warning. The package's own callers pass lower-case codes, so no persisted output and no token moves. `lnk_pipeline_access()` calls `presence$is_present(s)` three times and `.lnk_presence_fn()` hands the same function to `lnk_pipeline_mapping_code()` and `lnk_mapping_code()`, so an outside caller passing upper-case codes with an `lnk_presence` object gets a silent skip or an empty mapping code today.

**Touches:** `R/lnk_presence.R`, `tests/testthat/test-lnk_presence.R`, `man/lnk_presence.Rd`, `R/lnk_pipeline_mapping_code.R`, `tests/testthat/test-lnk_pipeline_mapping_code.R`

## Decided at the gate

No plan gate in this pane: drafted by the session that explored the code, parked for the coordinator's plan gate.

- **Fold case, do not refuse** (mechanism, decided in the plan, 2026-12-15): `is_present(sp)` becomes `tolower(sp) %in% present`. It is the smaller change, `.lnk_presence_fn()`'s named-logical branch already folds the same way (#351), and a test already holds the two forms equal, so folding keeps one answer across both. A refusal would turn every outside caller's silent `FALSE`, skip or empty code into an error and edit that reader and its test too; nothing is gained by it that the fold does not already give, since `present` holds lower-case codes only.
- No output, token, `config_hash` or persisted table moves; the pipeline's own calls pass lower-case codes.
- **Fold both sides** (Plan review, Gap 2; mechanism): `is_present` is `function(sp) tolower(sp) %in% tolower(present)`, so a hand-built presence table with an upper-case column (`BT`) keeps answering `TRUE` for `"BT"`, as it does today. `present` and `absent` stay as returned, and the `@return` bullets say they carry the table's own spelling, lower case in every bundled table.
- **The two mapping-code functions keep taking lower-case species arguments** (Plan review, Gap 1; mechanism): `lnk_pipeline_mapping_code()` and `lnk_mapping_code()` build `has_barriers_<sp>_dnstr` and `spawning_<sp>` names from `species_resident` / `species_anadromous` as given, so an upper-case `species_resident = "BT"` with an `lnk_presence` object returns `""` today and would return a bogus `ACCESS;...` after the fold (the same output they already give with `presence = NULL`). The plan documents that those arguments are lower case in their `@param` text and passes no upper-case species set through `mc_build` in a test; it does not lower-case the sets (that would move `mapping_code_<sp>` column names for upper-case callers). So the fold answers `is_present()`; it does not make an upper-case species set work in the two mapping-code functions.

## Phase 1: Batch 55, upper-case species codes in `is_present()`

- [ ] Before building: `bash "$T/skills/_shared/members_check.sh" origin 622 622-backlog-move-41-upper-case-species-codes --batch 55` (T from `soul_published_tree`); on any line but `FREE #615`, build nothing and write the line under `## Open decisions`
- [ ] Tests first: in `tests/testthat/test-lnk_presence.R`, `is_present("BT")`, `is_present(c("BT", "st", "Cm"))` and a mixed vector equal the lower-case answers on ADMS (TRUE FALSE TRUE) and on an absent species, and a table with an upper-case `BT` column answers `TRUE` for `"bt"` and `"BT"`: these fail on the unfolded function. Pins that already pass: `is_present(character(0))` stays `logical(0)`, `is_present(NA_character_)` is `FALSE`, `is_present(NULL)` is `logical(0)`
- [ ] In `tests/testthat/test-lnk_pipeline_mapping_code.R`: `.lnk_presence_fn()` of an `lnk_presence` object and of the equal named logical vector answer alike for upper-case, lower-case and mixed codes (the #351 test's pair, extended; fails on the unfolded function), and a mapping code built with the `lnk_presence` object and lower-case species is unchanged (a pin). No test passes upper-case `species_resident`
- [ ] `R/lnk_presence.R`: `is_present = function(sp) tolower(sp) %in% tolower(present)`; the `@return` bullets say `is_present` folds case and that `present` / `absent` keep the table's spelling, and the example shows `is_present("BT")`; the example block stays `\dontrun` as it is (it reads a bundle)
- [ ] `R/lnk_pipeline_mapping_code.R` and `R/lnk_mapping_code.R`: the `.lnk_presence_fn()` comment says an `lnk_presence` object's `is_present` and the named-logical form both fold case (a hand-made `is_present` is its own); the `species_resident` / `species_anadromous` `@param` text says lower-case codes; no code change
- [ ] `devtools::document()` touches `man/lnk_presence.Rd`, `man/lnk_pipeline_mapping_code.Rd` and `man/lnk_mapping_code.Rd` only, and carries the text above

## Phase 2: Verify and ship

- [ ] `NOT_CRAN=true Rscript -e 'devtools::test(filter = "lnk_presence|lnk_pipeline_mapping_code|lnk_pipeline_access|lnk_mapping_code")'` passes; `lintr::lint_package()` adds no lint over `origin/main` (per file, linter and line)
- [ ] Restore the unfolded `is_present` and watch the upper-case and mixed tests fail (the pins pass), then put the fold back
- [ ] `/code-check branch`
- [ ] `/planning-archive`, then `/gh-pr-push` with `Bump: patch` in the body (no NEWS or version edit; `/gh-pr-merge` releases) and `Closes #622`, `Closes #615` outside any code span

## Open decisions

1. The `groups` argument of `lnk_presence()` is matched lower case too (`intersect(groups[[g]], species_cols)`, `R/lnk_presence.R:111`): a hand-built upper-case group member promotes nothing, silently, the same family as #615 on a different argument. The bundle path is safe (`.lnk_presence_groups()` lower-cases). Move 41's issue says each other piece is filed as its own issue naming move 41, but an issue is not filed without its body reviewed, and fixing it here would change `present` for hand-built upper-case groups. What do you want done with it?
   a. File it as its own issue naming move 41, body drafted in `findings.md` (recommended)
   b. Fold `tolower(groups[[g]])` into this PR, with its own test
   c. Leave it unfiled

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (once over the branch)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: the new tests fail on the unfolded function and pass on the fold; the existing `lnk_presence`, access and mapping-code tests pass unchanged, which is the proof the pipeline's lower-case calls are untouched.
