# Findings — Backlog move 27: Closure runs model the groups the line rule reads (#551)

## Issue context

**If we do it:** a closure run models, or reads, every group whose barrier rows its recompute's downstream check reads, so a scratch closure build passes with no written override. **If we never do:** every closure run into a schema that lacks those groups needs `LNK_GUARD_DOWNSTREAM_NOTE`, and its focal groups' access is computed without those groups' barriers.

Backlog move 27 in `planning/backlog.md`. One phase per batch, one PR.

Batch 36: closure runs model the groups the line rule reads. Member: #546 (split from move 19, #531; #522's closure half).

## #546, as filed

A closure run resolves the outlet closure (`lnk_wsg_resolve(expand = TRUE)`, `fresh::frs_wsg_drainage()`); since 0.93.0 the recompute's post-condition (`lnk_wsg_downstream_check()`, error mode, in `wsg_recompute_one.R`) also refuses a group when a modelled group the line rule names for it (`.lnk_wsg_line_deps()`) holds no barrier rows in the schema. Measured under `default`, 241 modelled groups (`data-raw/logs/study_area_531/closure_line_rule.csv`):

| focal | outlet closure | added at one level | transitive |
|---|---|---|---|
| FINA | 5 | 17 | 192 |
| PARS + BULK | 9 | 18 | 192 |
| #527's 14 groups | 35 | 44 | 196 |

The one-level count there is taken over the whole closure (`lapply(clo, deps_of)`), not the focal groups alone.

## Read from the code (main at d1972cf9, 2026-12-01)

- `.lnk_wsg_line_deps(conn, aoi)` (`R/lnk_wsg_downstream_check.R`): the line rule for one group, FWA only, under a second a group.
- `.lnk_wsg_unheld(conn, cfg, wsgs)`: the groups among `wsgs` with no rows in `<schema>.barriers`.
- `.lnk_wsg_run_unread()` (#531): runs the check in warn mode on each run group, keeps what the run cannot supply; `study_area_lines_check.R` prints it and exits 3; `lines_check` in `study_area_lines.sh` refuses unless `LNK_GUARD_DOWNSTREAM_NOTE`.
- `wsg_recompute_one.R` reads `LNK_GUARD_DOWNSTREAM_NOTE` for every group alike, and stores nothing of the check: it prints `downstream check <status>`; `log_recompute.notes` is written only on failure (`.lnk_log_recompute_fail()`).
- `recompute_one()` in `study_area_run.sh` launches `wsg_recompute_one.R` with a fixed environment, so a per-group reason needs a change there.
- `habitat_variants_build.R` `run_base()`: models the outlet closure DS-first, each group checked in **error** mode before modelling, then re-settles the focal groups with an error-mode check after.
- `lnk_downstream_files()` / `lnk_downstream_load()` (`R/lnk_downstream.R`) load a target's dependencies' barrier rows from an export; the published export predates 0.93.0 (CLAUDE.md, #473 and #488: the next PUBLISH waits on the operator).
- `main` held #549's planning files in `planning/active/` after that issue closed; the baseline moves them into its archive.

## The proof's focal set (2026-12-01)

`data-raw/logs/closure_line_546/pick.R` over every modelled group under `default`, into an empty schema, on this Mac's fwapg (124 `working_*` schemas present): 241 groups, 201 whose closure's one level adds at least one group, 3 of those touching no existing `working_<wsg>`: LDEN (adds UDEN), NECL (adds BELA), TSAY (adds KITL). Line rules: NECL reads BELA; BELA reads ATNA and NECL; TSAY and KITL read each other.

Picked: **NECL**. Closure NECL, added BELA (2 groups). NECL's check reads BELA, in the run, so it should pass; BELA's reads ATNA, outside the run and not held, so BELA's recompute should record an override. TSAY would add KITL, whose check passes, so it would not exercise the override. Expected time from `fresh_default.log`: NECL 3.2 to 4.8 min, BELA 2.6 to 3.9 min, about 10 min with the recompute.
