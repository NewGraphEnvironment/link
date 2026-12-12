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

## Errors Encountered

| Error | Resolution |
|-------|------------|
