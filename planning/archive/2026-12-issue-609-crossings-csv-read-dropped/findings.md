# Findings — Backlog move 39 (#609)

## Issue context

Move 39 of `planning/backlog.md`: batch 52 (#604, the load reads fresh's 533k-row `crossings.csv` into `<working>.crossings`, which `.lnk_crossings_union()` drops and rebuilds from the database primitives before anything reads it) and batch 53 (#605, `test-lnk_wsg_deps.R` counts other sessions' temp tables). Full text: #609's body, #604, #605. None of the three has a comment that asks for anything.

## What the exploration found (2026-12-12, at `5532336b`, link 0.108.1)

- `lnk_pipeline_run()` runs `load`, `prepare`, `crossings`, `break`. `lnk_pipeline_prepare()` reads no `crossings` table (grep over `R/lnk_pipeline_prepare.R`). The first reader of `<schema>.crossings` after the load is the `crossings` step's own union, which does `DROP TABLE IF EXISTS` then `CREATE TABLE ... AS` from PSCIS, CABD and modelled crossings (`R/lnk_crossings_union.R:120`).
- What the load writes into `<schema>.crossings` that the union then drops: the fresh CSV rows for the group, the `user_crossings_misc` rows (id offset 1200000000), the `UPDATE barrier_status = 'PASSABLE'` of `.lnk_pipeline_apply_fixes()`, and `lnk_override()` of `.lnk_pipeline_apply_pscis()`. What it writes that is read: `crossing_fixes` (the union's LEFT JOIN, `.lnk_crossings_apply_overrides()`), `pscis_fixes` (`.lnk_crossings_apply_overrides()`), `crossing_assessments_link` (the barrier rules).
- `R/lnk_pipeline_break.R:271` builds `crossings_breaks` from `<schema>.crossings`, and `R/lnk_pipeline_classify.R:303` reads it: a script that runs load, prepare and break with no crossings step fails there once the read is gone. `data-raw/exp_gradient_extra_breaks.R:70` is such a script; the `\dontrun` examples of break (`:76`), classify (`:64`) and connect (`:68`) show the same chain.
- `user_crossings_misc` rows by group in the `bcfishpass` bundle: USKE 14, MSKE 8, QUES 3, UTRE 3, MIDR 3, TAKL 2, BONP 2, BOWR 1. `default` carries its own copy of the file (`inst/extdata/configs/default/overrides/`), counted in the proof phase.
- `data-raw/pretest_inputs.csv` line 129 is one pattern for the four override files (modelled fixes, PSCIS status, xref, misc); fresh's `crossings.csv` is already `none` (line 213).
- `data-raw/logs/fresh_pin_564/` (`run.sh`, `digest.R`) is the before/after build and digest pattern to adapt.
- Not in scope, found: `data-raw/compare_adms.R:54` and `data-raw/test_sequential_breaking.R:279` read the CSV themselves, as experiments.

## Issue draft: the union's missing misc branch

Title: `.lnk_crossings_union()` has no branch for `user_crossings_misc`, so its rows reach no output

**If we do it:** the weirs, unassessed culverts and flood-control structures in `overrides/user_crossings_misc.csv` count where bcfishpass counts them, and the file is read for something. **If we never do:** the file is declared in the bundles, validated and loaded every run, and changes nothing; the bundles carry rows (in the `bcfishpass` bundle: USKE 14, MSKE 8, QUES 3, UTRE 3, MIDR 3, TAKL 2, BONP 2, BOWR 1) a reader takes to be in the model.

## What happens

bcfishpass inserts the misc crossings into its `crossings` table (`smnorris/bcfishpass@3bd2824`, `model/01_access/sql/load_crossings.sql`). link's `.lnk_crossings_union()` builds `<schema>.crossings` from PSCIS, CABD and modelled crossings only, so the rows never reach it. Until backlog move 39 the load staged them into a table the union then dropped; that staging is gone, and the file is now read by nothing (the pre-run gate maps it `none`).

## Options

1. Add a misc branch to the union (source `MISC`, id offset `1200000000`, `barrier_status` from the row). The offset must not collide with the five CABD placeholders numbered `1200000001` to `1200000005` (RUNBOOK, "cabd_additions"), so choose another range. Changing output, it needs its own proof on the groups above and a parity read against the reference.
2. Leave the misc crossings out for good and take the file out of the bundles.

Backlog move 39 (#609) took the staging out. Written in terms of the package's own behaviour; nothing here is posted upstream.

## Phase 1 (2026-12-12)

- Red on main: the 9 new tests in `test-lnk_pipeline_load.R` and the misc rows of the map test in `test-pretest.R` (4 bundles) failed before the change; the other three override files already mapped to `crossings`.
- `user_crossings_misc` after the change: `lnk_load_overrides()` still reads it, and a **missing** file fails the load, but a malformed one does not. A copy of the `bcfishpass` bundle with the file replaced by `user_crossing_misc_id,blue_line_key` / `1,"unterminated` loaded it as 0 rows x 2 columns with no error or warning. So nothing checks its content; before this move the only check was that it could be appended to the CSV crossings.
- `pretest_reach()` from `wsg_run_one.R`'s entry points: `lnk_override.R` not reached, `lnk_pipeline_load.R` reached. Row 66 moved to `none`.
- `R/lnk_crossings_union.R` and `R/lnk_pipeline_pscis_build.R` said the load stages the xref staging table; the PSCIS build does (already so before this move). Corrected.
- `data-raw/exp_gradient_extra_breaks.R`: gained the crossings step, and reads dams from the local `cabd.dams` when there is no tunnel (instead of dropping dams, which the crossings step refuses). **Not run** (an old experiment that writes `working_adms` and `fresh_default_extrabreaks`).

## Phase 3 (2026-12-12): the temp-table check, three ways

A scratch R script ran `test-lnk_wsg_deps.R` with `testthat::test_file()` under `load_all()`, on the local fwapg. "Held" means a second connection in the same R session had `CREATE TEMP TABLE lnk_deps_seg (x int)` open; "leak" means a copy of the test file with `CREATE TEMP TABLE lnk_deps_leak (x int)` on the test's own connection just before the check.

| Case | Query | Other connection | Own leak | First test (passed / failed) |
|---|---|---|---|---|
| a | old (`relpersistence = 't'`) | held | none | 1 / 1 |
| b | new (`relnamespace = pg_my_temp_schema()`) | held | none | 2 / 0 |
| c | new | none | leaked | 1 / 1 |
| - | new | none | none | 2 / 0 |

The other two tests in the file passed in every case.

## Phase 2 (2026-12-12): equal digests

Evidence: `data-raw/logs/crossings_csv_604/` (its README). 165 table comparisons equal before and after, 0 differ (163 digests, and `pscis_fixes` absent on both sides for USKE under each bundle); a flipped `barrier_status` and a 1 mm length change both change a digest; `lnk_pipeline_load()` alone on BULK 1.30–1.77 s before, 0.04–0.08 s after.

## Phase 4 (2026-12-12): checks on the branch

- `devtools::test()`: 7973 passed, 0 failed, 0 errors, 10 skipped, 7 warnings (from `test-driver_config.R`, `test-lnk_csv_sync.R` and `test-lnk_pipeline_access.R`, none touched here).
- `devtools::check()`: 0 errors, 0 warnings, 3 notes (top-level files, `setNames` import, `lnk_rollup_wsg.Rd` line width), in code and files this branch does not change. `pkgdown::check_pkgdown()`: no problems.
- `lintr::lint_package()`: 4729 on main, 4721 on the branch. New: indentation notes in the proof scripts under `data-raw/logs/crossings_csv_604/`, left as the scripts that ran.
- The misc-branch issue is #611. Its body corrects the draft above: 42 rows in 14 groups (the draft listed 8), mostly culverts and beaver dams, and nothing validates the file's rows.

## Code-check round 4: the four claims and what replaced them

Each re-checked against its source after the edit.

| Claim | Was | Now | Source |
|---|---|---|---|
| comparison count | "165 equal digests" (NEWS, proof README, status block, findings) | 165 comparisons: 163 digests, 2 tables absent on both sides | `compare.csv` |
| tokens | "no output or token moves (165 equal digests)" | tokens argued from the code: no vocabulary row or spec input changed | `git diff` on `inst/` is empty |
| digest scope | "override-staging" tables | the five working tables named; `crossing_assessments_link` is in no digest | `digest.R` |
| misc file | "an unterminated quote loads as 0 rows" (status block, #611) | cut: nothing validates the rows. On the 42-row file a stray quote fails the load (line 3), or loads 9 or 29 rows with a warning (lines 10, 30) | re-run on copies of the file |
| lint count | 4722 | 4721 | re-run on the final tree |
| three unrecorded statements (proof README) | no other statement active; another session building; two launches stopped | replaced by what `timing.csv`, `run_*.out` and the commit times show | those files |

## Errors Encountered

| Error | Resolution |
|-------|------------|
| A proof launch waiting for a quiet database had to be stopped twice for code-check fixes | No build had started either time; relaunched with the committed script |
