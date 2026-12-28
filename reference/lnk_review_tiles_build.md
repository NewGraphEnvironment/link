# Build map tiles of the habitat review set

Writes one PMTiles file a review map can draw from: each segment of a
habitat review set
([`lnk_review_build()`](https://newgraphenvironment.github.io/link/reference/lnk_review_build.md))
once, with a column per species and stage for the habitat each config
draws, the species' access and, where the set has them, the segment's
grade and its class or why it has none. What each species' rule is, its
status and how much of it is drawn go in `keys.json` beside the tiles,
with the limits a map says beside the grades. The layer, the columns and
the zoom a segment can first appear at are the contract
`inst/extdata/review_tiles_v1.yaml`.

## Usage

``` r
lnk_review_tiles_build(
  set,
  dir,
  cache_dir = tools::R_user_dir("link", "cache")
)
```

## Arguments

- set:

  The review set: a directory, or an `s3://` or `https://` address.

- dir:

  Directory to write into, made if absent. Tiles already there are
  replaced; their receipt goes first, so a build that fails part way
  leaves none.

- cache_dir:

  Where downloaded files are kept (see
  [`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md)).

## Value

Invisibly, a list: `dir`, `recipe_id` and `receipt_sha256` of the
receipt, and `summary`, the number of features and of segments per
species and stage.

## Details

Three files land in `dir`: `review.pmtiles`, `keys.json` and
`receipt.json`, which names the other two by SHA-256 and the review set
they were made from by its recipe and its files' SHA-256. It reads no
database, so the same call makes the tiles again when the set is
replaced.

It stops, with a count of each cause, on a set whose rows do not make
one feature per segment: two rows for a species and stage, or rows of
one segment that disagree on its position, its line or a species'
access. It reads the written tiles back and stops when they end at a
lower zoom, or hold fewer segments, than were written.

## See also

Other export:
[`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md),
[`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md),
[`lnk_downstream_files()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_files.md),
[`lnk_downstream_load()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_load.md),
[`lnk_review_build()`](https://newgraphenvironment.github.io/link/reference/lnk_review_build.md),
[`lnk_scenario_export()`](https://newgraphenvironment.github.io/link/reference/lnk_scenario_export.md),
[`lnk_scenario_rollup()`](https://newgraphenvironment.github.io/link/reference/lnk_scenario_rollup.md),
[`lnk_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_build.md),
[`lnk_tiles_diff_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_diff_build.md)

## Examples

``` r
if (FALSE) { # \dontrun{
# needs tippecanoe 2.17 or later on the PATH
tiles <- lnk_review_tiles_build("s3://fresh-bc/habitat/review_segment",
                                dir = "review_tiles")
tiles$summary$features

# what a map says beside chinook rearing's lines
words <- jsonlite::fromJSON("review_tiles/keys.json")
words$keys[words$keys$rule_id == "CH_rear_v1", c("status", "difference")]
} # }
```
