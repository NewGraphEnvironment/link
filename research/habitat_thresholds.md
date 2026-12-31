# Habitat thresholds — what `default_tuned` reads, and the evidence behind `default`'s gradient and width values

**Verified:** 2026-12-30 (the open maxima); 2026-12-21; 2026-12-06 (#583's cells); 2026-12-04 (`default_tuned` against knowledge's `data/thresholds.csv` at `v0.7.0`, md5 `fe144782`; km and use rates from one build, link `3eda2d94`, fresh 0.58.0; the 2026-09-29 percentiles carried, not re-run) · **Issues:** #717, #690, #583, #480 (backlog move 12: #346, #343, #322), #284 (gradient and width), #290 (pooling), #282 (`default_tuned`); spawned knowledge#348, knowledge#349 · **Produced by:** `data-raw/thresholds_knowledge_fill.R`; `data-raw/habitat_variants_build.R` / `_score.R` with `variants_480.csv`, `wsg_roles_480.csv` → `data-raw/logs/default_tuned_480/`; for `default`'s values, `data-raw/query_habitat_thresholds_obs.R` and `_fiss.R` → `data-raw/logs/habitat_thresholds_284/` · **Status:** `default_tuned` reads the published table; link keeps no calibration of its own

`default_tuned` takes its flow, size, gradient and near-river numbers from knowledge, which tunes them against fish observations and publishes one row per rule component. link reads the table and reports its own size-matched use rate beside it as a check (the owner, 2026-12-03). `default`'s values are link's biological defaults; the evidence for its chinook (CH) and bull trout (BT) gradient and width values is the second half of this file.

## What `default_tuned` reads

`data-raw/thresholds_knowledge_fill.R` writes `default_tuned/parameters_habitat_thresholds.csv` from `default`'s, filling only the table's `fitted` rows (#480's plan gate, decisions 1, 4 and 5): a `size` or `gradient` row sets its column; a near-river exception sets the pair, measured by discharge (`<stage>_river_measure = discharge`, the width minimum cleared); a fitted rule with no exception clears the pair. `underpowered`, `no_response`, `no_stream_rule` and `not_modelled` rows leave `default`'s value, but for three opened maxima (below). The table is read at the tag and refused when its md5 moves.

`default_tuned` puts every group on `mad` (its own `parameters_habitat_method.csv`, 246 groups, decision 2), reads wet's discharge with main stems filled, and carries its own `dimensions.csv` and `rules.yaml` so the published near-river scope applies (`both` on CH rearing, where `default` keeps `wetland_flow`; CO and ST rearing are `both` in `default` too, and a spawning pair always applies to the spawn stream rule, so BT spawning's needs no scope; decision 7). It resolves to `cut-full-top-5 acc-v11 grad-seg q-wet-fill`, `default`'s cut, access and gradient tokens, and it inherits every other input to the barrier rows from `default`, so the two share segments and access.

| Species | Stage | Cell | `default` | `default_tuned` | Table status | `holds_196` |
|---|---|---|---|---|---|---|
| BT | rear | `rear_mad_min` | 0.021 | **0.35** | fitted | FALSE |
| BT | rear | `rear_gradient_max` | 0.1349 | **0.1049** | fitted | TRUE |
| BT | rear | near-river pair | none | none (fitted rule has none) | fitted | TRUE |
| BT | spawn | `spawn_channel_width_min` | 2 | 2 | fitted (`cw`) | TRUE |
| BT | spawn | `spawn_gradient_max` | 0.0549 | 0.0549, **kept** (published 0.25) | fitted (`cw`) | FALSE |
| BT | spawn | pair: discharge ≥ 1 m³/s within 500 m | none | **added** | fitted (`cw`) | FALSE |
| CH | rear | `rear_mad_min` | 0.5 | **0.75** | fitted | FALSE |
| CH | rear | `rear_gradient_max` | 0.0549 | **0.09** | fitted | FALSE |
| CH | rear | `rear_mad_max` | 100 | **open** | none published | |
| CH | rear | pair: discharge ≥ 3 m³/s within 1,000 m | width ≥ 15 m (3 m³/s on `mad`) | **discharge only** | fitted | TRUE |
| CO | rear | `rear_mad_min` | 0.03 | **0.1** | fitted | FALSE |
| CO | rear | `rear_gradient_max` | 0.0549 | 0.0549 | fitted | TRUE |
| CO | rear | `rear_mad_max` | 40 | **open** | none published | |
| CO | rear | pair: discharge ≥ 3 m³/s within 2,000 m | none | **added** | fitted | FALSE |
| GR | rear | `rear_channel_width_min` | 1.5 | 1.5 | fitted (`cw`) | TRUE |
| GR | rear | `rear_gradient_max` | 0.0549 | 0.0549 | fitted (`cw`) | FALSE |
| ST | rear | `rear_mad_min` | 0.02 | **0.5** | fitted | FALSE |
| ST | rear | `rear_gradient_max` | 0.0849 | 0.0849 | fitted | TRUE |
| ST | rear | `rear_mad_max` | 60 | **open** | none published | |
| ST | rear | pair: discharge ≥ 1 m³/s within 250 m | none | **added** | fitted | FALSE |

`holds_196` is knowledge's test of whether the pick holds on the 196-group evaluation; FALSE does not refuse a row here. Every spawning stage but BT's is `no_response`, WCT rearing `underpowered`, RB and KO `not_modelled`: those keep `default`'s values, and their tuning is a knowledge issue drafted with #480 (taking over #343 and #322). GR rearing and BT spawning were fitted on width; under `mad` they run on `default`'s MAD floors (0.021 and 0.041 m³/s), and BT spawning's width (2 m) is not read.

**The three open maxima (#690, owner 2026-12-28).** No fish record set `default`'s upper limits, the published rules carry none, and on `mad` they left the Bulkley, and for CO and ST the lower Morice, out. `default_tuned` reads 9999 (`open_cells` in the fill script); WCT's is open in `default` itself ([`habitat_baselines.md`](habitat_baselines.md), #717). A large river is drawn bank to bank; its CH records are from the margins (knowledge's `research/chinook_stream_size.md`). Evidence: `data-raw/logs/rearing_limits_690/`.

What the values were tuned on, stated rather than corrected (decisions 3 and 6): `default`'s minimal network (`cut-min`, run `20261102_203300-60ab009d`) with wet's annual discharge as `knw_link_flow()` reads it (a segment with none takes its parent's; a 0 stays); `default_tuned` runs on the full network with main stems filled. knowledge#348 retunes on wet's discharge, #349 on the full network.

Retired with #480: link's own calibrations in `default_tuned` (BT `rear_gradient_max` 0.1349, scored in #284; the BT, GR, RB and KO MAD minima of #302 and #331) and the per-threshold ladders that set them ([`habitat_scoring.md`](habitat_scoring.md), [`habitat_discharge_scoring.md`](habitat_discharge_scoring.md) keep the method and the record).

## What it changes, and where each change comes from

Built before #583 (GR 0.0349 and 4 m, CH 0.28 in `default`), #690 (CH, CO and ST rearing stopped at the maxima) and #697 (BT rearing at 0.1049 in `default`). Built on one segmentation (`default`'s base over the closure of the nine BT groups of #331, PARS, BULK and MORR; `default_tuned` and `default_mad`, which is `default` with every group on `mad` on wet with fill, classified as bundle variants on it), rearing and spawning km in the two groups that between them hold BT, GR, CH, CO and ST (`km_pars_bulk.csv`):

| Group | Species | Spawn `default` | Spawn `default_mad` | Spawn `default_tuned` | Rear `default` | Rear `default_mad` | Rear `default_tuned` |
|---|---|---|---|---|---|---|---|
| BULK | BT | 1,854 | 1,725 | 1,943 | 3,111 | 2,959 | 1,445 |
| BULK | CH | 1,266 | 984 | 984 | 2,101 | 1,138 | 1,209 |
| BULK | CO | 1,816 | 1,276 | 1,276 | 2,451 | 1,871 | 1,786 |
| BULK | ST | 1,298 | 1,013 | 1,013 | 2,634 | 2,267 | 1,324 |
| BULK | RB | 1,930 | 1,790 | 1,790 | 3,276 | 3,098 | 3,098 |
| BULK | PK | 1,864 | 1,065 | 1,065 | | | |
| PARS | BT | 1,683 | 1,794 | 2,031 | 2,663 | 3,030 | 1,530 |
| PARS | GR | 1,030 | 1,017 | 1,017 | 1,482 | 1,588 | 1,828 |
| PARS | RB | 1,570 | 1,683 | 1,683 | 2,546 | 2,862 | 2,862 |

The switch to `mad` moves every species; the filled rows move only their own. Every species and stage the table leaves to `default` (CM, PK, RB, SK; CH, CO, GR and ST spawning) holds the same km, to the hundredth, in `default_mad` and `default_tuned`, and each remaining difference sits in a filled cell. Traced segment by segment in PARS (`trace_pars.csv`): 226.6 of the 245.0 km GR rearing gains lie in the new gradient band (0.0349, 0.0549], and 1,502.3 of the 1,503.6 km BT rearing losses on segments whose discharge lies in [0.021, 0.35); the rest is rearing clusters joining or splitting.

## link's use rate beside the table's picks

The check the owner kept: the size-matched use rate of the habitat `default_tuned` drops or adds against `default` (observations per km in the band against the core both keep, within stream-order classes; `model_verdict.csv`, the rule in [`habitat_discharge_models.md`](habitat_discharge_models.md), "`cw` against `mad`"). Only BT has held-out groups (#331's seven); CH and ST are read on BULK and MORR, CO on MORR and GR on PARS, in-sample, so they decide nothing. `default` is read before #697. The bands mix the switch to `mad` with the filled rows; `default_mad`'s own bands are beside them in the file.

| Species, stage | Band | km | Found | Expected | Size-adjusted ratio | Reading |
|---|---|---|---|---|---|---|
| BT rear (held out) | dropped | 6,823 | 197 | 581 | 0.34 | little used: agrees with the 0.35 floor |
| BT rear (held out) | added | 94 | 9 | 6 | 1.57 | underpowered |
| BT spawn (held out) | dropped | 1,405 | 11 | 99 | 0.11 | little used |
| BT spawn (held out) | added | 953 | 20 | 60 | 0.33 | little used: the published pair adds water fish use little |
| CH rear (in sample) | dropped | 1,568 | 39 | 78 | 0.50 | on the line |
| CH rear (in sample) | added | 388 | 1 | 19 | 0.05 | little used |
| CO rear (in sample) | dropped | 400 | 14 | 19 | 0.72 | used |
| ST rear (in sample) | dropped | 2,195 | 85 | 139 | 0.61 | used: against the 0.5 floor |
| ST rear (in sample) | added | 240 | 2 | 15 | 0.13 | little used |
| GR rear (in sample, PARS) | added | 367 | 0 | 48 | 0.00 | unused: against the gradient loosening |

On the held-out BT groups `default_tuned` keeps 6,315 km of rearing against `default`'s 13,044, and 77.8 % of BT locations sit on rearing against 88.7 % (`totals.csv`). Where link's rate disagrees (BT spawning's pair, ST's floor, GR's gradient), the disagreement goes to knowledge with the retuning issues; link moves no value. `default` took GR's gradient anyway ([`habitat_baselines.md`](habitat_baselines.md)).

## The evidence behind `default`'s gradient and width values

Measured 2026-09 for #284, before `default_tuned` read knowledge's table; `default` holds these values.

| Species | Threshold | `default` | Confidence |
|---|---|---|---|
| CH | `spawn_gradient_max` | 0.0449 | medium |
| CH | `rear_gradient_max` | 0.0549 | medium |
| CH | `spawn_channel_width_min` | 4 | medium |
| CH | `rear_channel_width_min` | 1.5 | medium |
| CH | `spawn_gradient_min` | 0 | high |
| BT | `spawn_gradient_max` | 0.0549 | medium |
| BT | `rear_gradient_max` | 0.1349 | medium (0.1049 until #697; [`habitat_baselines.md`](habitat_baselines.md)) |
| BT | `spawn_channel_width_min` | 2 | medium |
| BT | `rear_channel_width_min` | 1.5 | medium |
| BT | `spawn_gradient_min` | 0 | medium |
| BT | `cluster_bridge_gradient` | 0.05 | medium |

### Method

The rule was fixed before any distribution was looked at, and applied mechanically (`candidates.csv`).

- **Use**: CH and BT observations from `bcfishobs.observations`, with `observation_exclusions` (`data_error | release_exclude`) and `Releases Database` records removed. The rest are restricted to the 55 groups persisted in `fresh_default` at the time where `wsg_species_presence` marks the species, match types A/B, one per species × `blue_line_key` × metre. That leaves CH 1,745 locations and BT 2,560, plus 1,970 DV pooled with BT where `species_pooling.csv` pools them (4,275 BT+DV locations once shared locations are counted once). The quantiles, selection ratios and floor test use the ones on accessible segments; for gradient that means accessible *and* on a stream edge or river polygon (CH 226 spawning-staged and 497 rearing-staged; BT+DV 3,988, BT alone 2,443). The bridge share and the `user_habitat_classification` overlap use all of them. `obs_ledger.csv` has every step.
- **The segment the model tests.** The pipeline breaks streams at every retained observation, so 99 % of points sit within 1 m of a break; the segment *starting* at the point (the upstream one) is used. A 100 m FWA window gradient from geometry Z checks it independently. The two agree for CH spawning (P95 0.044 vs 0.042) but not everywhere: **CH rearing is 0.060 vs 0.062, and the window value would snap to 0.0649 and flip that verdict to "change"**; pooled BT+DV is 0.131 vs 0.145, which snaps to 0.1449, one step above the candidate. The segment gradient is used because it is what the model tests; the window values are why scoring keeps the higher values in play.
- **Availability**: accessible length in the same groups, stream edges outside waterbodies (plus river polygons for gradient). The **selection ratio** is the share of observations in a bin divided by the share of accessible length in it.
- **Rule.** Gradient max = P95, snapped to the `x.xx49` grid, kept when within 0.5 percentage points of the current value. Width min = P5 of width on stream edges outside any waterbody (the only place the width test applies with a value to test), kept when within 0.5 m. A `spawn_gradient_min` floor needs under 5 % of spawning use below it *and* a selection ratio under 0.5 there. The bridge is raised if more than 10 % of BT observations are lost to clustering. Confidence: high = n ≥ 100 and the literature agrees; medium = n ≥ 30 or the literature alone; low otherwise. Only medium or better moves a value. The FISS sites and the literature can **veto** a candidate; they cannot create one.
- **Four changes after the rule first ran** (#284's archive, `planning/archive/2026-09-issue-284-*`): accessible segments only (decided after the numbers were seen; it moved three verdicts toward keeping), an inverted selection-ratio clause removed, and BT and DV pooled, then only where [`species_pooling.md`](species_pooling.md) says.

### Chinook (CH)

**Spawning gradient — keep 0.0449.** The P95 of 226 spawning observations is 0.044, which the rule rounds to the current value. Selection falls below 1 at 2–3 %, sits at about 0.4–0.5 from 3 to 5 %, and **no spawning observation** lies in (0.05, 0.055], across 2,140 km available. The literature would go tighter, not looser:

- Cooney & Holzer (2006, App. C, C-7/C-8) exclude reaches above 5 % for yearling (stream-type) CH, most of the interior populations here. About a third of the CH locations are in the lower Fraser and coastal Skeena, where ocean-type runs occur and Busch applies.
- Busch et al. (2011/2013) score 4–7 % at 0.05.
- Rebellato et al. (2024, Table 1), the documented origin of the bcfishpass values, uses 0–3 %.

The observations say 3–4.5 % still carries real spawning (14 observations), so the value stays. Confidence is medium, not high: the rule's "high" needs the literature to agree, and here it points lower.

**Spawning gradient floor — keep 0.** The flattest bin (≤ 0.25 %) is the most selected (ratio **2.8**; 41 % of spawning observations sit there), and no source starts spawning habitat above 0 %. This confirms the reverted 0.0025 floor in [`default_vs_bcfishpass.md`](default_vs_bcfishpass.md) ("Follow-up: spawn gradient minimum design").

**Spawning width — keep 4 m.** Most spawning observations sit on river polygons, where the width test does not apply. The 67 on stream edges outside any waterbody, with a width, give a P5 of 6.6 m and no observations at 4–6 m across 3,368 km available. The literature vetoes 6.6: Cooney & Holzer's 95th-percentile-low of redd reaches is 3.6 m wetted (bankfull under 3.7 m = none); Busch treats ≤ 4 m bankfull as unsuitable; Woll et al. (2017, Table 16) rate "channel size < 4 m" not suitable, the likely origin of the 4.

**Rearing gradient — keep 0.0549 (medium).** The P95 of 497 rearing-staged observations is 0.060, which the rule rounds to the current value. Use thins above 2 % but persists to about 10 % (ratio 0.1–0.5 from 5 to 10 %). The literature is mixed, and a scoring run is the place to test a higher value:

- For a higher value: Beamer et al. (2013) found no non-natal juveniles above 6.5 %; Woll (2017, Table 17) rates 3–7 % as low suitability and above 7 % as none; Agrawal et al. (2005, via Sheer 2009) give 8 % as the maximum, with very low value above 3.5 %.
- Against: Cooney & Holzer's above-5 % exclusion is expert opinion.
- The current 5 % has no source: Rebellato attributes it to Woll and to Porter et al. (2008), and neither states it.

**Rearing width — keep 1.5 m.** P5 1.7 m. The 1.5 m has no literature origin; bcfishpass describes it as a small-stream filter.

### Bull trout (BT)

bcfishobs gives BT **no life stage or activity at all**. BT and DV records are pooled (Method changes above), as the pipeline already pools them for access. Presence marked DV in 140 of 158 BT groups at the time (2026-09; the table has since been resynced, [`species_pooling.md`](species_pooling.md)), and the DV records are mostly Skeena and interior; the DV spawning records are mostly in MORR, ZYMO and BULK. The only staged char evidence comes from the DV records: in the committed evidence sets (`data-raw/logs/habitat_thresholds_284/`) 59 spawning and 587 rearing records; the 2026-09 first pass, over every Skeena group before the Hazelton split, counted 82 and 1,042 accessible and 76 and 991 gradient-tested, and the spawning-gradient figures below are from that first pass.

**Rearing gradient — 0.1349, as the observations argued (#697, the owner).** `default_tuned` carried 0.1349 from #284 until #480; knowledge's table fits 0.1049 (`holds_196` TRUE), so it reads 0.1049.

| Evidence | n | P95 | Rule |
|---|---|---|---|
| BT+DV pooled (primary) | 3,988 | 0.131 | 0.1349 |
| BT records only (comparison) | 2,443 | 0.125 | 0.1249 |
| DV rearing-staged | 587 | 0.154 | — |

- Pooled selection is about 0.7 from 5 to 12 %, dropping to 0.41 at 12–15 % and 0.24 at 15–20 %. DV rearing records are selected (ratio ≥ 1) from 6 % to 12 % (1.43 at 10.5–12 %) and drop to 0.72 at 12–15 %.
- The literature reads both ways ([`habitat_baselines.md`](habitat_baselines.md)); for it, Isaak et al. (2015) trim natal habitat at 15 % (under 1 % of occurrences above it), with a maximum habitat slope of 14.7 %; Porter et al. (2008) found BT CPUE highest in the steeper Thompson streams.
- FISS presence sites (n 15) have a P95 of 0.106: fewer, but they do not contradict it.

All-stage use includes adults, so this infers rearing from occurrence.

**Spawning gradient — keep 0.0549 (medium).** In the first pass the 76 gradient-tested DV spawning records give a P95 of 0.196, and the rule says 0.1949. Most are low-gradient: 46 (61 %) sit at or below 5 %, and the median is 0.031. The P95 is set by a thin tail: 17 at 5–10 %, 7 at 10–15 %, and **6 above 15 %**, which is what points at site ends on averaged segments can produce (Biases, below), not evidence of spawning on 20 % slopes. The literature vetoes it: redd sites are under 1 % (McPhail & Murray, via Ford et al. 1995) and spawning reaches are "relatively low gradient" (McPhail & Baxter 1996). No source gives a numeric reach-scale maximum.

**Spawning width — keep 2 m (medium).** DV spawning P5 is 1.12 m (n 40), and the rule says 1.1. The literature vetoes it: the source for 2 m in spawners, Hagen et al. (2015, §4.1.2, Parsnip and Pack), gives it as **wetted** width, the limit of use by migratory spawners. Wetted runs narrower than the channel width the model tests, so 2 m of channel width is, if anything, generous. Resident BT spawn in smaller streams (McPhail & Baxter 1996), but no source gives a number, so this stays open for scoring.

**Rearing width — keep 1.5 m (medium).** Pooled P5 is 1.47 m (BT alone 1.91 m) and pooled selection is ≥ 1 from 3 m; FISS presence sites have a P5 of 1.9 m with none below 1.5; juvenile occurrence is "very unlikely" below 2 m wetted width (Dunham & Rieman 1999, as cited in Dunham & Chandler 2001, pp. 3 and 26). The pooled P5 sits on the current value and nothing argues for a lower one.

**`spawn_gradient_min` — keep 0.** DV spawning selection is 2.04 in the flattest bin (`selection.csv`).

**`cluster_bridge_gradient` — keep 0.05.** Only 1.5 % of pooled BT+DV observations (62 of 4,275; BT alone 1.2 %, 31 of 2,560) sit on accessible segments that pass the rearing predicate yet end up `rearing = FALSE` (`bridge_bt.csv`). From fresh's `.frs_cluster_both()`: a rearing cluster is kept if spawning lies anywhere **upstream** of it, with no gradient test; failing that, if a downstream trace reaches spawning within 10 km through reaches under the bridge gradient. So the 5 % matters only for rearing **above** spawning. The bridge rule has no source.

### FISS site evidence

The `knowledge` repo's parse of provincial FISS data submissions covers COTR, LNTH, PINE, UNTH and UPCE: 9,679 sites, 362 with measured width. Only aggregates are committed here.

- **Modelled width error.** At 18 sites with a crew measurement and a MODELLED segment width, modelled width is a median 0.97 × measured, with a p10–p90 of 0.69–1.56 (about −30 % / +55 %); any width cutoff is resolved no better than that. The 81 FIELD_MEASURMENT segments match at 1.00 because fwapg built them from these same sites, so they are not independent.
- **Presence vs absence.** BT presence sites (n 16 for width, 15 for gradient) sit on wider, flatter water (median 5.5 m, 2.5 %) than sampled-without-BT sites (1.46 m, 8 %). No CH was caught at a site with measured width.

### Biases, stated rather than corrected

- Observation points often sit at the downstream end of a sampling site, and the pipeline breaks segments at them.
- Sampling clusters near road access and avoids big rivers and steep reaches, the likely reason BT use on NULL-width (order-1) segments is 0.12 of availability (pooled BT+DV; 0.08 for BT records alone).
- Segment gradient is an average: a reach can hold a short steep pitch above its mean, or a flat one below.
- **Access does not truncate the observed gradients.** Observations lift barriers, so 98 % of CH and 99 % of BT observation segments are accessible.
- `user_habitat_classification` holds 636 of the CH locations inside known spawning reaches and was itself built partly from observations, so it cannot confirm them.
- Coverage was `fresh_default`'s 55 groups. Most are interior, but the lower Fraser (LFRA, HARR, CHWK) and the lower and coastal Skeena (LSKE, KLUM, LKEL, ZYMO) carry 565 of the 1,745 CH locations. Harrison and Chilliwack fall runs are ocean-type, so the observations mix life histories the literature treats separately, and nothing here splits them. Vancouver Island and the central coast are not covered.
- River-polygon segments with NULL width fail the rule's `channel_width [0, 9999]` (a `BETWEEN`), so they drop out of spawning and rearing. 55 retained observations sit on them, 31 of those in TABR, UPCE and LPCE.

## Moved topics

The threshold work was one file until 2026-11; each old heading is findable by its text, less any issue number, in the file named.

| Old heading | Now in |
|---|---|
| Step 5 — scoring | [`habitat_scoring.md`](habitat_scoring.md) |
| Scoring design (fixed 2026-09-29, and 2026-10-02) | [`habitat_scoring.md`](habitat_scoring.md) |
| MAD (discharge) ranges for BT, GR, KO and RB | [`habitat_discharge.md`](habitat_discharge.md) (values), [`habitat_discharge_scoring.md`](habitat_discharge_scoring.md) (candidates, method, literature, results) |
| `default`'s MAD ranges, converted from its width minima | [`habitat_discharge.md`](habitat_discharge.md) |
| MAD on wet's discharge | [`habitat_discharge.md`](habitat_discharge.md) (summary and verdict), [`habitat_discharge_models.md`](habitat_discharge_models.md) (Build B) |
| `cw` against `mad` | [`habitat_discharge_models.md`](habitat_discharge_models.md) |
| Filling discharge on river-polygon main stems | [`habitat_discharge_models.md`](habitat_discharge_models.md) |
| The wetland floor on `rearing` | [`habitat_rearing_rules.md`](habitat_rearing_rules.md) |
| Through-wetland lines and the near-river test | [`habitat_rearing_rules.md`](habitat_rearing_rules.md) |
| Order-1 streams off large rivers on a measured width | [`habitat_rearing_rules.md`](habitat_rearing_rules.md) |
| Lake and wetland rearing connected to spawning | [`habitat_rearing_km.md`](habitat_rearing_km.md) |
| Lake connection lines | [`habitat_rearing_km.md`](habitat_rearing_km.md) |
| One meaning of `rearing_km` | [`habitat_rearing_km.md`](habitat_rearing_km.md) |
| `default`'s grayling and chinook values from knowledge's register | [`habitat_baselines.md`](habitat_baselines.md) |
