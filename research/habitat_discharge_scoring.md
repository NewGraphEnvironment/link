# Scoring the discharge minima: candidates, literature, sites and ladders

**Verified:** 2026-11-29 (the held-out band tables checked against the committed `verdict.csv` of `habitat_score_302` and `habitat_score_331`; the rule against `data-raw/habitat_variants_score.R` and `data-raw/habitat_score/README.md`; the calibration, FISS and literature numbers carried as measured and cited; nothing re-run) · **Issues:** #302 (the minima), #331 (wet's discharge, Build A), #299 (the validator on `mad`), #290 (pooling), #284 (the harness) · **Produced by:** `data-raw/query_habitat_thresholds_mad.R`, `data-raw/query_habitat_thresholds_fiss.R` → `data-raw/logs/habitat_thresholds_302/` (`candidates`, `width_mad_equivalent.txt`, `fiss_presence.csv`, `fiss_share_below_candidate.csv`); `data-raw/habitat_variants_build.R` / `_score.R` with `variants_302.csv`, `wsg_roles_302.csv` → `data-raw/logs/habitat_score_302/`; Build A with `variants_331.csv` → `data-raw/logs/habitat_score_331/` (link `5c57db98`, 199.5 min) · **Status:** retired with #480 (`default_tuned` reads knowledge's published table; the ladder inputs `variants_302.csv`, `wsg_roles_302.csv` and `variants_331.csv` are in git history before #480); this file is the record of link's own calibration

The design rule (ladders, core, held-out groups, the `expected` floor) is in [`habitat_scoring.md`](habitat_scoring.md), "Scoring design, fixed 2026-10-02 before any run". This file holds what went in and what came out.

## Candidates (before scoring)

Rule values from the observations, at the P05 of the rule fixed before the first full run. Values are m³/s, every maximum is open (9999). The `cw` equivalent is the median `mad_m3s` on `fresh_default` stream segments whose modelled width sits within 0.1 m of the species' width minimum (`width_mad_equivalent.txt`); it says how the candidate compares with what `cw` admits and is not evidence.

| Species | Threshold | Rule value | Evidence | n | `cw` equivalent |
|---|---|---|---|---|---|
| BT | `spawn_mad_min` | **0.027** | any stage, fallback (17 spawn-staged) | 2,592 | 2 m ≈ 0.041 |
| BT | `rear_mad_min` | **0.027** | any stage | 2,592 | 1.5 m ≈ 0.021 |
| GR | `spawn_mad_min` | **0.095** | any stage, fallback (7 spawn-staged) | 540 | 4 m ≈ 0.20 |
| GR | `rear_mad_min` | **0.095** | any stage | 542 | 1.5 m ≈ 0.021 |
| KO | `spawn_mad_min` | **0.57** | spawn-staged, one group | 31 | 2 m ≈ 0.041 |
| RB | `spawn_mad_min` | **0.011** | spawn-staged | 55 | 2 m ≈ 0.041 |
| RB | `rear_mad_min` | **0.0094** | any stage | 4,508 | 1.5 m ≈ 0.021 |

## Method

- **Instrument.** `lnk_habitat_validate()` over the 46 groups persisted in `fresh_default` that carry discharge, every one put on `mad` by a method-table override. Each observation location carries its segment's `mad_m3s`, joined from `fwa_stream_networks_discharge` on `linear_feature_id` (unique there). Pooling, exclusions, stage and access are the validator's own.
- **Which locations.** Accessible ones (`access` 1 or 2) on a segment the stage's rule tests on discharge under `mad`: spawning on a river polygon or a stream edge outside any waterbody; rearing on a river polygon or a stream edge anywhere, except one the species' own lake or wetland rule admits (taken from fresh's compiled SQL, not `rules.yaml`). This classification agreed with fresh's compiled `mad` predicates on every `fresh_default` segment for BT and GR at both stages. `rearing` itself is never cut by a rear range inside lakes and wetlands.
- **Rule values** are floored to two significant figures; KO rearing is lake-only, so KO gets a spawning range only.
- **Change 1 (operator, 2026-10-02, before the full run): thin spawning cells fall back to any stage.** Spawn-staged evidence is thin (17 BT with DV pooled and 7 GR locations on tested segments), and BT and GR cluster rearing on spawning, so an empty spawning range would also empty their stream rearing under `mad`. Where spawn-staged locations number under 30, the spawning minimum is the any-stage P05 on spawn-tested segments (`fallback: any stage`): BT and GR spawning went from NA to 0.027 and 0.095. The spawn-staged P05s, for the record, are BT 0.019 and GR 0.61.
- **No cap.** Use runs into the largest rivers (GR's P95 is 114 m³/s and its P99 131; BT's P99 is 80).
- **Coverage.** 9–28 % of tested locations sit on a line with no discharge (BT 11 %, GR 28 %, KO 15 %, RB 9 %); under `mad` they lose stream habitat whatever the range.

## Literature

No source gives a fitted MAD minimum for these four species and none supports a cap (full table: [`literature.md`](../planning/archive/2026-10-issue-302-mad-thresholds/literature.md), archived with #302's PWF).

- **BT.** Hagen et al. 2015 (Table 2, p. 31) found redds at spawning-time flows down to 0.25–0.30 m³/s, in a survey that skipped streams under 2 m by design. Isaak et al. 2015 (p. 2542) trim juvenile habitat below 0.0057 m³/s mean summer flow (about 1 m wetted). Neither is MAD, and neither bounds 0.027 or the landed value closely.
- **GR.** No number for MAD. Spawning is documented at 0.21–0.25 m³/s freshet flow in a constructed channel (House 2021, p. 76) and at about 400 m³/s in the Fond du Lac (p. 80), which rules out a cap. **The landed spawning minimum 0.96 sits above that small-stream site's freshet flow**; its MAD is not stated and is likely lower, so on one constructed channel in the NWT the literature leans lower.
- **KO.** Spawning at MAD 0.37–0.40 m³/s (Davidson Creek) and in a creek whose mouth MAD is 0.28 m³/s (AMEC 2015); in both the upstream limit is put down to migration, not flow. **Both sit below the candidate 0.57**, which rests on 31 locations in one group.
- **RB.** Spawning and rearing at MAD of about 0.1 m³/s (AMEC 2015); 0+ fish at 0.028 m³/s late-summer flow (Bustard 1988); juveniles down to 0.002 m³/s summer flow (via Sheer et al. 2009). Consistent with the candidates and with the landed rearing minimum 0.019.
- **Width to discharge.** Woll et al. 2017's Alaskan relation (w = 1.71 Q^0.471, Q in cfs) gives 0.021, 0.040 and 0.17 m³/s at 1.5, 2 and 4 m, close to the BC medians (0.021, 0.041, 0.20).

## FISS sites

Five groups have FISS snapshots: COTR, LNTH, PINE, UNTH and UPCE (`knowledge` @ `4fb1575`). The site's segment discharge is modelled, never measured, and the site is snapped within 50 m (KO is absent from all five).

| Species | Candidate | Present sites below it | Absent sites below it |
|---|---|---|---|
| BT | 0.027 | 23 % of 139 | 27 % of 2,027 |
| GR | 0.095 | 22 % of 97 | 26 % of 1,273 |
| RB | 0.0094 | 27 % of 241 | 17 % of 1,925 |

Presence and absence do not separate at these cutoffs, so FISS neither supports nor vetoes a candidate. About a quarter of the sites where the species was caught sit below its candidate; unlike the observation set these sites are not filtered to accessible, size-tested segments, and a 50 m snap can land a main-stem site on a side tributary.

## Results, 2026-10-02

The build ran at a clean `c2fed37` in 145 min over a 20-group closure (LHAF pre-flighted), 18 variants, every invariant asserted. The base recompute printed "There were 50 or more warnings", not recorded (`build_20261002_full.log`). The score ran under `--floor=expected`; held-out groups are pooled throughout.

| Step | Band km | Found | Expected at core rate | Ratio | Elevation-adjusted | Decision |
|---|---|---|---|---|---|---|
| BT rear P10→P05 | 2,037 | 45 | 297 | 0.15 | 0.16 | refuse |
| BT spawn P10→P05 | 1,439 | 30 | 247 | 0.12 | 0.12 | refuse |
| GR rear P10→P05 | 1,523 | 57 | 124 | 0.46 | 0.57 | refuse |
| GR spawn P10→P05 | 1,378 | 52 | 113 | 0.46 | 0.54 | refuse |
| RB rear P10→P05 | 1,032 | 19 | 138 | 0.14 | 0.16 | refuse |
| RB spawn P10→P05 | 1,267 | 8 | 10.1 | 0.80 | 0.93 | take |
| RB spawn P05→P02 | 630 | 1 | 5.0 | 0.20 | 0.23 | underpowered |

The two floors agree on every step that decides a value except RB spawning P10→P05: taken under the `expected` floor (10.1 expected), underpowered under the `found` floor (8 found); both land 0.011 and differ only in whether it counts as scored.

**What the anchor costs.** The anchor's `removed` band is the habitat `cw` keeps and `mad` at P10 drops. Fish use it at 0.36 (BT rear), 0.48 (BT spawn), 0.50 (GR rear) and 1.06 (RB rear) of the core rate. The band splits in two:
- **What P05 and P02 restore**, most of the band by length: rearing BT 3,062 of 4,505 km, GR 3,099 of 3,893, RB 569 of 864; spawning BT 1,961 of 2,752, GR 1,769 of 2,241. Its use relative to the core is BT rear 0.08, BT spawn 0.06, GR rear 0.36, GR spawn 0.47 and RB rear 0.42.
- **What no rung restores**, in the rearing ladders BT 1,444 km, GR 794 and RB 296, used at about the core rate for BT (0.97; 0.86 adjusted for elevation) and above it for GR (1.06) and RB (2.30). This is derived as the `removed` band in `bands_pooled.csv` minus the `removed` class in `elevation_adjusted.csv` (the remainder, since the score labels each segment by the first step whose flags differ); its makeup was not written to a file. A review query found lines with no discharge (mostly inside waterbodies), water below P02, and water at or above P02 that the rungs still drop (BT 146 km, GR 267 km).

Stream rearing on the held-out groups (`habitat_change.csv`):

| Species | `cw` | `mad` P10 | `mad` P05 | `mad` P02 |
|---|---|---|---|---|
| BT | 12,991 km | 8,679 (−33 %) | 10,712 (−18 %) | 13,235 (+2 %) |
| GR | 4,705 | 825 (−82 %) | 2,348 (−50 %) | 5,022 (+7 %) |
| RB | 8,186 | 7,821 (−4 %) | 8,853 (+8 %) | 9,849 (+20 %) |

These rearing rungs held spawning at its P05 candidate (BT 0.027, GR 0.095); the landed spawning ranges are tighter and BT and GR rearing clusters on spawning, so for BT and GR the P10 row is a lower bound on the loss at the landed values, a pair never built in this run (the spawning P10 rungs alone take BT rearing from 10,712 to 10,215 km and GR from 2,348 to 1,558). RB's P10 row is the landed pair. The landed pair was built later ([`habitat_discharge_models.md`](habitat_discharge_models.md)); the `cw` figure here is `default`'s.

**Reading it.**
- By the rule fixed before the run, BT, GR and RB rearing and BT and GR spawning stay at P10; the band to P05 is used at 0.12–0.46 of the rate of the larger water the anchor keeps. RB spawning's band is used at 0.80, so it moves to P05.
- **Elevation explains part of GR's gap, not BT's or RB rearing's.** Adjusted for elevation the GR steps read 0.57 and 0.54, above the 0.5 line, so an elevation-adjusted rule would have taken them; BT and RB rearing stay at 0.12–0.16; RB spawning rises from 0.80 to 0.93.
- **Stream size and sampling effort are not separated by this design (inference).** The core is the bigger water; if surveys cover large and small streams unevenly per km, part of the gap is where people look. The Biases list in [`habitat_thresholds.md`](habitat_thresholds.md) notes surveys avoid the largest rivers, which would cut the other way. A core split by stream size is the test; [`habitat_discharge_models.md`](habitat_discharge_models.md) is that test.
- **Cost:** at P10 a `mad` group keeps at least a third less BT rearing and at least four-fifths less GR rearing than `cw`; at P05 the losses would be −18 % and −50 %; at P02 they vanish.
- KO 0.57 is unscored and the literature argues lower (AMEC 2015: Davidson Creek 0.37–0.40; in Creek 661 spawning occurs at ≤ 0.283, above 0.105).
- Clustering moved a little habitat the other way (BT rear 3.2 and 1.1 km against 2,037 and 2,523 km added).

## Build A: wet's discharge, fixed rule

`variants_331.csv`: the `default` base on `cw`; BT P10 → P05 → P02 ladders for spawning and rearing on wet (`discharge_source: wet`) and the same ladders at fwapg's percentiles as a control, one segmentation; roles `wsg_roles_331.csv` (#302's BT rows); `--floor=expected`. The harness first had to accept #302-shaped rungs again: a `set` cell the base already carries (`*_mad_max = 9999` since #307) is dropped with a message; a rung whose own cell equals the base still stops the build.

| Ladder | Source | Stage | Step | Band km | Found | Expected | Ratio | Decision |
|---|---|---|---|---|---|---|---|---|
| rearing | wet | any | P10 0.043 → P05 0.020 | 1,772 | 21 | 241 | 0.09 | refuse |
| rearing | fwapg | any | P10 0.083 → P05 0.028 | 2,050 | 48 | 279 | 0.17 | refuse |
| spawning | fwapg | any | P10 0.083 → P05 0.028 | 1,442 | 32 | 250 | 0.13 | refuse |
| spawning | wet | spawn | P10 0.012 → P05 0.0063 | 1,448 | 0 | 0.7 | — | underpowered |
| spawning | wet | any | P10 0.012 → P05 0.0063 | 1,448 | 4 | 195 | 0.02 | refuse |

Rearing on wet walks to its P10, 0.043; the fwapg control reproduces #302's reading. Spawning on wet could not be read on its own stage (the held-out core holds 3 spawning-staged locations), so the rule would land P05 (0.0063) unscored; on any-stage records the step is refused hard (`habitat_score_331_spawn_any/` re-scores the same build). The landed spawning value is therefore the any-stage P10, 0.043 (operator, 2026-10-16).

**What `cw` keeps that `mad` drops**, at each source's P10 anchor (BT rearing, held out, bands against the ladder's core): fwapg 0.083, 4,597 km, 243 locations, ratio to core 0.39; wet 0.043, 2,815 km, 19 locations, 0.05. On fwapg the dropped water still holds main stems with no value; on wet it is little-used small water.
