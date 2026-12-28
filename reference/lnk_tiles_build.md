# Build a config's habitat tiles from a published export

Writes one PMTiles file for one config of a habitat export: each
segment's line, cut from its Freshwater Atlas feature, with its segment
columns and, per species, `<species>_access`, `_mapping_code_barrier`,
`_spawning`, `_rearing`, `_lake_rearing` and `_wetland_rearing`. The
columns, the layer and the zoom a segment first appears at (by stream
order) are link's tiles contract, `inst/extdata/tiles_habitat_v2.yaml`.
The file lands at `<root>/tiles/v2/config=<config>.pmtiles`, the key a
map reads; a change to the contract moves to a new version's key. link
no longer builds version 1, which held no barrier token; publishing a
root whose live manifest lists a version 1 file needs
`LNK_PUBLISH_REPLACE=1` and deletes that file, so move its readers to
the new key first.

## Usage

``` r
lnk_tiles_build(
  conn,
  catalog,
  config,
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
  [`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md).

- config:

  The config to tile.

- root:

  The export's root directory; the file is written under it.

- table:

  The scratch table the parts are loaded into, `schema.table`. It must
  not exist; it is dropped when the build ends.

- cache_dir:

  Where downloaded parts are kept (see
  [`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md)).

- link_state:

  `NULL`, or a list of `sha` and `dirty`: link's checkout as read by a
  caller before it wrote anything (the publish driver passes the state
  it read before its export, whose root can sit in the checkout).
  Otherwise read when the build starts.

## Value

The tiles entry, a list: `config`, `key`, `bytes`, `md5`, `features`,
`species`, `sources` (each part's `key` and `md5`) and `build` (link's
version, sha and dirty flag, tippecanoe's version and arguments, the
contract's version and fingerprint, `features_md5`).

## Details

`_mapping_code_barrier` is the second token of the species' mapping
code: one word on the crossings and dams below an accessible segment, as
the bundle's `parameters_mapping_code_rules.csv` writes it (link's
shipped rules: `NONE`, `MODELLED`, `ASSESSED`, `DAM` or `REMEDIATED`),
absent where access is 0.

The tiles are built from the parts the catalog lists for the config,
which
[`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md)
checks by md5 into a scratch table this function creates and drops; the
tiles entry names those parts' md5s, so a reader can tell whether the
tiles were built from the parts the manifest lists. The lines come from
this database's FWA, which the entry does not compare: its
`features_md5` (the md5 of every feature handed to tippecanoe) tells two
builds from the same input apart from others. The database must hold the
Freshwater Atlas stream network
(`whse_basemapping.fwa_stream_networks_sp`). Features are written by
tippecanoe (2.17 or later, on the PATH).

It refuses a segment whose FWA feature this database lacks, or whose cut
is not one line, and a segment whose segment columns differ between
species, rather than write tiles that leave segments out. It refuses
parts with no barrier token on an accessible segment (a tree exported
before the column, or a build that wrote no mapping codes), rather than
write tiles that silently lack it.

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
[`lnk_tiles_diff_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_diff_build.md)

## Examples

``` r
if (FALSE) { # \dontrun{
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
cat <- lnk_catalog("s3://fresh-bc/habitat/fwa/v1/manifest.json")
entry <- lnk_tiles_build(conn, cat, "default", root = "habitat_v1")
entry$key
#> "tiles/v2/config=default.pmtiles"
} # }
```
