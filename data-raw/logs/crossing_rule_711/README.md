# The 0.5 m outlet-drop rule under both models, on BULK and MORR (link#711)

**Verified:** 2026-12-30 · **Issue:** #711 · **Produced by:** the scripts in this directory, `data-raw/habitat_publish.R` and `data-raw/habitat_crossings_publish.R`; the counts of unplaced assessments by hand

What changes on the Bulkley (BULK) and Morice (MORR) when an assessed crossing is a human-made barrier by its outlet drop (0.5 m or more) instead of by the province's result, under `default` and under `default_tuned`? This replaces nothing: the first trial (#630, #631, 2026-12-19) stays at its own address, and `default_tuned` has since gained rearing on its main rivers (#690). The finding is in [`research/barrier_rules.md`](../../../research/barrier_rules.md).

## Measurement

Four builds at one commit (`46236696`) from one load of each input:

| config | crossing barriers | groups modelled | run | minutes |
|---|---|---:|---|---:|
| `default` | the province's result | 13 | `20261230_035110-34205f7b` | 75 |
| `default_tuned` | the province's result | 2, and 7 seeded | `20261230_050915-14a10dd0` | 21 |
| `default_xing` | the drop | 13 | `20261230_053042-384635a1` | 70 |
| `default_tuned_xing` | the drop | 2, and 7 seeded | `20261230_064232-79790ec7` | 20 |

- **Crossings:** `default` counts 1,145 of the 1,735 assessed crossings link placed as barriers, 1,039 by the province's result and 106 by a reviewer's correction over it, and **870 stop being barriers and none starts**: BULK 1,051 → 260, MORR 94 → 15. They are the same 870 as on 2026-12-19 (`measure/moved_since.csv` is empty). The province calls 726 of them `BARRIER` and 144 `POTENTIAL`, and 375 have a measured drop of 0.
- **What stays a barrier:** 155 crossings by their drop and 120 by a reviewer's correction, all 120 in BULK. 105 of those 120 have no measured drop. None stays on the province's result alone (`measure/default/crossings_reason.csv`).
- **What is equal within each pair:** segments, every habitat table, access, barrier lifts and their evidence, placements, every barrier that is not a PSCIS crossing, and the mapping code's first and third tokens (`measure/*/same.csv`).
- **What is equal across the pairs:** `default` and `default_tuned` hold the same segments, access, marks, placements and PSCIS barriers, and so do the two scenarios (`measure/across.csv`). So the rule moves the same segments under either model, 10.8 to 14.2 % of each species' accessible km; what differs is how much habitat lies on them.
- **What the script works out for itself:** the PSCIS barriers each build should hold, from the drop, status and correction, and the mark for one downstream on each of the 71,402 segments: none differs (`expected.csv`, `marks.csv`).
- **Main rivers:** `default_tuned`'s rearing on the Bulkley and Morice lines equals the 2026-12-28 build's to the metre for all seven rearing species (`measure/main_stems.csv`). Against the 2026-12-19 trial its rearing on the two groups is up 165 km for chinook, 257 for coho and 257 for steelhead, and its spawning has not moved.

Kilometres by the crossings below them, province's result → drop rule, both groups. `ASSESSED` has an assessed crossing counted somewhere below, and `NONE` has no human-made barrier below. Rearing leaves lake connection lines out. A rule never changes a config's total. Every token and group is in `measure/*/tokens_km.csv`.

| species | habitat | `default`, `ASSESSED` km | `default`, `NONE` km | all km | `default_tuned`, `ASSESSED` km | `default_tuned`, `NONE` km | all km |
|---|---|---:|---:|---:|---:|---:|---:|
| BT | spawning | 376 → 199 | 2,280 → 2,384 | 2,816 | 321 → 174 | 2,511 → 2,613 | 2,999 |
| BT | rearing | 784 → 407 | 3,587 → 3,807 | 4,841 | 126 → 81 | 2,129 → 2,171 | 2,306 |
| CH | spawning | 135 → 87 | 1,748 → 1,790 | 1,914 | 42 → 31 | 1,432 → 1,443 | 1,484 |
| CH | rearing | 370 → 196 | 2,762 → 2,886 | 3,316 | 94 → 39 | 2,126 → 2,170 | 2,321 |
| CM | spawning | 322 → 186 | 1,419 → 1,515 | 1,861 | 368 → 198 | 1,500 → 1,617 | 2,019 |
| CO | spawning | 352 → 190 | 2,267 → 2,373 | 2,765 | 112 → 74 | 1,834 → 1,867 | 1,964 |
| CO | rearing | 518 → 265 | 3,006 → 3,174 | 3,819 | 224 → 119 | 2,773 → 2,860 | 3,158 |
| KO | spawning | 1 → 1 | 26 → 26 | 27 | 1 → 1 | 26 → 26 | 27 |
| KO | rearing | 4 → 4 | 22 → 22 | 27 | 4 → 4 | 22 → 22 | 27 |
| PK | spawning | 364 → 193 | 2,322 → 2,432 | 2,835 | 58 → 43 | 1,539 → 1,555 | 1,610 |
| RB | spawning | 430 → 205 | 2,293 → 2,439 | 2,885 | 339 → 167 | 2,272 → 2,400 | 2,733 |
| RB | rearing | 938 → 423 | 3,554 → 3,882 | 4,975 | 790 → 352 | 3,635 → 3,920 | 4,861 |
| SK | spawning | 18 → 12 | 283 → 286 | 304 | 5 → 5 | 241 → 241 | 247 |
| SK | rearing | 17 → 4 | 134 → 147 | 151 | 13 → 0 | 124 → 137 | 137 |
| ST | spawning | 148 → 90 | 1,784 → 1,835 | 1,962 | 56 → 37 | 1,466 → 1,482 | 1,531 |
| ST | rearing | 578 → 307 | 3,219 → 3,407 | 4,109 | 101 → 47 | 2,282 → 2,333 | 2,437 |

## The trial

Private, at `s3://fresh-bc/habitat-trial/crossing-rule-2/`:

| object | what |
|---|---|
| `fwa/v1/manifest.json` | the export: parts, bundle files and provenance of the four configs |
| `fwa/v1/tiles/v2/config=<config>.pmtiles` | one tiles file per config, contract version 2, 21.5 MB each |
| `fwa/v1/rollup/v1/habitat_km.csv` | the roll-up table, 1,447 rows; `barrier_scenario` tells the two rule sets apart |
| `crossings/v1/crossings.geojson` | the crossing layer, 1,735 points (`inst/extdata/crossing_layer_v1.yaml`), and its `receipt.json` |

The export, tiles, table and layer were built at `3ee6dffb`. Between that commit and the builds', `R/`, `inst/extdata/` and `DESCRIPTION` differ only by the crossing layer's two new files.

| check | result |
|---|---|
| each tiles file at zoom 14 against its schema (`publish/tiles_check.txt`) | 71,402 segments, 0 cells differ in each |
| the same with three of the four schemas swapped (`publish/tiles_check_swapped.txt`) | fails for those three |
| the table against `lnk_rollup_wsg()` and `measure.R` (`publish/rollup_check.txt`) | 3,360 comparisons, 0 differ; 8 edited copies all fail |
| the layer's 870 `stops` against `measure.R`'s | the same crossings |
| downloaded files against the manifest and the receipt (`publish/readback.txt`) | 225 of 225 and the layer equal |
| unsigned requests for the manifest, tiles, table and layer | 8 of 8 refused (403) |
| the 2026-12-19 trial's 171 objects, before and after | key, ETag and date the same |

## Limits

- **The layer leaves out assessments link places on no stream.** 216 lie inside BULK (133 with a measured drop, 16 of those 0.5 m or more) and 2 inside MORR (both with a drop, neither 0.5 m). No build counts them under either rule.
- **Three of BULK's crossings are on side channels** (`main_flow` 0), which no build's barriers hold.
- **`ASSESSED` does not say the assessed crossing is the next one down.** A segment that leaves `ASSESSED` for `MODELLED` was already above that modelled crossing.
- **The modelled crossings had a newer version at their source** when the builds started. All four ran under a written note on the version loaded 2026-12-29, so that they read one load.
- **Two inputs log no version:** the discharge table the tuned pair reads and `fwa_stream_networks_order_parent`. Every other input has one version across the four runs. All ran in one chain on one database, with nothing loaded between them.

## Files

`run.sh` the chain; `measure.R` one pair, `across.R` the four together, into `measure/`; `check_rollup.R` the table; `readback.sh` the published files; `builds/` each run's groups, phases and minutes; `verify/` the verifier's output and the versions of the four inputs a loader recorded; `publish/` the build and publish logs and the checks; `old_trial_before.tsv` and `old_trial_after.tsv` the first trial's listing. The tiles were checked with #630's `crossing_rule_630/check_tiles.R`.
