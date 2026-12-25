# Findings — Backlog move 51: Coho in the Nazko, and a timeout on the weekly CSV sync (#674)

## Issue context

**If we do it:** `default` models coho in the Nazko (NAZR) by the rule the owner decided for the upper Fraser, in time for the province-wide builds, and a stuck run of the weekly override-CSV sync ends in 20 minutes. **If we never do:** coho stays off the map in the Nazko, or the province-wide builds are made without it and owed again, and a stuck sync holds a runner for six hours.

The batches and their order are in `planning/backlog.md`, move 51. Run `/planning-init <this issue>` to plan it: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 51, and places it nowhere in `planning/backlog.md`.

## Batch 67: Coho in the Nazko

**Why here:** one presence cell and one `acc` row, before move 17's provincial builds so they carry it.

**Touches:** `inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv`, `inst/extdata/configs/default/wsg_species_presence_review.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/vocabulary.csv`, `inst/extdata/configs/default_mad/README.md`, `inst/extdata/configs/default_minimal_mad/README.md`, `inst/extdata/configs/default_tuned_xing/README.md`, `tests/testthat/test-lnk_vocabulary.R`, `tests/testthat/test-lnk_log.R`, `tests/testthat/test-lnk_csv_sync.R`, `research/species_presence.md`, `research/habitat_thresholds.md`, `CLAUDE.md`, a new `data-raw/logs/presence_check_669/`

**Decided at the gate:** nothing to decide. The owner decided the rule and the cell on 2026-12-24. The change is an overlay row and a tracker row with decision `add`; DFO's counts do not go into `observations_link.csv`, as #669 says the overlay row is enough.

**Done when:** NAZR `co` reads `t` in the loaded table of `default` and `default_tuned` and no other species cell moves; a run of the presence check with `--seed-tracker`, `--out=data-raw/logs/presence_check_669` and `--evidence=data-raw/logs/presence_check_402/evidence` (without `--out` it overwrites the dated record in `presence_check_402/`) flags the cell `present_unsupported` and leaves its decided row unchanged; the vocabulary resolves for the seven bundles of the `default` family at the new `acc` token and for `bcfishpass` unchanged; `research/species_presence.md` states the rule, and the research check reads it and `research/habitat_thresholds.md` `OK`. After the release, the merging session gives its version on the knowledge issue #669 names.

**Needs:** fresh at link's `DESCRIPTION` pin and a local fwapg holding `fresh_default`, for the presence check.

| issue | title |
|---|---|
| #669 | Mark coho present in the Nazko (NAZR), by the upper Fraser coho rule |

## Batch 68: A timeout on the weekly CSV sync

**Why here:** one line in one workflow, too small for a move of its own.

**Touches:** `.github/workflows/sync-bcfishpass-csvs.yml`

**Decided at the gate:** nothing to decide.

**Done when:** the job carries `timeout-minutes: 20`. After the merge, the merging session starts a run by hand from the default branch and it ends inside 20 minutes; a red exit for shape or review drift is the sync's own result.

| issue | title |
|---|---|
| #668 | Set a timeout on the weekly override-CSV sync workflow |


## Read at planning (2026-12-25, main at 73f832b2)

- #669 and #668 are open, with no comments. No open PR; no remote branch mints `acc-v11`.
- With NAZR `co` set to `t` in memory, the `acc` spec moves and `cut`, `grad` and `flow` do not, for `default`, `default_tuned`, `default_tuned_xing`, `default_mad`, `default_minimal` and `default_minimal_mad`; `lnk_pipeline_species()` for NAZR goes from CH, KO, RB to CH, CO, KO, RB. `default_parent` cannot be tried in memory: it reads `default_minimal` from disk and refuses the mismatch, which real files remove.
- CO is already promoted present in NAZR by the salmon group (CH), so its barriers already cut streams; the move adds classification, access and a mapping code.
- The local bcfishobs holds no CO record in NAZR (32 CH), so no record changes how it counts.
- The overlay is 262 rows (249 `t`, 13 empty); the tracker 356 rows, all decided (248 add, 96 keep, 12 remove). The presence-check merge sorts the tracker by group then species and never changes a decided row.
- The sync workflow has one job, `sync`, with no `timeout-minutes`.
