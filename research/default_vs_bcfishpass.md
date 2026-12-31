# default vs bcfishpass — method departures

**Verified:** 2026-11-29 [Not re-run: the WCRP 0.5 multiplier, the Shass Creek figures, Observations §3's +4/+18/+93 km, `csv_only` 60.2 km and the 88.83 to 2.32 km figures.] · **Issues:** #51, #55, #130, #284, #310, #311, #324, #326, #364, #501, #697, #717 ·
**Produced by:** a read of `inst/extdata/configs/{default,bcfishpass}/dimensions.csv`, `parameters_fresh.csv`, `parameters_habitat_thresholds.csv`, `rules.yaml` and `config.yaml`; `R/lnk_rules_build.R`, `R/lnk_compare_rollup.R`, `R/lnk_compare_run.R`, `R/lnk_pipeline_classify.R`; the habitat SQL of a local bcfishpass checkout (`7f444f1b`, not the pinned reference build) and fresh's inclusive `BETWEEN` range predicates (`R/utils.R`). Not re-run: every result figure in "Results", the observations' BABL sockeye buckets and the 5,670-segment count in Departures §6, which keep their dated producers; nothing here was rebuilt. The 2026-05 per-group result tables (link 0.9.0, fresh 0.21.0) were deleted: the bundles have changed too much for them to be read as current.

link ships two bundles: `bcfishpass` (checks link against bcfishpass; parity in `research/bcfishpass_parity.md`) and `default` (link's own method, which departs on purpose). This file records each departure and why. How a result is measured is in `research/bcfishpass_comparison.md`; bcfishpass's own rules, species by species, are in `research/bcfishpass_methodology.md`.

## What the rollup measures

`lnk_compare_rollup()` and `lnk_compare_run()` give, per group and species, spawning and rearing km (rearing split into stream, lake and wetland km by the polygon each line sits in, with lake connection lines apart), accessible km, and lake and wetland rearing hectares:

| habitat_type | unit | link side | bcfishpass side |
|---|---|---|---|
| `spawning`, `rearing` | km | summed `length_metre` where the flag is true | the same on `habitat_linear_<sp>` |
| `lake_rearing` | ha | distinct `waterbody_key` polygon area where `lake_rearing` is true | distinct polygon area where a rearing segment has the key |
| `wetland_rearing` | ha | the same on the wetland polygons where `wetland_rearing` is true | the same where `rearing` is true |

Known asymmetries (the measurement-asymmetry decision):

1. **A lake's km and its hectares describe the same water and are never added.** link reports centerline km (`rearing_lake`, `rearing_wetland`) and polygon hectares as separate columns. A lake's connection lines (edge 1450 in a lake polygon) are left out of `rearing` and `rearing_lake` km on both sides and reported as `rearing_lake_connection`. bcfishpass folds lake hectares into km with a 0.5 multiplier for CO and SK in `crossings_upstream_habitat_wcrp` (`co_spawningrearing_km = co_spawning_km + 0.5 × co_rearing_ha`); link keeps separate columns, so a query such as "much wetland upstream, short linear extent" keeps its information.
2. **bcfishpass classifies a segment with one `rearing` boolean, with no lake or wetland distinction.** Its lake and wetland hectares are therefore the polygon area under segments the model rears, which is what the model assigns, not what it intends.

## Departures from bcfishpass (intentional)

### 1. Lake rearing extended beyond SK/KO

Two settings are separate: the dimension (`rear_lake: yes/no`, whether a species rears in lakes at all) and the area floor (`rear_lake_ha_min`, applied when it does). The `bcfishpass` bundle has `rear_lake_only = yes` for SK alone (its dimensions file has no KO row); fresh's thresholds file carries 200 ha for SK and KO and NA for every other species. `default` gives each rearing species a lake rule and its own floor in `dimensions.csv`, which `lnk_rules_build()` prefers over the shared thresholds column:

| Species | `bcfishpass` `rear_lake` | `default` `rear_lake` | `default` `rear_lake_ha_min` |
|---|---|---|---:|
| BT, WCT, RB, CT, DV | no (CT, DV, RB: no dimensions row) | yes | 10 |
| CH | no | yes | 100 |
| CO | no | yes | none (no lake or wetland floor, #310) |
| GR | no dimensions row | yes | 40 |
| ST | no | yes | 60 |
| SK, KO | yes (SK; no KO row) | yes | 200 |
| CM, PK | no | no | not applicable |

The floors are the stated biology: BT, WCT, RB, CT and DV rear as residents and sub-adults in modest lakes; GR populations in the north favour larger systems; ST is ocean-type, so smaller lakes are less likely; CH uses Cultus, Pitt and Stave class systems; CO uses small lakes and ponds to overwinter, so it has no floor. Literature citations for each (BT lake rearing in the Babine, Quesnel, Kootenay and Stuart populations, ST lake rearing, resident-form lake use, population-specific thresholds) have not been compiled; the floors are not literature-derived.

### 2. Wetland rearing added

`rear_wetland = yes` in `default` for BT, CH, CO, CT, DV, RB, ST and WCT (not GR or SK); in the `bcfishpass` bundle only CO has it. Reaches through wetlands (edge types 1050 and 1150) support juvenile CO (side channels, beaver complexes) and sub-adult rearing of resident species. They rear through the stream door (`rear_wetland_flow = stream`, #364) and are bounded by `rear_wetland_ha_min` (1 ha for BT, CH, CT, DV, RB, ST and WCT; none for CO, #311). Citations for the wetland choice have not been compiled.

Spawn and rear rules both list the explicit stream edge types 1000, 1100, 2000 and 2300 (checked in each bundle's `rules.yaml`), so 1050/1150 and the rare 2100 canal are not spawning habitat. Wetland-flow lines of a species with `rear_wetland_flow = stream` (every `default` species that has `rear_wetland = yes`) rear only where they would rear as a stream, under the stream rule's width and gradient tests; they do not spawn.

### 3. Intermittent streams are not excluded in either bundle

Earlier text said bcfishpass excludes intermittent streams and `default` includes them. The code does not show that: neither bundle's `rules.yaml` tests `feature_code`, and bcfishpass's habitat SQL (`model/02_habitat_linear/`) has no filter on it; the intermittent feature code (`GA24850150`) is only used to tag `INTERMITTENT` in the mapping code (`R/lnk_pipeline_mapping_code.R`, `load_streams_mapping_code.sql`). So including intermittent reaches is not a departure, and the claims to the contrary in `default`'s `config.yaml` description and README are stale. The stance stands as `default`'s: FWA's intermittent flag is unreliable (field work finds productive fish-bearing reaches under it, and CO juveniles use seasonal water), so an intermittent flag would not be used to remove habitat. The flag is independent of `edge_type`, which describes how a line flows (stream, canal, lake centerline); dropping 1050/1150 from spawning (§2) is a separate matter.

### 4. Spawn gradient minimum — deferred

`default` ships with `spawn_gradient_min = 0`, as bcfishpass does (`parameters_fresh.csv`, every species in both bundles). A floor of 0.0025 was tested and over-pruned spawning reaches that fish records validate (see "Follow-up: spawn gradient minimum design"). The principle, excluding flat depositional reaches too flat to hold gravel, is defensible; a floor needs calibration, which has not been done.

### 5. River-polygon channel-width threshold skipped

`river_skip_cw_min = yes` in both bundles' `dimensions.csv`, for every species (bcfishpass's spawn rule tests `channel_width > spawn_channel_width_min OR waterbody_key IS NOT NULL` for river polygons). The channel-width threshold applies to stream-type segments, one channel; on river polygons (braided, anabranching) channel width is a poor proxy.

### 6. A spawning width (or discharge) exactly at the minimum spawns

Decided 2026-10-11 (operator, #324). bcfishpass spawns on width strictly greater than `spawn_channel_width_min`, and discharge strictly greater than `spawn_mad_min`, for every species (`load_habitat_linear_<sp>.sql`, `smnorris/bcfishpass@f8db4b9`; the same test is in the 2026-11-29 checkout). `default` keeps the tie: a segment at exactly the minimum spawns, because fresh's range predicate is inclusive (`BETWEEN`). The `bcfishpass` bundle keeps the tie too (decided 2026-10-27, operator, #326): no fresh option is needed, because widths carry two decimals, so a bundle minimum 0.005 above bcfishpass's would reproduce `>` exactly; that nudge was declined, and the bundle's thresholds stay bcfishpass's values. The tie is not small: on 2026-10-11, 5,670 segments in `fresh.streams` sat at exactly 2.0 m. In BT on the `bcfishpass` bundle it is 1.78 km (PCEA), 4.54 km (FINA) and 5.27 km (PARS) of spawning (`research/bcfp_segmentation_parity.md`).

### 7. Bull trout rear in steeper streams

`default` draws BT rearing to 13.49 % (`rear_gradient_max` 0.1349), bcfishpass to 10.49 % (#697). The value is the owner's judgement with link's held-out check; the basis and what it adds are in [`habitat_baselines.md`](habitat_baselines.md).

### 8. No upper flow limit on westslope cutthroat rearing

`default` leaves WCT's `rear_mad_max` open (9999), bcfishpass stops at 40 m³/s (#717). What the limit rests on is not known, and young cutthroat were caught on the Elk River above it. It is read only in a group sized by discharge (`mad`), so it changes nothing `default` draws; the basis is in [`habitat_baselines.md`](habitat_baselines.md). The other threshold cells that differ are recorded where they were decided: grayling's rearing gradient and spawning width and chinook's rearing discharge minimum there too; the discharge ranges of BT, GR, KO and RB, which bcfishpass leaves blank, in [`habitat_discharge.md`](habitat_discharge.md); and chinook's near-river pair, on through-wetland lines, in [`habitat_rearing_rules.md`](habitat_rearing_rules.md).

## Results

At link 0.10.0 (fresh 0.21.0, bcfishpass `ea3c5d8`, May 2026), on ADMS, BULK, BABL, ELKR and DEAD, both bundles built the same way:

- spawning km were equal for every species the bundles share, except DEAD steelhead (+13.37 km under `default`);
- `default` rearing km were higher for every rearing species, from +8.34 km (DEAD CO) to +1,538.09 km (BABL ST; BABL CH +1,376 km, +184 %);
- lake hectares were 0 under the `bcfishpass` bundle for BT, CH, CO and ST, and equal to `default`'s for SK;
- wetland hectares matched for CO (ADMS 816.71 under `default` against 817.06 under `bcfishpass`).

Those tables were deleted (see the header). Parity of the `bcfishpass` bundle against bcfishpass is in `research/bcfishpass_parity.md`; no current default-against-bcfishpass table has been built.

## Observations

### 1. Lake and wetland rearing both differentiate

Lakes: `frs_habitat_classify()` honours `waterbody_type: L` rules and `lake_ha_min` (fresh#165, v0.17.0), so `default`'s per-species `rear_lake_ha_min` differentiates `lake_rearing_ha`; the `bcfishpass` bundle gives 0 for BT, CH, CO, ST and WCT (no rear L rule) and matches `default` only for SK, where both declare lakes at 200 ha. Wetlands: `lnk_rules_build()` emits an edge-type rule for wetland flow (adds those lines to `rearing` km) and a `waterbody_type: W` rule (sets the `wetland_rearing` flag behind the hectares); `rear_wetland_ha_min` gates the polygon (fresh#169, v0.17.1).

### 2. Linear km differs under `default` for rearing, not for spawning

`rearing` km are higher under `default` through the departures above (wetland flow and lake rearing; FWA 1050/1150 and lake centerlines; for BT, steeper streams since #697). The size depends on the group's base network: BABL CH +1,376 km (+184 %), DEAD CH +31 km (+24 %), in the 2026-05 results. Spawning predicates are structurally equal between the bundles: the same explicit edge types, `spawn_lake = no`, the same connectivity gating per species, the same spawning thresholds in `parameters_habitat_thresholds.csv` (the discharge minima differ and act only in a group on `mad`), and the same dimension rows except sockeye's `spawn_connected_lake_adjacent` (`yes` in `bcfishpass`, `no` in `default`). The one 2026-05 exception was DEAD steelhead; its cause was not traced. RB is modelled under `default` and has no bcfishpass reference, so its comparison cells are NA.

### 3. SK spawning — connectivity is honoured

Two faults in the first `default` bundle made SK spawning 10 to 20 times bcfishpass's, both fixed: the dimensions file lacked the columns `lnk_rules_build()` needs to emit the permissive-spawn `spawn_connected:` block (`default`'s `rules.yaml` has it for SK and KO), and `spawn_lake = yes` for SK and KO emitted a lake spawn rule that credited whole lake centerlines (Babine Lake alone is 177 km). `spawn_lake = no` for both, as bcfishpass has it, so sockeye spawn in streams only. Before the explicit edge types, SK spawning still differed by +4 km (ADMS), +18 (BULK), +93 (BABL), from the categorical `[stream, canal]` edge types that included 1050/1150. Beach-spawning sockeye (Babine, Shuswap) are a separate phenotype and are not modelled in the SK category; they would need their own dimensions row.

### 4. RB is modelled under `default`

bcfishpass has no `habitat_linear_rb` table (its habitat SQL covers BT, CH, CM, CO, PK, SK, ST and WCT). `default` models RB (rainbow trout, the resident form), as rows of its dimensions file; RB was paused between 2026-11-02 and 2026-11-23 and is modelled again since #501. Its numbers are the same order as BT and ST in the same groups.

### 5. The compare reference is model-only; bcfishpass's published output also carries known habitat

`bcfishpass.habitat_linear_<sp>` is bcfishpass's rule-based classification. `streams_habitat_linear` layers model and known habitat in one integer column (for example `spawning_sk`): 1 or 2 are the model (2 also confirmed), 3 is known habitat from `user_habitat_classification.csv` that the model did not produce (coding: `research/bcfp_view_column_coding.md`). Example, BABL sockeye (2026-05): Shass Creek at the top of Babine (blue line key 360886269) carries 3.87 km coded 3, 0 km in `habitat_linear_sk` (the model misses the intermittent reaches) and 0 km in link's `bcfishpass` bundle then. Since #55, link applies the file as an overlay in classification (`lnk_pipeline_classify()`; known-habitat rows keep spawning and rearing in `lnk_habitat_gate()`), so link's output now carries known habitat the way the published bcfishpass output does. Not re-measured on Shass Creek.

### 6. Three-way overlap: where the model catches what bcfishpass needs the file for

Splitting `spawning_sk` into model (1, 2) and known (3) and intersecting with link's `default` output gives four buckets (BABL SK, 2026-05, before the explicit edge types and with no gradient floor). It is the yardstick for any gradient floor, and `default_over` is expected to be smaller now, because 1050/1150 no longer count as spawning:

| bucket | km | segments | reading |
|---|---:|---:|---|
| `high_conf`: `default` ∩ bcfishpass model | 58.1 | 197 | the rule systems converge |
| `default_catches_known`: `default` ∩ known, not in the model | 13.2 | 34 | our rules reach what bcfishpass needs observations for |
| `csv_only`: known, `default` misses | 60.2 | 238 | known habitat our rules do not reach |
| `default_over`: `default` only | 79.6 | 229 | possible over-prediction, or unsurveyed habitat |

Most of `default_over` is flat-gradient or wetland-flow reaches, the candidates for a gradient floor. The script is `data-raw/maps/sk_spawning_BABL_sources.R`; the 2026-05 buckets were not re-run.

### 7. Residual `csv_only` — gradient against connectivity

The 60.2 km of `csv_only` by gradient (BABL SK, 2026-05):

| gradient bin | km | segments |
|---|---:|---:|
| [0, 0.0025) | 10.1 | 81 |
| [0.0025, 0.005) | 2.93 | 8 |
| [0.005, 0.01) | 4.86 | 16 |
| [0.01, 0.05) | 33.0 | 100 |
| [0.05+) | 9.29 | 33 |

About 10 km is under a 0.0025 floor (a floor excludes it correctly, since the file overrides gradient for known gravel reaches). The other 50 km is above the floor and mostly edge type 1000 (48 km): reaches bcfishpass confirms by observation that `default`'s connectivity does not reach, probably tributaries above reaches the model leaves disconnected. Recovering them is the known-habitat overlay (#55, applied since), not a tighter rule set.

### 8. Segment-length averaging can mask sub-reach gradient

`csv_only` segment lengths (BABL SK, 2026-05): median 92 m, mean 253 m, maximum 2,932 m. A segment carries one gradient averaged over its length, so a 2 km segment averaging 0.001 can hold a 400 m sub-reach above a floor. The comparison with bcfishpass's segmentation has changed: since #326 link breaks where bcfishpass does on the `bcfishpass` bundle (segment counts 0.9995 to 1.006 times bcfishpass's, `research/bcfp_segmentation_parity.md`), and `default` has two- to three-fold fewer segments. Whether the averaging still matters at floor scale is untested; a build can read the parent segment's gradient (`grad-parent`, `research/minimal_network.md`).

## Follow-up: spawn gradient minimum design

`spawn_gradient_min = 0.0025` for all `default` species, on a five-group rerun (2026-05), over-pruned spawning that fish records validate: ADMS SK fell 88.83 to 2.32 km (the Adams River outlet is iconic spawning but measures 0 gradient), BULK spawning lost 230 to 255 km per species in braided floodplains, and the BABL `default_catches_known` bucket in Observations §6 fell from 13 km to 0, because every segment where the model matched known spawning was excluded. It was reverted to 0; a calibrated floor belongs in a later change.

Candidates:

1. **A lower threshold (0.001 or 0.0005):** keeps the "measurement = 0" exclusion and rescues low-gradient depositional spawning.
2. **Exclude only `gradient = 0`:** many zeros are measurement artefacts on short segments; `gradient > 0` separates data gaps from flat hydrology.
3. **Per-species floors:** SK, CH and CO lake-outlet spawning is depositional by nature, so a lower or zero floor; BT and ST in headwater and intermountain systems expect steeper gravel, so a stricter one.
4. **Edge-type exemption:** stream segments downstream of a lake (`waterbody_type = L`) get gravel from lake sorting, so they are exempt even at near-zero gradient.

FWA segments run from tens of metres to over 2 km and carry a mean gradient, so a long segment can hide 300 to 500 m above any sensible floor. Worth testing: re-segment at fixed intervals (300 to 500 m), recompute per-sub-segment gradient from the DEM and compare, to see how much of the BABL SK `csv_only` is averaging and how much a real connectivity gap; or classify against a segment's maximum or a high percentile rather than its mean. Any floor should be judged against the four buckets in §6, not the rollup km alone, since a floor trades `default_over` reduction against `default_catches_known` preservation.

## Related

- `research/bcfishpass_comparison.md`: how the comparison is made.
- `research/bcfishpass_methodology.md`: bcfishpass's rules, species by species.
- link#51 (closed): this work. link#52 (open): channel class as a break position. link#21 (open): temperature and thermal energy, out of scope for `default`.
