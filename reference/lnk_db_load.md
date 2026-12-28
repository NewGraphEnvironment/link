# Load a habitat export into PostgreSQL

Fetches the parts a catalog lists, checks each one's size and md5
against the manifest before reading it, and writes their rows to one
table, keyed
`(config, species, blue_line_key, downstream_route_measure)`. Each row's
line is its FWA feature's geometry between its two measures: join
`whse_basemapping.fwa_stream_networks_sp` by `linear_feature_id` and cut
with
`ST_LocateBetween(geom, downstream_route_measure, upstream_route_measure)`,
never by measure equality (a segment's measures need not equal its
feature's).

## Usage

``` r
lnk_db_load(
  conn,
  catalog,
  configs = NULL,
  table = "habitat.fwa_v1_segment",
  cache_dir = tools::R_user_dir("link", "cache")
)
```

## Arguments

- conn:

  A DBI connection to PostgreSQL.

- catalog:

  A catalog from
  [`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md),
  optionally filtered to some of its parts. A config is loaded from the
  parts given for it, so filter by config rather than by species when
  reloading.

- configs:

  Configs to load, or `NULL` for every config in `catalog`.

- table:

  Target table, `schema.table`. Defaults to the name the dataset ID
  gives, `habitat.fwa_v1_segment`.

- cache_dir:

  Where downloaded parts are kept. A cached part is reused while its md5
  still matches the manifest. Local parts are read in place.

## Value

Invisibly, a data frame of `key` and `rows` loaded.

## Details

The table holds the column contract this link reads. A tree exported
before a column was added to v1 (`access`, link#423) loads with that
column NULL, and a table loaded before it gains the column; the columns
a tree holds are read from its manifest. A part that names its S3
version (`version_id`, link#334) is fetched at that version. The bucket
keeps a superseded version for at least 30 days after the republish that
replaced it; past that, or for a reader not allowed to name versions,
the current object is read, and it loads only if its md5 still matches
the manifest's.

Everything runs in one transaction: a part that fails its md5, a column
mismatch, a duplicate key or a short read leaves the table as it was.
Loading a config replaces that config's rows (all species), so a reload
never mixes two builds of one config. Other configs' rows are untouched.

## See also

Other export:
[`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md),
[`lnk_downstream_files()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_files.md),
[`lnk_downstream_load()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_load.md),
[`lnk_review_build()`](https://newgraphenvironment.github.io/link/reference/lnk_review_build.md),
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
cat <- lnk_catalog("s3://fresh-bc/habitat/fwa/v1/manifest.json")
lnk_db_load(conn, cat, configs = "default")

DBI::dbGetQuery(conn, "
  SELECT species, round(sum(length_metre) / 1000) AS rearing_km
    FROM habitat.fwa_v1_segment
   WHERE config = 'default' AND rearing
   GROUP BY species")
} # }
```
