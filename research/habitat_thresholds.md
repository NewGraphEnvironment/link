# Habitat thresholds — gradient and channel width for Chinook and bull trout

**Verified:** 2026-11-29 (values in force read from `inst/extdata/configs/default/` and `default_tuned/`; the 2026-09-29 observation percentiles carried as measured, not re-run) · **Issues:** #284 (gradient and width), #290 (the pooling tracker), #282 (`default_tuned`), #283 (the validator, [`habitat_validation.md`](habitat_validation.md)); spawned knowledge#28 (habitat weights) · **Produced by:** `data-raw/query_habitat_thresholds_obs.R` and `data-raw/query_habitat_thresholds_fiss.R` → `data-raw/logs/habitat_thresholds_284/` (`candidates.csv`, `obs_ledger.csv`, `bridge_bt.csv`); literature reviews archived with #284's PWF (`literature.md`) · **Status:** BT `rear_gradient_max` 0.1349 scored and held (see [`habitat_scoring.md`](habitat_scoring.md)); every other CH and BT value examined and kept

This file holds the evidence for the gradient and channel-width thresholds of Chinook (CH) and bull trout (BT). The rest of the threshold work is split by topic; the "Moved topics" table says where each part went.

## Verdict

Values in force, read from `parameters_habitat_thresholds.csv` and `parameters_fresh.csv` in the `default` bundle and in `default_tuned`, which `extends: default` and replaces only the thresholds file.

| Species | Threshold | `default` | `default_tuned` | Confidence |
|---|---|---|---|---|
| CH | `spawn_gradient_max` | 0.0449 | 0.0449, kept | medium |
| CH | `rear_gradient_max` | 0.0549 | 0.0549, kept | medium |
| CH | `spawn_channel_width_min` | 4 | 4, kept | medium |
| CH | `rear_channel_width_min` | 1.5 | 1.5, kept | medium |
| CH | `spawn_gradient_min` | 0 | 0, kept | high |
| BT | `spawn_gradient_max` | 0.0549 | 0.0549, kept | medium |
| BT | `rear_gradient_max` | 0.1049 | **0.1349**, scored on held-out groups | high |
| BT | `spawn_channel_width_min` | 2 | 2, kept | medium |
| BT | `rear_channel_width_min` | 1.5 | 1.5, kept | medium |
| BT | `spawn_gradient_min` | 0 | 0, kept | medium |
| BT | `cluster_bridge_gradient` | 0.05 | 0.05, kept | medium |

One gradient or width value moves: BT rearing gradient loosens. Every other threshold the observations argued against was vetoed by the literature. `spawn_gradient_min` and `cluster_bridge_gradient` live in `parameters_fresh.csv`; both are kept, so `default_tuned` still inherits that file from `default`. `default_tuned` also carries discharge minima ([`habitat_discharge.md`](habitat_discharge.md)).

"Scored" means run against the observation validation. Step 5 scored the one moved value and it held. The CH rows could not be scored with the data available ([`habitat_scoring.md`](habitat_scoring.md), "Why BT only"); the other BT rows were not tested.

## Method

The rule was fixed before any distribution was looked at, and applied mechanically (`candidates.csv`). Four changes were made to it afterwards, listed at the end of this section with what they moved.

- **Use**: CH and BT observations from `bcfishobs.observations`, with `observation_exclusions` (`data_error | release_exclude`) and `Releases Database` records removed. The rest are restricted to the 55 groups persisted in `fresh_default` at the time where `wsg_species_presence` marks the species, match types A/B, one per species × `blue_line_key` × metre. That leaves CH 1,745 locations and BT 2,560, plus 1,970 DV pooled with BT where `species_pooling.csv` pools them (4,275 BT+DV locations once shared locations are counted once). The quantiles, selection ratios and floor test use the ones on accessible segments; for gradient that means accessible *and* on a stream edge or river polygon (CH 226 spawning-staged and 497 rearing-staged; BT+DV 3,988, BT alone 2,443). The bridge share and the `user_habitat_classification` overlap use all of them. `obs_ledger.csv` has every step.
- **The segment the model tests.** The pipeline breaks streams at every retained observation, so 99 % of points sit within 1 m of a break; the segment *starting* at the point (the upstream one) is used. A 100 m FWA window gradient from geometry Z checks it independently. The two agree for CH spawning (P95 0.044 vs 0.042) but not everywhere: **CH rearing is 0.060 vs 0.062, and the window value would snap to 0.0649 and flip that verdict to "change"**; pooled BT+DV is 0.131 vs 0.145, which snaps to 0.1449, one step above the candidate. The segment gradient is used because it is what the model tests; the window values are why scoring keeps the higher values in play.
- **Availability**: accessible length in the same groups, stream edges outside waterbodies (plus river polygons for gradient). The **selection ratio** is the share of observations in a bin divided by the share of accessible length in it.
- **Rule.** Gradient max = P95, snapped to the `x.xx49` grid, kept when within 0.5 percentage points of the current value. Width min = P5 of width on stream edges outside any waterbody (the only place the width test applies with a value to test), kept when within 0.5 m. A `spawn_gradient_min` floor needs under 5 % of spawning use below it *and* a selection ratio under 0.5 there. The bridge is raised if more than 10 % of BT observations are lost to clustering. Confidence: high = n ≥ 100 and the literature agrees; medium = n ≥ 30 or the literature alone; low otherwise. Only medium or better moves a value. The FISS sites and the literature can **veto** a candidate; they cannot create one.
- **Change 1, after the rule had run: use restricted to accessible segments.** The rule did not say which observations the P95 and P5 come from; the first run took all of them while the selection ratios used accessible segments only. Review caught the mismatch and all statistics were made accessible-only, because use on a segment the model already blocks cannot inform a habitat cutoff. **This was decided after the numbers had been seen, and it moved three verdicts**: CH spawning gradient P95 0.052 → 0.044 (rule 0.0549 change → keep); CH rearing gradient 0.063 → 0.060 (0.0649 → keep); BT rearing gradient on BT records alone 0.131 → 0.125 (0.1349 → 0.1249), and on the pooled set adopted later 0.140 → 0.135 (**0.1449 → 0.1349**). The pre-change values are what scoring tests beside the kept ones.
- **Change 2: one clause is inverted, and is removed.** "Keep when the selection ratio just above the cutoff is ≥ 1" has it backwards: fish selecting habitat the cutoff excludes argues for loosening. `candidates.csv` still reports the ratio. The clause only ever fired for BT spawning gradient, which the literature vetoes either way.
- **Change 3: BT and DV pooled.** Inland, DV records are bull trout under the old or a mistaken name; on the coast either species occurs and their habitat biology is close enough not to separate here. BT+DV is the primary BT evidence and DV is no longer capped at low confidence; BT records alone stay beside it (`evidence_role = "comparison: BT records only"`, `bridge_bt.csv` `set = BT_any`). Pooling moved one value: BT rearing gradient 0.1249 → 0.1349.
- **Change 4: DV is pooled with BT only where `species_pooling.csv` says so, and the Skeena is split at Hazelton** ([`species_pooling.md`](species_pooling.md)). 852 DV records in LSKE, KLUM, LKEL and ZYMO drop out. BT rearing gradient P95 0.1348 → 0.1309 (n 4,764 → 3,988); the rule still gives **0.1349**, clearing the 0.13 line that would drop it to 0.1249 by 0.0009. BT spawning width P5 1.16 → 1.12 m (rule 1.2 → 1.1 m), vetoed either way. No verdict moved.

## Chinook (CH)

**Spawning gradient — keep 0.0449.** The P95 of 226 spawning observations is 0.044, which the rule rounds to the current value. Selection falls below 1 at 2–3 %, sits at about 0.4–0.5 from 3 to 5 %, and **no spawning observation** lies in (0.05, 0.055], across 2,140 km available. The literature would go tighter, not looser:

- Cooney & Holzer (2006, App. C, C-7/C-8) exclude reaches above 5 % for yearling (stream-type) CH, most of the interior populations here. About a third of the CH locations are in the lower Fraser and coastal Skeena, where ocean-type runs occur and Busch applies.
- Busch et al. (2011/2013) score 4–7 % at 0.05.
- Rebellato et al. (2024, Table 1), the documented origin of the bcfishpass values, uses 0–3 %.

The observations say 3–4.5 % still carries real spawning (14 observations), so the value stays. Confidence is medium, not high: the rule's "high" needs the literature to agree, and here it points lower.

**Spawning gradient floor — keep 0.** The flattest bin (≤ 0.25 %) is the most selected (ratio **2.8**; 41 % of spawning observations sit there), and no source starts spawning habitat above 0 %. This confirms the reverted 0.0025 floor in [`default_vs_bcfishpass.md`](default_vs_bcfishpass.md) ("Follow-up: spawn gradient minimum design").

**Spawning width — keep 4 m.** Most spawning observations sit on river polygons, where the width test does not apply. The 67 on stream edges outside any waterbody, with a width, give a P5 of 6.6 m and no observations at 4–6 m across 3,368 km available. The literature vetoes 6.6: Cooney & Holzer's 95th-percentile-low of redd reaches is 3.6 m wetted (bankfull under 3.7 m = none); Busch treats ≤ 4 m bankfull as unsuitable; Woll et al. (2017, Table 16) rate "channel size < 4 m" not suitable, the likely origin of the 4. Modelled width is also only good to about −30 % / +55 % (FISS site evidence, below), as wide as the gap between 4 and 6.6.

**Rearing gradient — keep 0.0549 (medium).** The P95 of 497 rearing-staged observations is 0.060, which the rule rounds to the current value. Use thins above 2 % but persists to about 10 % (ratio 0.1–0.5 from 5 to 10 %). The literature is mixed, and a scoring run is the place to test a higher value:

- For a higher value: Beamer et al. (2013) found no non-natal juveniles above 6.5 %; Woll (2017, Table 17) rates 3–7 % as low suitability and above 7 % as none; Agrawal et al. (2005, via Sheer 2009) give 8 % as the maximum, with very low value above 3.5 %.
- Against: Cooney & Holzer's above-5 % exclusion is expert opinion.
- The current 5 % has no source: Rebellato attributes it to Woll and to Porter et al. (2008), and neither states it.

**Rearing width — keep 1.5 m.** P5 1.7 m. The 1.5 m has no literature origin; bcfishpass describes it as a small-stream filter.

## Bull trout (BT)

bcfishobs gives BT **no life stage or activity at all**. BT and DV records are pooled (Method, Change 3), as the pipeline already pools them for access. Presence marked DV in 140 of 158 BT groups at the time (2026-09; the table has since been resynced, [`species_pooling.md`](species_pooling.md)), and the DV records are mostly Skeena and interior; the DV spawning records are mostly in MORR, ZYMO and BULK. The only staged char evidence comes from the DV records: in the committed evidence sets (`data-raw/logs/habitat_thresholds_284/`) 59 spawning and 587 rearing records; the 2026-09 first pass, over every Skeena group before the Hazelton split, counted 82 and 1,042 accessible and 76 and 991 gradient-tested, and the spawning-gradient figures below are from that first pass.

**Rearing gradient — 0.1049 → 0.1349 (high).**

| Evidence | n | P95 | Rule |
|---|---|---|---|
| BT+DV pooled (primary) | 3,988 | 0.131 | 0.1349 |
| BT records only (comparison) | 2,443 | 0.125 | 0.1249 |
| DV rearing-staged | 587 | 0.154 | — |

- Pooled selection is about 0.7 from 5 to 12 %, dropping to 0.41 at 12–15 % and 0.24 at 15–20 %. DV rearing records are selected (ratio ≥ 1) from 6 % to 12 % (1.43 at 10.5–12 %) and drop to 0.72 at 12–15 %.
- The literature agrees: Isaak et al. (2015) trim natal habitat at 15 % (under 1 % of occurrences above it), with a maximum habitat slope of 14.7 %; Porter et al. (2008) found BT CPUE highest in the steeper Thompson streams.
- FISS presence sites (n 15) have a P95 of 0.106: fewer, but they do not contradict it. The current 0.1049 has no source.

Caveat: all-stage use includes adults, so this is rearing inferred from occurrence.

**Spawning gradient — keep 0.0549 (medium).** In the first pass the 76 gradient-tested DV spawning records give a P95 of 0.196, and the rule says 0.1949. Most are low-gradient: 46 (61 %) sit at or below 5 %, and the median is 0.031. The P95 is set by a thin tail: 17 at 5–10 %, 7 at 10–15 %, and **6 above 15 %**, which is what points at site ends on averaged segments can produce (Biases, below), not evidence of spawning on 20 % slopes. The literature vetoes it: redd sites are under 1 % (McPhail & Murray, via Ford et al. 1995) and spawning reaches are "relatively low gradient" (McPhail & Baxter 1996). No source gives a numeric reach-scale maximum.

**Spawning width — keep 2 m (medium).** DV spawning P5 is 1.12 m (n 40), and the rule says 1.1. The literature vetoes it: the source for 2 m in spawners, Hagen et al. (2015, §4.1.2, Parsnip and Pack), gives it as **wetted** width, the limit of use by migratory spawners. Wetted runs narrower than the channel width the model tests, so 2 m of channel width is, if anything, generous. Resident BT spawn in smaller streams (McPhail & Baxter 1996), but no source gives a number, so this stays open for scoring.

**Rearing width — keep 1.5 m (medium).** Pooled P5 is 1.47 m (BT alone 1.91 m) and pooled selection is ≥ 1 from 3 m; FISS presence sites have a P5 of 1.9 m with none below 1.5; juvenile occurrence is "very unlikely" below 2 m wetted width (Dunham & Rieman 1999, as cited in Dunham & Chandler 2001, pp. 3 and 26). The pooled P5 sits on the current value and nothing argues for a lower one.

**`spawn_gradient_min` — keep 0.** DV spawning selection is 2.04 in the flattest bin (`selection.csv`).

**`cluster_bridge_gradient` — keep 0.05.** Only 1.5 % of pooled BT+DV observations (62 of 4,275; BT alone 1.2 %, 31 of 2,560) sit on accessible segments that pass the rearing predicate yet end up `rearing = FALSE` (`bridge_bt.csv`). From fresh's `.frs_cluster_both()`: a rearing cluster is kept if spawning lies anywhere **upstream** of it, with no gradient test; failing that, if a downstream trace reaches spawning within 10 km through reaches under the bridge gradient. So the 5 % matters only for rearing **above** spawning. Newly admitted 10.5–13.5 % rearing is kept when spawning lies above it, and otherwise only when it can reach spawning below through gentler water. The literature gives the bridge rule no origin.

## FISS site evidence

The `knowledge` repo's parse of provincial FISS data submissions covers COTR, LNTH, PINE, UNTH and UPCE: 9,679 sites, 362 with measured width. Only aggregates are committed here.

- **Modelled width error.** At 18 sites with a crew measurement and a MODELLED segment width, modelled width is a median 0.97 × measured, with a p10–p90 of 0.69–1.56 (about −30 % / +55 %); any width cutoff is resolved no better than that. The 81 FIELD_MEASURMENT segments match at 1.00 because fwapg built them from these same sites, so they are not independent.
- **Presence vs absence.** BT presence sites (n 16 for width, 15 for gradient) sit on wider, flatter water (median 5.5 m, 2.5 %) than sampled-without-BT sites (1.46 m, 8 %). No CH was caught at a site with measured width.
- **Units upstream.** `average_gradient_percent` holds proportions; reported to `knowledge`, not corrected here.

## Biases, stated rather than corrected

- Observation points often sit at the downstream end of a sampling site, and the pipeline breaks segments at them.
- Sampling clusters near road access and avoids big rivers and steep reaches, the likely reason BT use on NULL-width (order-1) segments is 0.12 of availability (pooled BT+DV; 0.08 for BT records alone).
- Segment gradient is an average: a reach can hold a short steep pitch above its mean, or a flat one below.
- **Access does not truncate the observed gradients.** Observations lift barriers, so 98 % of CH and 99 % of BT observation segments are accessible.
- `user_habitat_classification` holds 636 of the CH locations inside known spawning reaches and was itself built partly from observations, so it cannot confirm them.
- Coverage was `fresh_default`'s 55 groups. Most are interior, but the lower Fraser (LFRA, HARR, CHWK) and the lower and coastal Skeena (LSKE, KLUM, LKEL, ZYMO) carry 565 of the 1,745 CH locations. Harrison and Chilliwack fall runs are ocean-type, so the observations mix life histories the literature treats separately, and nothing here splits them. Vancouver Island and the central coast are not covered.
- River-polygon segments with NULL width fail the rule's `channel_width [0, 9999]` (a `BETWEEN`), so they drop out of spawning and rearing. 55 retained observations sit on them, 31 of those in TABR, UPCE and LPCE. That is model behaviour, not a threshold.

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
