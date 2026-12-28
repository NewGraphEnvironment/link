# Build habitat change tiles: one config against another

Writes one PMTiles file showing, segment by segment, where the spawning
and rearing flags of config `to` differ from those of config `from`: per
species, `<species>_spawning` and `<species>_rearing` are 1 where `to`
gains the habitat, -1 where it loses it and 0 where the two agree, and
`n_gained` and `n_lost` count a segment's gains and losses, so a map
draws the change with one filter. Every segment is a feature, so the two
configs must hold the same segments (export them for the same groups).
The columns, layer and zooms are link's change tiles contract,
`inst/extdata/tiles_habitat_diff_v1.yaml`; the file lands at
`<root>/tiles/diff/v1/<to>~<from>.pmtiles`.

## Usage

``` r
lnk_tiles_diff_build(
  conn,
  catalog,
  from,
  to,
  root,
  table = NULL,
  cache_dir = tools::R_user_dir("link", "cache"),
  link_state = NULL
)
```

## Arguments

- conn:

  A DBI connection to PostgreSQL with the FWA stream network.

- catalog:

  A catalog from
  [`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md)
  holding both configs.

- from:

  The config compared against.

- to:

  The config whose changes the tiles show.

- root:

  The export's root directory; the file is written under it.

- table:

  The scratch table the parts are loaded into, `schema.table`. It must
  not exist; it is dropped when the build ends.

- cache_dir:

  Where downloaded parts are kept (see
  [`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md)).

- link_state:

  `NULL`, or a list of `sha` and `dirty`, as for
  [`lnk_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_build.md).

## Value

The change tiles entry, a list: `from`, `to`, `key`, `bytes`, `md5`,
`features`, `segments_changed`, `species`, `sources` (each part's `key`
and `md5`, both configs) and `build` (as
[`lnk_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_build.md)'s).

## Details

Both configs' parts are loaded from the catalog by
[`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md),
which checks each by md5, into one scratch table this function creates
and drops; the entry names those parts' md5s. The two configs must cut
the same segments and give them the same access: the builder refuses a
segment found under one config only, segment columns that differ, a
species modelled in a group under one config only, and access that
differs, since a change in a flag would then be a change in the network
rather than in the habitat rules. The database must hold the Freshwater
Atlas stream network; features are written by tippecanoe (2.17 or
later).

## See also

Other export:
[`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md),
[`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md),
[`lnk_downstream_files()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_files.md),
[`lnk_downstream_load()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_load.md),
[`lnk_review_build()`](https://newgraphenvironment.github.io/link/reference/lnk_review_build.md),
[`lnk_review_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_review_tiles_build.md),
[`lnk_scenario_export()`](https://newgraphenvironment.github.io/link/reference/lnk_scenario_export.md),
[`lnk_scenario_rollup()`](https://newgraphenvironment.github.io/link/reference/lnk_scenario_rollup.md),
[`lnk_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_build.md)

## Examples

``` r
if (FALSE) { # \dontrun{
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
cat <- lnk_catalog("habitat_v1/manifest.json")
entry <- lnk_tiles_diff_build(conn, cat, from = "default",
                              to = "default_tuned", root = "habitat_v1")
entry$key
#> "tiles/diff/v1/default_tuned~default.pmtiles"
} # }
```
