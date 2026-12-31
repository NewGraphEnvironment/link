# Rules that admit stream and wetland lines to `rearing`

**Verified:** 2026-11-29 (the values in force read from `inst/extdata/configs/default/dimensions.csv`, `parameters_habitat_thresholds.csv` and `rules.yaml`, and the emission logic from `R/lnk_rules_build.R`; the measured tables checked against the committed `wetland_door_364/README.md` and `order1_327/README.md`; the wetland-floor numbers carried as measured on 2026-10-07 and not re-run) · **Issues:** #311 (the wetland floor; fresh#237, fresh#240), #364 (through-wetland lines and the near-river pair; fresh#262, fresh#263), #327 (the order-1 exception), #324 and #326 (bcfishpass's exception), #346 (CH's tuned flow floor) · **Produced by:** `data-raw/logs/wetland_floor_311/` (`run.R`, `summarise.R`, `obs.R`, README with the full tables); `data-raw/habitat_variants_build.R` / `_score.R` with `variants_364.csv`, `wsg_roles_364.csv` and `data-raw/logs/wetland_door_364/summarise.R` → `data-raw/logs/wetland_door_364/`; `variants_327.csv`, `wsg_roles_327.csv` → `data-raw/logs/order1_327/` · **Status:** `default` rears through-wetland lines through the stream door; CH's near-river pair applies to those lines only; the order-1 exception is declined in `default`

## Values in force

From `default`. `default_tuned` has its own `dimensions.csv` since #480, `default`'s with CH's `rear_near_river` at `both` ([`habitat_thresholds.md`](habitat_thresholds.md)). The rules are built by `lnk_rules_build()`; `rules.yaml` is what fresh reads.

| What | Setting in `default` |
|---|---|
| Wetland floor `rear_wetland_ha_min` | 1 ha for BT, CH, RB, ST, WCT (and the inert CT, DV); CO none (removed with #310); a floor sits on the W polygon rule over mainlines 1000 / 1100 |
| Through-wetland lines (FWA 1050 / 1150) `rear_wetland_flow` | `stream` for BT, CH, CO, ST, WCT, RB (and CT, DV): the line rears where it would as a stream; GR `free` (no wetland rule); CM, PK, SK, KO `free` with no wetland rule (`rear_wetland = no`) |
| Near-river pair | CH only: `rear_river_measure = model`, `rear_river_discharge_min` 3 m³/s, `rear_river_channel_width_min` 15 m (the pair is a width under `cw`), `rear_river_distance_max` 1,000 m; `rear_near_river = wetland_flow` (the pair applies to the 1050 / 1150 rule only) |
| Order-1 exception `rear_stream_order_bypass` | `no` for every species; the `bcfishpass` bundle sets `yes` for BT, CH, CO, ST and WCT |

## The wetland floor on `rearing`

**What changed.** fresh v0.38.0 gates `rearing` on a W rule's `wetland_ha_min` (before, only the `wetland_rearing` bucket used it); link pinned v0.39.0, so `default*` rearing narrowed with no config change. The 1050 / 1150 wetland-flow rear rule had no floor of its own: on NATR BT it held 26.6 km of rearing in wetlands under 1 ha. **Operator call (2026-10-07): a declared `rear_wetland_ha_min` bounds both wetland rear rules**, so `lnk_rules_build()` put it on the wetland-flow rule too, as a W rule placed after the polygon rule (fresh takes the first W rule as the bucket and `requires_connected` anchor).

**What stands today.** The floor on the 1050 / 1150 rule applies only where that rule does not inherit the species' stream tests: the builder skips it when `rear_wetland_flow = stream` ("the stream door has no floor: it tests the line as a stream, and the floor stays on the W polygon rule"). Every wetland-rearing species in `default` is on the stream door, so in `default` the floor bounds only the W polygon rule over mainlines 1000 / 1100 (`rules.yaml`). The measurements below were taken on the earlier, floored wetland-flow rule.

**Measured** on one segmentation per group (NATR, PARS, BULK, ADMS), three runs: A fresh 0.36.2 with the old rules; B fresh 0.39.0 with the old rules; C fresh 0.39.0 with the floored rules.
- **A → B, fresh alone:** reproduces five of fresh's six published numbers exactly (the sixth, sub-floor wetland-flow km, fresh gives as an upper bound: 26.6 here, about 26.4 there). `rearing` loses at most 75 segments / 3.6 km (PARS RB) and no observation species-location. The buckets roughly double (NATR BT lake 310 → 521 km, wetland 684 → 1,287 km).
- **B → C, the floor on the wetland-flow rule:** wetland-flow rearing in sub-floor wetlands goes to 0. Largest losses NATR RB −46.7 km, NATR BT −34.1, PARS RB −28.0, PARS BT −26.2, BULK ST −23.8. Part of the loss is on other edges: rearing `cluster_rearing` no longer connects to spawning once the sub-floor link is gone (17.4 of BULK ST's 23.8 km, 6.8 of NATR BT's). 3 of 2,265 species-locations on rearing are lost. Against bcfishpass rearing km the departure moves by at most 1.1 points (NATR BT +13.8 % → +12.7 %, PARS BT +1.7 % → +0.6 %).

**Reading.** Across the four groups the floor removed 198.8 km (2,078 segment-species) of rearing, and observations sit on 3 of those species-locations, so fish observations barely use the small-wetland rearing it removes. The floor's value (1 ha) was not calibrated; BT's notes cite beaver complexes, often small, which are exactly what it removes. Calibrating it on observations is open.

**Caveats.** Province-wide, 40 edge-1050 lines (about 6.6 km, 2026-10-07) have no `waterbody_key`, which a W-typed rule drops. The wetland-flow rule is written as edge codes in both `edge_types` modes since #364; before it, `"categories"` mode matched no FWA line. Mainlines (1000 / 1100) in sub-floor wetlands still rear through the stream rule, which has no waterbody test (0–0.62 km per floored species).

## Through-wetland lines and the near-river test

**The question.** Before #364 `default` reared every through-wetland line (FWA 1050 / 1150) a species could reach, with no slope, size or distance test. The wanted rule: such a line rears where it would as a stream, meaning slope in range and either big enough or within a short distance downstream of a large river. For CH the tuned values (#346) are a flow of at least 0.75 m³/s, or a river of at least 3 m³/s within 1 km.

**What was built.** `rear_wetland_flow = stream` makes the 1050 / 1150 rule inherit the species' gradient, size and near-river pair. The pair is a threshold (fresh 0.42.0), measured by channel width under `cw`; 3 m³/s converts to **15 m**, the narrowest well-populated width bin whose median fwapg discharge reaches it (`data-raw/query_mad_width_equivalent.R`). `rear_near_river` scopes it (`both`, `stream` or `wetland_flow`); `lnk_rules_build()` writes no numbers, only `near_river: false` on rules outside the scope, and always on river-polygon rules. The `bcfishpass` bundle gives CO `rear_wetland_flow = gradient`.

**Scored** on ADMS, BULK, CHWK, CLWR and SQAM: 291 CH locations, all held out from the choice of values; floor of record `expected`.

| Arm | Added km (found / expected) | Removed km (found / expected) | Net km | Locations captured (of 291) |
|---|---|---|---|---|
| stream door, no pair | 3.3 (0 / 0.2) | 43.1 (0 / 3.1) | −39.8 (−1.2 %) | 260 |
| pair, scope `both` | 275.6 (1 / 19.5, ratio 0.05) | 31.2 (0 / 2.2) | +244.3 (+7.1 %) | 261 |
| pair, scope `wetland_flow` | 4.3 (0 / 0.3) | 31.2 (0 / 2.2) | −27.0 (−0.8 %) | 260 |
| pair, scope `stream` | 274.4 (1 / 19.4) | 43.1 (0 / 3.1) | +231.3 (+6.7 %) | 261 |
| pair by discharge, 3 m³/s, filled | 61.4 (0 / 4.3) | 38.9 (0 / 2.8) | +22.5 (+0.7 %) | 260 |
| pair by order 5 | 290.9 (2 / 20.5, ratio 0.10) | 31.0 (0 / 2.2) | +259.9 (+7.6 %) | 262 |

- **The door alone** removes 43.1 km of CH rearing (0 locations found, 3.1 expected) and keeps capture at 260 of 291. On `cw` groups CH's size test is a width of 1.5 m, so the door keeps 83 to 95 % of through-wetland CH rearing in four groups (58 % on SQAM). The issue's province-wide 10,197 → 2,338 km was with the 0.75 m³/s floor, which is #346's `rear_mad_min`, not `default`'s width.
- **The pair on every stream rule** adds 275.6 km with 1 location against 19.5 expected (ratio 0.05): refused. **On through-wetland lines only** it adds 4.3 km (0 found, 0.3 expected) and decides nothing either way.
- **The ladders**, holding scope `both`, read the same way: each anchor (the pair at its tightest, 30 m or 250 m) admits 158 to 196 km with at most one location against 10 to 13 expected; every later step is underpowered.

**Decision (operator, 2026-10-21):** `default` takes the stream door for BT, CH, CO, ST, WCT, CT, DV and RB; CH's pair applies to its 1050 / 1150 rule only (`rear_near_river = wetland_flow`), the rule the issue stated, and on these groups neutral.

**Lines of edge type 1200 and 1400 inside a wetland reach no rear rule in `default`, by the owner's decision** (#316, 2026-11-23). Of the 15,484 km of them measured in October 2026, 97 % have no channel width: through the stream door at most 156 km would become BT rearing, and admitting them as lakes are admitted would rear about 15,000 km on no evidence of width or slope.

**Open.** CO's door scores no bands here (CO's known rearing reaches sit in these groups); it costs 67.9 km (−1.7 %) and no capture. Whether a lake's flow line counts as "a river" under each measure is a fresh biology question (fresh#262). The W polygon rule still admits 1000 / 1100 mainlines in wetlands of at least 1 ha with no size test (CH 2.5 to 142.0 km per group; `rear_wetland_area_only`'s call). CH's 0.75 m³/s flow floor and CO's pair are #346's.

## Order-1 streams off large rivers on a measured width

**The question.** bcfishpass rears an order-1 line whose parent is order 5 or more when its channel width is below the rearing minimum, for BT, CH, CO, ST and WCT (`smnorris/bcfishpass@620dbe4`, `load_habitat_linear_bt.sql`). fwapg models no width for order 1 (`WHERE s.stream_order > 1` in its `channel_width.sql`), so the exception admits only field-measured or river-polygon widths. Does `default` take it?

**Why fwapg leaves order 1 out was not found.** The Thorley & Irvine (2021) channel-width appendix in Zotero drops only widths of 0 or over 300 m, catchments under 0.1 ha and negative gradients; the 2021b memo has no stored file. a research note in the fresh repository (`fwapg_channel_width.md`) finds the regression itself is not order-limited.

**Scored** with the rule fixed before the build (a band expecting fewer than 10 locations under `--floor=expected` declines), each arm one species' `rear_stream_order_bypass = yes` on `default`:

| Arm | Added rearing km | Locations found / expected |
|---|---|---|
| BT order-1 | 21.4 (BULK 19.1, ADMS 2.3; CHWK, FINA, PCEA, SQAM 0) | 0 / 1.4 |
| CH order-1 | 11.7 (BULK 11.7, ADMS 0.02) | 0 / 0.8 |
| ST order-1 | 12.8 (BULK) | 0 / 1.1 |
| CH near-river pair at `both` (the wider door) | 272.9 (BULK 145.9, SQAM 54.3, CHWK 43.1, ADMS 18.3, CLWR 11.4) | 1 / 19.1 |

BT also adds 15.8 km in PARS (in-sample, 0 of 1.5). It adds nothing in FINA or PCEA, where #324 found bcfishpass's exception moved BT on the `bcfishpass` config: `default` already rears those lines, or they have no measured width. The CH pair row reproduces #364's refusal.

Every order-1 band is underpowered, so **`default` declines the exception** (owner, 2026-11-23; the `bcfishpass` bundle keeps it), and it is small: at most 0.6 % of a species' rearing in any group. A rules change that leaves the species set alone reaches no output token (`cfg$species` is in the `acc` payload and the bypass adds no species), so adopting it later needs a re-model but no token.
