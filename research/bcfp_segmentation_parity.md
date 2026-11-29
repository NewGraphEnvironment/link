# Where streams break: bcfishpass and link, step by step

**Verified:** 2026-11-29 (the bcfishpass side re-read at `smnorris/bcfishpass@620dbe4`: gradient classes, species lists, the 1990 date and the fixed 14-group list of the five access scripts, and the delete-non-minimal step of `01_model_access_natural.sh`; link's side re-read in `R/lnk_pipeline_prepare.R`, `R/lnk_pipeline_break.R`, the `bcfishpass` and `default` bundles' `parameters_fresh.csv`, `dimensions.csv` and `config.yaml`. The segment counts, break censuses and km figures are as measured on 2026-10-11 and 2026-10-27 and were not re-run) [Not re-read: the five-script table's habitat-lift column and the sentence that the CWF test workflow runs four models.] · **Issues:** #324, #326, #223, #396, #349 · **Produced by:** `data-raw/habitat_diff_segments.R`, `data-raw/breaks_diff.R`, `data-raw/logs/rearing_diff_324/` (`mechanism.R`, `breaks.R`), `data-raw/logs/segmentation_326/` · **Status:** the difference is explained; link breaks streams where bcfishpass does

## How bcfishpass breaks streams

`01_model_access_natural.sh`, run by `ng-prod.yaml` (the build our reference snapshot comes
from) with five models: `bt ch_cm_co_pk_sk ct_dv_rb st wct`. The CWF test workflow runs four,
without `ct_dv_rb`.

1. For each model, `model_access_<model>.sql` builds that model's barriers: its gradient
   classes, falls and subsurface flow, minus the barriers its own observation and habitat rules
   lift, in the groups its own rule allows.
2. It deletes every barrier with another barrier of the same model downstream, leaving the
   downstream-most per flow path. This runs **after** step 1's lifts.
3. `break_streams()` cuts the network at observations, then at each model's remaining barriers,
   then at `user_habitat_classification` endpoints, then at crossings.

The five scripts differ, and each difference changes where streams break:

| model | gradient classes | groups built in | observations that lift a barrier | lifts at | since | control table | habitat lifts |
|---|---|---|---|---|---|---|---|
| `bt` | 25, 30 % | BT present | BT, CH, CM, CO, PK, SK, ST | ≥ 1 | any date | no | BT + salmon + ST |
| `ch_cm_co_pk_sk` | 15, 20, 25, 30 % | any of CH, CM, CO, PK, SK present | CH, CM, CO, PK, SK | ≥ 5 | 1990 | yes | salmon |
| `st` | 20, 25, 30 % | ST present | salmon + ST | ≥ 5 | 1990 | yes | salmon + ST |
| `wct` | 20, 25, 30 % | WCT present | WCT | ≥ 1 | any date | no | none |
| `ct_dv_rb` | 25, 30 % | a fixed list of 14 groups (CCIRA, LDEN / UDEN, COWN), not presence | BT, DV, CT, RB | ≥ 1 | any date | no | any species |

## How link breaks them today

Since #326, `.lnk_pipeline_prep_minimal()` (`R/lnk_pipeline_prepare.R`), then `lnk_pipeline_break()`:

1. **Lifts match bcfishpass's per script.** The `bcfishpass` bundle's `parameters_fresh.csv`
   carries the BT, salmon, ST and WCT rows of the table above (`observation_threshold`,
   `observation_date_min`, `observation_species`, `observation_control_apply`); the five salmon
   rows are identical, so per-species sets equal bcfishpass's pooled model. The CT, DV and RB
   rows carry no observation columns, so the bundle lifts nothing for them (`.lnk_lift_rules()`
   reads only positive whole-number thresholds).
2. **Groups: by presence.** A break set is built for each species in `cfg$species` that
   `lnk_presence()` finds present in the group, with the salmon and `ct_dv_rb` group
   expansion. bcfishpass builds `ct_dv_rb` only in a fixed list of 14 groups; link has no such
   model.
3. **Reduction after the lifts.** Each species' set is gradient at its classes, falls and
   (bcfishpass bundle) subsurface flow, minus that species' rows in the group's
   `barrier_overrides`, plus every user-definite barrier. `fresh::frs_barriers_minimal()`
   keeps the downstream-most position per flow path, per species, never on the union. Only
   those positions, and the independent `falls`, `barriers_definite` and `subsurfaceflow`
   sources, break the network.
4. **Observation breaks by bundle.** The `bcfishpass` bundle breaks at every observation, as
   bcfishpass does; `default` only at each species' top observation per line (#396,
   `pipeline: observation_breaks`). The `bcfishpass` builds of BULK and PARS were unchanged by
   it: the same segment counts, the same census of break classes, and every parity value equal
   to #326's round 2. Record: `observation_breaks.md`.

Two residuals were named at #326 and measured at 0 on 2026-10-27, and have not been measured since. **Cross-group lifts:** the reduction lifts by the group's own overrides, while the access view lifts by every group's persisted rows, so where another group lifts its copy of a shared barrier and this group does not, that position would still prune the frontier above it here. Reading the persisted table at prepare time made segmentation depend on host and run order, so it was refused. Counted over the 11 cross-section groups, where 38 rows carry another group's override and each holder lifts too. Since 0.93.0 each gradient position has one holder and a group's working lift at a position equals the owner's (`RUNBOOK.md` §5, "One holder per position"), which closes most of this by construction; the province-wide count was never made. **Classify's scope:** classify's access gate reads the group's gradient barriers only, while the per-species sets span whole lines, so a frontier pruned by an out-of-group barrier is classify-accessible above it until `lnk_habitat_gate()` settles the persisted flags. Counted on PCEA BT and LFRA BT, CH, CO and ST.

## Measured since #326

`bcfishpass` config into a development `fresh` schema on the 11 cross-section groups, and `default` on PCEA,
FINA, PARS and LKEL, at link `21e0fea2` on fresh 0.43.0 (2026-10-27, round 2), not re-run since. Evidence is
`data-raw/logs/segmentation_326/` (its README).

| Group | link segments | bcfishpass segments | link-only breaks | bcfishpass-only breaks |
|---|---|---|---|---|
| BULK | 42,989 | 42,965 | 28 | 7 |
| ELKR | 38,245 | 38,214 | 33 | 4 |
| FINA | 28,650 | 28,650 | 0 | 0 |
| KISP | 30,873 | 30,852 | 22 | 1 |
| KOTR | 37,674 | 37,610 | 61 | 3 |
| LFRA | 27,612 | 27,442 | 158 | 2 |
| LKEL | 3,374 | 3,360 | 14 | 0 |
| MORR | 29,100 | 29,093 | 8 | 2 |
| PARS | 43,776 | 43,655 | 114 | 6 |
| PCEA | 37,972 | 37,957 | 15 | 0 |
| USKE | 27,255 | 27,268 | 1 | 15 |

- **The 454 link-only breaks have named sources:** falls 129, observations, crossings and habitat
  endpoints 320, gradient 4, user-definite 1. Before #326, PCEA alone had 68,118.
- **`default` segments drop 2.1 to 2.7-fold:** PCEA 106,079 → 39,566, FINA 70,329 → 30,136,
  PARS 97,537 → 46,341, LKEL 7,448 → 3,378.
- **Parity:** 120 of 122 pairs within tolerance, with accessible km 44 of 44 within 0.11 %. The
  two pairs over are BULK SK (parked). #223's FINA frontier at 3,834.78 m holds.
- **BT habitat, segment by segment:**

  | Group | Rearing link-only / bcfishpass-only (km) | Spawning link-only (km) |
  |---|---|---|
  | FINA | 0 / 0.06 | 4.6 |
  | PCEA | 0.1 / 1.2 | 1.8 |
  | PARS | 0 / 8.1 | 5.5 |
  | LKEL | 0 / 0 | 0 |

  The segmentation movement of 71–85 km per BT-only group is gone. PARS's 8.1 km are order-1
  lines the direct-child test in `frs_order_child()` leaves out (fresh#158; 10.7 km fail it).
  Before the exception it was −24.8 km. Link-only spawning is fresh's `>=` at exactly the minimum, kept (below).
- **Accessible segments that still hold a barrier more than 1 m inside them:** 27
  segment-species on 13 positions, BT 9. Each barrier is 1.07 to 1.43 m from its nearest break.
  This is the metre-rounded family of #349 (fresh#258). A first run also found barrier rows
  `lnk_barriers_unify()` dropped when `FWA_LocateAlong()` returned no point for a measure in
  FWA's millimetre segment gap (11 of 18 BT cases); that is fixed. 
- **The CH / CO / ST / WCT waterbody and edge filter** on the order-1 exception, which
  `frs_order_child()` does not apply, would turn away at most 2.7 km per species per group
  (BULK CH). In LFRA and KOTR it would turn away 0 km.

## Where they differ, and since when

| date | change | what it did to the breaks |
|---|---|---|
| 2026-04 (fresh#160) | per-model downstream-most reduction adopted (ADMS 27,443 → 677 barriers) | close to bcfishpass, but the reduction ran **before** lifts |
| 2026-05-01 (#96) | falls added to `break_order` | fixed a fall that bcfishpass breaks at (HORS blk 356357296); consistent with step 2, since the fall below it is lifted by the observations between them |
| 2026-05-03 (#45) | per-species derivation; presence filter deliberately **not** applied | the earlier hardcoded models were already unfiltered |
| 2026-07-03 (#223) | reduction dropped: every position breaks | fixed access (a reduction before lifts let a lifted main-stem barrier prune real tributary frontiers), but doubled segments: FINA 26k → 70k, PARS 48k → 97k, PCEA 34k → 106k, LKEL 3.4k → 7.4k |
| 2026-10-11 (#324) | first direct comparison of break positions | link holds all but 1 of bcfishpass's 24,393 PCEA breaks, plus 68,118 extra |
| 2026-10-27 (#326) | per present species, reduce the **post-lift** set | FINA: 28,650 segments against bcfishpass's 28,650, every one of 20,394 breaks held both ways |

#223 called its break set "matching bcfishpass, which segments at every gradient barrier" (a comment in `R/lnk_pipeline_prepare.R` before #326, and NEWS 0.44.0). Neither half was measured, and step 2 above contradicts the second: its checks were `accessible_km` within 0.05 % on 11 groups and 8 species, and spawning and rearing byte-identical before and after on LKEL only, a group with salmon present where the extra breaks move 1.4 km. Nobody compared break positions until #324.

## Why the parity numbers never showed it

- **Mapping-code parity is an exact-key inner join** (`R/lnk_compare_mapping_code.R`: merge on `blue_line_key` and the segment-start measure rounded to 3 decimals). Each bcfishpass segment joins only the link piece starting at the same measure, and link's extra pieces drop out. PARS BT 98.91 % after #223 was 43,600 joined rows of link's 97,538 segments.
- **`accessible_km` sums each side whole**, and agrees within 0.05 % (44 of 44). Extra breaks do not move access.
- **#223's habitat check ran on LKEL only**, where salmon are present and the extra breaks move 1.4 km. In PCEA, FINA and PARS they moved 71 to 85 km of BT rearing both ways (below).

Only an overlap join, which reconciles both networks, sees segment-level disagreement.

## What segmentation did to BT habitat before the present-species breaks

PCEA BT rearing read +1.87 % against bcfishpass after the lake-connection-line split, with accessible km in agreement (PCEA BT 5,003.0 / 5,003.4, -0.01 %), so the difference was in the `rearing` flag. The measurement was made on 2026-10-11 against the `fresh` schema as PCEA last modelled it (link 0.50.0, fresh 0.33.0), with the upstream SQL at `smnorris/bcfishpass@620dbe4` (model run 142).

**Method.** The two sides were segmented differently (PCEA: 106,079 link segments against 37,957, the same 14,315.7 km), so an exact join was wrong. `data-raw/habitat_diff_segments.R <WSG> <sp> <schema> <rearing|spawning>` cuts both networks into their measure-interval overlaps per `blue_line_key`, carries each side's attributes onto every piece, and stops unless the pieces cover both networks and link-only minus bcfishpass-only equals the flag-total difference (PCEA: 0.0 m and 0.0 km gaps). Pieces under 1 cm are dropped: within each side a segment's upstream measure can overshoot the next segment's start by up to 3.93 mm (inherited from FWA), and each overshoot makes a sliver that pairs the reach above one side's break with the reach below the other's. `mechanism.R` gives each disagreeing piece one mechanism, first match wins.

**Result.** BT `rearing` km, link minus bcfishpass, by mechanism (the rollup's `rearing` row, which leaves lake connection lines out; each total reconciles to the parity cross-section, PCEA 1,655.8 − 1,625.5 = +30.3 km):

| WSG | rear gradient | connectivity, split stream | connectivity, other | width exception | access | net | segmentation net | segmentation gross |
|---|---|---|---|---|---|---|---|---|
| PCEA | +21.72 | +4.51 | +3.52 | −1.22 | +1.80 | +30.33 | +26.22 | 70.8 |
| FINA | +12.21 | −25.25 | −0.06 | 0 | +0.23 | −12.88 | −13.04 | 73.4 |
| PARS | +19.28 | −9.48 | +0.21 | −24.78 | +0.94 | −13.83 | +9.81 | 84.9 |
| LKEL | +0.07 | +1.34 | 0 | 0 | +0.24 | +1.65 | +1.41 | 1.4 |

From `data-raw/logs/rearing_diff_324/<wsg>_bt_mechanism_net.csv`, scope `rearing`. Segmentation is rear gradient plus connectivity on a stream that carries its own gradient split; both move km both ways and the table nets them. "Connectivity, other" (at most 3.91 km gross, PCEA) is rearing where both segments pass the thresholds and the stream carries no gradient split of its own: a split on a neighbouring stream of the same cluster would explain it, but that is not shown.

**Segmentation was the cause.**

- link's breaks held almost all of bcfishpass's: of bcfishpass's breaks, 24,392 / 24,393 (PCEA), 20,378 / 20,392 (FINA), 30,699 / 30,733 (PARS) and 2,549 / 2,554 (LKEL) have a link break within 1 m. PCEA's 68,118 extra link breaks were gradient positions (29,959 at 25 / 30 %, 19,888 at 20 %, 18,254 at 15 %) plus 15 falls and 2 crossings.
- link built a break set for every species the config models, not filtered by presence, and fed every 15 / 20 / 25 / 30 % position in (#223). bcfishpass builds its 15 % (CH, CM, CO, PK, SK) and 20 % (ST, WCT) barriers only in groups where those species are present, and deletes non-minimal barriers before `break_streams()`. None of those species is present in PCEA, FINA or PARS (they hold BT, DV, GR and RB, PARS also KO), so bcfishpass never breaks at a 15 or 20 % position there. This document calls such groups **BT-only**; in LKEL, where CH, CO and ST are present, bcfishpass breaks at their minimal positions.
- The 25 / 30 % extras lie above BT's own frontier and do not touch BT habitat.

**How finer segments moved habitat.**

- **Rear gradient.** A threshold is tested on a segment's average gradient. Where link split one bcfishpass segment, its pieces sat either side of the average, so some passed `rear_gradient_max` where the parent failed and some failed where it passed.
- **Spawning** moved the same way, plus one rule difference. In PCEA (link 925.7 / bcfishpass 918.5 km), 7.30 of the 9.29 link-only km and all 2.05 bcfishpass-only km were spawn-gradient flips at 0.0549. Another 1.78 km lie on segments whose width is exactly 2.0 m: bcfishpass spawns on width > `spawn_channel_width_min`, fresh on width ≥ it (4.54 km in FINA, 5.27 in PARS). Rearing's width test is `>=` on both sides.
- **Connectivity.** Both sides keep rearing only in clusters connected to spawning, so a flip carries along the stream. Joining (PCEA blk 359497146): link broke at 3,051 m at a 15 % position, its 2,771 to 3,051 m piece (4.3 %) spawned and bcfishpass's 2,771 to 3,329 m segment (7.2 %) did not, so link reared 2.75 km on the stream and bcfishpass none. Cutting (FINA blk 359421737): link carved 1,036 to 1,267 m (13.6 %) out of bcfishpass's 393 to 1,267 m segment (10.2 %), splitting the cluster and cutting 5.5 km of rearing above it from 0.39 km of spawning at the mouth.

**Two smaller mechanisms.**

- **bcfishpass's order-1 width exception.** Its BT, CH, CO, ST and WCT rearing admits an order-1 line with parent order ≥ 5 whose channel width is below the minimum (`load_habitat_linear_bt.sql`, lines 90 to 97 at the pinned commit). The exception sits inside `channel_width <= max`, so a NULL width is never admitted: of PCEA's 3,306 such bcfishpass segments, 3,236 have no width and none of them rears. It was −8.37 km on PCEA's connection lines (offset by +0.17 km of link-only rearing; two 1450 lines, blks 359386479 and 359555604, in a lake on an order-9 stem), 1.22 km in the `rearing` row, and 24.78 km on 54 lines in PARS, none of them connection lines. The `bcfishpass` bundle takes the exception since #326 (see "Decisions in force").
- **Access.** Three PCEA segments (1.8 km) whose downstream end is a subsurface-flow (1410) or falls barrier rear in link: its classify-time `accessible` is TRUE there, while `streams_access` and bcfishpass read 0. FINA, PARS and LKEL have under 1 km each. Cause not established; the later habitat gate (#349) settles the persisted flags on `streams_access`.

At group level link on the `bcfishpass` config reproduced BT rearing to within 0.5 to 1.9 % in these four groups, and under that segmentation alone moved 71 to 85 km of the `rearing` row per BT-only group in both directions (LKEL, with salmon present: 1.4 km).

Caveat: the two persist schemas (`fresh`, `fresh_default`) do not share one segmentation, so a join of the two configs on `id_segment` is invalid unless both sides are checked to come from the same segmentation.

## Decisions in force

The `bcfishpass` config is there to match bcfishpass step by step wherever link can; decided 2026-10-11 and implemented at #326's gate (2026-10-26 and 2026-10-27).

- **Both configs break where bcfishpass does:** in the groups each model's own rule allows (the "groups built in" column), the access barrier set after observation and habitat lifts, reduced to the downstream-most position per flow path. `default` breaks for its own present species (GR and KO at 15 %, RB), so the two configs no longer share one segmentation. A break above a species' first barrier changes nothing for that species, so there was no reason for `default` to differ; #223's failure was reducing the pre-override set, not reducing as such.
- **The `bcfishpass` config takes bcfishpass's order-1 width exception, with fresh's width and gradient tests and not bcfishpass's waterbody and edge-type filter for CH, CO, ST and WCT** (at most 2.7 km per species per group; `data-raw/logs/segmentation_326/order1_waterbody_filter.log`). `bcfishpass/dimensions.csv` sets `rear_stream_order_bypass` to `yes` for BT, CH, CO, ST and WCT; `default/dimensions.csv` sets it to `no` for every species. fwapg models no width on order 1 (`stream_order > 1` in its channel width SQL; PARS order 1: 552 field-measured, 4 river-polygon, 19,184 NULL, 0 modelled), so the exception admits order-1 lines only on a measured width. Whether `default` takes it, on measured widths only, is a separate decision, not made.
- **Spawning size minimum: both configs test `>=`; bcfishpass tests `>`**, so a segment at exactly the minimum spawns in link and not in bcfishpass (BT at 2.0 m: PCEA 1.78, FINA 4.58, PARS 5.49 km link-only). In the 11 persisted groups widths sit at two decimals (7,043 segments at exactly 2.0 m, the next width 2.01; 2,549 at 4.0 m, next 4.01), so a bundle minimum 0.005 above bcfishpass's would reproduce `>` with no fresh change. Decided 2026-10-27 (operator): not done, because it is parity only and the bundle's thresholds stay bcfishpass's values. Recorded as an intentional departure in `research/default_vs_bcfishpass.md`, §6.
