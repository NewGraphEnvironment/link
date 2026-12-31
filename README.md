# link <img src="man/figures/logo.png" align="right" height="139" alt="link hex sticker" />

<!-- badges: start -->
[![Lifecycle: experimental](https://img.shields.io/badge/lifecycle-experimental-orange.svg)](https://lifecycle.r-lib.org/articles/stages.html#experimental)
<!-- badges: end -->

> Develop, test and communicate intrinsic habitat and connectivity models for the BC Freshwater Atlas stream network

link is a tool for building models of where each fish species could spawn and rear on a stream network, and which of that habitat fish can reach. Current models rate habitat from stream gradient, channel width and discharge, resolve access past natural barriers such as falls and steep gradients, and record the road and rail crossings and dams that sit below. Its value is flexibility: every fish habitat definition and threshold is a row in a config, so a model can be changed, run beside another, checked against fish observations and traced back to the habitat definitions that produced it.

<img src="man/figures/readme-pars.png" alt="Two maps of the Table River basin, a tributary of the Parsnip River, side by side: bull trout spawning and rearing reaches under link's default config and under default_tuned" width="100%" />

*Bull trout habitat in the Table River, a tributary of the Parsnip River in northern BC, under two configs on the same stream segments: `default` (left) and `default_tuned` (right), which takes its thresholds from a published table tuned against fish observations. Orange reaches are spawning and green rearing. `default_tuned` drops rearing from the smallest and steepest streams and adds spawning beside the larger rivers.*

## Installation

```r
pak::pak("NewGraphEnvironment/link")
```

link is under active development and its functions change between releases (see [NEWS](https://newgraphenvironment.github.io/link/news/index.html)). Pin a release for reproducible work: `pak::pak("NewGraphEnvironment/link@vX.Y.Z")`.

link runs against a PostgreSQL database holding the BC Freshwater Atlas through [fwapg](https://github.com/smnorris/fwapg), set up as for [fresh](https://github.com/NewGraphEnvironment/fresh).

## Example

A model is a config, and its habitat definitions are tables you can read and edit:

```r
library(link)

cfg    <- lnk_config("default")
loaded <- lnk_load_overrides(cfg)

th <- as.data.frame(loaded$parameters_habitat_thresholds)
th[th$species_code %in% c("BT", "GR"),
   c("species_code", "spawn_gradient_max", "spawn_channel_width_min",
     "rear_gradient_max", "rear_channel_width_min")]
#>   species_code spawn_gradient_max spawn_channel_width_min rear_gradient_max rear_channel_width_min
#> 1           BT             0.0549                       2            0.1349                    1.5
#> 5           GR             0.0249                       3            0.0549                    1.5
```

Run it for a watershed group, then sum the habitat each species can reach:

```r
conn <- lnk_db_conn()
cfg$pipeline$schema <- "fresh_default"
lnk_pipeline_run(conn, aoi = "PARS", cfg = cfg, loaded = loaded,
                 mapping_code = TRUE)

lnk_rollup_wsg(conn, aoi = "PARS", species = c("BT", "GR"),
               schema = "fresh_default")
#>    wsg species accessible_km accessible_observed_km accessible_unobserved_km
#> 1 PARS      BT       6882.15                 953.72                  5928.43
#> 2 PARS      GR       4608.68                 369.82                  4238.86
#>   spawning_km rearing_km rearing_lake_connection_km
#> 1     1682.66    2778.29                      40.16
#> 2     1095.23    1694.73                      31.35
```

Change a threshold, run again, and compare. Each run records its inputs, its parameters and the source versions its data was loaded from, in log tables beside its results.

## Learn more

- [Bull trout and Arctic grayling in the Parsnip River](https://newgraphenvironment.github.io/link/articles/pars-habitat-connectivity.html): a full run for one watershed group, with maps for both species.
- [Function reference](https://newgraphenvironment.github.io/link/reference/)

## Ecosystem

<!-- BEGIN ecosystem.yml -->
<!-- Generated from the source registry; edit the registry, not this block. -->

| Package | Role |
|---|---|
| **link** | Build, compare and test fish habitat and access models, every fish habitat definition editable (this package) |
| [fresh](https://www.newgraphenvironment.com/fresh/) | Splits streams at barriers, classifies habitat by species, traces what's upstream |
| [wet](https://www.newgraphenvironment.com/wet/) | Typical flow in nearly every stream, tested against gauges; station flow and temperature |
| [flooded](https://www.newgraphenvironment.com/flooded/) | Maps floodplains from terrain: the valley floor a river can spread across |
| [drift](https://www.newgraphenvironment.com/drift/) | Maps what changed in land cover, where and when, in a floodplain or any area, from free satellite maps or your own |
| [fly](https://www.newgraphenvironment.com/fly/) | Puts BC's historic airphotos back on the map from free thumbnails |
| [cd](https://www.newgraphenvironment.com/cd/) | How far any BC watershed's climate has shifted from your chosen baseline |
| [knowledge](https://www.newgraphenvironment.com/knowledge/) | Starts from each species' life history and tunes its fish habitat definitions from where sampling did and did not catch it |
| [floodplains](https://www.newgraphenvironment.com/floodplains/) | Maps BC's floodplains and how the land in them changed, one watershed group at a time |
| [crate](https://www.newgraphenvironment.com/crate/) | Canonical schemas for data that changes shape, and provenance receipts for outputs |
| [peek](https://www.newgraphenvironment.com/peek/) | Turns detection records from any survey into what was there and how often it was missed |
| [stac_floodplains_bc](https://www.newgraphenvironment.com/stac_floodplains_bc/) | Floodplains and land-cover change, a screen for where to look; by watershed group |
<!-- END ecosystem.yml -->

Its maps are styled with [gq](https://www.newgraphenvironment.com/gq/).

## Data and methods it builds on

link's access model follows the method of [bcfishpass](https://github.com/smnorris/bcfishpass), built by Simon Norris and maintained with contributions from many groups. link also reads bcfishpass's community-maintained corrections to crossings, barriers and habitat, synced weekly into the `default` and `bcfishpass` configs so they stay in one place. A `bcfishpass` config applies bcfishpass's own rules, so results can be checked against the method they come from. Fish observations come from [bcfishobs](https://github.com/smnorris/bcfishobs), and the stream network from [fwapg](https://github.com/smnorris/fwapg) and the [BC Freshwater Atlas](https://www2.gov.bc.ca/gov/content/data/geographic-data-services/topographic-data/freshwater).

## Citation

```r
citation("link")
```

## License

MIT (see [`LICENSE`](LICENSE)). Redistributed bcfishpass data carries its own license: see [`NOTICE.md`](NOTICE.md) and [`LICENSE-bcfishpass`](LICENSE-bcfishpass).
