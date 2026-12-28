# Write a habitat export's roll-up table

Writes one CSV of what a habitat export adds up to: kilometres of
spawning and rearing per config, watershed group and species, split by
the species' access code, the barrier token below
(`mapping_code_barrier`) and whether the line lies in a stream, a lake,
a wetland or is a lake connection line. It covers every config in the
root, so a page showing two configs or two barrier definitions reads its
numbers from one file beside the tiles. The columns and how to sum them
are link's roll-up contract, `inst/extdata/rollup_habitat_v1.yaml`; the
file lands at `<root>/rollup/v1/habitat_km.csv`.

## Usage

``` r
lnk_scenario_rollup(
  conn,
  catalog,
  root,
  cache_dir = tools::R_user_dir("link", "cache"),
  link_state = NULL
)
```

## Arguments

- conn:

  A DBI connection to PostgreSQL with the Freshwater Atlas.

- catalog:

  A catalog from
  [`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md),
  every part of the root.

- root:

  The export's root directory; the file is written under it.

- cache_dir:

  Where downloaded parts are kept (see
  [`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md)).

- link_state:

  `NULL`, or a list of `sha` and `dirty`, as for
  [`lnk_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_build.md).

## Value

The roll-up entry, a list: `key`, `bytes`, `md5`, `rows`, `sources`
(every part's `key` and `md5`), `barrier_rules` (per config and
`config_hash`: `scenario`, `built_in`, and the rules file's `key` and
`md5`) and `build` (link's version, sha and dirty flag, the contract's
version and fingerprint).

## Details

Over a config, group and species, the `spawning` rows sum to
[`lnk_rollup_wsg()`](https://newgraphenvironment.github.io/link/reference/lnk_rollup_wsg.md)'s
`spawning_km`, the `rearing` rows other than `lake_connection` to its
`rearing_km`, and the `lake_connection` ones to its
`rearing_lake_connection_km`, each before that function rounds. `km` has
six decimals, so a sum over n rows is within n half millimetres. The
table holds habitat only, so `accessible_km` cannot be had from it. A
species the build modelled in a group with none of a habitat has one row
of 0 km; a species it did not model has none.

`barrier_scenario` names which crossings each group's build counted as
human-made barriers: the rule ids of the `parameters_barrier_rules.csv`
in the root's own copy of the build's bundle, never today's bundle.

The parts are read from the catalog, each checked by md5, and summed in
duckdb. They do not say which lines lie in lakes and wetlands, so the
database must hold the Freshwater Atlas stream network and its lake,
reservoir, wetland and river polygons; nothing is written to it. It
refuses, rather than write a table that is short or cannot be explained:
a root exported before `mapping_code_barrier`, accessible segments with
no token, a line the database's atlas lacks or classes under another
edge type, a repeated segment, a line whose waterbody the database has
no polygon for (but the 12 the atlas itself has none for, which count as
stream), parts that are not what the manifest says, and a build whose
bundle the root holds no copy of.

Any export into the root drops the table, since it covers every config
there; write it again after.

## See also

Other export:
[`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md),
[`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md),
[`lnk_downstream_files()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_files.md),
[`lnk_downstream_load()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_load.md),
[`lnk_review_build()`](https://newgraphenvironment.github.io/link/reference/lnk_review_build.md),
[`lnk_review_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_review_tiles_build.md),
[`lnk_scenario_export()`](https://newgraphenvironment.github.io/link/reference/lnk_scenario_export.md),
[`lnk_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_build.md),
[`lnk_tiles_diff_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_diff_build.md)

## Examples

``` r
if (FALSE) { # \dontrun{
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
cat <- lnk_catalog("habitat_v1/manifest.json")
entry <- lnk_scenario_rollup(conn, cat, root = "habitat_v1")

# Chinook rearing km by what lies below, one config against another
km <- read.csv(file.path("habitat_v1", entry$key))
ch <- subset(km, species == "CH" & habitat == "rearing" &
               waterbody != "lake_connection")
xtabs(km ~ config + mapping_code_barrier, ch)
} # }
```
