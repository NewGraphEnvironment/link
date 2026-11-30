# Persist per-WSG output into the province-wide habitat tables

The write half of the persist family, beside
[`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md),
which creates the tables (named `lnk_pipeline_persist()` before 0.95.0,
link#177).

## Usage

``` r
lnk_persist_write(
  conn,
  aoi,
  cfg,
  species,
  schema = paste0("working_", tolower(aoi))
)
```

## Arguments

- conn:

  DBI connection.

- aoi:

  Watershed group code (e.g. `"LRDO"`).

- cfg:

  An `lnk_config` object with `cfg$pipeline$schema` set.

- species:

  Character vector of species codes to persist. Should match what
  [`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md)
  was called with — typically
  [`lnk_pipeline_species()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_species.md)
  output for the AOI. Empty for a group where only species the bundle
  pauses are present: no habitat table is written, and the other tables
  are replaced as usual.

- schema:

  Working schema (per-WSG staging). Default
  `paste0("working_", tolower(aoi))`.

## Value

`conn` invisibly.

## Details

Copies the per-WSG staging tables (`<schema>.streams`,
`<schema>.streams_habitat`) from the working schema into the persistent
province-wide tables (`<persist_schema>.streams`,
`<persist_schema>.streams_habitat_<sp>`, one per species), and, where
the working schema holds them, its barriers, overrides, access,
mapping-code and near-river tables and its PSCIS placement
(`<persist_schema>.pscis`, with `match_source` `snap` or `xref`).
Wide-per- species pivot — fresh's long-format `streams_habitat` (one row
per segment-species) becomes one row per segment in each per-species
table.

Idempotent: each call DELETEs all rows for the given AOI before
INSERTing the fresh ones, so re-running a WSG cleanly replaces its data
without affecting other WSGs.

Column projection is driven by `cols_streams` + `cols_habitat` (named
vectors at the top of `R/lnk_persist_init.R`) — single source of truth
shared with
[`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md).

Call after
[`lnk_pipeline_connect()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_connect.md)
in the per-WSG orchestrator, before computing any rollup queries that
should reflect the final per-species classification.
