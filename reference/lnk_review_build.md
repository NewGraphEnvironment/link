# Write the habitat review set

Writes one GeoParquet of the habitat two configs draw for a few
watershed groups, with the grade the knowledge repository gave each
segment and what each species' rule is, so a map can show them together.
One row per segment, species and stage (rearing or spawning), whether or
not the rule draws it, with the segment's line cut from its Freshwater
Atlas feature. The columns are the contract
`inst/extdata/review_segment_v1.yaml`.

## Usage

``` r
lnk_review_build(
  conn,
  catalog,
  grades,
  dir,
  config = "default_tuned_review",
  config_default = "default",
  cache_dir = tools::R_user_dir("link", "cache")
)
```

## Arguments

- conn:

  A DBI connection to PostgreSQL holding the Freshwater Atlas stream
  network. It writes one temporary table and drops it.

- catalog:

  A catalog from
  [`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md)
  holding both configs.

- grades:

  Path or URL (`https://` or `s3://`) of the grades' `manifest.json`.

- dir:

  Directory to write into, made if absent. A set already there is
  replaced; its receipt goes first, so a build that fails part way
  leaves none.

- config:

  The config the grades were made from. `default_tuned_review` is the
  review map's own: `default_tuned_parent` with the tuned rule for
  westslope cutthroat rearing drawn, which no other bundle adopts.

- config_default:

  The config to show beside it.

- cache_dir:

  Where downloaded files are kept (see
  [`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md)).

## Value

Invisibly, a list: `dir`, `recipe_id` and `receipt_sha256` of the
receipt, and `summary`, the row counts and the kilometres each config
draws by species and stage.

## Details

Three files land in `dir`: `segments.parquet`, `keys.parquet` (the
grades' key table, its bytes unchanged, which also holds the status of a
species the build models in none of the groups) and `receipt.json`,
which names the other two by SHA-256 and what they were made from.

The groups and the species and stages come from the grades: the groups
they were made for, and each row of their key table whose species the
build models there. A species the build models with no key has no rows.

It stops, naming each cause, rather than write a set whose parts
disagree: grades made from another build than the export holds; a grade
row with no segment, or a segment with no grade row where its key has
grades; a segment under one config only, or at another position or
access under the other; a file that is not what its manifest says; and a
database whose atlas gives a segment no single line of its own length.

## See also

Other export:
[`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md),
[`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md),
[`lnk_downstream_files()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_files.md),
[`lnk_downstream_load()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_load.md),
[`lnk_review_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_review_tiles_build.md),
[`lnk_scenario_export()`](https://newgraphenvironment.github.io/link/reference/lnk_scenario_export.md),
[`lnk_scenario_rollup()`](https://newgraphenvironment.github.io/link/reference/lnk_scenario_rollup.md),
[`lnk_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_build.md),
[`lnk_tiles_diff_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_diff_build.md)

## Examples

``` r
if (FALSE) { # \dontrun{
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
set <- lnk_review_build(
  conn,
  catalog = lnk_catalog("s3://fresh-bc/habitat/fwa/v1/manifest.json"),
  grades = "s3://fresh-bc/habitat/review_grade/manifest.json",
  dir = "review_segment")

# chinook rearing km, as each config draws it
set$summary[c("km_tuned_CH_rear", "km_default_CH_rear")]

# needs a GDAL with the Parquet driver
ch <- sf::st_read("review_segment/segments.parquet", query = paste(
  "SELECT * FROM segments WHERE species_code = 'CH' AND stage = 'rear'"))
plot(ch["grade"])
} # }
```
