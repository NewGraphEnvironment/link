# Lake and wetland rearing, and what `rearing_km` counts

**Verified:** 2026-11-29 (the distances and species set read from `inst/extdata/configs/default/dimensions.csv`; the single predicate and the km splits read from `R/lnk_rollup_wsg.R` and `R/lnk_aggregate.R`; the 2026-10 measurements carried as measured and checked in part against the committed READMEs of `lake_connection_317` and `lake_connection_319`; the upstream bcfishpass lines are cited at their pin and were not re-read) · **Issues:** #310 (lake and wetland rearing connected to spawning; fresh#240), #317 (lake connection lines), #319 (one meaning of `rearing_km`), #316 (wetland construction lines, measured and left out), #478 (`lnk_aggregate()` on `fresh::frs_aggregate()`) · **Produced by:** the fresh repository's `bucket_connected_240` log directory (the distance ladder); `data-raw/logs/lake_connected_310/` (the change on one segmentation); `data-raw/logs/lake_connection_317/` (`measure.R`, `summarise.R`, `rollup_check.R`, `parity_bcfishpass.R`); `data-raw/logs/lake_connection_319/` (`parity_crosssection_{before,after}.txt`, `score_schemas_connection_km.csv`) · **Status:** `default` keeps a lake or wetland polygon for rearing only within 10 km of same-species spawning; lake connection lines stay in the `rearing` flag and are reported apart in every rollup, including `lnk_aggregate()`

## Values in force

| What | Setting |
|---|---|
| `rear_lake_connected_distance_max`, `rear_wetland_connected_distance_max` | 10,000 m for BT, CH, CO, ST, WCT and RB (lakes and wetlands); GR lakes only; CT and DV carry the values but are inert (no thresholds row, so no rules); SK and KO have none (their spawning is anchored to their lake rearing) |
| Which rule carries it | `requires_connected: spawning` with `connected_distance_max` on the **first** rear L / W rule only |
| Lake centrelines | the additive L rule admits lake and reservoir lines (`1000/1100/1200/1250/1300/1350/1400/1450/1475`) with `thresholds: false`, so they count in `rearing` |
| The km split | `rearing_km` leaves lake connection lines (edge 1450 in a lake or reservoir polygon) out; `rearing_lake_connection_km` carries them (`lnk_rollup_wsg()`, `lnk_aggregate()`, the validator's cost) |
| One predicate | `.lnk_sql_lake_connection()` (`R/lnk_rollup_wsg.R`): a lake-polygon line with `edge_type = 1450`, NULL-safe |

## Lake and wetland rearing connected to spawning

**The question.** A species' `lake_rearing` / `wetland_rearing` bucket used to keep every accessible polygon over its size floor, whether or not that species spawns anywhere near it. fresh v0.37.0 lets the first rear L / W rule keep a polygon only where same-species spawning lies on it or within `connected_distance_max` metres up- or downstream. The bundle states the distance (operator, 2026-10-06: "reasonable number stated in rules").

**What the distance is for.** It tests whether a polygon sits in a species' spawning network; it is not a cap on how far fish move, and movement distances in the literature are all longer. Juvenile coho move up to 38 km downstream to winter rearing in beaver ponds, off-channel ponds and side channels with the first fall freshets (Scarlett and Cederholm 1984, in Pollock et al. 2004) and from the main river into ponds in autumn (Peterson 1980, 1982, in Swales and Levings 1989). Adfluvial bull trout, rainbow trout and grayling rear in natal tributaries and move to lakes, with spawning migrations of tens of kilometres (Lake Billy Chinook / Metolius bull trout; Francois Lake rainbow recruitment from its tributaries). Any cap under about 10 km is conservative for every species here. bcfishpass's only precedent is SK's 3 km between lake and spawning, a spawning-side test.

**The ladder** (fresh, NATR BT, buckets area-only, km of polygon lines):

| distance | lake km | wetland km |
|---|---|---|
| unconnected | 521.4 | 1,287.3 |
| 0.5 km | 486.6 | 870.3 |
| 1 km | 495.9 | 954.9 |
| 3 km | 514.5 | 1,190.9 |
| 10 km | 517.4 | 1,265.3 |

Above 3 km the lake curve is flat (+0.6 %); wetlands still gain 6 % from 3 to 10 km.

**Value: 10,000 m for every species, lakes and wetlands**: the largest distance measured and still under every movement distance above; the literature gives no basis for a number per species, so one number keeps the departure legible; per-species and per-type columns exist so a calibrated value can replace it cell by cell. It applies to every species in `default`'s additive rear branch with lake or wetland rearing: BT, CH, CO, GR (lakes only), RB, ST and WCT (operator, 2026-10-07). SK and KO are unchanged: a rearing test anchored on spawning would be circular for them, and the builder refuses it. **Uncalibrated:** neither the value nor the per-species sameness is scored on observations.

**Hectares and centreline km follow different tests.** The distance filters only the bucket. Lake centrelines reach `rearing` through the L rule and then through the rearing cluster pass like any stream: kept when spawning lies anywhere upstream (no distance), or downstream within the bridge limits. RB has `cluster_rearing = FALSE`, so its lake centreline km follow no spawning test at all. The divergence therefore runs both ways (hectares kept with km dropped, and km kept with hectares dropped; at most 14 polygons per species); `lake_connected_310/` counts both.

**Measured** on one segmentation (ADMS, NATR; #311's scratch builds re-classified at main and at the branch): spawning is unchanged for every species and SK / KO are row-identical. Rearing rises by the lake centrelines: +237 to +255 km per species on ADMS (SK and KO 0) and +408 to +525 km on NATR (BT +525.4, of which 508.6 are lake lines and 10.5 are stream rearing that lake lines reconnect to a cluster). Adams Lake alone holds 211.6 km of ADMS's lake km, 148.8 km of it 1450 connection lines joining tributaries to the main flow across the lake, so lake km ran at about three times the main-flow length; against bcfishpass ADMS CH went from +14 % to +91 % rearing and CO from +3 % to +75 %. The buckets move little at 10 km (NATR BT lake 20,826 → 20,739 ha, wetland 17,128 → 16,772 ha; CO on ADMS gains 52 lakes under 2 ha). fresh's `lake_rearing` bucket reads `fwa_lakes_poly` only, so reservoir lines rear but are never `lake_rearing` (fresh#250, 2026-10-07; not re-checked against current fresh).

## Lake connection lines: in `rearing`, out of the km

**The question.** #310 admitted every line in a lake polygon to `default`'s rear L rule. The FWA connectors among them (1450, "Construction line, connection") join each tributary mouth to the lake's main-flow line (1200). They are not a flow path, so a lake's km grew with its tributary count. Should they count?

**Two jobs, one flag.** fresh's `rearing` flag both decides connectivity (`cluster_rearing` joins adjacent rearing segments and 1450 joins inlet rearing to the lake) and is what the rollups sum. Taking 1450 out of the rule would fix the km but could cut inlet rearing off from spawning past the lake.

**Decision (operator, 2026-10-08): lake km are flow lines. Connection lines stay in the flag and the rollups report them apart.** The rules are unchanged, nothing re-classifies, clustering is untouched; `rearing_lake` km are lake flow lines only and `rearing` km leave connection lines out. **Construction flow lines are not connectors:** 1400 ("other flow / inferred connection") stays in the km (operator, 2026-10-08), and in wetlands it is usually the only line through the polygon (#316, 15,484 km of construction lines lie in wetlands, 97 % with no width, at most 156 km would become BT rearing). The rule applies on both sides: bcfishpass counts connection lines too (BT 65.9 km on ADMS and 88.1 km on NATR in `fresh.streams_vw_bcfp`; SK the same lines link does).

**Measured** (ADMS, NATR, #310 run B; km):

| group | species | rearing old → new | connection | vs bcfp old → new |
|---|---|---|---|---|
| ADMS | BT | 784.9 → 620.7 | 164.2 | +16.4 % → +2.0 % |
| ADMS | CH | 588.9 → 428.3 | 160.7 | +91.1 % → +38.9 % |
| ADMS | CO | 614.5 → 451.9 | 162.6 | +75.0 % → +28.7 % |
| ADMS | SK | 229.9 → 70.8 | 159.1 | 0.0 % → 0.0 % |
| NATR | BT | 3,985.5 → 3,710.4 | 275.0 | +29.8 % → +24.4 % |
| NATR | KO | 345.4 → 132.4 | 213.0 | — |

Lake 1400 is at most 1.4 km of rearing (NATR RB), so leaving it in moves only NATR BT and RB. **ADMS CH and CO stay above bcfishpass**, which has no CH or CO lake rearing there; what remains is lake flow lines (Adams Lake's 62.8 km of 1200 among them), #310's position that lakes rear CH and CO. **SK and KO rearing km fall sharply** because their lake rearing is mostly 1450: SK by 55–95 % on the seven groups measured (ADMS 69 %; on the bcfishpass config BULK 59 %, NECR 55 %, CHWK 77 %, NASR 79 %, THOM 83 %, QUES 95 %), KO by 62 % on NATR. On the bcfishpass config SK rearing reads 0.0 % against the reference in BULK, CHWK, NASR, NECR, QUES and THOM, connection km equal on both sides to within 0.3 %; the pinned CH / CO / ST bands (BBAR, THOM, MFRA) do not move. Applying the rule to link alone would have read SK as −69 %. What does not move: the flags, spawning, the buckets, and connectivity of inlet rearing (unchanged; dropping 1450 from the rule would be the experiment that needs it).

## One meaning of `rearing_km`

**Decision (operator, 2026-10-08): one meaning in link's group rollups.** `lnk_rollup_wsg()`'s default `rearing_km` leaves lake connection lines out and `rearing_lake_connection_km` carries them, so the validator's cost reads the split too. `data-raw/parity_crosssection.R` and `data-raw/wsg_vignette_data.R` apply `.lnk_sql_lake_connection()` to `fresh.streams_vw_bcfp`. `lnk_aggregate()` splits the same way since its rebuild on `fresh::frs_aggregate()` (#478): its `rearing_km` leaves connection lines out and `rearing_lake_connection_km` carries them (the earlier note that its per-crossing default still summed the flag is retired). The older one-off scripts with their own SQL (`data-raw/compare_adms.R`, `data-raw/exp_gradient_extra_breaks.R`) still sum the flag.

**Capture still reads the flag.** bcfishobs A / B records inside a lake or reservoir polygon (local fwapg, 2026-10-08):

| species | in a lake | on 1450 | on 1200 |
|---|---|---|---|
| BT | 146 | 94 | 44 |
| CO | 445 | 124 | 301 |
| RB | 1,357 | 710 | 624 |
| KO | 354 | 282 | 67 |
| SK | 270 | 128 | 139 |

About half sit on a connection line because a lake fish is matched to the nearest line; they are evidence for the lake, not the line, so capture keeps them and cost does not.

**Parity cross-section** (bcfishpass config, BT rearing km, link / bcfp, `parity_crosssection_{before,after}.txt`):

| group | before | after | connection km (link / bcfp) |
|---|---|---|---|
| FINA | 2845.6 / 2858.5 (−0.45 %) | 2452.1 / 2464.9 (−0.52 %) | 393.6 / 393.6 |
| PARS | 2575.1 / 2588.9 (−0.53 %) | 2565.3 / 2579.2 (−0.54 %) | 9.8 / 9.8 |
| PCEA | 2023.5 / 2001.4 (+1.10 %) | 1655.8 / 1625.5 (+1.87 %) | 367.7 / 375.9 |
| LKEL | 222.8 / 221.1 (+0.75 %) | 211.3 / 209.7 (+0.79 %) | 11.5 / 11.5 |

25 of 25 pairs pass both times; accessible and spawning do not move. PCEA's gap widens because link carries 8.2 km fewer connection lines in BT rearing than bcfishpass there.

**Upstream bcfishpass counts connection lines as rearing and has no rule that sets them apart** (read at `smnorris/bcfishpass@620dbe4`, model run 142, 2026-10-07, `v0.7.15-50-g620dbe43`). SK (`model/02_habitat_linear/sql/load_habitat_linear_sk.sql:6-28`): rearing is every segment in a lake or reservoir of at least `rear_lake_ha_min`, whatever its edge type. BT (`load_habitat_linear_bt.sql`, "REARING ON SPAWNING STREAMS"): a gradient plus channel-width / MAD test with no waterbody or edge-type filter. The per-crossing totals (`load_crossings_upstream_habitat_01.sql:73-86`) sum `length_metre` where `rearing_<sp> > 0`; the WCRP views also sum the flag, their only edge-type special case being wetland flow (1050) at half length. No SQL in the repo names edge 1450. These files last changed upstream on 2026-04-16 (`50688d5`). So link on the `bcfishpass` config still reproduces bcfishpass at segment level, and a bcfishpass-published rearing km equals link's `rearing_km + rearing_lake_connection_km`.

**The earlier scores keep their numbers for the species they scored.** BT, CH, GR and RB rear on no connection line in any #284 / #300 / #302 / #305 score schema, and #284's `habitat_change.csv` reproduces 36 of 36 under the new default. SK and KO do (KO KOTL about 310 km), so a re-score would move the in-sample KO cost rows; no verdict reads them. The validation baseline moves for BT: it scored the bcfishpass config, whose BT rear rule admits connection lines ([`habitat_validation.md`](habitat_validation.md), "Baseline").
