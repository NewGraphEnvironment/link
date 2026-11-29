# Rule flexibility — three configs, one pipeline, one CSV

**Verified:** 2026-11-29 (the mechanism and the three rules blocks were rebuilt with `lnk_rules_build()` from today's bundles; the BABL numbers were not re-run and keep their 2026-05 date) · **Issues:** link#69, fresh#180, fresh#182 · **Produced by:** `data-raw/rule_flexibility_demo.R` (BABL rollups, committed in `rule_flexibility_data.rds`), and `lnk_rules_build()` on a copy of `default`'s `dimensions.csv`.

This page demonstrates that link's habitat classification methodology is fully expressed in `dimensions.csv` cells. Three different models are produced from the same pipeline by swapping a small set of cells per config:

| config | what it expresses |
|---|---|
| **Use case 1** (`default`; the BABL numbers below are from `default` as it was in 2026-05) | linear `rearing_km` includes mainlines through L/W polygons; lake/wetland AREAS roll up via bucket flags |
| **Use case 2** | linear `rearing_km` excludes mainlines through L/W polygons; lake/wetland AREAS still roll up |
| **bcfishpass bundle** | strict partition matching bcfishpass's per-species access SQL; no polygon-area rollup at all |

The mechanism: stream-edge rules with `in_waterbody: false` (link#69 phase 1, [fresh#180](https://github.com/NewGraphEnvironment/fresh/issues/180)) plus L/W polygon rules with `area_only: true` ([fresh#182](https://github.com/NewGraphEnvironment/fresh/issues/182)) plus a `[1000, 1100]` mainlines edge filter on polygon rules. All three knobs surface as per-species columns:

- `rear_stream_in_waterbody` — `yes` = stream rule has no `in_waterbody` filter (matches inside AND outside polygons); `no` = stream rule emits `in_waterbody: false` (outside polygons only).
- `rear_lake_area_only` — `yes` = L polygon rule emits `area_only: true` (drives `lake_rearing` bucket flag only, excluded from main rear); `no` = L rule contributes to both.
- `rear_wetland_area_only` — same shape on the W rule.
- `rear_wetland_polygon` — emit the W polygon rule at all?

## The matrix

In the 2026-05 demo the three configs differed only in the cells listed below for the rear path (spawning rules, thresholds, barriers, breaks and observations were identical). That holds for use cases 1 and 2 (the second is `default` with three cells flipped); the `bcfishpass` bundle now also differs from `default` in thresholds, order-1 rearing exception and other cells, so it is a separate bundle, not a three-cell flip.

| species cohort | dial | use case 1 (default) | use case 2 | bcfishpass |
|---|---|---|---|---|
| rear_wetland=yes, rear_lake=yes species | `rear_stream_in_waterbody` | yes | **no** | **no** |
| | `rear_lake_area_only` | no | **yes** | no |
| | `rear_wetland_area_only` | no | **yes** | no |
| | `rear_lake` | yes | yes | **no** |
| | `rear_wetland_polygon` | yes | yes | **no** |

Bold cells are the flips from default. SK / KO are exempt (they're `rear_lake_only` species — the L rule is the rear classification, must continue matching the whole lake polygon).

## What the pipeline produces

BABL × CO under each config. Rollup numbers from the 2026-05 demo run (`compare_bcfishpass_wsg("BABL", cfg)`, since replaced by `lnk_compare_run()`); today's `default` would give different km (it adds connected-lake rules and a wetland floor), so read them as showing the size of the three cells' effect then:

| habitat | unit | use_case_1 | use_case_2 | bcfishpass |
| --- | --- | --- | --- | --- |
| spawning | km | 817.32 | 817.32 | 817.32 |
| rearing | km | 1388.90 | 1271.02 | 1271.02 |
| lake_rearing | ha | 54507.85 | 54507.85 | 0.00 |
| wetland_rearing | ha | 5786.74 | 5786.74 | 0.00 |

**bcfishpass parity** (bcfishpass.habitat_linear_co reference, identical for all configs):


| habitat | bcfp_value (km) | uc1 diff_pct | uc2 diff_pct | bcfp diff_pct |
| --- | --- | --- | --- | --- |
| spawning | 805.15 | +1.5% | +1.5% | +1.5% |
| rearing | 1289.90 | +7.7% | -1.5% | -1.5% |

The bcfishpass column also reports the parity comparison number (`diff_pct` against `bcfishpass.habitat_linear_co`). The other two configs are NewGraph methodology — no parity claim.

## Rules.yaml — the CO `rear` block per config

Rebuilt 2026-11-29 with `lnk_rules_build()` on `default`'s `dimensions.csv` and thresholds (`edge_types = "explicit"`), flipping only the three cells above for use case 2, and on the `bcfishpass` bundle's own files. The diff between configs is the durable proof: every model decision lives in a CSV cell, not in code. Today's `default` rules carry more than they did when the BABL numbers were produced: `near_river: no` on the river rule, `requires_connected: spawning` with a 10 km `connected_distance_max` on the wetland and lake rules, and a lake rule that admits lake and reservoir lines (`1000` to `1475`) with `thresholds: no`. Use case 1 below is today's `default`; its wetland-flow rule (`1050`, `1150`) no longer carries the `thresholds: no` flag the 2026-05 rules had (the cause was not traced here).

**use_case_1 (today's `default`)**

```yaml
CO:
  rear:
  - edge_types_explicit:
    - 1000
    - 1100
    - 2000
    - 2300
  - waterbody_type: R
    channel_width:
    - 0.0
    - 9999.0
    near_river: no
  - edge_types_explicit:
    - 1050
    - 1150
  - waterbody_type: W
    edge_types_explicit:
    - 1000
    - 1100
    requires_connected: spawning
    connected_distance_max: 10000.0
  - waterbody_type: L
    edge_types_explicit:
    - 1000
    - 1100
    - 1200
    - 1250
    - 1300
    - 1350
    - 1400
    - 1450
    - 1475
    thresholds: no
    requires_connected: spawning
    connected_distance_max: 10000.0
```

**use_case_2 (three cells flipped)**

```yaml
CO:
  rear:
  - edge_types_explicit:
    - 1000
    - 1100
    - 2000
    - 2300
    in_waterbody: no
  - waterbody_type: R
    channel_width:
    - 0.0
    - 9999.0
    near_river: no
  - edge_types_explicit:
    - 1050
    - 1150
  - waterbody_type: W
    edge_types_explicit:
    - 1000
    - 1100
    area_only: yes
    requires_connected: spawning
    connected_distance_max: 10000.0
  - waterbody_type: L
    edge_types_explicit:
    - 1000
    - 1100
    - 1200
    - 1250
    - 1300
    - 1350
    - 1400
    - 1450
    - 1475
    thresholds: no
    area_only: yes
    requires_connected: spawning
    connected_distance_max: 10000.0
```

**bcfishpass** (the first three rules: the order-1 rearing exception `channel_width_min_bypass`, then the river rule and the wetland-flow rule with its gradient cap; no wetland or lake polygon rule is emitted)

```yaml
CO:
  rear:
  - edge_types_explicit:
    - 1000
    - 1100
    - 2000
    - 2300
    channel_width_min_bypass:
      stream_order_min: 1
      stream_order_max: 1
      stream_order_parent_min: 5
      width_known_below_min: yes
  - waterbody_type: R
    channel_width:
    - 0.0
    - 9999.0
    channel_width_min_bypass:
      stream_order_min: 1
      stream_order_max: 1
      stream_order_parent_min: 5
      width_known_below_min: yes
    near_river: no
  - edge_types_explicit:
    - 1050
    - 1150
    thresholds: no
    gradient:
    - 0.0
    - 0.0549
```

## How to reproduce

**Do not run `data-raw/rule_flexibility_demo.R` on a database holding a build you want to keep.** It models BABL under each variant with `lnk_pipeline_run()`, writing into the default bundle's persist schema on the connected database and replacing that group's rows. Its output, `research/rule_flexibility_data.rds`, is committed. The rendering script (`data-raw/rule_flexibility_render.R`) has already replaced this page's placeholders with the tables, so a second render stops on the missing placeholders; edit the tables by hand if a re-run changes them.

To see the rules without a database, build each variant from a copy of `dimensions.csv` with `lnk_rules_build(csv, to, thresholds, edge_types = "explicit")` and diff the `rules.yaml` files (this is how the blocks above were made).

## Why this matters

bcfishpass models the same partition logic, but as `WHERE` clauses inside per-species access SQL templates. To audit a model variant, a reader has to read the SQL. link surfaces the same partition logic as a CSV table — readable in a spreadsheet, diffable in git. A new model variant is a CSV edit and a `lnk_rules_build()` invocation; no code change.
