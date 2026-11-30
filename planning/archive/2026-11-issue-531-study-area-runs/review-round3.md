# Review round 3 (#531): the pre-spend check against the post-condition, by enumeration

## Checklist read

- **code-check.md**: every H3 under `## Mechanisms`, prose only (tables skipped), in full for "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies"; the remaining nine by their opening prose. Of `## Rules that stand alone`, `## Security` and `## Spreadsheets and PDFs`, none read in full (none names a shape this diff uses).
- **code-check-r.md**: read in full: "`tryCatch()` nests its handlers, so a `stop()` in one is caught by a later one", "`$` on a list partial-matches, so a longer sibling key answers for a missing one", "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree, not the installed package", "`paste()` with a zero-length argument returns length ONE, not zero". About 180 other headings not read in full (index line only).
- **code-check-shell.md**: read in full: "`a && b || c` runs `c` when any step before the `||` fails", "A failed `cd` lets every later command run in the directory you were already in", "A `local` statement cannot read a variable it is assigning in the same statement". About 110 other headings not read in full.
- **code-check-spatial.md**: none read in full (the diff runs no spatial code of its own; the dam snap it reaches is unchanged).

## The mechanism

Rounds 1 and 2 share one assumption: **a group's name in the run's list means the post-condition's refusal on that group is cured once the run lands.** Round 1 stood "the schema holds a barrier row for H" in for the whole check. Round 2 dropped a run group with no FWA streams here, which running it does not cure. The cure depends on what the run writes: each run group's own rows in `<schema>.barriers`, under its own code (`lnk_persist_write()` deletes and inserts `WHERE watershed_group_code = <wsg>` only). Those rows include its CABD dams (`id_barrier = dam_id`, `barrier_source = 'CABD'`) when they pass the bundle's barrier rules. They reach the dispatcher's `LNK_SCHEMA` directly or after consolidate. The run loads no FWA streams and no `cabd.dams`, and changes no bundle file, line rule, closure or outlet. So the enumeration asks, for each refusal branch and field: does the cure for it consist only of "the run group writes its own `barriers` rows"?

## Enumeration

Columns: **in run?** is whether the group behind the refusal is in the run. **Cured by the run?** means the post-condition, run after every group has landed and been consolidated, no longer refuses. **Pre-check** is `.lnk_wsg_run_unread()`.

| # | Branch / field of `lnk_wsg_downstream_check()` | Group in run? | Cured by the run? | Pre-check | Agree? |
|---|---|---|---|---|---|
| 1 | `on_fail = "ignore"` early return | n/a | n/a (neither caller passes it) | never passes it | yes |
| 2 | input validation `stop()`s (conn, aoi, cfg, loaded, override) | n/a | no | raises, so the script exits 1 and `lines_check` FATALs (fails closed) | yes |
| 3 | `.lnk_require_fwa_downstream()` stop | n/a | no | non-shortcut: raises (fails closed). Shortcut: not run. The model legs' own guard calls it before any write, so a run without the routine fails at model time, before any recompute | yes in effect |
| 4 | `frs_wsg_drainage()` error, or no outlet for `aoi` (`.lnk_dams_blocking_downstream` stop) | n/a | no | non-shortcut: raises (fails closed). Shortcut: not run. Measured: every modelled group under `default` (241) and `bcfishpass` (217) has an outlet in `frs_wsg_outlets()` | yes |
| 5 | `wsgs_unloaded` (a path group with no FWA streams) | no | no (the run loads no FWA) | kept | yes |
| 6 | `wsgs_unloaded` | yes | no | kept (not subtracted) | yes |
| 7 | `unheld` from the line rule (a modelled line dep holding no `barriers` rows) | no | no | kept (`setdiff(wsgs_unheld, wsgs)`) | yes |
| 8 | `unheld` from the line rule | yes | yes, if the group lands at least one `barriers` row. Measured: every group in `fresh_default` (241) and `fresh` (217) holds rows; the fewest is 353 | dropped | yes (a group landing zero rows is not reachable on the measured data) |
| 9 | `unheld` from `fwa_absent` (a modelled group, not `aoi`, not unloaded, with no FWA here) | no | no | kept (setdiff) | yes |
| 10 | `unheld` from `fwa_absent` | yes | no | kept (`intersect(wsgs_unheld, run_absent)`, round 2's fix) | yes |
| 11 | `aoi` itself with no FWA streams | yes (it is the run group) | no; and neither check names `aoi` in its own `fwa_absent` | the other run groups' checks name it, so it is kept through `run_absent`; a one-group run has no refusal on either side | yes |
| 12 | `wsgs_missing`: blocking dam (psc 1/2, main stem, below the outlet, in a modelled group on the closure) not persisted | no | no | kept (`setdiff(wsgs_missing, wsgs)`) | yes |
| 13 | `wsgs_missing` | yes | yes. `wsg_run_one.R` runs with `dams = TRUE`. `.lnk_pipeline_prep_dams()` uses the same `cabd`, `matched` and `usa` SQL, so the dam snaps to the same group. `.lnk_crossings_union()` keeps it under its snapped group. Both shipped bundles' `parameters_barrier_rules.csv` select `BARRIER;POTENTIAL`, which is psc 1/2. `lnk_barriers_unify()` persists it with `id_barrier = dam_id` and `barrier_source = 'CABD'` on `blue_line_key = watershed_key`, the same main-stem test as the probe | dropped | yes for the shipped bundles (see the note below) |
| 14 | `cabd_additions` placeholders (`usa`, ids from 1200000000) under `cabd_additions_barriers` | either | the same as 12/13. The numbering is over the whole CSV in both the guard and prep, so the ids agree | the same as 12/13 | yes |
| 15 | closure filter (`dams` kept only in modelled path groups) | n/a | it narrows both sides alike | the same check | yes |
| 16 | `near` narrowing (dams within 65 m of non-unloaded path polygons) | n/a | it filters candidates only; the nearest-stream snap is unchanged | the same check | yes |
| 17 | override (`LNK_GUARD_DOWNSTREAM_NOTE`) | n/a | the post-condition passes (status `override`); the recompute inherits the driver's environment | `lines_check` proceeds with a WARN; whitespace-only reads as unset on both sides (`tr -d '[:space:]'` against `nzchar(trimws())`) | yes |
| 18 | post-condition skipped for a group with no non-paused species (`if (length(active) > 0L)` in `wsg_recompute_one.R`) | yes | n/a (never checked) | the pre-check checks it anyway | over-refusal only (none such today) |
| 19 | readers outside the run that #274 recomputes | not in run | `recompute_readers_check.R` recomputes a reader only when its warn-mode check passes, and names the rest | not checked | yes (handled where it runs) |
| 20 | **Shortcut**: the run holds every modelled group | all modelled in run | rows 7, 9 and 12 are empty sets; 8, 13 and 14 are cured as above; 5, 6, 10 and 11 are not | keeps every outlet group with no FWA, a superset of 5, 6, 10 and 11 (every modelled group has an outlet) | yes (accepted over-refusal) |
| 21 | the schema read at check time against at recompute time | — | the run deletes and writes only its own groups' rows (`DELETE … WHERE watershed_group_code = <wsg>`). Consolidate replaces only the groups a source holds. `--refresh-primitives` reloads `cabd.dams` before `lines_check` (line 1693 before 1841). No step in the run removes a group outside it from the dispatcher's `barriers` | — | yes |
| 22 | `modelled` (resolver) against the groups `wsg_run_one.R` actually builds (`lnk_pipeline_species(paused = TRUE)`, else SKIP) | — | — | — | measured identical for `default` (241/241) and `bcfishpass` (217/217) |

**No cell passes a run that the post-condition refuses.** Two cells depend on facts the code does not enforce. Neither is reachable today, and neither is a finding:

- **Row 8.** A run group that lands zero barrier rows would be dropped by the pre-check and refused by the post-condition. Every modelled group carries gradient or crossing rows, and the smallest holds 353.
- **Row 13.** The probe hard-codes psc `IN (1, 2)`. The pipeline selects dams through the bundle's `parameters_barrier_rules.csv`. A bundle whose rules leave out POTENTIAL dams would make the post-condition refuse a psc-2 dam forever, and the pre-check would drop it when its group is in the run. Both shipped rule files select `BARRIER;POTENTIAL`. The gap is in the guard, from before this branch, not in the pre-check.

## Elsewhere in the branch

- `study_area_compare.R`: the classed condition reaches the handler intact. `wsg_compare_mapping_code()` calls `lnk_compare_mapping_code()` with no wrapping `tryCatch`, and `tryCatch` picks the first matching handler, which is the classed one. `species` is NULL there, so the class can fire.
- `wsg_recompute_one.R`: the inner `tryCatch(…, error = function(e) stop(.rc_post(e)))` is a single handler. The outer `tryCatch` around `recompute_wsg()` catches the re-raised classed error, as intended.
- `recompute_failure_lines`: `RC_TSV` is always created (`: > "$RC_TSV"`) before the branch that calls it, so the `done < "$RC_TSV"` redirect cannot fail under `set -e`.
- `wsg_run_one.R`'s drop of `working_<wsg>`: nothing on the run path reads `working_<wsg>` after `wsg_run_one.R` exits. `wsg_recompute_one.R`, `study_area_recompute.sh` and `study_area_finish.sh` hold no reference to it, and `pretest_run.sh` only models. The drop runs after the log row is closed and only on success.
- `lnk_pipeline_run()` stamp: `run_uid` and `run_label` default through `Sys.getenv(…, NA)`, and `""` falls through to `none`.

## Verdict

Clean.

index, diff and changed files read from file
