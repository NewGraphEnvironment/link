# Read a habitat export's manifest

The manifest written by
[`lnk_scenario_export()`](https://newgraphenvironment.github.io/link/reference/lnk_scenario_export.md)
is the only index of a published tree: the bucket is not listable, so
readers go through it. Each part's Hive fields (`config`, `species`,
`code`) come from its key, the one place they are written, and its
`href` resolves relative to the manifest.

## Usage

``` r
lnk_catalog(manifest)
```

## Arguments

- manifest:

  Path or URL of `manifest.json`.

## Value

A data frame, one row per part: `dataset`, `config`, `species`, `code`,
`drainage`, `wsgs`, `key`, `href`, `rows`, `bytes`, `md5`, and
`version_id` (the S3 object version a publish recorded, NA in a tree
built locally or published before link#334;
[`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md)
fetches that version, so a reader pinned to a manifest, and allowed to
name versions, reads the parts it lists while the bucket keeps them: at
least 30 days after a republish supersedes them; otherwise a part reads
only if its content is unchanged). Attributes: `manifest` (where it was
read), `id`, `built`, `provenance`, `datasets` (each dataset's column
contract as the export wrote it), `configs` (per config: the log rows of
each build, config hashes, the builds' tokens, discharge, bundles),
`files` (the provenance and bundle files), `tiles` (per config, its
PMTiles file from
[`lnk_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_build.md):
`key`, `md5`, `bytes`, `version_id` once published, the md5s of the
parts it was built from, and how it was built; an empty list in a tree
with none), `tiles_diff` (per pair of configs, its change tiles from
[`lnk_tiles_diff_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_diff_build.md),
the same fields with `from` and `to`; an empty list in a tree with none)
and `rollup` (the roll-up table from
[`lnk_scenario_rollup()`](https://newgraphenvironment.github.io/link/reference/lnk_scenario_rollup.md):
`key`, `md5`, `bytes`, `rows`, `version_id` once published, its
`sources`, each build's `barrier_rules` and `build`; an empty list in a
tree with none).

## Details

`manifest` may be a local path, an `https://` URL (an anonymous read,
for a public prefix) or an `s3://` URL. An `s3://` read goes through the
`aws` command line with the caller's credentials, which a private prefix
needs: `habitat/` is staged private (link#308).

## See also

Other export:
[`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md),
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
cat <- lnk_catalog("s3://fresh-bc/habitat/fwa/v1/manifest.json")
table(cat$config, cat$species)

# which builds produced the default config's parts?
runs <- attr(cat, "configs")[[1]]$runs
vapply(runs, function(r) r$run_id, character(1))
} # }
```
