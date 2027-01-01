# Scoring threshold variants against fish observations

**Verified:** 2026-11-29 (rule and harness read against `data-raw/habitat_variants_score.R` and `data-raw/habitat_score/`; step 5 verdict and km tables checked against the committed `verdict.csv` and `habitat_change.csv`; the build and score were not re-run) · **Issues:** #284 (step 5), #302 (MAD ladders), #283 (the validator, [`habitat_validation.md`](habitat_validation.md)), #290 (pooling), #293 (km-sum noise); spawned knowledge#28 (habitat weights) · **Produced by:** `data-raw/habitat_variants_build.R` and `data-raw/habitat_variants_score.R` → `data-raw/logs/habitat_score_284/` (run `20260930_014921-53610765`, link `a11a001` build and `031c5cc` score) and `data-raw/logs/habitat_score_302/` (link `c2fed37`, 145 min) · **Status:** step 5 scored BT `rear_gradient_max` 0.1349 and held it; the CH values were not scorable

The evidence behind each threshold is in [`habitat_thresholds.md`](habitat_thresholds.md); this file holds how a change to one was scored and what the scores said. **The per-threshold ladders were retired with #480:** `default_tuned` reads knowledge's published table, the harness refuses a ladder row, and the input files cited below (`variants.csv`, `wsg_roles.csv`, `variants_302.csv`, `wsg_roles_302.csv`) are in git history before #480. `data-raw/habitat_score/README.md` says which of the harness's inputs still build at HEAD. Two pre-registered rules exist and `data-raw/habitat_variants_score.R` implements both (`--floor=found|expected`, default `expected` since #725, `found` before): neither is merged into the other. The MAD ladders ([`habitat_discharge_scoring.md`](habitat_discharge_scoring.md), [`habitat_discharge_models.md`](habitat_discharge_models.md)) use the floor of record, `expected`.

## Rule and floors in force

| | step 5 (gradient, #284) | MAD ladders (#302 and after) |
|---|---|---|
| Fixed on | 2026-09-29, before any run | 2026-10-02, before any run |
| A band is habitat when | its observations per km ≥ 0.5 × the core's, held-out groups pooled | the same |
| Power floor | n ≥ 10 locations **found** in the band | locations **expected** at the core's rate (band km × core rate) ≥ 10 |
| Underpowered step | changes nothing; the earlier verdict stands, recorded as scored but underpowered | an underpowered first step lands P05, marked unscored |
| Floor of record | `found` (the alternative was discussed after the build and agreed on every deciding step) | `expected` |
| In-sample groups | reported, never decide | reported, never decide |

The `found` floor can confirm a loosening but hardly ever reject one: a band fish avoid produces few locations, so it reads "underpowered", not "refuse". The `expected` floor is set by the band's length before any fish are counted. Both readings are in `verdict.csv` (`decision`, `decision_expected_floor`); the `--floor` flag sets which one a run's `stamp_score.txt` names as its "floor of record". Since #480 that label is all it sets: a model or bundle variant is decided on the expected count whatever the flag says.

## Step 5 — scoring

The validator exists: `lnk_habitat_validate()` and `data-raw/habitat_validate.R` ([`habitat_validation.md`](habitat_validation.md)). Two findings from it shape this step:

- **CH spawning cannot be scored on spawn-staged observations.** 237 of 245 sit in `user_habitat_classification` spawning reaches, which `default` forces to habitat. Use the any-stage capture and `share_spawning_outside_uhc`.
- **BT rearing 0.1349 scores in-sample,** because it is the P95 of the same BT+DV locations. Hold records out (by project, date or group) through the function's `observations` argument.

### Scoring design, fixed 2026-09-29 before any run

Every threshold variant is scored on the **same segmentation**. Each pilot group is prepared once under `default` and re-classified once per variant, because two full runs were not bit-reproducible at the time (the PSCIS tie moved a segment; fixed since, but the shared segmentation stays the cheaper and cleaner design). Access does not depend on the habitat thresholds, so every variant carries `default`'s `streams_access`.

- **Variants** (`data-raw/habitat_score/variants.csv`): BT `rear_gradient_max` at 0.1249, 0.1349 (`default_tuned`) and 0.1449, each differing from `default` in that one cell.
- **Groups** (`wsg_roles.csv`): held out ELKR, BULL, UARL, REVL, CLRH, LILL, BABL and BABR, none among the 55 the step-1 percentiles came from; in-sample PARS, KOTL, BULK and MORR. The twelve resolve to a 23-group drainage closure modelled downstream-first so access sees the barriers below each pilot; only the pilots are re-classified.
- **The band.** Each variant steps from its neighbour nearer `default` in the ladder 0.1049 → 0.1249 → 0.1349 → 0.1449. The band is the set of segments whose stream-rearing flag differs between the two, joined on `(id_segment, watershed_group_code)`. **The core** is the segments rearing under every variant of the ladder, `default`'s rearing outside every band.
- **Observations** are the validator's: the #290 pooling from `default`'s tracker, buffer 0. All stages count, since BT carries no life stage; that is the population 0.1349 was calibrated on. BT has no `user_habitat_classification` reaches, so no forced habitat sits in the core.
- **The walk** goes outward from `default` and stops at the first step not taken. The literature veto stands.

**Why BT only, and why these groups.** Before any band was computed, observation locations per gradient window were counted with no density attached (`power_windows.txt`; FWA segment gradients, so upper bounds). The eight pilots first planned held out ELKR and BULL for BT and UNTH and LNTH for CH:

| window | first held-out set | widened BT set | all 8 pilots | non-calibration groups (106 BT, 94 CH) |
|---|---|---|---|---|
| BT 0.1049–0.1249 | 10 | 43 | 66 | 95 |
| BT 0.1249–0.1349 | **1** | 33 | 15 | 45 |
| BT 0.1349–0.1449 | 0 | 22 | 17 | 35 |
| CH spawn-staged 0.0299–0.0449 | 0 | | 2 | 35 |
| CH spawn-staged 0.0449–0.0549 | 1 | | 1 | 19 |
| CH rear-staged 0.0549–0.0649 | 2 | | 2 | 17 |

As first planned the rule could not have decided five of the six steps, so the held-out BT set was widened to the densest non-calibration BT groups (UARL, REVL, CLRH, LILL, BABL and BABR beside ELKR and BULL), giving the 43 / 33 / 22. CH was dropped: its locations outside the calibration set are spread thin (the densest groups hold 5, 2 and 5 per step: OWIK, LISR and CARR), and reaching n ≥ 10 would take three to six more groups per step on counts that are upper bounds before the access, width and cluster filters. **The CH verdicts stay "keep", unscored** (operator, 2026-09-29, prompted by the plan review that found the gap).

The questions scoring had to answer: how much rearing length the BT gradient change adds against the observation capture it buys (testing BT-only 0.1249 and the pooled window value 0.1449 beside 0.1349); how much of the newly admitted BT rearing sits above spawning, where the 0.05 downstream bridge decides whether it survives; and whether spawning capture at 3–4.5 % justifies keeping the CH cutoff above the literature's 3 % (unscorable: no held-out spawn-staged location in that window).

### Results, 2026-09-29

**In plain terms.** The old line said BT stop rearing at about 10 % gradient. Moving it to 12, 13 and 14 %, we checked whether bull trout turn up in the streams each move adds, on groups not used to choose the number. Between 10 and 13 % they do, at roughly two-thirds to nine-tenths of their rate in normal rearing at the same elevation, so that water is habitat; past 13 % they mostly do not (8 sightings where about 25 were expected). So 0.1349 holds. Steep water looks emptier than it is partly because it sits high, where every stream holds fewer fish; the elevation-adjusted ratio compares like with like. Across the 12 groups the change adds about 6 % more rearing.

**Verdict: BT `rear_gradient_max` 0.1349 holds.** Held-out groups pooled; the core is 18.1 locations per 100 km.

| step | band km | found | expected at the core rate | ratio | elevation-adjusted | rule (`found` floor) | `expected` floor |
|---|---|---|---|---|---|---|---|
| 0.1049 → 0.1249 | 422 | 46 | 76 | 0.60 | 0.75 | take | take |
| 0.1249 → 0.1349 | 163 | 21 | 29 | 0.71 | 0.89 | take | take |
| 0.1349 → 0.1449 | 138 | 8 | 25 | 0.32 | 0.40 | keep (n < 10) | refuse |

- Both steps to 0.1349 are taken and the step past it is not: underpowered under the rule as fixed, refused under the alternative floor, so `default_tuned` kept 0.1349 either way (until #480, which took knowledge's 0.1049). `default` has held it since #697 ([`habitat_baselines.md`](habitat_baselines.md)).
- **Capture against cost** (held out, all stages): stream-rearing capture goes from 81.2 % under `default` to 84.2 % at 0.1349 (1,841 → 1,908 of 2,266 locations) for 585 km more rearing (+5.7 %). 0.1449 adds 138 km for 8 more.
- **How much rearing the change adds** (`habitat_change.csv`, `default` → 0.1349, BT stream rearing): **19,133 → 20,237 km, +1,105 km (+5.8 %)** across the 12 groups; spawning is unchanged.

  | group | role | before | after | added |
  |---|---|---|---|---|
  | KOTL | in-sample | 1,599 km | 1,742 km | +143 km (+8.9 %) |
  | UARL | held out | 777 | 846 | +69 (+8.8 %) |
  | BULL | held out | 1,062 | 1,151 | +89 (+8.3 %) |
  | ELKR | held out | 2,123 | 2,284 | +161 (+7.6 %) |
  | CLRH | held out | 988 | 1,048 | +60 (+6.1 %) |
  | LILL | held out | 906 | 958 | +51 (+5.7 %) |
  | REVL | held out | 561 | 593 | +32 (+5.6 %) |
  | PARS | in-sample | 2,635 | 2,775 | +140 (+5.3 %) |
  | BULK | in-sample | 3,010 | 3,169 | +159 (+5.3 %) |
  | BABR | held out | 1,724 | 1,806 | +82 (+4.8 %) |
  | MORR | in-sample | 1,692 | 1,770 | +78 (+4.6 %) |
  | BABL | held out | 2,055 | 2,097 | +42 (+2.0 %) |

  The mountainous Kootenay and Columbia groups gain most and the Babine least. These are the only groups modelled at both cutoffs, so "about 6 %" elsewhere is a guess.
- **In-sample groups agree** (ratios 0.89, 0.70, 0.65; elevation-adjusted 0.94, 0.75, 0.69) and never decide.
- **The core itself tapers** with gradient: 18.6, 19.8, 15.6 and 11.8 locations per 100 km at ≤ 2, 2–5, 5–8 and 8–10.5 %. A cutoff is one line across a slope, not a cliff the fish see (knowledge#28 takes up weights instead).
- **Elevation is a confound.** Core rearing thins from 24.6 to 19.3 to 10.2 per 100 km across the low, mid and high thirds of each group's own rearing, and the steep bands sit mostly high: 263 of the first band's 422 km, and 366 of the 585 km the two steps to 0.1349 add (63 %; `elevation.csv`, held out). The adjusted ratio compares each band with the core at its own elevation mix; it raises the first two steps and the third stays low.
- **The bridge.** Of the first band's 422 km, 140 km has spawning upstream and 282 km (67 %) survives only through the 5 % downstream bridge; the later bands are 70 % and 74 % bridge-only. 101 km of the first band lies outside its gradient window: lower-gradient stream the looser cutoff connects to a spawning cluster.
- **Clustering moves a little habitat the other way:** loosening removed 1.1 km of rearing (BULK, KOTL, LILL; 0.07 km held out) while adding 1,365 km, when a newly admitted segment merges clusters.
- **Absences** do not reach these groups: the FISS snapshots cover none of the twelve.
- **Re-running the score changes only the last digit or two** of the km sums and ratios: double-precision length sums in Postgres depend on summation order (#293). No count, printed ratio or verdict moves.

## Scoring design, fixed 2026-10-02 before any run

The same harness extended for MAD (`data-raw/habitat_score/README.md`); the candidates, method and results are in [`habitat_discharge_scoring.md`](habitat_discharge_scoring.md).

- **Ladders.** One per species × stage, BT/GR/RB spawning and rearing (6 ladders, 18 variants; `variants_302.csv`): an **anchor** at P10 steps from the `cw` base straight to `mad`, taken by construction (the operator's direction to add a range) with its bands reported and deciding nothing; then P10 → P05 → P02, walked out as step 5 walked. The other stage's range is held fixed at its candidate through `set`, because BT and GR rearing needs spawning upstream and a rearing rung with no spawning range would score nothing. Rungs carry `default`'s gradient cutoffs.
- **The core** is the habitat every rung keeps, which is the anchor's. The `cw` base is left out: it tests a width floor and fails NULL widths, and no `mad` rung does either, so a core cut by it would differ from the bands on an axis no step is about (on PARS, KOTL, MORR and BULK it would drop about 5 % of the km at `mad_m3s` ≥ 0.05 and 17 % at ≥ 0.02). `set` may hold only `*_mad_*` cells, so the bands differ from the core in discharge alone.
- **Held-out groups** (`wsg_roles_302.csv`): discharge-covered and outside the 55 `fresh_default` groups of which the 46 with discharge were the calibration set, chosen as the densest per window before any build. BT: REVL, ELKR, KOTR, UARL, MURR, UBTN, LHAF; GR: UBTN, MURR, LHAF; RB: SIML, OKAN, KETL, ELKR, REVL, KOTR. PARS and KOTL are in-sample. HERR and LNTH were dense but left out because their closures pull in the upper Fraser.
- **Rule:** the `expected` floor above; a step is taken when its band is habitat; the walk stops at the first step not taken; an underpowered first step lands P05, marked unscored (operator, 2026-10-02).
- **KO is unscorable:** it is present in four discharge-covered groups, all calibration groups. Its candidate lands unscored, as CH did in step 5.
