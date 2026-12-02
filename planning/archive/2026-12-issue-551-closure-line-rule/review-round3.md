# Code-check round 3 (#551 / #546), branch at 3bfe04e0 against 7e254fd8

## Checklist read

- code-check-python.md: read in full. No rule applies, because the diff has no Python.
- code-check.md: the `## Mechanisms` intro, plus the prose (not the `|` rows) of "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Written data outlives the fix" and "One fact derived twice". The other 6 mechanism H3s and every stand-alone rule were read in the index only.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: index only (0 sections read in full). Earlier rounds read the shell and R sections that apply here (`$(...)` under `set -e`, PIPESTATUS, `strsplit` on empty input, `getFromNamespace` under load_all), and this round did not re-read them.

## The mechanism behind round 2

#546 changes what "the run's groups" means. Before it, they were the closure lists, or the operator's lists in exact mode. Now they are the closure lists plus the added groups. Every consumer that took a host's bucket, or the run's set, to be the closure is a place the change reaches. Round 2's defect is one instance of that. The added set is filtered by "held passes the check as it stands", which is the driver's criterion. The variants base reused that filter, but its own criterion is the resume rule: the group was built at HEAD with a clean tree. Round 2's prose defects are the same shape: a rule described as "the same as" another one instead of from its own code.

Every place the changed set reaches, and its verdict:

- Driver buckets, `run_wsgs.tsv`, the recompute scheduler's `recompute_ready`, consolidate and accounting all read `HOST_BUCKET` / `DISP_BUCKET` after the append. Fine.
- `lines_check` (both callers) and the compare (`CMP_WSGS`). Fine.
- `recompute_one`'s env (`LINE_RUN` = `RUN_ALL`; `--recompute-only` uses `RO_RUN_ALL` ∪ `LINE_ADDED`), and `recompute_parity.sh` / `recompute_sweep.sh`, which get their defaults. Fine.
- The variants base (`keep_held`). Reviewed below: fine.
- `study_area_verify.sql`'s `expected_n` comes from the operator and the driver prints no count. The README used 2. Fine.
- The finish's "Re-run just those" recipe (`study_area_finish.sh:1116-1122`) was patched. The kept-host recipe was not: finding 1.
- The packer plan against `run_wsgs.tsv` in `host_speeds_calibrate.R`: finding 2.

## Round 2's fix (`keep_held = TRUE` in the variants base)

Checked, and found sound:

- **The skip and `added` agree.** `lnk_wsg_resolve(wsgs = NULL)` (the `modelled` set in `.lnk_wsg_line_added`) and `lnk_pipeline_species(paused = TRUE)` both intersect `cfg$species` + `cfg$species_paused` with presence. So a kept group is never skipped as species-less while it is still in `added`.
- **The `done` test decides every kept group.** It reads `streams_access` rows plus the group's newest `log` row at HEAD with a clean tree.
- **Barrier rows loaded by `lnk_downstream_load()` get re-modelled.** That function writes no `log` or `streams_access` rows, so a group held only through it fails `done`. This costs time but is not wrong: `.lnk_wsg_line_deps()` names only groups with FWA lines in this database, so the re-model can run.
- **The order is safe.** A stale kept group is re-modelled after the focal groups' model-time habitat gate, which is one-way. But each variant pass, the base variant included, re-classifies, re-persists, copies the re-settled access and gates again. And the focal groups' working-habitat digest reads only their own-group breaks. So neither the scored habitat nor the digest check reads the stale order.
- The `line_added.txt` and `say()` text now also lists kept groups that are already done. This is cosmetic.

## Findings

- **[severity: fragile]** data-raw/study_area_hosts.sh:674-677 (and RUNBOOK.md:3562-3564, which describes the same recovery). The kept-host recovery's "one group" recipe is a bare `wsg_recompute_one.R <WSG>`, with no `LNK_LINE_ADDED` / `LNK_RUN_WSGS`.
  - `.lnk_wsg_line_added()` can give an added group to a remote host (`host_index > 0`). So a kept host can hold one, and a kept group's readers (`recompute_deps.tsv`) can include one.
  - Run bare, an added group takes the full error-mode check. That check refuses by construction, because the group's line rule reads groups outside the run (BELA reads ATNA in the proof). The recompute row is then marked failed.
  - The diff added exactly this caveat to the sibling recipe in `study_area_finish.sh:1116-1122` ("except a group the line rule added … recompute it with the run"), but not to this one.
  - Fix: add the same caveat (or the `--recompute-only --wsgs=` form) to the kept-host text and to the RUNBOOK paragraph.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** data-raw/host_speeds_calibrate.R:140-148, against data-raw/study_area_run.sh:1902-1924 and data-raw/study_area_finish.sh:829-834. Calibration breaks for a closure-mode run that adds groups.
  - With component atoms, the packer's `--plan-out` lists each host's closure members (`study_area_buckets.R:610-616`: `unlist(resolved)`), and the run takes those lists in closure mode.
  - The driver now appends the added groups to the host buckets, and `run_wsgs_write` records them. The calibrator matches each plan host to the run host given exactly the same group set, and refuses otherwise: "no run host was given the same groups as a plan host".
  - So any component-atom closure run that adds a group cannot be calibrated, even though the summary still prints the calibrate command.
  - Its projected legs also leave out the added groups' modelling time. FINA's closure of 5 adds 17, so the projection would badly understate the leg.
  - A run holding every modelled group adds none, so a provincial run is unaffected. A partial run packed with `--plan-out`, such as the baked-in focal set, is affected.
  - Fix: one of
    - leave `line_added.tsv` groups out of `run_sets` and out of the leg projection, and name them as skipped;
    - have the packer add the same level;
    - stop printing the hint when `line_added.tsv` is non-empty.
  - **Rule:** code-check.md "One fact derived twice"

## Prose checked against artifacts

All match:

- `pick.csv`: 241 groups; 201 add at least one group; LDEN→UDEN, NECL→BELA and TSAY→KITL are the 3 that touch no working schema.
- `closure_line_rule.csv`: FINA's 5 adds 17, PARS+BULK's 9 adds 18, `527_14`'s 35 adds 44. Each is one level, modelled groups only, closure excluded, which is the empty-schema answer of `.lnk_wsg_line_added`.
- `log_recompute.tsv`: BELA's row has the `guard(override)` note naming ATNA and #546; NECL's row has no note.
- `20261201_235559_recompute.log`: BELA override, NECL pass.
- `verify.log`: the NOTE names BELA, and the run PASSes with 2 groups.
- The round 2 roxygen and NEWS rewording matches the code.

index, diff and changed files read from file
