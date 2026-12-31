## Checklist read

- code-check.md, 15 of 39 headings read (24 not): the prose of all 14 under "Mechanisms" (table rows skipped), and "Documentation Staleness".
- code-check-python.md, code-check-r.md, code-check-shell.md, code-check-spatial.md: index lines only this round. The fixes are prose about link's own code and data; no heading beyond the index was needed.

index, diff and changed files read from file

## Findings

All four are in sentences round 3's fixes wrote. The first three are the mechanism named in the brief: true of one member, stated for the set.

- **[severity: fragile]** RUNBOOK.md:2401-2404 and CLAUDE.md:240 (A6, B41) — "Edit the bundle's own file" / "edit the bundle's own parameters file" is wrong for most bundles, and for one it breaks the parity reference.
  - `bcfishpass`: its thresholds are frozen. `RUNBOOK.md:2499`, about 100 lines below, says "Never tune here". `RUNBOOK.md:2432`, in the same section as the new bullet, calls the parameters files "frozen derived copies". So "a threshold is not a copy: edit it" contradicts both.
  - `default_tuned` and `default_tuned_review`: `data-raw/thresholds_knowledge_fill.R` writes their thresholds (`RUNBOOK.md:2499-2505`), so a hand edit is lost at the next fill.
  - A bundle that inherits has no file of its own. `lnk_config("default_minimal")` resolves to `default/parameters_habitat_thresholds.csv`, so an edit there moves `default` and every bundle that inherits it.
  - A change to `rear_lake_ha_min` also needs the rules rebuilt (`RUNBOOK.md:2510`).
  - Smallest correct wording, RUNBOOK: "Change the value in the table itself, where §7 "Where habitat thresholds live" says that bundle's comes from: never `bcfishpass`'s frozen file, and a bundle that inherits its parent's table needs one of its own first." CLAUDE.md: "A threshold is not changed by an overlay: … Where each bundle's table is edited, and which is frozen, is `RUNBOOK.md` §7, "Where habitat thresholds live"."
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "Documentation Staleness"

- **[severity: fragile]** RUNBOOK.md:2401-2404 and CLAUDE.md:240 (A6, B39, B40) — "the table in memory, which is the one the run log records", "the log would show a value the model never read" and "loaded and logged" hold for the thresholds and not for the method table. No log table stores the method table.
  - Evidence: `.lnk_log_specs()` (`R/lnk_log.R`) lists eight tables, and the snapshot writer's list (`R/lnk_log.R:1050-1078`) has thresholds, `parameters_fresh`, dimensions, barrier lifts and barrier rules. Neither has the method table. A method overlay moves only `config_hash`.
  - Shown on a temporary bundle: an overlay putting BULK on `mad` loads as `mad`, while the table classify reads says `cw`.
  - Also, connect reads only the thresholds (`R/lnk_pipeline_connect.R:94`). Classify reads both (`R/lnk_pipeline_classify.R:90-98`).
  - Why it matters: someone checking whether a group ran on discharge would look in the log for a value that is not there.
  - Smallest correct wording, RUNBOOK: "Classify reads both by path (connect the thresholds too), and an overlay changes only the table in memory. For the thresholds that is the table the run log records, so the log would show a value the model never read; the method table is in no log table. Neither gives a warning." CLAUDE.md: "is loaded but never modelled".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** research/species_presence.md:86 (B44) — "among the cells reviewed in November 2026 (34 of 327)" joins a count to the wrong set. The 327 are every absent-but-recorded cell the October check flagged. 137 of them are kokanee, which stayed `pending` through November and were decided on 2026-12-12.
  - Evidence: `wsg_species_presence_review.csv` at each November commit (last 2026-11-29) has all 137 kokanee rows `pending`; the 2026-12-12 commit has them decided. This file's own line 121 dates kokanee to 2026-12-12.
  - The cells reviewed in November are the other 190, and 27 of those were last recorded in 1995 (`presence_check_402/disagreements.csv`, `year_newest`). 1995 is still the most common year in both sets.
  - The places hold in both: Taku 6 of 10 (6 of 8 without kokanee), Unuk 4 of 5.
  - The wording came from round 3b's suggestion, which had the same error.
  - Smallest correct wording: "was the most common among the 327 absent-but-recorded cells of the first check (34), and among those in the Taku (6 of 10) and the Unuk (4 of 5), so many sites can be one crew's work."
  - **Rule:** code-check.md "One fact derived twice" ; code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** CLAUDE.md:240 (A5) — "A new column or cell in a copy goes in the overlay" cannot be done for three of the copies the bundles load. The refusal is loud, so the cost is time, not a wrong result.
  - `user_habitat_classification.csv` has a `canonical_schema`, so an overlay on it is refused (`RUNBOOK.md:2394` says so).
  - `user_barriers_definite.csv` and `user_barriers_definite_control.csv` have no column with unique values, and `.lnk_overlay_apply()` refuses a table whose key repeats (`R/lnk_overlay.R:36-41`). §7 lists the function's other refusals but not this one.
  - Evidence: `.lnk_load_entry()` on `default`, with an overlay keyed on each column in turn, was refused for all three files; `cabd_exclusions.csv` was accepted as a control.
  - The rule was already this broad before the branch; the fix kept it.
  - Smallest correct wording: add "(the loader refuses one on `user_habitat_classification` and on a table with no unique column, such as the two `user_barriers_definite` files)", and add the repeated table key to §7's list of refusals.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and found right

- `CLAUDE.md` below the marker equals `origin/main`'s byte for byte, and the head equals the supplied copy.
- Dropped text: the `cp -r` sentence in `CLAUDE.md` was right to go. The shared planning convention says to use a worktree or a clone, "never `cp -r`".
- The lines round 3's fixes added were searched for IPv4 addresses and home paths: none. Other kinds were not searched this round.
- One stale copy outside the branch's diff, not a finding: `research/known_suspected_km.md:3` and `:148-149` still speak of #400 and #398 as to come. Both closed on 2026-11-17 and `observation_breaks.md` now says done. That file is dated 2026-10-31.
- Not run: any model, recompute, tiles build or test suite, or the reference database.

## Verdicts

A1 ok diagram; `R/lnk_load_overrides.R` loads the override files
A2 ok `R/lnk_pipeline_crossings.R` builds crossings from the primitives
A3 ok PSCIS loaded through `bcdata`, `data-raw/snapshot_bcfp.sh:10`
A4 ok `R/lnk_rollup_wsg.R`, `R/lnk_access.R`, `R/lnk_pipeline_mapping_code.R`
A5 MISLEADING three copies refuse an overlay: `user_habitat_classification`, `user_barriers_definite`, `user_barriers_definite_control` (finding 4). A presence cell does go there
A6 MISLEADING "edit the bundle's own file" fails for frozen, generated and inheriting bundles (finding 1); "logged" is false for the method table (finding 2). "Never modelled" holds for both, shown on temporary bundles
A7 ok 95 % and 61 % before the changes (`recompute_cost_261`). No whole recompute has been split with all three changes in. The share after the first change alone, 41 to 83 % on 2026-10-29, is given lower in the same file and at `RUNBOOK.md:3348`
A8 ok `R/lnk_pipeline_access.R:215-297` (one cached walk per key, present species only); three sources at `R/lnk_access.R:140`; `steps.tsv` CHWK 7 walks, SALR 5
B1 ok first start step, no fact beyond the wait
B2 ok container name, fresh `docker/docker-compose.yml:57`
B3 ok service `db`, same file line 55
B4 ok `data-raw/snapshot_bcfp.sh` header, loads 1 to 3
B5 ok same header, loads 4 and 5
B6 ok not re-measured; `RUNBOOK.md` §6 carries the warning
B7 ok instruction; the port matches the psql line under it
B8 ok no host or credential there
B9 ok `R/lnk_pipeline_mapping_code.R`, accessible needs data and no barrier
B10 ok same file, line 220
B11 ok line 221, not gated on access
B12 ok line 222, not gated on access
B13 ok line 231
B14 ok `parameters_mapping_code_rules.csv`, precedence 2; aliases in `R/lnk_mapping_code_rules.R:155-163`
B15 ok same table, precedence 3 for both residences
B16 ok same table, precedence 4; the resident row's extra terms are already excluded by rows 2 and 3
B17 ok same table, precedence 5
B18 ok bcfishpass `model_access_bt.sql:16` (local clone)
B19 ok same file, the `fwa_upstream` join from line 66
B20 ok same file, union from line 182
B21 ok `inst/extdata/configs/default_parent/config.yaml:25`
B22 ok same file, line 26
B23 ok `lnk_log_read()` takes `run_uid`; example id
B24 ok `data-raw/study_area_verify_negative.sh` takes the uid
B25 ok root as in `data-raw/habitat_publish.R:45`; bucket access not tested
B26 ok `R/lnk_scenario_export.R:634,676-680`
B27 ok same file, lines 620 and 910
B28 ok same file, lines 644 and 685
B29 ok same file, lines 596-608, key is the snapshot's md5
B30 ok `R/lnk_export_groups.R:112`
B31 ok same line, table `barrier_overrides`
B32 ok `R/lnk_export_groups.R:255`
B33 ok `R/lnk_tiles_build.R:50`, contract version 2
B34 ok `data-raw/habitat_publish.R:27`
B35 ok `data-raw/logs/tiles_335/README.md:36,38` (6.6 GB and 1,460 MB, 8.06 together); one `tempfile()` folder, `R/lnk_tiles_build.R:494-518`; no `-t` in `.lnk_tippecanoe_args()`, and tippecanoe 2.79.0's manual gives `/tmp`. No other copy says 7 GB outside the evidence README
B36 ok `records.csv.gz`: 69,911 of 119,883 is 58.3 %, and 348; definition as in `rb_st_497/README.md` "Method" and `data-raw/rb_st_records_check.R:92-129`
B37 ok `default/config.yaml:76` and the entry above it
B38 ok as advice: both tables are read by path, so an overlay on either is never modelled
B39 MISLEADING the log records no method table, and connect reads only the thresholds (finding 2)
B40 MISLEADING true of the thresholds only (finding 2). "No warning" holds for both
B41 MISLEADING frozen, generated and inheriting bundles (finding 1)
B42 ok `data-raw/wsg_run_one.R:42`
B43 ok `gh issue view`: all six closed; #398 and #400 closed with #470 (2026-11-17), #402 on 2026-11-24. "Above" resolves for #399, #401 (own sections) and #403 (line 121). The bullet now lists nothing owed under "Owed"; #723 is to re-verify that file
B44 MISLEADING 34 of 327 is not the November review's set; that is 27 of 190 (finding 3). The Taku and the Unuk hold
B45 ok as B36; the two copies agree, and `species_pooling.csv:13` does not contradict them
B46 ok `data-raw/study_area_run.sh:571-579`: a detached HEAD gives an empty branch name, refused when there are remote hosts; lines 1146-1163 want an upstream at HEAD. A dispatcher-only run skips both. git refuses the worktree if another checkout holds the branch, which it says itself

Paragraphs read whole: each still makes sense in its place, except the `RUNBOOK.md` §7 bullet, which contradicts line 2432 of its own section (finding 1).
