# Stage Crossing-Level Overrides

Second phase of the habitat classification pipeline. Stages, in the
working schema, the config bundle's crossing-level corrections for an
AOI. It builds no crossings table:
[`lnk_pipeline_crossings()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_crossings.md)
builds `<schema>.crossings` from the database primitives (PSCIS
assessments, CABD dams, modelled stream crossings) and applies them
there:

## Usage

``` r
lnk_pipeline_load(conn, aoi, cfg, loaded, schema)
```

## Arguments

- conn:

  A
  [DBI::DBIConnection](https://dbi.r-dbi.org/reference/DBIConnection-class.html)
  object (localhost fwapg, typically from
  [`lnk_db_conn()`](https://newgraphenvironment.github.io/link/reference/lnk_db_conn.md)).

- aoi:

  Character. Today accepts a watershed group code (e.g. `"BULK"`).
  Filtering against `watershed_group_code` columns in the CSVs means
  polygon / ltree AOIs are not yet supported here; those will come as a
  follow-up.

- cfg:

  An `lnk_config` object from
  [`lnk_config()`](https://newgraphenvironment.github.io/link/reference/lnk_config.md).

- loaded:

  Named list of tibbles from
  [`lnk_load_overrides()`](https://newgraphenvironment.github.io/link/reference/lnk_load_overrides.md).
  Carries the override CSVs (`user_modelled_crossing_fixes`,
  `user_pscis_barrier_status`, `crossing_assessments_link`) this phase
  stages.

- schema:

  Character. Working schema name (validated). Must already exist — call
  [`lnk_pipeline_setup()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_setup.md)
  first.

## Value

`conn` invisibly, for pipe chaining.

## Details

1.  **Modelled crossing fixes** — imagery/field corrections of modelled
    crossings (`structure`). A modelled crossing with a structure other
    than `"OBS"` is left out of the crossings table; an `"OBS"` one is
    set `"PASSABLE"`.

2.  **PSCIS barrier status overrides** — expert-curated
    `user_barrier_status` values replace the assessed `barrier_status`
    of a PSCIS crossing.

The `barrier_status` column on `<schema>.crossings` is the
bcfishpass-parity label — `{PASSABLE, POTENTIAL, BARRIER, UNKNOWN}` —
from the crossing's source and these overrides. Which crossings count as
human-made barriers is a separate question, answered by the bundle's
barrier rules (`parameters_barrier_rules.csv`, link#341), which may read
this status or the assessment's measurements.

Falls, user-identified definite barriers, observation exclusions, and
habitat classification CSVs are loaded by
[`lnk_pipeline_prepare()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_prepare.md)
where they are consumed, not here.

Writes to these tables under the caller's working schema:

- `<schema>.crossing_fixes` — modelled fixes for the AOI (only when the
  config bundle has fixes matching this AOI)

- `<schema>.pscis_fixes` — PSCIS status overrides for the AOI (only when
  the config bundle has entries matching this AOI)

- `<schema>.crossing_assessments_link` — the bundle's own field
  assessments of crossings, typed (whenever the bundle declares
  `crossing_assessments_link`, rows or none; link#557), which a barrier
  rule reads as `field_assessment`

## See also

Other pipeline:
[`lnk_habitat_gate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_gate.md),
[`lnk_pipeline_access()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_access.md),
[`lnk_pipeline_break()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_break.md),
[`lnk_pipeline_classify()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_classify.md),
[`lnk_pipeline_connect()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_connect.md),
[`lnk_pipeline_crossings()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_crossings.md),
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
lnk_pipeline_load(conn, aoi = "BULK", cfg = cfg, loaded = loaded,
                  schema = schema)

# Inspect what was staged
DBI::dbGetQuery(conn, sprintf(
  "SELECT structure, count(*) FROM %s.crossing_fixes GROUP BY 1", schema))

DBI::dbDisconnect(conn)
} # }
```
