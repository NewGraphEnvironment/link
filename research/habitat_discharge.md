# Mean annual discharge minima for BT, GR, KO and RB

**Verified:** 2026-12-06 (`default`'s GR spawning minimum kept at 0.20 as a placeholder at its 3 m width, and CH's rearing minimum 0.5, both from knowledge's baselines register at `cd0208c4`, #583); 2026-12-04 (`default_tuned`'s minima re-read after #480, from knowledge's table at `v0.7.0`); 2026-11-29 (minima read from `parameters_habitat_thresholds.csv` in `default` and `default_tuned`, the method table and `default_tuned/config.yaml`; the calibration and scoring numbers carried as measured on their dates, the wet-source tables checked against `data-raw/logs/habitat_score_331/verdict.csv`; nothing re-run) · **Issues:** #302 (calibrated minima), #307 (`default`'s width-converted minima), #580 and #588 (GR's and CH's values from knowledge's register, #583), #331 (wet's discharge), #343 (GR, KO and RB on wet, handed to knowledge with #480), #480 (`default_tuned` from knowledge's table), #286 (the per-group `cw`/`mad` method), #299 (the validator on `mad`) · **Produced by:** `data-raw/query_habitat_thresholds_mad.R` → `data-raw/logs/habitat_thresholds_302/`; `data-raw/query_width_mad_equivalent.R` → `data-raw/logs/habitat_thresholds_307/`; `data-raw/query_habitat_thresholds_mad.R` and `data-raw/discharge_wet_load.R` with `--discharge-source` → `data-raw/logs/discharge_wet_331/`; scoring in [`habitat_discharge_scoring.md`](habitat_discharge_scoring.md) · **Status:** since #480 `default_tuned` takes its MAD minima from knowledge's published table where a rule is fitted (BT, CH, CO and ST rearing) and `default`'s elsewhere, with every group on `mad`; link's observed minima below (#302, #331) are retired; `default` is on `cw` in every group, so its minima move no output

Under the `mad` habitat model (the method table, [`habitat_discharge_models.md`](habitat_discharge_models.md)), fresh tests a stream rule's size on mean annual discharge (`mad_m3s`) against `*_mad_min` / `*_mad_max`. A species with no MAD range in a `mad` group fails every inheriting stream rule and keeps only waterbody habitat. This file holds the minima in force and where they came from. `default`'s method table is all `cw`, so its minima move nothing until a group is moved to `mad`. `default_tuned` puts every group on `mad` since #480 ([`habitat_thresholds.md`](habitat_thresholds.md), "What `default_tuned` reads").

## Values in force

Values are m³/s, every `*_mad_max` is 9999 (open) for these species. `default` reads fwapg's `fwa_stream_networks_discharge`; `default_tuned` reads wet's (`pipeline: discharge_source: wet`) and fills edge 1250 lines with no value (`discharge_fill: true`). `bcfishpass` carries no range for these species (it is the parity reference).

| Species | Threshold | `default` (width-converted, #307, but where noted) | `default_tuned` (since #480) | link's observed value, retired with #480 |
|---|---|---|---|---|
| BT | `spawn_mad_min` | 0.041 | 0.041 (`default`'s; BT spawning was fitted on width) | 0.043 (any-stage P10 on wet, unscored) |
| BT | `rear_mad_min` | 0.021 | **0.35** (knowledge, fitted) | 0.043 (scored on wet: P10 → P05 refused) |
| GR | `spawn_mad_min` | 0.20 (converted from the earlier 4 m width; kept as a placeholder at 3 m, #583) | 0.20 (`default`'s; `no_response`) | 0.96 (scored on fwapg) |
| GR | `rear_mad_min` | 0.021 | 0.021 (`default`'s; GR rearing was fitted on width) | 0.97 (scored on fwapg) |
| KO | `spawn_mad_min` | 0.041 | 0.041 (`default`'s; `not_modelled`) | 0.57 (candidate, unscored) |
| RB | `spawn_mad_min` | 0.041 | 0.041 (`default`'s; `not_modelled`) | 0.011 (scored on fwapg) |
| RB | `rear_mad_min` | 0.021 | 0.021 (`default`'s; `not_modelled`) | 0.019 (scored on fwapg) |

knowledge's table also sets CH (0.75), CO (0.1) and ST (0.5) rearing minima in `default_tuned`, above `default`'s (0.5, 0.03, 0.02). KO rearing is lake-only, so KO has a spawning range only. CH's rearing minimum in `default` is 0.5 since #583 (#588): mean annual flow under 0.5 m³/s rates no rearing potential for juvenile chinook in the Mat-Su, whose chinook are stream-type (Woll 2015), in place of bcfishpass's 0.28 from Agrawal 2005's model of ocean-type fall-run chinook (via Sheer 2009); Woll's flows come from a regional regression, not fwapg's or wet's model, and knowledge's register (`inst/method/baselines.csv` at `cd0208c4`) holds the reading. It acts only under `mad`: on one build of TESR's Yukon groups it removes 215 km of CH rearing on lines with flow in [0.28, 0.5), holding no chinook location in an underpowered core ([`habitat_baselines.md`](habitat_baselines.md)). `default`'s other MAD minima (CH spawning, CM, CO, PK, SK, ST, WCT) come from bcfishpass and are untraceable in the sources its documentation cites: the spawning minima (CH 0.46, CO 0.164, SK 0.175, ST 0.447) were not found in Rebellato et al. 2024's sources, and WCT's minima equal CO's, as its rearing cap did until #717. Their rearing caps (CH 100, CO 40, ST 60, WCT 40 m³/s) read as axis limits of the curves they came from, not biology. WCT's is open since #717 ([`habitat_baselines.md`](habitat_baselines.md)), and `default_tuned` opens the other three (#690).

**What `mad` costs against `cw`** is in [`habitat_discharge_models.md`](habitat_discharge_models.md): at #331's BT values (0.043, retired in #480) on wet's discharge a `mad` group kept 19.8 % less stream rearing than `cw`, and the water it drops is used at under a fifth of the size-matched rate; GR on fwapg's discharge keeps 76 % less. Read it before moving a group to `mad`.

## `default`'s minima, converted from its width minima

`default` sized BT, GR, KO and RB streams on channel width only, so under `mad` they kept no stream habitat and comparing `cw` with `mad` inside `default` compared something with nothing. The conversion makes the two models test the same biological stream size two ways (for GR spawning no longer since #583: its width moved from 4 m to 3 m and its 0.20, converted from 4 m, was kept as a placeholder, because no MAD source grounds it either way and link's retired observed floor, 0.96, sits far above it); `default_tuned` carried link's observed ranges until #480 and reads knowledge's fitted ones now, so the contrast between biology and observation survives.

**The rule.** Each width minimum maps to the median `mad_m3s` on `fresh_default` stream segments that are stream edges 1000/1100/2000/2300 outside waterbodies, with modelled channel width within 0.1 m of the minimum, discharge joined on `linear_feature_id`. The median is floored to two significant figures; maxima stay open; a stage converts only where a stream rule inherits a size range. Run at link `f52c8f0`, it reproduces #302's ad hoc query exactly: n 36,601 / 24,509 / 5,977 at 1.5 / 2 / 4 m, medians 0.0214 / 0.04115 / 0.2010 (`habitat_thresholds_307/`). The conversion is a width equivalence, not a habitat-use estimate, and unscored.

**Sensitivity.** The 2 m median, 0.04115, sits 0.00015 above the floor's boundary, so a small shift in the population (more groups, a discharge refresh) could give 0.040. The values are pinned in the CSV and in a test, and the producer records the population, so such a drift shows as a diff. On wet, `default`'s width minima convert to 0.043 (2 m) and 0.023 (1.5 m) against 0.042 and 0.021 on fwapg, so `default` stays on fwapg.

**Literature check** (decision rule fixed first: a mismatch is reported and moves no value). BT redds sit at spawning-time flows of 0.25–0.30 m³/s (Hagen et al. 2015, a survey that skipped streams under 2 m by design), so 0.041 is below the use range, as a floor should be. GR spawning occurs at 0.21–0.25 m³/s freshet flow in a constructed channel (House 2021): the converted 0.20 sits just under it and the 0.96 `default_tuned` carried until #480 above it, so the converted value is the one consistent with the only small-stream record. KO spawning occurs at MAD 0.28–0.40 m³/s, where migration sets the upstream limit, not flow (AMEC 2015). RB spawns and rears at MAD of about 0.1 m³/s (AMEC 2015) and 0+ fish occur at 0.028 late-summer flow (Bustard 1988). Woll et al. 2017's Alaskan width relation (w = 1.71 Q^0.471, Q in cfs) gives 0.021 / 0.040 / 0.17 m³/s at 1.5 / 2 / 4 m, close to the BC medians.

**Before and after** (NATR and ADMS on held segmentation; `habitat_thresholds_307/README.md`, link at the time):
- `cw` moves nothing: every species' `streams_habitat` digest matches main.
- Under `mad` the four species get stream habitat back: NATR BT goes from 0 to 1,487 km spawning and 0 to 2,525 km rearing off waterbodies; CH, CO and SK on ADMS are unchanged.
- Within `default`, `mad` and `cw` agree to about 5 % after connect (NATR BT spawning −4.5 %, rearing +1.5 %; GR −5.4 / −4.8 %; RB −4.7 / +3.3 %; ADMS BT +1.7 / +5.0 %, RB +0.8 / +3.6 %). That is the width equivalence holding, not a validation.
- Lake and wetland buckets shrank under `mad` at the time (NATR BT lake 521 → 304 km, wetland 1,287 → 710 km) because fresh gated them on a rear range, sizing a lake by the flow through it. fresh#240 removed the gate; link has pinned a fresh with area-only buckets since, so a rear range no longer touches the buckets ([`habitat_rearing_rules.md`](habitat_rearing_rules.md)).

**Not done.** `default`'s CH, CO, SK and ST minima are not converted (CO spawning would be 0.041 against 0.164, moving existing outputs; a separate decision). `default` sets no `discharge_fill`, so a line with no `mad_m3s` still fails every MAD test (NATR has none on its stream edges). `default_extrabreaks` and `default_rearbreaks` keep the old CSV; they are `cw` segmentation experiments.

## Calibration on fish observations

Until #480 the `default_tuned` ranges were set by one rule, fixed and committed before the first full run (`a7f919e`): spawn minimum = P05 of spawn-staged locations; rear minimum = P05 of locations at any stage; values floored to two significant figures; fewer than 30 locations leaves the cell NA. They were then scored on held-out groups ([`habitat_discharge_scoring.md`](habitat_discharge_scoring.md)), which walked BT, GR and RB rearing and BT and GR spawning to **P10** and RB spawning to P05, so the landed values are the P10 percentiles, not the P05 the rule first named. KO's candidate rests on 31 locations in one group, and the literature (AMEC 2015: Davidson Creek 0.37–0.40; a creek whose mouth MAD is 0.28) puts KO spawning lower. No source gives a fitted MAD minimum for any of the four species, and none supports a cap: use runs into the largest rivers (GR's P95 is 114 m³/s, BT's P99 80).

Coverage: 9–28 % of tested locations sit on a line with no discharge (BT 11 %, GR 28 %, KO 15 %, RB 9 %, any stage, fwapg). Under `mad` those lose stream habitat whatever the range; that is a property of the discharge layer ([`habitat_discharge_models.md`](habitat_discharge_models.md), "Filling discharge on river-polygon main stems").

## MAD on wet's discharge

### In plain language

**What we asked.** Our habitat model can decide whether a stream is big enough for bull trout by its width or by how much water flows through it. We had set the flow cut-off (0.078 m³/s) using an older flow dataset (fwapg's). A newer, more complete one (wet) is now available, so we redid the work on it.

**What we found.**
- **The new cut-off is 0.043 m³/s, about half the old one,** for both spawning and rearing.
- **It moved because the new dataset covers more of the province, not because the two disagree.** Where both have a flow value they match almost exactly. The new one adds nine Skeena groups the old one never covered, where bull trout use smaller water, and that pulls the number down.
- **At the new cut-off, flow is the better test for bull trout.** Streams the width test keeps but the flow test drops hold very few bull trout (about a fifth of the normal rate); streams only the flow test keeps hold more than the normal rate for rearing, and about 70 % of it for spawning. Switching a group from width to flow would keep about 20 % less rearing habitat, but the habitat dropped is habitat fish rarely use.
- **Nothing changed in `default`,** whose groups all use the width test. `default_tuned` has put every group on flow since #480, and not at this cut-off: bull trout rearing takes the knowledge repository's fitted 0.35 m³/s, and spawning keeps `default`'s 0.041.

**How we did it.** We took every bull trout observation location in the groups already modelled, read the flow at each, and set the cut-off where about the smallest 10 % of them fall. We checked it against seven groups held back from the setup, asking whether fish use the extra streams a looser cut-off would add. They did not, so the cut-off held.

**Limits.**
- **Coverage.** The cut-off comes from 53 groups, about a third of the groups in BC where `default` marks bull trout present (158 at the time; 167 now, 246 groups in the province). It was checked on 7 other groups, 4 in the Columbia and 3 in the Peace.
- **No Skeena check.** None of the checking groups is in the Skeena, yet most of the change came from there; we cannot say the value is right there.
- **Spawning was not tested on its own:** only 3 spawning-staged observations sit in the checking groups. Spawning uses the same cut-off as rearing, a judgement call.
- **Dolly Varden are counted as bull trout** in the Fraser, Columbia, Mackenzie (Peace) and the Skeena above Hazelton, not in the lower Skeena or on the coast ([`species_pooling.md`](species_pooling.md)). About 44 % of the locations used (1,970 of 4,504) carry a Dolly Varden record.
- **Observations show where people looked, not just where fish are;** that bias is not removed.
- **Only bull trout was redone** (#343).

### Detail

`default_tuned` reads mean annual discharge from wet's published product (`discharge.fwa_v1_segment_monthly`, `historical`, `month = 0`, `pick`; 0 m³/s read as no value) instead of fwapg's table. wet gives an annual value to 4.50 M lines against fwapg's 2.00 M (rows 4.53 M and 2.72 M; wet's 29,491 zeros and fwapg's 713 k NULLs carry none). **Nothing moves while every group is on `cw`**: on NATR one prepare under `default_tuned` re-joined from each source changed `mad_m3s` on 189,092 of 189,200 rows and no habitat flag (`discharge_wet_331/cw_unchanged_natr.csv`). Every host running the bundle needs wet's table (`data-raw/discharge_wet_load.R`, which loads the annual pick only; a full wet load on a host is replaced by it under `--force` or a differing `--expect-load`, and reloads with `wet::wet_db_load(conn, wet::wet_catalog())`).

**Why the values move: coverage, not the source.** On the BT observation locations both sources value, they agree (`source_vs_coverage.*`):

| Locations (BT, any stage) | n | P05 | P10 | P50 |
|---|---|---|---|---|
| valued by both, fwapg | 2,999 | 0.024 | 0.076 | 1.34 |
| valued by both, wet | 2,999 | 0.028 | 0.075 | 1.35 |
| valued by wet only, groups both cover | 320 | 0.091 | 0.12 | 186 |
| groups fwapg does not cover (wet) | 1,178 (the nine groups' counts below sum to 1,179; the source CSVs disagree the same way) | 0.011 | 0.019 | 0.23 |

- The 320 locations only wet values in shared groups are main stems (median width 203 m), the edge 1250 water the fill later covers; they sit far above any minimum.
- The 1,178 are in nine Skeena groups fwapg carries no discharge for (BULK 468, MORR 357, KISP 195, MSKE 69, USKE 32, KLUM 30, ZYMO 19, LSKE 8, LKEL 1). Their water is smaller and pulls the pooled percentiles down: wet's calibration P10 is 0.044 against fwapg's 0.084 (on the 47 calibration groups both cover, wet's is 0.091).
- **Spawning-staged locations are mostly Skeena:** the producer tests 58 on wet (fwapg 17), 41 of them in the Skeena (MORR and BULK hold most), P10 0.013. No held-out group is in the Skeena.
- The values are PCIC-routed in the Skeena groups as in the held-out ones, so this is not wet's water balance.

**Verdict.** BT rearing P10 → P05 is refused on wet (band km 1,772, 21 found, 241 expected, ratio 0.09; the same ladder on fwapg's percentiles gives 0.083 against #302's 0.078 at an older build). BT spawning: the held-out core holds 3 spawning-staged locations, so every step is underpowered; on any-stage records P10 → P05 is refused hard (ratio 0.02). The landed spawning value is the any-stage P10 (0.043), unscored as a spawning rung. It was first chosen as 0.012, the spawn-staged P10, before the Skeena split was measured. GR, KO and RB keep their fwapg-fitted values (#343). The method and the ladders are in [`habitat_discharge_scoring.md`](habitat_discharge_scoring.md); the `cw` against `mad` result at these values is in [`habitat_discharge_models.md`](habitat_discharge_models.md).

**Not done.** GR, KO and RB on wet (#343). A held-out group in the Skeena, which would let the spawning-staged value be scored.
