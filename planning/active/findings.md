# Findings — Backlog move 52: Filled-discharge exports, test schemas named per run, and remote drops that report failure (#683)

## Issue context

**If we do it:** a bundle that fills discharge exports in seconds per group on any query plan, two runs of link's test suite can share a database, and `state_clean.sh` ends in an error when a remote drop fails. **If we never do:** such an export can sit for hours unless a planner setting is known, a shared database reads as test regressions, and a failed remote drop prints as `dropped`.

The batches and their order are in `planning/backlog.md`, move 52. Run `/planning-init <this issue>` to plan it: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 52, and places it nowhere in `planning/backlog.md`.

## Batch 69: The export reads filled discharge once per group

**Why here:** first in the move, because its proof reads `fresh_default_tuned`, which is on #540's list of schemas to drop once the review map's grades are done. They are done, so keep that schema until this batch's proof has run.

**Touches:** `R/lnk_scenario_export.R`, `R/lnk_discharge.R`, `tests/testthat/test-lnk_scenario_export.R`, `tests/testthat/test-lnk_discharge.R`, `RUNBOOK.md`, `CLAUDE.md`, a new `data-raw/logs/export_discharge_681/`

**Decided at the gate:** nothing to decide. The export loops species first, then groups, so each group's table is kept for the whole export, told apart by group, source and fill. If the plan edits `R/lnk_discharge.R`, which the pre-run gate watches, the move merges before move 17's gate or after its runs.

**Done when:** the exported rows of two groups, one of them CHWK, are identical before and after; every species of CHWK exports in under 60 s at default planner settings, and so does a group the `streams` statistics do not hold, proved on a scratch copy; `CLAUDE.md` no longer tells a reader to set `random_page_cost`.

| issue | title |
|---|---|
| #681 | `lnk_scenario_export()` can stall on a bundle that fills discharge: read the discharge into a temp table first |

## Batch 70: Live tests name their schemas per run

**Why here:** the suite proves the other two batches, and two sessions sharing a database read its collisions as regressions.

**Touches:** `tests/testthat/setup.R`, a new `tests/testthat/helper-schema.R`, a new `tests/testthat/test-schema_names.R`, and the seventeen live test files batch 70 lists in `planning/backlog.md`

**Decided at the gate:** nothing to decide. Every live test that holds a fixed name uses the helper; a name already made per run may stay. A run meant to be offline still reaches a local database, as #676 reports, but with names made per run it can no longer break another run.

**Done when:** two runs of the live suite at once on one database both pass, and the refusing test fails on a fixed name put back.

| issue | title |
|---|---|
| #676 | Live tests that create schemas under a fixed name break each other when two runs share a database |

## Batch 71: `state_clean.sh` reads a remote drop from what it prints

**Why here:** one script and its test, too small for a move of its own; useful before move 17's host steps, and not a wait.

**Touches:** `data-raw/state_clean.sh`, `tests/testthat/test-state_clean.R`

**Decided at the gate:** nothing to decide. `data-raw/study_area_remote.sh` already judges a remote command by a status the remote side prints. The tests stub `docker` as well as `ssh`, and test the reload on a copy of the script in a temporary tree with a stub `snapshot_bcfp.sh` and `HOME` pointed there, so no test reaches a real database or checkout.

**Done when:** a stub `ssh` that runs its command and always exits 0 makes a failed drop, and a failed reload, end the script non-zero and named by host.

| issue | title |
|---|---|
| #677 | state_clean.sh reports a failed drop as dropped where ssh does not pass exit statuses |



## Exploration (2026-12-26, at `c12c3732`)

**Batch 69.**
- `.lnk_export_rows()` (`R/lnk_scenario_export.R:161`) joins `.lnk_discharge_sql(wsg, fill, source)` inline. Its one
  caller in `R/` loops config, species, drainage code, then group (`:1040` on), so a table made inside it would be made once per species.
- `.lnk_discharge_join()` and `.lnk_discharge_coverage()` already stage the same subquery in an analyzed temp table.
- Staging, measured once per group on wet's table at the server's settings: CHWK 13.6 s (the first read, cold),
  BBAR 1.1, ZYMO 1.1, BULK 0.5; 5,766 to 32,472 lines, 0.5 to 2.1 MB each, every line once.
- `fresh_default_tuned` holds 49 groups, all `wet` and filled, built at `ec033c70`. CHWK has 8,660 segments and nine
  species; BBAR 24,977 and seven; ZYMO 23,859 and eight.
- The export fixture's lines (101, 201, ...) are not Freshwater Atlas lines, so a filled read of it returns nothing:
  the tests mock `.lnk_discharge_sql()`.
- Other inline readers of the filled discharge are the validator (`R/lnk_habitat_validate.R:619`) and two `data-raw/`
  scripts. #681 does not name them and no stall is recorded there; not in this move.

**Batch 70.**
- Live blocks open a connection five ways: `skip_if_no_db()`, `lnk_db_conn(dbname = ...)`, `local_fwapg()`, a direct
  `DBI::dbConnect(RPostgres::Postgres(), ...)`, and file-level helpers around those (`discharge_conn()`, `band_conn()`).
- `lnk_tiles_build()` and `lnk_tiles_diff_build()` name a table per process in the fixed schema `zz_lnk_tiles`; four
  test calls pass no `table`.
- `skip_if_no_db()` turns any error of `CREATE SCHEMA IF NOT EXISTS working` into a skip, so a collision there hides tests.

**Batch 71.**
- `remote_run()` (`data-raw/study_area_remote.sh`) passes standard input through, prints the remote status last, and
  returns 255 when none is printed. Sourcing the file defines functions and one variable, and runs nothing.
- `state_clean.sh` writes fixed log paths under `/tmp`; nothing else in the repo reads them.
- Today's `ssh` stub in `test-state_clean.R` prints nothing and exits 0, which will correctly read as a failure once
  the status is read from the output, so the stub changes with the script.

**Environment.** The installed fresh is below link's floor of 0.62.0, so the work runs with a library that holds
fresh 0.62.0 ahead of the shared one. crate 0.26.0 meets the export's floor.

## Learned while building (2026-12-26)

- **A temp table with fresh statistics does not fix a query whose other tables' statistics lack the group.** The planner
  still expects one row from `streams` and loops the habitat, access and mapping-code joins, which grows with the square
  of the group (35 s a species on 23,859 rows). Test a planner fix on a copy whose statistics lack the group, not only on
  the analyzed schema.
- **An unfilled export (`default`) can meet the same loops** where the statistics lack a group. It is left alone: its join
  to the whole discharge table would be read in full under a hash, and this move keeps the scheduled export's SQL as it is.
- **The validator, `discharge_fill_count.R` and `habitat_variants_score.R` read the filled discharge inline too.** No stall
  is recorded there and #681 does not name them.
- **A function that opens its own log, called inside a subshell already redirected to that path, loses what it wrote:** the
  outer writer overwrites the status marker. So the remote drops pass the log's path and redirect nothing.
- **The refusing test reads parsed code, so a new way to write a table needs a verb in `sn_verb`.** It judges live blocks
  only; a stubbed connection's fixed names pass.
- **A check that recognises shapes misses the next shape; test it on the population it guards.** Two review rounds each found
  a spelling the refusing test let through. Making every per-run name in the live tests fixed, one at a time, and requiring
  a refusal found three more in one run, and keeps finding them as tests are added.
- **Read the list of writers from the package, not by hand:** a link function writes to its `schema` when its own SQL does or
  it calls one that does, and `match.call()` on its signature names a table handed over by position.
