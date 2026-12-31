# default config

NewGraph default habitat-classification config. Method distinct from bcfishpass — intended for general-purpose watershed modelling rather than provincial-standard reproduction. Per-WSG comparison against the bcfishpass variant lives in `research/default_vs_bcfishpass.md`.

Documented departures from bcfishpass:

- Intermittent streams included in the rearing set.
- Wetland reaches (edge_type 1050/1150) as rearing habitat for species flagged `rear_wetland=yes` in dimensions.csv.
- Both wetland rear rules require wetlands of at least `rear_wetland_ha_min` (1 ha for BT, CH, RB, ST and WCT; CO none): the 1050/1150 wetland-flow rule and the polygon rule for mainlines through wetlands (link#311). Mainlines in smaller wetlands can still rear through the stream rule, which has no waterbody test.
- Lake rearing expanded beyond SK/KO to BT, CH, CO, GR, RB, ST and WCT. Lines in lake and reservoir polygons (FWA construction lines 1200/1250/1300/1350/1400/1450/1475) are `rearing`, with no channel-width test (link#310). The compare rollups report the 1450 connectors, which join tributaries to a lake's main-flow line, as `rearing_lake_connection` km, outside `rearing` km (link#317).
- Lake and wetland rearing (`lake_rearing` / `wetland_rearing`, the hectares) count only polygons with same-species spawning on them or within 10 km up- or downstream (`rear_*_connected_distance_max`; link#310, fresh#240). SK and KO are unchanged: their spawning is anchored on their lake rearing.
- CO rears in lakes and wetlands of any size (link#310).
- `river_skip_cw_min=yes` — channel-width thresholds dropped on river-polygon segments where they're not meaningful.
- Mean-annual-discharge minima for BT, GR, KO and RB, which bcfishpass leaves unranged: this bundle's own width minima converted to discharge (link#307). They act only in a group put on `mad`. GR's spawning minimum (0.2 m³/s) was converted from its earlier 4 m width and is kept as a placeholder, so for GR spawning `cw` and `mad` no longer test one stream size two ways.
- Grayling's rearing gradient (5.49 %, where the grayling catch rate in electrofishing records holds) and spawning width (3 m, a placeholder), and chinook's rearing discharge minimum (0.5 m³/s, from a stream-type population, Woll 2015, in place of 0.28 from an ocean-type model), from the knowledge repository's baselines register (`inst/method/baselines.csv` at `cd0208c4`; link#580, link#588). The register records what each rests on and whether it is grounded or a placeholder.
- Bull trout's rearing gradient (13.49 %, where bcfishpass has 10.49 %): the owner's judgement from field experience with bull trout in British Columbia, with link's held-out check against fish records, which took the steps to 13.49 % and not the next one, counting bull trout and Dolly Varden together. For bull trout alone that check does not settle it, published sources read both ways, and the knowledge repository's register proposes 15 % (`research/habitat_baselines.md`; link#697). `default_tuned` and the bundles that extend it keep their fitted 10.49 %.
- Chinook rear on a through-wetland line (edge_type 1050/1150) too small for them where a river of at least 15 m modelled width (3 m³/s in a group on `mad`) is within 1 km (the `rear_river_*` near-river pair; `research/habitat_rearing_rules.md`; link#364).
- No upper flow limit on westslope cutthroat rearing, where bcfishpass has 40 m³/s: what that limit rests on is not known, and young cutthroat were caught on the Elk River where it carries 45 to 55 m³/s; other rivers that size are hardly tested (`research/habitat_baselines.md`; link#717). It acts only in a group put on `mad`, so it changes nothing this bundle draws.
- Not a departure: a segment is matched to a known habitat range of `user_habitat_classification` on measures rounded to the metre (`pipeline: habitat_range_mode: contain_round`), bcfishpass's join; with exact containment, the earlier rule, about 1.1 km of BABL's 97.76 km of listed sockeye spawning went uncredited (link#603).
- Not a departure: `spawn_gradient_min` stays 0, as in bcfishpass. A 0.0025 floor to exclude depositional reaches over-pruned observed spawning and was reverted (`research/default_vs_bcfishpass.md` §4); calibrating it is link#284.

Not in this config:

- Temperature / thermal refugia / GSDD — needs Poisson SSN + Hillcrest CW regression + water-temp-bc composed end-to-end. Separate follow-up.
- Channel-class-based segmentation — separate research question ([link#52](https://github.com/NewGraphEnvironment/link/issues/52)).

## What is in here

| File | Role |
|------|------|
| `config.yaml` | Manifest — points at everything below, plus pipeline parameters |
| `rules.yaml` | Built rules YAML (consumed by `frs_habitat_classify()`). Regenerate from `dimensions.csv` via `lnk_rules_build()` |
| `dimensions.csv` | Source of `rules.yaml`, and the source of truth: species × habitat biology encoded for NewGraph defaults, plus each species' `residence` (resident or anadromous), which the persisted mapping codes read (link#189). Columns in `configs/README.md`. `data-raw/build_rules.R` copies it to `inst/extdata/parameters_habitat_dimensions.csv` and builds the top-level sample `inst/extdata/parameters_habitat_rules.yaml` from it, which fresh's `sync-link-rules` workflow carries to fresh (link#129). |
| `parameters_fresh.csv` | Per-species fresh overrides (spawn_gradient_min, observation_threshold, etc.) |
| `parameters_habitat_thresholds.csv` | Per-species gradient / channel-width / MAD / lake-area thresholds and edge types, read by classify and connect. fresh's copy, plus mean-annual-discharge minima for BT, GR, KO and RB converted from this bundle's own channel-width minima (spawning 2 m → 0.041 m³/s; BT, GR and RB rearing 1.5 m → 0.021, KO rearing lake-only and unranged; maxima open; link#307, producer `data-raw/query_width_mad_equivalent.R`; GR spawning's 0.20 m³/s, converted from its earlier 4 m width, kept as a placeholder now its width is 3 m), with GR's rearing gradient and spawning width and CH's rearing MAD minimum from the knowledge repository's baselines register (link#580, link#588), BT's rearing gradient set to 0.1349 (link#697), WCT's rearing MAD maximum opened (link#717), and CH's rearing near-river pair (link#364). The ranges let a group put on `mad` size its BT, GR, KO and RB streams by discharge instead of dropping them. A line with no `mad_m3s` still fails every MAD test: this bundle sets no `discharge_fill`, and a group with no discharge coverage (BULK) keeps no stream habitat. Provenance in `config.yaml`. |
| `parameters_habitat_method.csv` | Per-watershed-group habitat size model, `cw` (channel width) or `mad` (mean annual discharge), handed to fresh by classify. All `cw`; a frozen copy of bcfishpass `parameters/example_newgraph`, not csv-synced, so moving a group to `mad` is a reviewed edit (update its `checksum` in `config.yaml`). Columns in `configs/dictionary_parameters_habitat_method.csv`. |
| `species_pooling.csv` | Which observation species count as evidence for which model species, and where: one dated, sourced row per decision, scoped to a region, sub-region (`inst/extdata/wsg_regions.csv`) or WSG. Either side can be a group from `species_groups.csv`. Read by `lnk_species_pooling()`; columns in `configs/dictionary_species_pooling.csv`. Anything unlisted is not pooled. After an edit, update its `checksum` in `config.yaml` (`lnk_config_verify()` reports the drift until you do). |
| `species_groups.csv` | Named sets of species (`SALMON`, `CHAR`) usable on either side of a pooling row. |
| `presence_groups.csv` | The species that share presence (`salmon`: CH, CM, CO, PK, SK; `ct_dv_rb`: CT, DV, RB): where one member is present in a group, `lnk_presence()` makes every member present, which decides only where streams break. bcfishpass's `wsg_salmon` and `wsg_ct_dv_rb`. Not the pooling groups above. Columns in `configs/dictionary_presence_groups.csv` (link#292). |
| `species_modelled.csv` | Which rules species the bundle models: one row per species in `rules.yaml`, `t` or `f`. A paused species (`f`, with its reason, date and issue) keeps its rules and thresholds but is not classified, adds no gradient breaks, and gets no access, habitat or mapping code; `cfg$species` leaves it out. Turning it back on is a one-cell edit. Columns in `configs/dictionary_species_modelled.csv`. After an edit, update its `checksum` in `config.yaml`. |
| `overrides/` | Shared jurisdiction data — same barrier corrections, PSCIS status overrides, observation exclusions, habitat confirmations and species presence as the bcfishpass variant, each a byte-for-byte copy of bcfishpass's file that the weekly sync keeps. These are BC-specific facts, not method choices. Redistributed under `LICENSE-bcfishpass` at the repo root. Four files there are link's own: `wsg_species_presence_overlay.csv`, link's cells on the presence copy (the #402 review's decisions and the `ko` column, one row each with its reason; link#431), `observation_exclusions_link.csv`, fish records link finds wrong that bcfishpass does not list, in the copy's columns (link#436), `observations_link.csv`, fish records the provincial database does not hold, each with its source, which count as provincial records do (link#542), and `crossing_assessments_link.csv`, our crews' field assessments of crossings, which the barrier rules read (link#557). |

The bundle is consumed via `lnk_config("default")` + `lnk_load_overrides(cfg)`. Project-experimental configs can declare `extends: default` to inherit this bundle and override specific entries (e.g. point a project's `user_barriers_definite` at a project-local CSV).

## What NOT to do here

- Do not hand-edit `rules.yaml` — edit `dimensions.csv` and run `lnk_rules_build()`.
- Do not hand-edit the copies under `overrides/` — they are bcfishpass's files; write link's change as a row in the overlay or link's exclusions file, and offer it upstream.

## Regenerating rules.yaml

```r
link::lnk_rules_build(
  csv = system.file("extdata", "configs", "default", "dimensions.csv",
                    package = "link"),
  to = "inst/extdata/configs/default/rules.yaml",
  edge_types = "explicit"
)
```

See `data-raw/build_rules.R` for the canonical invocation (both variants regenerate there).

## See also

- `research/default_vs_bcfishpass.md` — per-WSG comparison + biological rationale
- `research/bcfishpass_comparison.md` — bcfishpass variant DAG + results
