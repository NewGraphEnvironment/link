# default_tuned config

The `default` bundle with the habitat thresholds knowledge tunes against fish observations, run on mean annual discharge (MAD) in every watershed group. `config.yaml` declares `extends: default`; this bundle holds five files of its own.

| File / key | Role |
|------|------|
| `config.yaml` | Manifest. `extends: default`; persist schema `fresh_default_tuned`; wet's discharge with main stems filled; declares its own thresholds, method table, dimensions and rules |
| `parameters_habitat_thresholds.csv` | `default`'s, with knowledge's fitted rules filled in and three rearing maxima opened by `data-raw/thresholds_knowledge_fill.R` |
| `parameters_habitat_method.csv` | Every watershed group of the presence table on `mad` |
| `dimensions.csv` | `default`'s, with chinook's rear near-river scope `both` (on every rear stream rule) in place of `wetland_flow` |
| `rules.yaml` | Built from this bundle's dimensions and thresholds by `data-raw/build_rules.R` |

Everything else (`parameters_fresh.csv`, `overrides/`, `break_order`, cluster settings) is inherited from `configs/default/`. `lnk_config("default_tuned")$chain` lists both.

## Where the numbers come from

knowledge publishes a table of tuned rules, one row per rule component, with a status (`data/thresholds.csv`). This bundle reads it at tag `v0.7.0` (md5 `fe144782de25d74d76864992b12c643d`, recorded in `config.yaml`'s provenance). Only rules with status `fitted` fill. Three more cells are opened (below); every other cell is `default`'s:

| Species, stage | Filled | Kept at `default`'s |
|---|---|---|
| BT rearing | MAD floor 0.35 m³/s, gradient 0.1049, no near-river pair | |
| BT spawning | width 2 m, near-river pair 1 m³/s within 500 m | gradient 0.0549 (the published 0.25 is to be refit); MAD floor 0.041 m³/s (the rule was fitted on width) |
| CH rearing | MAD floor 0.75 m³/s, gradient 0.09, near-river pair 3 m³/s within 1,000 m | |
| CO rearing | MAD floor 0.1 m³/s, gradient 0.0549, near-river pair 3 m³/s within 2,000 m | |
| GR rearing | width 1.5 m, gradient 0.0549, no near-river pair | MAD floor 0.021 m³/s (the rule was fitted on width) |
| GR spawning | | width 3 m (not read: every group is on `mad`), MAD floor 0.2 m³/s (knowledge's spawning fit is `no_response`) |
| ST rearing | MAD floor 0.5 m³/s, gradient 0.0849, near-river pair 1 m³/s within 250 m | |

Every near-river pair is measured by discharge. Every other species and stage (WCT, whose fit is underpowered; RB and KO, not modelled in the run knowledge tuned on; every spawning stage but BT's) keeps `default`'s values.

The rearing MAD maxima of CH, CO and ST are open (9999), where `default` stops at 100, 40 and 60 m³/s. No fish record set those limits and the published rules carry none, and on MAD they left the Bulkley River, and for coho and steelhead the lower Morice River, out of rearing (link#690). They are listed, each with its reason, in `open_cells` in `data-raw/thresholds_knowledge_fill.R`; it refuses an entry the published table comes to fill or `default` comes to open. Rearing drawn on a large river is the whole channel line. WCT's maxima are `default`'s: rearing open there too, because what its 40 m³/s rested on is not known (link#717; [`research/habitat_baselines.md`](../../../../research/habitat_baselines.md)), and spawning 59.15 m³/s. Its published rearing rule is drawn by [`default_tuned_review`](../default_tuned_review/README.md), for the habitat review map alone. Every other MAD maximum is open or blank in `default` too.

Two differences between where the numbers were tuned and where this bundle runs them: knowledge tuned on the minimal network's segments; this bundle classifies the full network. Both read wet's mean annual discharge (its annual pick), but knowledge's flow read gives a segment with no flow of its own its parent line's and keeps a 0 m³/s as a value; this bundle fills main stems along the network and reads 0 as none. The research doc, [`research/habitat_thresholds.md`](../../../../research/habitat_thresholds.md), has the per-row evidence.

## When the table moves

1. Change `table_tag` and `table_md5` in `data-raw/thresholds_knowledge_fill.R` and run it; it refuses a table whose md5 is not the pinned one.
2. Run `data-raw/build_rules.R` (this bundle's `rules.yaml` bakes in its thresholds' `rear_lake_ha_min`), and commit `rules.yaml` only if its body moved.
3. Update the checksums in `config.yaml`'s `provenance:` block (`lnk_config_verify(lnk_config("default_tuned"))` reports the drift until you do), and the expected cells in `tests/testthat/test-lnk_config.R`.
4. Runs record the values themselves in `<schema>.log_parameters_habitat_thresholds`, keyed on `config_hash`.

Do not tune the `bcfishpass` bundle's copy: it is the parity reference.
