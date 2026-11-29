# bcfishpass methodology — canonical reference

**Verified:** 2026-11-29 · **Issues:** #51, #130, #223, #310, #317, #326, #364 ·
**Produced by:** a read of the per-species `model/02_habitat_linear/sql/load_habitat_linear_<sp>.sql` files in a local bcfishpass checkout (`7f444f1b`, not the pinned reference build); the `bcfishpass` and `default` bundles' `dimensions.csv` and `config.yaml`; `R/lnk_compare_rollup.R` and `R/lnk_compare_run.R`; a read-only count of FWA edge types and of a persisted group's `streams` on the local database. Not re-checked: the stated reasons for the choices (biology, not code), and bcfishpass's behaviour at the pinned reference build.

bcfishpass's per-species classification logic, the dimensions link sets to match it, and the methodology
choices made or deferred. How the comparison is made is in `research/bcfishpass_comparison.md`; how
each bundle departs is in `research/default_vs_bcfishpass.md`; the per-group parity results are in
`research/bcfishpass_parity.md`; the 2026-04 per-column audit that set the waterbody dimensions is
`research/dimensions_audit.md` (historical).

## Reading the rollup

The rollup has one row per (config, group, species, habitat type). Two `config` values mean two
different questions:

| `config` | meaning | use |
|---|---|---|
| `bcfishpass` | link's `bcfishpass` bundle against bcfishpass's `habitat_linear_<sp>` | parity test: `diff_pct` near 0; a row over 5 % is a defect to investigate |
| `default` | link's `default` bundle against the same table | methodology comparison: the difference is intentional; its size says how much more or less habitat the bundle credits |

When discussing a parity gap, cite the `bcfishpass` rows (`research/bcfishpass_parity.md`); when
discussing a departure of the `default` method, cite the `default` rows. The rollup is
`lnk_compare_rollup()` (a reader of persisted state) and `lnk_compare_run()`. The dated CSV slices
once saved under `data-raw/logs/` came from a retired `tar_make()` driver and are not produced now.

## Rollup query asymmetry on `lake_rearing` / `wetland_rearing`

The two hectare metrics filter differently on each side (`lnk_compare_rollup()`, `lnk_compare_run()`):

| side | filter |
|---|---|
| link | `h.lake_rearing IS TRUE` (a boolean set only where the species' rules have a lake rear rule), joined to the lake and reservoir polygon tables on `waterbody_key` |
| bcfishpass | `h.rearing IS TRUE` on segments whose `waterbody_key` matches the polygon table |

Where a species has no lake rule in the bundle, link's flag is false everywhere and the hectares are 0,
so a -100 % row against bcfishpass is not a parity defect: bcfishpass counts rearing segments that
happen to sit in a lake. Filter out `lake_rearing` and `wetland_rearing` rows for a species and bundle
whose lake or wetland dimension is `no`, or read them as information only. The same asymmetry holds
for wetlands. Making the bcfishpass-side query apply the same per-species gate is a possible
follow-up, not a blocker.

## Per-species rear-rule waterbody filter

Read from the "REARING ON SPAWNING STREAMS" insert of each `load_habitat_linear_<sp>.sql`, and matched
to the `bcfishpass` bundle's `dimensions.csv`:

| species | rear-rule waterbody filter | edge types | wetland flow (1050/1150) | dimensions |
|---|---|---|---|---|
| BT | none (no waterbody and no edge filter) | all | yes | `rear_all_edges = yes` |
| CH | strict: `wb='R' OR (wb IS NULL AND edge IN list)` | 1000/1100/2000/2300 | no | `rear_stream_in_waterbody = no` |
| CM | no freshwater rearing | none | none | `rear_no_fw = yes` |
| CO | permissive: `wb='R' OR wb IS NULL OR edge IN list`, plus `OR edge IN (1050,1150)` | 1000/1100/2000/2300 and 1050/1150 | yes | `rear_stream_in_waterbody = yes`, `rear_wetland = yes` |
| PK | no freshwater rearing | none | none | `rear_no_fw = yes` |
| SK | lakes and reservoirs of at least `rear_lake_ha_min` (200 ha) | none | none | `rear_lake_only = yes` |
| ST | permissive: `wb='R' OR wb IS NULL OR edge IN list` | 1000/1100/2000/2300 | no | `rear_stream_in_waterbody = yes` |
| WCT | strict: `wb='R' OR (wb IS NULL AND edge IN list)` | 1000/1100/2000/2300 | no | `rear_stream_in_waterbody = no` |

The spawn rule is strict for every species (`wb='R' OR (wb IS NULL AND edge IN list)`), matching
`spawn_stream_in_waterbody = no` everywhere. The width test on spawning is `channel_width >
spawn_channel_width_min OR river polygon` (`river_skip_cw_min = yes` for all), and the rear rule has
an inline exception for first-order streams under a parent of order 5 or more (below). One detail the
table does not show: the later two rearing passes (downstream of spawning, and the slope-limited
pass) use the permissive filter for WCT, as they do for ST and CO, while CH's stay strict.

## FWA edge types in persisted streams

A persisted group's `streams` (MORR, `fresh_default`, built 2026-11-03), by edge type:

| edge_type | category | description | segments | km |
|---|---|---|---:|---:|
| 1000 | stream | single line, main flow | 20,694 | 7,531.5 |
| 1200 | construction | construction line, main flow | 3,133 | 389.5 |
| 1050 | stream | single line, main flow through wetland | 2,127 | 310.9 |
| 1450 | connector | construction line, connection | 1,315 | 384.0 |
| 1250 | construction | double-line river, main flow | 1,176 | 295.6 |
| 1100 | stream | single line, secondary flow | 172 | 39.9 |
| 1410 | connector | construction line, network connector | 98 | 30.3 |
| 1350 | construction | double-line river, secondary flow | 78 | 14.7 |
| 1475 | construction | lake arm | 41 | 24.6 |
| 1400 | connector | construction line, other flow or inferred connection | 18 | 7.1 |
| 1150 | stream | single line, secondary flow through wetland | 14 | 3.0 |
| 1300 | construction | construction line, secondary flow | 14 | 1.4 |
| 2000 | canal | single line, canal | 1 | 0.6 |

The FWA stream network table itself holds only flow-line edge types: 1000, 1050, 1100, 1150, 1200, 1250,
1300, 1350, 1400, 1410, 1425, 1450, 1475, 2000, 2300 and 6010. Lake and wetland shorelines (1500, 1525,
1700), river polygon banks, island shorelines, watershed boundaries and coastlines are other tables, so
`rear_all_edges = yes` reaches only these types. link removes 6010 (`edge_type != 6010` in
`lnk_pipeline_prepare()`). Edge type 1410 is a barrier in bcfishpass's subsurface-flow source.

## Methodology choices

### 1. Subsurface flow (edge types 1410, 1425) — opt-in barrier, not default-excluded

`subsurfaceflow` is not in the `default` bundle's `pipeline.break_order`, so `default` keeps stream
connectivity through subsurface stretches; the `bcfishpass` bundle lists it, as a barrier, for parity.
`break_order` is the per-config switch.

Why deferred: FWA's subsurface flag varies in quality across regions, as its intermittent flag does.
Treating it as an automatic barrier loses habitat where the flag over-reaches; treating it as flow-through
over-credits where a subsurface stretch does stop fry. Open research: where in BC the flag is reliable,
which species and life stages care, and what other evidence exists (mapped channel sites, dry-season
presence). No open issue tracks it.

### 2. Wetland shoreline (1700) — not in linear rollups; the area metric covers it

Edge type 1700 is not in the FWA stream network table. Even if it were, it would stay out of the linear
rearing rollup: wetland flow (1050, 1150) is already credited as linear rearing where the species rule
includes it (`rear_wetland = yes`: CO in the `bcfishpass` bundle; BT, CH, CO, CT, DV, RB, ST and WCT in
`default`), and wetland habitat is also counted in the `wetland_rearing_ha` column, so km and hectares
for one wetland would double-count. A shoreline-edge metric (perimeter km of wetland edge) would be its
own dimension and rollup column; not built.

### 3. BT `rear_all_edges` — `yes` in the `bcfishpass` bundle, `no` in `default`

bcfishpass's BT rule has no edge filter, so the `bcfishpass` bundle sets `rear_all_edges = yes`. The
edge types that reach it are the table above: flow lines, including the construction and connector
types (1200, 1250, 1300, 1350, 1400, 1450), which are river-polygon centerlines and network
connectors rather than shorelines or boundaries. Inside lakes, 1450 lines join each tributary mouth to
the main-flow line and are not flow paths; they stay in the `rearing` flag for connectivity and the
compare rollups report them apart as `rearing_lake_connection` (see `research/habitat_thresholds.md`,
"Lake connection lines"). The `default` bundle sets `rear_all_edges = no` for BT.

### 4. `rear_stream_order_bypass` — `yes` for BT, CH, CO, ST and WCT in the `bcfishpass` bundle

bcfishpass's rear rules carry `(cw >= rear_cw_min OR (stream_order_parent >= 5 AND stream_order = 1))`
for BT, CH, CO, ST and WCT. The `bcfishpass` bundle sets `rear_stream_order_bypass = yes` for those five
(since #326, through fresh's `frs_order_child()`), and `no` for CM, PK and SK. The `default` bundle sets
`no` for every species. What the exception still leaves apart is measured in
`research/bcfp_segmentation_parity.md`.

## Known parked departures

BULK sockeye spawning (+10.99 %) and rearing (+7.39 %) against bcfishpass, tracked as #130 (carried
from fresh#190, closed there): two qualifying rearing lakes on one blue line, where link credits more
upstream spawning than bcfishpass. Sockeye spawning agrees within 2 % on ADMS and BABL, the other groups with sockeye in the parity table. The
mechanism is not pinned down; it is revisited if more multi-lake groups show a similar gap. Current
figures: `research/bcfishpass_parity.md`.

## Reading order for new contributors

1. This file: the methodology stance and the edge type catalogue.
2. `research/bcfishpass_comparison.md`: how the comparison is made.
3. `research/default_vs_bcfishpass.md`: how the bundles differ.
4. `inst/extdata/configs/bcfishpass/dimensions.csv` and `default/dimensions.csv`: the per-species dials.
5. `inst/extdata/configs/<bundle>/rules.yaml`: the emitted predicates (`data-raw/build_rules.R`).

## Conventions

- Methodology goes in `dimensions.csv` or the bundle's sibling parameter files, not in code;
  `lnk_rules_build()` emits `rules.yaml`.
- A parity tweak edits the `bcfishpass` bundle's files only; `default` is link's own method and may
  differ.
- What is found about bcfishpass's per-species behaviour goes in the table above; read it before
  assuming a rule is uniform across species.
- After a `dimensions.csv` change, re-run `data-raw/build_rules.R`; the `rules.yaml` diff goes in the
  same commit.
