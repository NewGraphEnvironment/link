# Code-check round 1 (#531)

## Checklist read

- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). Not read: 24 other H3s (Rules that stand alone, Security, Spreadsheets and PDFs); none of them name a tool or shape this diff uses.
- code-check-r.md: "A `data-raw/` script must load the source tree, not the installed package"; "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "`strsplit()` drops a trailing empty field, so a trailing separator vanishes". 129 not read.
- code-check-shell.md: "`a && b || c` runs `c` when any step before the `||` fails"; "`if ! cmd; then rc=$?` captures the negation, not the command"; "Reading a file line-by-line drops the last line without a trailing newline"; "Empty arrays under `set -u` on bash 3.2". 71 not read.
- code-check-spatial.md: none read (99 not read); the diff makes no spatial call of its own.

## What the pre-spend check computes against what the post-condition reads

`lnk_wsg_downstream_check()` (R/lnk_wsg_downstream_check.R, about lines 541 to 600) refuses a recomputed group `aoi` on any of four inputs. `.lnk_wsg_run_unread()` (same file, about lines 735 to 754) covers two of them.

| Post-condition input | What it reads | Pre-spend check | Can the pre-spend check pass a run the post-condition refuses? |
|---|---|---|---|
| `unheld` | `.lnk_wsg_line_deps(aoi)` ∩ modelled, then `.lnk_wsg_unheld()` (any row in `<schema>.barriers`) | the same two functions, less the run's own groups | Only if a run group fails to land, which no pre-spend check can know. Covered. |
| `fwa_absent` | modelled groups with no FWA streams, less `aoi` and `unloaded` | modelled groups with no FWA streams, the run's own groups included | No. Covered, and it refuses a little more. |
| `unloaded` | every group on `frs_wsg_drainage(aoi)` with no FWA streams, **species-less groups included** (`down` is not intersected with `modelled`) | not computed; `absent` reads modelled groups only | **Yes**: finding 2. |
| dams (`missing_dams`) | blocking dams on `aoi`'s downstream path in modelled groups, checked **dam by dam** against `barriers` (`barrier_source = 'CABD'`, `id_barrier`) | not computed; "held" means any barrier row for the group | **Yes**: finding 1. |

## Findings

- **[severity: bug]** R/lnk_wsg_downstream_check.R:735-754 (`.lnk_wsg_run_unread()`), data-raw/study_area_lines_check.R — the pre-spend check stands "the schema holds some barrier row for group H" in for "every barrier the recompute's walk reads is persisted", and the post-condition does not use that proxy for dams. `.lnk_barriers_cabd_persisted()` asks per dam id whether that dam is a CABD row in `barriers`. Its own comment says it is dam-level because group-level presence "would let the guard pass on a schema that has the streams but not the barriers". So a run that leaves out a held group H passes `lines_check` and then fails every recompute downstream of a blocking dam H's rows do not carry. That happens whenever H was built before the dam data moved:
  - a CABD reload (including this run's own `--refresh-primitives`, which runs before `lines_check`) adds a dam or changes its passability code;
  - the weekly `cabd_passability_status_updates` sync turns a dam in H into a barrier;
  - a row is added or reordered in `cabd_additions.csv`. The placeholders are numbered `row_number() + 1200000000` in CSV order, so H's persisted ids stop matching.

  Each of these refuses (`link#227` branch) after modelling and consolidate have been paid for. This is the #527 failure mode the check was added to prevent, through a different branch. The roxygen ("this asks the same of the run's whole list") and the RUNBOOK §8c paragraph read as covering the post-condition. Either run the probe and the dam-level persisted check for the run's groups against held outside groups (and the run's groups themselves, whose dams the run will persist), or narrow the docs to the line-rule branch and name the dam branch as unchecked.
  - **Rule:** code-check.md "A guard that fails toward pass" ; code-check.md "A proxy is not the property"

- **[severity: fragile]** R/lnk_wsg_downstream_check.R:740 — `absent <- .lnk_wsg_fwa_unloaded(conn, modelled)` reads FWA presence for modelled groups only. The post-condition's `unloaded` (line ~557) reads every group on `frs_wsg_drainage(conn, aoi, outlets)` less `aoi`, and does not intersect with `modelled`, so a species-less downstream group whose FWA streams the database lacks refuses the recompute (`link#464`). The pre-spend check never calls `frs_wsg_drainage()`, so it passes such a run. This only happens in a database loaded with some groups' FWA (the cloud-loader case #473 measured), but there the refusal comes after spend. Compute each run group's drainage path and test all of it, or say in the doc and the driver's output that this branch is not checked.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** R/lnk_compare_mapping_code.R:290-296 with data-raw/study_area_compare.R:79-85 — the classed skip `lnk_compare_no_shared_species` fires whenever `link_sp` is non-empty and `intersect(link_sp, ref_sp)` is empty, and that includes `ref_sp` empty. An empty `ref_sp` is a broken reference: `fresh.streams_vw_bcfp` exists (the driver's pre-flight checks only that the table exists, study_area_run.sh:1013) but `.lnk_mc_species_cols()` finds no `mapping_code_<sp>` columns on it, for example a snapshot loaded in a different shape. Every group then takes the skip, `length(no_ref) == length(wsgs)` holds, the script exits 0 without writing `out_csv`, and `run_finish_compare` (study_area_finish.sh:805-807) prints `✓ compare CSV: <path>` for a file that does not exist. Before this branch every group raised a plain error and the compare failed (`COMPARE_FAIL=1`). Condition the class on `length(ref_sp) > 0L` as well.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** data-raw/wsg_run_one.R:242-245 — `LNK_KEEP_WORKING` is validated only after `lnk_pipeline_run()` has modelled, persisted and closed the group's log row. A value other than `0` or `1` (`true`, `yes`) therefore runs the whole model and then `stop()`s, so the script exits 1 with the group persisted and its working schema kept. The driver sets the variable explicitly on both legs, so it is not affected. `pretest_run.sh` (line ~256) does not set it and inherits the operator's environment, so an exported `LNK_KEEP_WORKING=true` records every gate pick as a failed exit after it has done the work. Validate the value where `LNK_HABITAT_GATE` and `LNK_GUARD_DOWNSTREAM` are validated, before the run.
  - **Rule:** code-check.md "A guard that fails toward pass"

index, diff and changed files read from file
