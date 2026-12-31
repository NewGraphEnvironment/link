# `cw` against `mad`: which model's habitat do fish use?

**Verified:** 2026-12-14 (which bundles set the fill, read against their `config.yaml`); 2026-11-29 (the fill rule read against `R/lnk_discharge.R` and `default_tuned/config.yaml`; the band tables checked against the committed `model_verdict.csv` and `habitat_change.csv` of `habitat_score_300`, `_305` and `_331m`; the scores and the fill measurements were not re-run) · **Issues:** #300 (the comparison), #389 and #480 (`default_mad` on five groups, the last section), #305 (the main-stem fill), #331 (Build B on wet), #302 (the ladders, [`habitat_discharge_scoring.md`](habitat_discharge_scoring.md)), #286 (the per-group method table), #343 (GR, KO and RB on wet, open) · **Produced by:** `data-raw/habitat_variants_build.R` / `_score.R` with `--base=default_tuned` and `variants_300.csv` → `data-raw/logs/habitat_score_300/` (link `482c075`, 68.2 min), `variants_305.csv` → `habitat_score_305/` (link `312e195`), `variants_331_model.csv` → `habitat_score_331m/` (link `5bd9b325`, 79.4 min); the fill by `data-raw/discharge_fill_count.R` → `data-raw/logs/discharge_fill_305/` (`coverage_edge.csv`, `reach.csv`, `accuracy*.csv`, `band_reach.csv`) · **Status:** at #331's BT values (0.043 / 0.043, retired in #480) on wet's discharge `mad` was the closer model for BT; GR and RB were last compared on fwapg's discharge; `default` keeps every group on `cw`, and since #480 `default_tuned` and `default_mad` put every group on `mad` (the last section)

The comparison asks, in `default_tuned` at its landed ranges, whether the habitat each model keeps and the other drops is where fish are. It informs a method-table edit and moves nothing by itself.

## What the readings were, in order

| Build | Discharge | BT minima | Main-stem fill | BT rearing band only `cw` keeps | Reading |
|---|---|---|---|---|---|
| #300, 2026-10-03 | fwapg | 0.078 | none | ratio 0.71, 246 found | `cw`-only habitat; `mad`-only open |
| #305, 2026-10-06 | fwapg | 0.078 | on | 0.19, 52 found | `cw`-only not habitat |
| #331 Build B, 2026-10-16 | wet (and fwapg control) | 0.043 | on | 0.18, 22 found | **`mad` closer** (wet); same on fwapg |

The change between the first and second rows is the discharge gap on river-polygon main stems, not a threshold. The change between the second and third is the lower minimum, not the source.

## Design of the comparison (fixed 2026-10-02 before any run)

The #284 harness with a **model-only variant**: a variant that changes no threshold cell and puts its species' groups on `mad` (`data-raw/habitat_score/README.md`).

- **Base:** `default_tuned` on `cw` (`--base=default_tuned`), so the `mad` side carries the landed ranges and BT `rear_gradient_max` 0.1349 on both sides. Variants `bt_mad`, `gr_mad`, `rb_mad`, `ko_mad`; spawning and rearing move together as in a real switch. The `cw` base is not #302's: segments are not compared across builds.
- **Core and bands:** the core is segments both models flag; bands are `cw`-only (the variant's `removed`) and `mad`-only (its `added`), per flag. KO is in-sample (present only in KOTL and PARS) and decides nothing.
- **Stream size is stream order**, classes 1, 2, 3 and 4+ (operator, 2026-10-02): neither model tests order, so it sides with neither. **Expected** locations in a band = Σ over classes of band km × the core's rate in that class, from that stage's own observations, pooled over the groups of one role. **Thin classes merge:** walking up from order 1, a class joins the next until the core holds at least 10 locations (added after plan review: #302's GR rearing anchor kept 30 km of core in orders 1–3 against 1,826 km of `cw`-only band there); if none reaches 10, the adjustment is the pooled ratio. Order 0 and NULL are priced at their own rate when their core holds 10 locations, else the core's pooled rate. `model_verdict.csv` reports the band km priced on a merged or pooled rate.
- **Why each band differs is reported, not scored** (`model_reason.csv`): a `cw`-only segment has no discharge (`mad_null`), is outside the MAD range (`outside_mad_range`), or is inside it and dropped by connectivity or clustering (`in_mad_range`); a `mad`-only segment has no width, is outside the width range, or is inside it.
- **Rule** per species × flag, stage `any`, held-out groups pooled: a band is habitat when expected ≥ 10 and the size-adjusted ratio ≥ 0.5; expected under 10 is "underpowered" and reads nothing. The unadjusted ratio, the #302 reading and the found count are written beside it; staged rows are reported and decide nothing.
- **Reading the two bands together:** `cw`-only habitat and `mad`-only not: `cw` is closer. The reverse: `mad` is closer. Both habitat: each misses habitat the other finds. Neither: the models differ only on water fish use little. An underpowered band leaves its half open.
- Under `default` and `bcfishpass` at the time, BT, GR, KO and RB had no MAD range, so on `mad` they lost all stream habitat by construction; that needs no score.

## `cw` against `mad` on fwapg's discharge, 2026-10-03

The build ran after the colima disk was grown (the first attempt stopped at a full volume), over a 20-group closure with PARS pre-flighted. The base's re-classify reproduced its own habitat digest, and band identity holds per group within 0.01 km on all 23 group × species pairs.

**Of record (held out, stage `any`, size-adjusted):**

| Species | Flag | `cw`-only km | Found | Expected | Ratio (size-adj.) | Ratio (unadj.) | `mad`-only km | Found | Expected | Reading |
|---|---|---|---|---|---|---|---|---|---|---|
| BT | rearing | 4,993 | 246 | 347 | **0.71** | 0.33 | 170 | 8 | 6.7 | `cw`-only habitat; `mad`-only open |
| BT | spawning | 2,752 | 225 | 325 | **0.69** | 0.47 | 145 | 6 | 14.3 (0.42) | `cw` closer |
| GR | rearing | 3,893 | 158 | 322 | **0.49** | 0.49 | 14 | 0 | 1.2 | `cw`-only not habitat; `mad`-only open |
| GR | spawning | 2,241 | 135 | 188 | **0.72** | 0.72 | 13 | 0 | 1.1 | `cw`-only habitat; `mad`-only open |
| RB | rearing | 864 | 123 | 83 | **1.49** | 1.01 | 500 | 19 | 35 (0.54) | each misses habitat the other finds |
| RB | spawning | 274 | 91 | 39 | **2.33** | 2.07 | 933 | 29 | 83 (0.35) | `cw` closer |

What `mad` keeps against `cw` on held-out groups (the first build of the landed pair; `cw` is `default_tuned`'s, with BT 0.1349; #302's 12,991 km BT figure was under `default`):

| Species | Rearing | Spawning |
|---|---|---|
| BT | 13,526 → 8,703 km (−35.7 %) | 8,983 → 6,376 km (−29.0 %) |
| GR | 4,705 → 825 km (−82.5 %) | 3,042 → 813 km (−73.3 %) |
| RB | 8,186 → 7,821 km (−4.5 %) | 5,522 → 6,181 km (+11.9 %) |

**The `cw`-only band is two kinds of water, and one carries the verdict** (`model_reason.csv`, `model_size.csv`):
- **Water with no discharge value.** For BT rearing, 504 of 4,993 km; 433 km of it is edge type 1250 (main flow through double-line river polygons), almost entirely order 4+. It holds 204 of the band's 246 locations, at 40 per 100 km against the core's 15. This is a gap in `fwa_stream_networks_discharge`, not a threshold, and it is the most-used water in the comparison; the same holds for every species (GR rearing 463 km at 14 per 100 km, RB rearing 178 km at 48, RB spawning 161 km at 53).
- **Water below the MAD minimum.** For BT rearing, 4,459 km holding 41 locations (0.9 per 100 km). In orders 1–3, where most lies, `cw`-only rearing is used at 0.22 of the size-matched core (42 found, 192 expected); BT spawning 0.14, GR rearing 0.18, RB rearing 0.61, RB spawning 0.36. The order 4+ part is used at or above the core rate (BT rearing 1.31, BT spawning 1.36, RB rearing 3.31, RB spawning 3.41; GR 0.77 and 0.78).

**Reading it.** What the verdict measured was mostly the discharge layer's gap on large rivers: `mad` drops river-polygon main stems because they carry no discharge, and those are the most-used reaches. Below the minimum, `mad` drops small water fish use at a fifth (BT) to three-fifths (RB rearing) of the size-matched rate, which is what a minimum should do. The size adjustment mattered for BT and RB (BT rearing 0.33 → 0.71) and did nothing for GR: GR has almost no small-water core (30 km and no locations in orders 1–3), so every class merged and its 0.49 rests on no size control. The `mad`-only side decides little (underpowered for BT rearing and GR in both flags; RB rearing's 500 km read 0.54, mostly order 1–2 water with no channel width). GR rear-staged locations use `cw`-only rearing at 0.89 and spawning at 0.98, above the any-stage 0.49 and 0.72. KO (in-sample) loses 88 km of spawning under `mad` holding 3 locations (11.9 expected). The result was: fill the main-stem gap before any group moves to `mad`.

## Filling discharge on river-polygon main stems

The fill is a bundle knob, `pipeline: discharge_fill`, set in `default_tuned` and, since #480, `default_mad`, and since #598 `default_minimal_mad` (`default`, `default_minimal` and `bcfishpass` set none; absent means false; logged per group in `<schema>.log.discharge_fill`). Rule (`R/lnk_discharge.R`): an edge 1250 line with no value takes, in order, `fill_upstream` (the nearest valued line upstream on its own `blue_line_key`, any edge type and group; a lower bound, since discharge grows downstream), else `fill_downstream` (the nearest valued line downstream on the same line; an upper bound), else `fill_tributary_max` (the largest value on any line upstream of it by `fwa_upstream()`, never its own `blue_line_key`; a lower bound that reaches a river with no value anywhere). The receiving river is never used (the Beatton would take the Peace). Other edge types are not filled.

Two gates decide where it runs: **only in groups the table covers** (without that a stray headwater line would give the Skeena's order-9 mouth in LSKE 0.003 m³/s, and "no discharge" would read as "below the minimum"), and **only for groups that read discharge** (on `mad` in the method table or under a rule-level `mad:`). A lower bound is safe against a MAD minimum (a filled value that clears it means the true one does) and not against a finite maximum (WCT spawning's 59.15 m³/s; in `default`'s table also CH, CO and ST rearing's 100, 40 and 60, which `default_tuned` opened in #690; WCT rearing's 40 is open in both since #717), where a filled main stem could be admitted; since #480 `default_tuned` and `default_mad` put every group on `mad`, as `default_minimal_mad` does since #598, so for those species a filled main stem above a cap can now pass it. The #302 calibration scripts read the raw table on purpose: the ranges were set with NULL locations excluded.

**The gap, in the 123 groups with any discharge** (`coverage_edge.csv`, 2026-10-06): edge 1250 is 28,122 km, of which 6,243 km (22 %) has no value (the "most" holds only province-wide); 4,152 km are rows absent from the table and 2,091 km rows with a NULL value, almost all order 4+. Every edge 1250 line sits in a waterbody fundamental watershed and the absent ones mostly have a watershed in `fwa_streams_watersheds_lut` (4,098 of 4,152 km), so the loss is downstream of the lookup, in fwapg's per-watershed discharge step, and which step drops them is not established (those intermediate tables were not in the local database). Edge 1000 NULLs (about 9 % in every order) are out of scope.

**Reach** (`reach.csv`): of the 4,152 km absent, the fill reaches all but 4.8 km (3,407 km by `fill_upstream`, 3,189 of it from over 10 km away; 740 by `fill_tributary_max`; 0.1 by `fill_downstream`). Of the 2,091 km NULL, only 229 km is reached; the other 1,862 km, in 12 northern groups, sits on lines whose tributaries are NULL too.

**Accuracy** (`accuracy.csv`, `accuracy_min.csv`): masking one valued line says little (its neighbour shares its fundamental watershed; median error 0.01 %, P90 1.6 %). Taking the first valued line at least 10 km upstream (1-in-50 sample, 1,249 lines): median error −26 %, P90 77 %, under in 93 % of lines; against every species' MAD minimum it never admits a line the true value would refuse, and refuses a line the true value would admit on 7.7 km of 399 (BT) and 40 km of 375 (GR). The tributary tier has median −1.6 %, P90 72 %, under in 64 % of lines and over in 13 %; it wrongly admits 0.56 km of 385 at GR's minimum and nothing for BT or RB.

**On #300's held-out `cw`-only bands** (`band_reach.csv`, BT rearing): all 433 km of edge 1250 with no discharge is filled and clears BT's minimum (103 km by `fill_upstream`; 330 km is the Beatton in UBTN, with no row anywhere along its line, filled by the tributary tier). GR's 330 km of Beatton clears GR's 0.97 on 193 km. What stays NULL is 71 km of non-1250 water (edge 1000/1100 with no value anywhere).

**The fill off reproduces #300:** a `built.csv` row from before the fill has none and reads as raw; re-scoring #300's schemas with the fill code reproduces its outputs (byte-identical `summary`, `totals`, `habitat_change`, `model_bands*`, digests; `model_reason`, `model_size` and `model_verdict` within 7.4e-15 relative, the double-sum noise of #293).

### Re-scored with the fill, 2026-10-06

The same comparison on #300's segmentation (`score300_default_tuned` and `working_score300_*` reused, only the variants rebuilt; the base re-classify reproduced #300's habitat digest on all 12 focal groups); the difference from #300 is the fill and nothing else.

| Species | Flag | `cw`-only km | Found | Expected | Ratio | #300 ratio | `mad`-only ratio | Reading | #300 reading |
|---|---|---|---|---|---|---|---|---|---|
| BT | rearing | 4,491 | 52 | 269 | **0.19** | 0.71 | 1.20 (underpowered) | `cw`-only not habitat; `mad`-only open | `cw`-only habitat |
| BT | spawning | 2,319 | 31 | 249 | **0.13** | 0.69 | 0.41 | differ only on little-used water | `cw` closer |
| GR | rearing | 3,611 | 101 | 409 | **0.25** | 0.49 | 0 (underpowered) | `cw`-only not habitat | same |
| GR | spawning | 1,959 | 78 | 224 | **0.35** | 0.72 | 0 (underpowered) | `cw`-only not habitat | `cw`-only habitat |
| RB | rearing | 731 | 38 | 60 | **0.64** | 1.49 | 0.54 | each misses habitat the other finds | same |
| RB | spawning | 140 | 6 | 16 | **0.39** | 2.33 | 0.35 | differ only on little-used water | `cw` closer |

What `mad` keeps against `cw` on held-out groups: BT rearing 13,526 → 9,205 km (−32.0 %), spawning 8,983 → 6,809 (−24.2 %); GR rearing 4,705 → 1,108 (−76.5 %), spawning 3,042 → 1,096 (−64.0 %); RB rearing 8,186 → 7,955 (−2.8 %), spawning 5,522 → 6,315 (+14.4 %).

**#300's `cw`-favouring verdicts were the discharge gap.** With main stems filled the edge 1250 water moves into the core. BT rearing's `cw`-only band keeps 52 of its 246 locations; every verdict that read "`cw` closer" or "`cw`-only habitat" now reads "`cw`-only not habitat" or "differ only on little-used water". For BT rearing, 4,390 of 4,491 km is `outside_mad_range` on `modelled` discharge, used at 0.19 of the size-matched core. What stays NULL is not main stem (`mad_null` 71 km for BT rearing with 10 locations, 44 km for GR and 45 km for RB; GR loses 137 km of the Beatton, 4 locations, on a `fill_tributary_max` value below its 0.97 minimum, a lower bound).

## Build B: `default_tuned` on wet's discharge

#300's comparison on `default_tuned` as it shipped from #331 to #480 (BT 0.043 / 0.043, fill on; since #480 its BT rearing minimum is 0.35): the base on `cw` and two model-only variants putting the BT groups on `mad`, one reading wet (what a group moved to `mad` would get) and one reading fwapg at the same thresholds as a control on the same segmentation. The fill off was not scored: on wet it reaches 5 km of #302's groups' edge 1250 (fwapg 506 km). A first run died on a full disk (`habitat_score_331m_diskfull/`).

**Of record (held-out, stage `any`, size-adjusted):**

| Source | Flag | `cw`-only km | Found | Expected | Ratio | `mad`-only km | Found | Expected | Ratio | Reading |
|---|---|---|---|---|---|---|---|---|---|---|
| wet | rearing | 3,109 | 22 | 124 | **0.18** | 364 | 17 | 10 | **1.64** | `mad` closer |
| wet | spawning | 1,496 | 15 | 107 | **0.14** | 267 | 13 | 19 | **0.69** | `mad` closer |
| fwapg | rearing | 3,269 | 21 | 141 | 0.15 | 314 | 17 | 10 | 1.65 | `mad` closer |
| fwapg | spawning | 1,633 | 17 | 129 | 0.13 | 239 | 13 | 18 | 0.72 | `mad` closer |

`mad` against `cw` on held-out groups: wet rearing 13,881 → 11,136 km (**−19.8 %**), spawning 8,983 → 7,754 (**−13.7 %**); fwapg rearing 13,881 → 10,925 (−21.3 %), spawning 8,983 → 7,589 (−15.5 %).

- **At #331's values `mad` is the closer model for BT.** What only `cw` keeps is used at under a fifth of the size-matched core rate; what only `mad` keeps is used above it for rearing (1.64) and at 0.69 for spawning. At 0.043 the `mad`-only rearing band has power for the first time and reads habitat; spawning's `mad`-only band had power at 0.078 and read "not habitat" (0.42, 0.41), and now reads habitat.
- **The source barely matters at the same thresholds:** wet and fwapg differ by 1.5 points of rearing. What wet changes is the water with no value: `mad_null` in the `cw`-only rearing band is 6 km (1 location) on wet against 71 km (10) on fwapg; of the rest, 3,091 km (20 locations) is below the minimum and 12 km (1) inside the range.
- **The cost falls from about a third to about a fifth,** mostly from the lower minimum, not the source (−32 % at 0.078 on fwapg; −19.8 % at 0.043 on wet).

## `default`, `default_mad` and `default_tuned` on five groups

**Verified:** 2026-12-05 · **Produced by:** three `study_area_run.sh` closure builds of PARS, ELKR, LNIC, BULK and MORR (19 groups each) into scratch schemas, `default` first with its 50 line-rule groups, the other two seeded with those groups' barrier rows (`data-raw/barriers_seed.R`); `data-raw/logs/default_mad_389/km.R` → `km.csv`, `km_totals.csv`

`default_mad` is `default` with every group on `mad`, on wet's discharge with the fill. Set beside `default` it changes the model alone; beside `default_tuned`, knowledge's filled thresholds and `default_tuned`'s own dimensions (CH rearing's near-river pair at `both`). Accessible km are the same in all three bundles for every species and group: they share the `cut` and `acc` tokens and inherit every other input to their barrier rows from `default`.

| Species | Stage | Groups | `default` km | `default_mad` | `default_tuned` | `mad` against `default` |
|---|---|---|---|---|---|---|
| BT | spawning | 5 | 6,522 | 6,420 | 7,216 | −1.6 % |
| BT | rearing | 5 | 10,344 | 10,534 | 5,325 | +1.8 % |
| CH | spawning | 3 | 2,303 | 1,794 | 1,794 | −22.1 % |
| CH | rearing | 3 | 3,829 | 2,329 | 2,541 | −39.2 % |
| CO | spawning | 3 | 3,260 | 2,357 | 2,357 | −27.7 % |
| PK | spawning | 3 | 3,320 | 1,905 | 1,905 | −42.6 % |
| CM | spawning | 1 | 1,862 | 2,019 | 2,019 | +8.4 % |
| ST | rearing | 3 | 4,711 | 4,142 | 2,573 | −12.1 % |
| RB | rearing | 5 | 10,327 | 10,433 | 10,433 | +1.0 % |

- **For BT, GR and RB the switch to `mad` moves little** (2.1 % or less for BT and RB, and GR spawning; GR rearing +7.3 % in PARS), because #307 converted their MAD minima from their own width minima.
- **For the salmon it moves a lot, and the cause is `default`'s MAD values, not the model.** `default`'s CH, CO, PK, SK and ST MAD minima predate #307 and were never converted from their width minima: pink spawning needs 0.41 m³/s where its 2.1 m width would convert to about a tenth of that, so it loses 43 %; chum's 0.023 is looser than its width, so it gains 8 %. A `mad` group under `default` is therefore judged on another size of stream than a `cw` group for these species. Converting their minima as #307 did, or tuning them, is what would make `default`'s two models agree.
- **`default_tuned` differs from `default_mad` only where knowledge's table fills a cell:** BT both stages, CH, CO, GR and ST rearing. CM, PK, RB, SK and WCT, and the other spawning stages, hold the same km in both, which repeats on five groups what #480's variants build found on one segmentation.
- **wet values most lines of these groups:** 19 (LARL) to 1,572 (LSKE) lines per group carry no flow after the fill, of 19 groups, against 26,099 of 26,099 in BULK on fwapg (`coverage_default_mad.csv`, `control_coverage.csv`).

