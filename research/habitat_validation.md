# Habitat validation against fish observations

**Verified:** 2026-11-29 (the method read against `R/lnk_habitat_validate.R` and `data-raw/habitat_validate.R`; the baseline numbers are from 2026-09-27 and 2026-10-09 and were not re-run, so they describe the `fresh_default` and `fresh` schemas as they stood then) [Only `R/lnk_habitat_validate.R` was read for the method; the driver script was not.] · **Issues:** #283 (the validator), #284 (step 5 scores with it), #290 (pooling as data), #203 (full-key joins), #299 (`cw` / `mad` per group), #319 (one meaning of `rearing_km`), #436 (link's own exclusions) · **Produced by:** `lnk_habitat_validate()` via `data-raw/habitat_validate.R` → `data-raw/logs/habitat_validate_283/` (link 0.52.0 @ `911bed3` per its `stamp.txt`; `summary.csv`, `totals_shared.csv`, `misses.csv`, `misses_binned.csv`, `diff.csv`, `stamp.txt`) · **Status:** a baseline of two bundles; step 5 and every threshold score since use it ([`habitat_scoring.md`](habitat_scoring.md))

## What it measures

For a persisted run (one bundle's schema), per group × species × stage (`any`, `spawn`, `rear`):

- **Capture:** the share of observation locations on segments the run models as accessible, spawning, rearing (the `rearing` flag: lines the bundle's rear rules admit and its connectivity passes keep, wetland and lake lines included where the rules admit them), or any rearing (the flag plus the lake and wetland buckets).
- **Cost:** `accessible_km`, `spawning_km` and `rearing_km` from `lnk_rollup_wsg()`, so capture cannot be raised by calling more of the network habitat. `rearing_km` leaves lake connection lines (FWA edge 1450 in a lake or reservoir polygon) out and `rearing_lake_connection_km` carries them, while capture still reads the `rearing` flag: about half of in-lake records sit on a connection line and are lake evidence ([`habitat_rearing_km.md`](habitat_rearing_km.md)).
- **Misses:** why each missed location's segment is not habitat. The bundle's own predicates (`fresh::frs_habitat_predicates()` over its `rules.yaml` and thresholds) are re-evaluated with the gradient, then the size, relaxed to the stage minimum. Labels: `not_accessible`, `fails_gradient`, `fails_width`, `width_null`, `fails_gradient_or_width`, `fails_gradient_and_width`, `gradient_below_min`, `no_mad_threshold`, `rule_excludes`, `post_predicate` (clustering, access gating, or a lake / wetland bucket's `requires_connected: spawning` test), `no_segment`.
- **Absences:** FISS sites sampled without the species, as a false-positive check.

The driver scores one or two bundles and diffs two on the groups both hold, first asserting that both retained the same observations.

## Method

- **Observations:** `bcfishobs.observations` with `observation_exclusions` and the bundle's own `observation_exclusions_link` (`data_error | release_exclude`, matched on `observation_key`) and every `Releases Database` record removed. The model species must be present in the group per `wsg_species_presence`. Which observation species count as each model species comes from the pooling bundle's `species_pooling.csv` via `lnk_species_pooling()` ([`species_pooling.md`](species_pooling.md)): for `default`, DV counts as BT in the Fraser, Mackenzie, Columbia and the Skeena above Hazelton, where BT is present, and the alias-code rows (steelhead run-timing codes, `ABT`, `CCT`, ...) apply as the pipeline applies them. The driver resolves it once, from the first bundle that declares a tracker (or `--pooling=`), and applies it to both bundles; `stamp.txt` records which. Match types are A/B only (stream, within 100 m). One location per species × `blue_line_key` × metre, staged if any record there is.
- **Other sources:** `observations` takes any table or data frame with `species_code`, `watershed_group_code`, `blue_line_key` and `downstream_route_measure`, so crew data, eDNA or a held-out subset can be scored the same way; a source can give its own `is_spawn` / `is_rear`. The two bcfishobs filters (`match_types`, `source_exclude`) default on; a source lacking the column a filter needs errors, so it passes `NULL`. A data frame without `observation_key` gets row numbers as keys and then both exclusion tables must be `NULL`.
- **The segment:** the one *starting* within 1 m of the point, because the pipeline breaks at observations; otherwise the containing one. Every join is on the full `(id_segment, watershed_group_code)` key.
- **Accessible:** `streams_access.access_<sp> IN (1, 2)`, the definition `accessible_km` uses. The habitat flags are gated by `streams_habitat.accessible`, which differs slightly, so spawning capture is not strictly a subset of accessible capture; step 5 used the latter.
- **Size model per group:** each group is re-tested on the model the bundle's `parameters_habitat_method.csv` gives it, resolved by classify's own rule (fresh's `frs_habitat_models()`). A `mad` group's predicates test `mad_m3s`, joined on `linear_feature_id` from the discharge source `cfg` reads (the persist does not carry it), and its size relaxation moves discharge, not width. The width labels mean "the group's size dimension"; the `model` and `mad_m3s` columns split them. `no_mad_threshold` is a `mad` miss the species' missing MAD range alone explains (BT, GR, KO and RB in `bcfishpass`; `default` and `default_tuned` carry ranges for them); MAD maxima bind (WCT spawning 59.15 m³/s; CH, CO and ST rearing 100, 40 and 60 where a bundle reads `default`'s, open in `default_tuned` since #690), so on `mad` a big-river miss also reads `fails_width` and `mad_m3s` tells it from a small one. The validator uses the method table of the `cfg` it is given: a schema built under another table, or with `lnk_pipeline_classify(method_csv =)`, is not detected. It does not show as a disagreement either: a `cw` predicate on a run classified on `mad` is looser, so the error reads as extra `post_predicate` misses (27 of ADMS's BT rearing misses when tried). `no_mad_threshold` is a floor and not a count, since a miss with the same cause can also read `width_null` or `fails_gradient_and_width`; once the range exists the label cannot appear, so a new range is scored on capture, cost and use rate. It also reads `<schema>.log` and stops on a group built by another config, or logged with another `discharge_fill`, `discharge_source` or near-river pair than `cfg` reads, and re-tests a near-river rule against the distances persisted in `<schema>.streams_near_river`.
- **Buffer:** `buffer_m` credits habitat that starts within that distance *upstream* on the same stream, because points often mark the downstream end of a site; the driver reports 0 and 100 m.
- **Absences:** from the `knowledge` repo's FISS snapshots (COTR, LNTH, PINE, UNTH and UPCE), snapped within 100 m and kept only inside those groups. A site is an absence of a species when it caught no fish, or listed species and none could be that species. A site that caught fish but listed none is left out (that is most empty lists; counting them was 63 % of BT absences in the first draft). A group × species with no absence rows reports `NA`, not 0.

## Reading it: what the score is not

1. **Accessible capture is partly circular.** Observations lift barriers and are break points, so it reads 96–99 % and says little.
2. **CH spawning capture is almost entirely the overlay.** With `apply_habitat_overlay` on, `default` forces `user_habitat_classification` reaches to habitat: **237 of the 245** spawn-staged CH locations in the shared groups sit in a confirmed spawning reach, and the 8 outside are captured 4 of 8 under either bundle. Spawn-staged CH capture cannot score a CH spawning threshold; the `*_outside_uhc` shares are the part the observations did not decide.
3. **Thresholds set from these observations score in-sample.** BT `rear_gradient_max` 0.1349 is the snapped P95 of these same BT+DV locations, so part of its capture gain is guaranteed. Score it on held-out records by passing a different `observations` table.
4. **The two schemas differed in build vintage as well as config** at the baseline: 4 of the 55 `fresh_default` groups and 39 of the 59 `fresh` groups had run-log rows, so the diff below is not a pure config effect.
5. **Known biases:** sampling clusters near road access, and fish are only observed where they have access, so observed gradients are cut off at the access limit.

## Baseline: `default` vs `bcfishpass`, 51 shared groups, buffer 0 (2026-09-27)

`totals_shared.csv`. Shares are % of observation locations (n_obs).

| species | stage | n | bundle | spawning | rearing (flag) | any rearing | spawning outside UHC | spawning km | rearing km |
|---|---|---|---|---|---|---|---|---|---|
| CH | any | 1,734 | bcfishpass | 82.1 | 86.6 | 86.6 | 76.7 | 15,640 | 21,570 |
| CH | any | 1,734 | default | 85.2 | 87.7 | 88.8 | 76.9 | 15,959 | 27,602 |
| CH | spawn | 245 | bcfishpass | 84.5 | 86.5 | 86.5 | 50.0 (n 8) | | |
| CH | spawn | 245 | default | 98.4 | 88.2 | 91.4 | 50.0 (n 8) | | |
| CH | rear | 510 | bcfishpass | 76.5 | 84.1 | 84.1 | | | |
| CH | rear | 510 | default | 77.5 | 84.7 | 84.7 | | | |
| BT | any | 3,771 | bcfishpass | 66.3 | 83.6 | 83.6 | 66.3 | 46,512 | 76,872 |
| BT | any | 3,771 | default | 66.9 | 82.3 | 84.1 | 66.9 | 47,099 | 75,280 |
| BT | rear | 622 | bcfishpass | 40.7 | 64.5 | 64.5 | | | |
| BT | rear | 622 | default | 42.6 | 65.6 | 66.1 | | | |
| BT | spawn | 64 | bcfishpass | 43.8 | 71.9 | 71.9 | | | |
| BT | spawn | 64 | default | 43.8 | 70.3 | 73.4 | | | |

BT has no `user_habitat_classification` rows, so its outside-UHC share is its share. These are the run of 2026-09-27, before the 2026-10 changes to rules and segmentation; they describe that vintage and are not today's `default`.

- **BT:** `default` captured slightly more rear-staged locations (66.1 vs 64.5 % on any rearing) with 1,592 km *less* rearing, the edge-type rule (bcfishpass's BT `rear: []` tests any edge), not the thresholds, which were the same in both bundles. **Re-read under the cost that leaves connection lines out (2026-10-09):** 2,503 km of the bcfishpass bundle's 76,872 km is lake connection lines (74,369 km without them), while `default`'s 75,280 km has none, so `default` carried about 911 km *more* BT rearing and the 1,592 km gap was those lines. Capture is unchanged; CH has no connection lines on either side (`lake_connection_319/README.md`).
- **CH:** `default` modelled 6,032 km (28 %) more rearing for 1.1 points more stream-rearing capture on the any stage (2.2 with lake and wetland rearing).
- **Buffer 100 m** adds 0.4–2.8 points of spawning capture and 0–1.6 of rearing capture across rows: the "downstream end of the site" bias is real but small.

**Absences** (only 3 of the 51 shared groups had FISS snapshots: COTR, PINE, UPCE). CH: 68 sites, 11 (16 %) on modelled spawning, 12–15 on rearing. BT: 858 sites, 587 (68 %) on modelled spawning, 678–686 on rearing. Most FISS sampling is juvenile electrofishing, which says little about BT spawning. Not decision-grade.

**Misses** (`misses.csv`, `default` over its 55 groups, any stage): BT 268 `fails_gradient`, 130 `width_null`, 103 `fails_width`, 83 `fails_gradient_and_width`, 63 `post_predicate`, 26 `not_accessible`; CH 51 `fails_gradient`, 47 `width_null`, 27 `not_accessible`. For BT the gradient maximum is the binding threshold, which step 5 moved; NULL width is second (130 locations, consistent with 49 % of accessible BT stream length having no width). `misses_binned.csv` carries the gradient × width bins.

## Relation to the step 5 counts

At buffer 0 on its own 55 groups, `fresh_default` retained **4,275** BT+DV and **1,745** CH locations, exactly the pooled counts the threshold calibration used under the Hazelton split; the filters are the same code path. The region rule alone reproduced the earlier CSVs byte for byte (every group in both schemas is in a pooled region); the Hazelton split moved BT: 852 DV records in LSKE, KLUM, LKEL and ZYMO no longer count, so the shared BT set fell from 4,600 to 3,771 locations and the rear-staged set from 1,047 to 622. The BT rows above are that re-run (knowledge @ `508bf44`, same database); the CH rows are unchanged. [`species_pooling.md`](species_pooling.md) has the scenarios.

## How step 5 uses it

Step 5 did not diff two independently built schemas (two full runs differed by a segment through the PSCIS tie, fixed since). Instead `data-raw/habitat_variants_build.R` prepares each group once under `default` and re-classifies it per threshold variant into `score284_<variant>`; `data-raw/habitat_variants_score.R` runs this validator on every variant schema and then scores each step with `lnk_habitat_validate_band()`, locations per km on the segments the step moves against the core every step agrees on. Held-out groups, not held-out records, answered point 3: none of the eight deciding groups were among the 55 the percentile came from. Results: [`habitat_scoring.md`](habitat_scoring.md); evidence `data-raw/logs/habitat_score_284/`.
