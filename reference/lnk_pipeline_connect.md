# Apply Rearing-Spawning and Waterbody Connectivity

Sixth and final phase of the habitat classification pipeline. Runs the
connectivity logic that `frs_habitat()` executes internally —
rearing-spawning clustering via
[`fresh::frs_cluster()`](https://newgraphenvironment.github.io/fresh/reference/frs_cluster.html)
and connected-waterbody rules via `fresh:::.frs_connected_waterbody()` —
configured by per-species flags in `loaded$parameters_fresh`:

## Usage

``` r
lnk_pipeline_connect(
  conn,
  aoi,
  cfg,
  loaded,
  schema,
  species = NULL,
  thresholds_csv = NULL
)
```

## Arguments

- conn:

  A
  [DBI::DBIConnection](https://dbi.r-dbi.org/reference/DBIConnection-class.html)
  object.

- aoi:

  Character. Watershed group code (kept for signature consistency with
  the other pipeline phases; not used in this phase — connectivity
  operates on the classified table which is already AOI-scoped).

- cfg:

  An `lnk_config` object from
  [`lnk_config()`](https://newgraphenvironment.github.io/link/reference/lnk_config.md).

- loaded:

  Named list of tibbles from
  [`lnk_load_overrides()`](https://newgraphenvironment.github.io/link/reference/lnk_load_overrides.md).
  Carries `parameters_fresh` and `wsg_species_presence`.

- schema:

  Character. Working schema name: connectivity reads `<schema>.streams`
  and `<schema>.user_habitat_classification`, and updates
  `<schema>.streams_habitat`.

- species:

  Character vector. Species to run connectivity for. Default derives the
  same way as
  [`lnk_pipeline_classify()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_classify.md).

- thresholds_csv:

  Path to the habitat thresholds CSV. Default `NULL` uses the config's
  own `files$parameters_habitat_thresholds`, falling back (with a
  message) to the copy shipped with fresh when the config declares none.

## Value

`conn` invisibly, for pipe chaining.

## Details

- `cluster_rearing` — enables three-phase rearing-spawning clustering
  for the species

- `cluster_direction`, `cluster_bridge_gradient`,
  `cluster_bridge_distance`, `cluster_confluence_m` — cluster parameters

- `cluster_spawning` — enables spawn clustering for rules with
  `requires_connected: rearing` (e.g. SK spawning adjacent to rearing
  lakes)

Mutates `<schema>.streams_habitat` in place, adjusting `spawning` /
`rearing` booleans per species based on connectivity.

Calls
[`fresh::frs_habitat_connect()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat_connect.html),
the step
[`fresh::frs_habitat()`](https://newgraphenvironment.github.io/fresh/reference/frs_habitat.html)
runs. A bundle that sets `pipeline: known_spawning_connect:` also hands
it the bundle's known habitat (`<schema>.user_habitat_classification`,
written by
[`lnk_pipeline_prepare()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_prepare.md)):
a segment the table marks as known spawning then counts as spawning when
a rearing cluster is tested, for the species the key lists under
`species:` (each must have `cluster_rearing` in
`loaded$parameters_fresh`), in the upstream check for those under
`upstream:` (all of them when it is absent). Known spawning never sets
`spawning` here. Segments are matched to the table's ranges by
`pipeline: habitat_range_mode:` (`contain` when absent). Under a bundle
that applies the overlay (`apply_habitat_overlay`),
[`lnk_pipeline_classify()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_classify.md)
has already written known spawning into `spawning` by the same range
rule, so the trigger adds nothing there.

## See also

Other pipeline:
[`lnk_habitat_gate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_gate.md),
[`lnk_pipeline_access()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_access.md),
[`lnk_pipeline_break()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_break.md),
[`lnk_pipeline_classify()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_classify.md),
[`lnk_pipeline_crossings()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_crossings.md),
[`lnk_pipeline_load()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_load.md),
[`lnk_pipeline_mapping_code()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_mapping_code.md),
[`lnk_pipeline_prepare()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_prepare.md),
[`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md),
[`lnk_pipeline_setup()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_setup.md),
[`lnk_pipeline_species()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_species.md),
[`lnk_presence()`](https://newgraphenvironment.github.io/link/reference/lnk_presence.md),
[`lnk_working_schemas()`](https://newgraphenvironment.github.io/link/reference/lnk_working_schemas.md)

## Examples

``` r
if (FALSE) { # \dontrun{
conn   <- lnk_db_conn()
cfg    <- lnk_config("bcfishpass")
loaded <- lnk_load_overrides(cfg)
schema <- "working_bulk"

lnk_pipeline_setup(conn, schema)
lnk_pipeline_load(conn, "BULK", cfg, loaded, schema)
lnk_pipeline_prepare(conn, "BULK", cfg, loaded, schema,
                     conn_tunnel = conn)  # writes <schema>.dams
lnk_pipeline_crossings(conn, "BULK", cfg, loaded, schema)
lnk_pipeline_break(conn, "BULK", cfg, loaded, schema)
lnk_pipeline_classify(conn, "BULK", cfg, loaded, schema)
lnk_pipeline_connect(conn, "BULK", cfg, loaded, schema)

DBI::dbDisconnect(conn)
} # }
```
