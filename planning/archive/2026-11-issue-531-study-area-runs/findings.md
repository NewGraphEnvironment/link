# Findings — Backlog move 19: Study-area runs at 0.95.0: the recompute, the closure, the working schemas (#531)

## Issue context

**If we do it:** a `study_area_run.sh` run on 0.95.0 gets past recompute and can publish, a closure run models every group its downstream check reads, and finished runs stop filling the database with working schemas. **If we never do:** every scheduled study-area run on 0.95.0 or later stops at recompute and publishes nothing, scratch closure builds need a written override, and leftover schemas fill the disk again.

Move 19 of link's backlog, `planning/backlog.md`. Waits on nothing. It lands before move 17, whose provincial runs go through this driver.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 19, and places it nowhere in the backlog file.

### Batch 27: Study-area runs at 0.95.0

**Why here:** one end-to-end `study_area_run.sh` on a small closure proves all three; all edit the driver chain.

**Touches:** `data-raw/wsg_recompute_one.R`, `data-raw/study_area_run.sh`, `data-raw/study_area_compare.R`, `data-raw/study_area_wsgs.R`, `data-raw/wsg_run_one.R`, `R/lnk_pipeline_run.R`, a new `R/lnk_working_schemas.R`.

**Decided at the gate:** #522's option (the line rule, loading from an export, or the documented override); whether a finished run drops its working schemas unless asked to keep them; why the recompute exits 1 (the `tryCatch` at `wsg_recompute_one.R`'s end drops the error text) and whether the compare should skip a group whose species the reference does not model.

| issue | title |
|---|---|
| #527 | study_area_run on 0.95.0: 14 of 17 recompute jobs exit 1 with no message |
| #522 | Closure runs leave out groups that own stretches of the focal groups' lines (0.93.0 guard) |
| #525 | Runs leave their working schemas behind; nothing removes them |

## Members (2026-11-29)

- #527: run at `8e5facf9` (0.95.0), `--refresh-primitives --buckets-exact --config=default --recompute-jobs=4`, 17 groups on two hosts. 14 recompute jobs rc=1 (KAKC, UPET, TSEA, MUSK, PITR, CHES, SAHD, UTRE, LSAL, SALR, MIDR, LNRS, EUCL, EUCH), log showing only `FAILED for <WSG>`. Compare: `no shared mapping_code_<sp> columns` for LNRS, PITR (RB) and SAHD, TSEA, UPET (GR). Same invocation at `2da2db35` (2026-11-16) completed. Its logs are not on the machine this branch was built on.
- #522: since 0.93.0 the downstream check refuses a group when a modelled group touching a line on its downstream paths holds no barrier rows (`wsgs_unheld`); the driver resolves with the outlet closure, which leaves those groups out. Options: line rule, export load, documented override.
- #525: about 300 GB of working and test schemas filled the disk on 2026-11-26. Proposed: drop on success and in a `finally` unless `keep =`; a helper lists link-made schemas with age and maker.

## Exploration (at `67e164ae`, 0.95.1)

- `wsg_recompute_one.R`'s handler prints `FAILED for <WSG>` then `message(conditionMessage(e))`; the driver's `recompute_one()` sends stdout and stderr to `<TS>_recompute.d/<WSG>.log`, and `study_area_finish.sh` concatenates those into `<TS>_recompute.log`. So by reading, the error text should be there: why it was not is Phase 1's question.
- `.lnk_guard_message()` builds a non-empty message for each refusal shape (unheld, unloaded, dams), so an empty `stop()` from the check is not the explanation by reading either.
- `--buckets-exact` takes each host's list as given (`study_area_wsgs.R --exact`, `lnk_wsg_resolve(expand = FALSE)`), so a 17-group exact run lacks any line-rule group outside it: the 0.93.0 check's `wsgs_unheld` refusal is the likely cause of the 14 failures, which would make #527's recompute half the same defect as #522.
- `study_area_compare.R` catches each group's error and prints `ERROR:`; the finish phase judges the compare by its exit status only, so those lines did not fail the run. The run exited 1 on the recompute.
- `wsg_run_one.R:224` passes `cleanup_working = FALSE` (since #206), so every modelled group leaves `working_<wsg>`. `lnk_pipeline_run()` drops it on success when `cleanup_working = TRUE`. `habitat_variants_build.R:777` decides for itself (`cleanup_working = !w %in% focal`).
- `lnk_pipeline_setup()` creates the schema with no comment; Postgres keeps no creation time for a schema.

## Phase 1: #527's cause (2026-11-29)

- Each of the 14 failed groups reads 5 to 25 modelled groups under the line rule, and every one has some outside the 14: KAKC and PITR read BARR LSTR MSTR STIR USTK; UPET, TSEA and SAHD read BEAV COAL DUNE LFRT LIAR LPET ULRD; the Fraser groups read LFRA SETN HARR CHWK etc. (`data-raw/logs/study_area_531/line_deps_527.csv`). The 3 groups that passed are not named in #527. With `--buckets-exact` into a schema not holding those groups, `wsgs_unheld` refuses all 14, so #527's recompute half is #522. It is not confirmed without the job logs, which were asked for on #527 (comment 7260611893) together with the schema name. A province-holding schema would refute this reading. A host holding only some groups' FWA would also refuse, through `fwa_absent`.
- The compare: GR was modelled at `2da2db35` (0.83.0), so SAHD, TSEA and UPET (GR only) probably printed the same `ERROR` then. RB was paused until 0.91.0 (#501), so LNRS and PITR (RB only) were skipped as paused-only groups. The compare's columns did not change in 0.95.0.
- `.lnk_wsg_line_deps()` per group costs 0.1 to 1.2 s (feeds the Phase 4 choice between calling it per group and walking `recompute_deps.R`).

## Phase 4 measurement: the outlet closure against the line rule (2026-11-29)

`data-raw/logs/study_area_531/closure_line_rule.{R,csv}` (`default`, 241 modelled groups):

| focal | outlet closure | added at one level | transitive set | closure s | line rule s |
|---|---|---|---|---|---|
| FINA | 5 | 17 | 192 | 1.7 | 69.5 (every group once, cached for the rest) |
| PARS+BULK | 9 | 18 | 192 | 1.7 | 0 (cached) |
| #527's 14 | 35 | 44 | 196 | 1.6 | 0 (cached) |

The transitive line rule covers most of the province from any start, because a main stem's line touches every group along it and each of those reads its own main stems. The 40-group ceiling trips for all three. One level gives 22, 27 and 79 groups, and the added groups then fail their own post-condition unless they get an override. `.lnk_wsg_line_deps()` costs 0.1 to 1.2 s per group, so the exact-list check for a 17-group run costs seconds called per group, against about 70 s for the province-wide `recompute_deps.R` map.

## Errors Encountered

| Error | Resolution |
|-------|------------|
