# Findings — Backlog move 44: A crossing-rule scenario drawn on the tiles, and a roll-up table beside them (#638)

## Measured while planning (2026-12-18, local fwapg, read only)

PSCIS crossings by location, before link's correction file is applied.

| measure | BULK | MORR |
|---|---|---|
| outlet drop of 0.5 m or more (all `BARRIER` today) | 162 | 16 |
| outlet drop of exactly 0.5 m | 12 | 4 |
| `BARRIER` or `POTENTIAL` with a smaller drop | 920 | 81 |

- No negative drops. Province-wide, 114 remediated crossings, all `PASSABLE`: 21 hold a drop of 0.5 m or more, 83 a smaller one.
- Of the province's `BARRIER` crossings that `user_pscis_barrier_status.csv` corrects on BULK and MORR, 8 have a drop of 0.5 m or more.
- The trial prefix `s3://fresh-bc/habitat-trial/fwa/v1` holds `default` and `default_tuned` on BULK and MORR, built 2026-12-07 by link 0.107.1 (`cut-full-top-5`, `acc-v9`), with v1 tiles for both and their change tiles.
- The table above is the raw provincial view. On the network #593 built under `default_tuned`, after the correction file (2026-12-19): barriers with a drop of 0.5 m or more 145 (BULK) and 15 (MORR); with a smaller drop 801 and 79; with none 105 and 0. Not barriers with a drop of 0.5 m or more: 3067 and 197962, both exactly 0.5 m, both corrected to `PASSABLE`. Corrected to a barrier with a small drop: 10, all BULK.
- Province-wide, measured drops of 0.5 m or more by the province's result: 2,368 assessed `BARRIER`, 2 `POTENTIAL`, 14 `PASSABLE`, 7 `UNKNOWN`; 5 design `BARRIER`; 21 remediated. Statuses held: `ASSESSED`, `DESIGN`, `REMEDIATED`.
- Re-checked 2026-12-19 at `60fd67d5` (link 0.112.3): the commits since the draft (`3c1f97f5`) touch `lnk_presence()` and none of this plan's files.

## Measured while reviewing, kept for `research/barrier_rules.md` and `RUNBOOK.md` (2026-12-19)

Sources: #480's working tables and #593's persisted builds (BULK, MORR and their closures), and the 241-group `fresh_default` build of 2026-11-03, read in SQL during the review. To be confirmed on this move's builds where they touch BULK and MORR.

- **The one crossing between 870 and 871 is on a side channel:** the scenario takes 871 PSCIS crossings out on #480's working crossings (792 BULK, 79 MORR) and 870 (791, 79) on #593's persisted `barriers`. BULK's working `crossings` hold 1,053 PSCIS barriers and its persisted `barriers` 1,051: the two missing, PSCIS 198090 and 197665, sit on side channels (`blue_line_key` other than `watershed_key`), which `lnk_barriers_unify()` leaves out. 198090 (drop 0, result `BARRIER`) leaves under the scenario and is the one; 197665 (drop 0, corrected to `POTENTIAL`) stays. Every persisted one is in `crossings`.
- **Which rule keeps a barrier** (#480's copy): BULK 140 by `outlet_drop` and 121 by `status_corrected`; MORR 15 by `outlet_drop`; none in either by `status_unmeasured`.
- **One crossing joins, outside BULK and MORR:** PSCIS 3231 in LSKE, drop 0.6 m, result `UNKNOWN`.
- **"A crossing never blocks access" is false; "which crossings count as barriers never changes access" is true.** 134 of the province build's 226 user-definite barriers sit at the exact measure of a PSCIS crossing that counts as a barrier (more sit at one that does not: of 87 in this move's 13 groups, 84 sit at a placed PSCIS crossing, and 57 at one that counts under `default`'s rules, 9 under the scenario's) (131 of them noted as based on assessment comments), and at 46 of them BT access goes from 1 to 0 at the crossing.
- **What the second token leaves unsaid** (province build): 36 % of accessible BT segments reading `MODELLED` and 40 % reading `ASSESSED` have a dam counted as a barrier further down; 63 % of CH segments reading `DAM` have something other than a dam as the next barrier; 8,337 of 8,929 BT segments reading `REMEDIATED` have no human-made barrier below. `REMEDIATED` passes over crossings that do not count as barriers (ADMS PSCIS 197464, above 359).
- **Side channels:** link counts no crossing off a main line, so a few segments above a modelled barrier on their own side channel read `NONE` (blue line 360236670, SQAM, 2.9 km). Noted, not reported as a defect.
- `overrides/user_pscis_barrier_status.csv` holds 332 `BARRIER`, 27 `POTENTIAL` and 1,028 `PASSABLE` rows, no blank status and no duplicate id.
- **Running `study_area_run.sh` on a scratch R library:** fresh must be installed from GitHub at its tag, because the pre-flight reads the recorded `RemoteSha`; an `R CMD INSTALL`ed copy is refused. `--preflight-only` writes no `_line_added.tsv`: the groups it would add are only in its log.
- **For the PR body:** with crate 0.26.0 installed, main's link cannot export until this PR merges; modelling is unaffected.

## Issue context

**If we do it:** a map shows what an outlet-drop rule for assessed crossings changes against the province's PSCIS result on BULK and MORR, in the mapping-code classes bcfishpass writes, and a published table beside the tiles gives every reader the same kilometres of spawning and rearing per species, access class, config and barrier scenario. **If we never do:** the crossing comparison stays as counts in `research/barrier_rules.md`, nothing can draw it, and every map page recomputes or copies its numbers.

This is move 44 of `planning/backlog.md` (#633's pass). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 44, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 58: A crossing-rule scenario drawn on the tiles

**Why here:** #630: a config that is `default_tuned` plus barrier-rule rows under which, for an assessed PSCIS crossing, an outlet drop of 0.5 m or more makes it a barrier and less makes it passable, whatever the province's result says; a crossing with no outlet-drop measurement keeps its status, as does every modelled crossing and dam. `outlet_drop` is already a column the rules read from `pscis_assessment` (`R/lnk_barrier_rules.R`), and a rule's `applies_to` scopes it to PSCIS, so the scenario is rule rows and no rule code; `default_tuned` declares no barrier rules of its own, so the new bundle declares the whole file, `default`'s `dam_status` row kept, and its `status_unassessed` and `field_assessment` rows, scoped to PSCIS and modelled crossings together, split so modelled crossings keep them. A crossing rule never changes `access_<sp>`: it moves barrier-below marks, the mapping code's second token (`ASSESSED`, `MODELLED`, `DAM`, `REMEDIATED`, `NONE`) and per-crossing totals, so it should reach no output token (as with #557) and resolve to `default_tuned`'s tokens, which the plan checks. The export's parts carry one long `access` column and the tiles `<sp>_access`, and neither a mapping code, so the tiles need the second token per species: a column added to the export, whose contract is crate's (as `access` was added with #423), and to the tiles contract. Then BULK and MORR built under the new config beside `default_tuned` at one commit, each in its own persist schema, tiles for both published to the trial prefix with a manifest entry, and read back at z14 against their rows as #593 did. `research/barrier_rules.md` measured under `bcfishpass` a related rule on ADMS and BULK (outlet drop above 0.6 m or slope times length above 120): in place of the province's result (kept where both measurements are null) it took BULK's PSCIS crossings from barrier to not on 779 of 1,564; #630's rule is outlet drop alone, at 0.5 m. No open move touches these files.

**Touches:** a new `inst/extdata/configs/default_tuned_outlet_drop/` (the name is the plan gate's), `R/lnk_scenario_export.R`, `R/lnk_tiles_build.R`, `man/lnk_tiles_build.Rd`, a new `inst/extdata/tiles_habitat_v2.yaml`, `R/lnk_publish.R`, `data-raw/habitat_publish.R`, `data-raw/pretest_inputs.csv`, `tests/testthat/test-lnk_scenario_export.R`, `tests/testthat/test-lnk_tiles_build.R`, `tests/testthat/test-lnk_publish.R`, `tests/testthat/test-lnk_config.R`, `tests/testthat/test-lnk_vocabulary.R`, `tests/testthat/test-lnk_barrier_rules.R`, `tests/testthat/helper-export.R`, `RUNBOOK.md`, `research/barrier_rules.md`, a new `data-raw/logs/crossing_rule_630/`

**Decided at the gate:** to be asked at this move's plan gate: the bundle's name; whether a value of exactly 0.5 m is a barrier (the province reads its own class bounds upward); whether our own field assessments still decide over the outlet-drop rule; the mapping code's second token as an optional column of the export's v1 contract (a crate release first) or a new contract; tiles contract v2 (the v1 contract forbids a column change and `R/lnk_tiles_build.R` pins its fingerprint) unless the owner reverses that rule; the trial-prefix publish, on the owner's word.

| issue | title |
|---|---|
| #630 | A crossing-rule scenario under default_tuned: an outlet drop of 0.5 m or more decides an assessed crossing, on BULK and MORR, with tiles |

## Batch 59: A roll-up table beside the tiles

**Why here:** #631: an exported function that writes one roll-up table from the published parts, one row per group, config, barrier scenario, species, habitat (spawning or rearing) and access class, with its km, written beside the tiles with a manifest entry and read back against `lnk_rollup_wsg()` on the same schema; the `default` against `default_tuned` rows first, batch 58's once that scenario is built. Access class is the parts' `access` and the mapping code's second token, which batch 58 adds to the parts, so this batch follows it. It shares batch 58's publish driver, manifest and read-back, so the move pays for one trial publish.

**Touches:** a new `R/lnk_tiles_rollup.R` (the name is the plan gate's), a new `tests/testthat/test-lnk_tiles_rollup.R`, a new `man/lnk_tiles_rollup.Rd`, `NAMESPACE`, `R/lnk_publish.R`, `R/lnk_scenario_export.R`, `R/lnk_catalog.R`, `man/lnk_catalog.Rd`, `man/lnk_db_load.Rd`, `man/lnk_downstream_files.Rd`, `man/lnk_downstream_load.Rd`, `man/lnk_scenario_export.Rd`, `man/lnk_tiles_build.Rd`, `man/lnk_tiles_diff_build.Rd`, `tests/testthat/test-lnk_publish.R`, `data-raw/habitat_publish.R`, `data-raw/pretest_inputs.csv`, `RUNBOOK.md`, a new `data-raw/logs/tiles_rollup_631/`

**Decided at the gate:** to be asked at this move's plan gate: CSV or Parquet; whether lake and wetland km are split out as `lnk_rollup_wsg()` does; the function's name.

| issue | title |
|---|---|
| #631 | Publish a roll-up table beside the tiles: km of spawning and rearing per species, by access class, config and barrier scenario |




## Segment count against #593's build (2026-12-19)

BULK holds 42,534 segments under `default_tuned` in this move's build and 42,531 in #593's; MORR holds 28,868 in both. The cause was not checked: the code, `acc-v10` and the primitives' load all changed between the two builds. The comparison this move makes is within one commit and one load, where the three configs' segments are equal.

## Two builds the output tokens do not tell apart

`default_tuned` and `default_tuned_xing` resolve to the same four tokens, and the export now carries a column in which they differ (`mapping_code_barrier`). A reader that files builds by the tokens alone would merge them; `log.config_name` and `config_hash` tell them apart.
