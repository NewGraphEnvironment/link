# Plan review: backlog sweep 2026-12-04 (#579)

Blockers raised: 0
Owner forks: 2

Reviewer: a Plan agent, synchronous, 2026-12-04 (about 16:45 to 16:53 UTC), brief: each new batch's Touches against every file its members name, each closure against its asks, the placed count, the lanes, the mechanical checks. Each finding below was probed before it was folded in or declined.

## Gaps

- **G1. Batch 43 missed `README.md`.** Confirmed: `README.md:38-41` prints GR's row `0.0249 4 0.0349 1.5` as output. Folded: added to batch 43's Touches (no open move touches it).
- **G2. Batch 43 overlaps move 12 through the PARS vignette.** Confirmed: `vignettes/pars-habitat-connectivity.Rmd:99-100` holds `rear_grad_max` 0.0349 and `spawn_cw_min_m` 4. Folded at first as a vignette edit in batch 43 with move 12 waiting on move 33; corrected after the review: move 12 has been in flight since 2026-12-04 00:54 UTC, and the vignette's table prints "the values in force for this run", its cached run, which move 12's batch 19 rebuilds. So batch 43 leaves the vignette alone, no row changes, and open decision 1 says why.
- **G3. GR's spawning MAD minimum was converted from the old 4 m width.** Confirmed: `inst/extdata/configs/default/README.md:30`. Folded: a gate item in batch 43 and its umbrella (reconvert from 3 m, or keep #580's placeholder).
- **G4. Batch 44 missed where a bundle setting is checked and documented.** Confirmed: `.lnk_config_pipeline_check()` at `R/lnk_config.R:422`; `dictionary_parameters_fresh.csv` rows 6-8 cite `R/lnk_pipeline_connect.R:107`. Folded: `R/lnk_config.R`, `tests/testthat/test-lnk_config.R`, the dictionary, `inst/extdata/configs/README.md` and `data-raw/pretest_inputs.csv` added; the gate's callers are left alone by routing the rule through `.lnk_habitat_gate_overlay(cfg, loaded)`, stated in the batch, so batch 44 does not touch move 12's `data-raw/habitat_variants_build.R`. `CLAUDE.md` and `NEWS.md` are not listed, as most batches do not list them.
- **G5. The stub S3 is a fixture script.** Confirmed: `tests/testthat/fixtures/publish_488/aws`, copied by `stub_aws()`. Folded: added to batch 45; findings corrected.
- **G6. `data-raw/wsg_species_presence_map.R:19` cites a section of `research/species_presence.md`.** Confirmed. Folded: added to batch 46, with the citation to follow the heading.
- **G7. Three singles carried stale blockers.** Confirmed: #212 closed 2026-11-23, #204 closed 2026-11-27, fresh's two id_segment issues closed. Folded: #213, #203 and #169 reworded (none closed: each ask is unbuilt or still waits), and the `**Verified:**` block names the states.

## Ordering

- **O1. Move 17's wait on move 34 had the wrong reason.** Confirmed from fresh's NEWS: v0.59.0 sends the same SQL for link until it opts in; v0.60.0 refuses duplicate keys. Folded: open decision 2 and batch 25's prose give that reason and offer a pin-only alternative (owner fork).
- **O2. The FISS-workbook wait would make move 33 waiting.** Folded: moved out of batch 43's gate into the sweep's open decision 5 (owner fork).
- **O3. Move 35's lane J though it clashes with move 29 (lane E).** Declined: harmless, move 29 waits on move 35; the lane letters run independent moves apart, and move 35 is independent of 33 and 34.

## Assumption

- **A1. #132's 60 km MORR ST gap may be stale.** Confirmed: `research/dimensions_audit.md:6` says the ~50 km figure was not re-measured after the `rear_stream_in_waterbody` fix. Folded: the figure is dropped from the ranking and the umbrella, and batch 44 measures the gap as it stands first.

## Acceptance and mechanical checks

- **M1. Non-numeric stand-ins.** Confirmed: `backlog_moves.sh` refuses a non-numeric umbrella. Folded: `#9001` to `#9004` throughout, as the draft has.
- **M2. The research body was never scanned.** Folded: Phase 2 scans it with `public_leak_scan` beside the umbrella drafts.
- **M3. Placing the research issue at filing differs from move 30's precedent.** Folded: named under "Decided at the gate".

## Checked and holding

The placed count (45 of 45, #579 exempt); no closure warranted; move 29's waits; moves 15 and 25 clash with nothing new; the model and headless cells; no other repository's issue named as `<repo>#N` in the notes.

## Files the plan names

```
planning/backlog.md
planning/active/task_plan.md
planning/active/findings.md
inst/extdata/configs/default/parameters_habitat_thresholds.csv
inst/extdata/configs/default/config.yaml
inst/extdata/configs/default/README.md
README.md
DESCRIPTION
R/lnk_pipeline_classify.R
R/lnk_pipeline_connect.R
R/lnk_habitat_gate.R
R/lnk_preflight_fresh.R
R/lnk_config.R
tests/testthat/test-lnk_publish.R
tests/testthat/fixtures/publish_488/aws
research/species_presence.md
data-raw/wsg_species_presence_map.R
```
