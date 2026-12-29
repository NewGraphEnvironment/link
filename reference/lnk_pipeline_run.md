# Run the link pipeline end-to-end for one watershed group

Modelling-only umbrella: chains the `lnk_pipeline_*` phases and the
persist write-out into a single call. Produces per-WSG segment data in
the persistent province-wide tables (`<persist_schema>.streams`,
`streams_habitat_<sp>` per species, `barriers`).

## Usage

``` r
lnk_pipeline_run(
  conn,
  aoi,
  cfg,
  loaded,
  schema = paste0("working_", tolower(aoi)),
  dams = TRUE,
  cleanup_working = TRUE,
  mapping_code = FALSE,
  habitat_gate = TRUE,
  log = TRUE,
  run_uid = Sys.getenv("LNK_RUN_UID", NA_character_),
  run_label = Sys.getenv("LNK_RUN_LABEL", NA_character_),
  notes = NA_character_
)
```

## Arguments

- conn:

  DBI connection to the local pipeline database (typically localhost
  fwapg).

- aoi:

  Watershed group code (e.g. `"ADMS"`). Validated against
  `^[A-Z]{3,5}$`.

- cfg:

  An `lnk_config` object (from
  [`lnk_config()`](https://newgraphenvironment.github.io/link/reference/lnk_config.md)).

- loaded:

  Named list from
  [`lnk_load_overrides()`](https://newgraphenvironment.github.io/link/reference/lnk_load_overrides.md).

- schema:

  Working schema name. Default `paste0("working_", tolower(aoi))`.
  Per-WSG staging tables live here; dropped on exit when
  `cleanup_working = TRUE`. A schema that holds results is refused
  before anything is written, because this one is dropped and made
  again: `fresh`, any `fresh_*`, the config's own `cfg$pipeline$schema`,
  and any schema holding a run-log table.

- dams:

  Logical. When `TRUE` (default), pass `conn` as `conn_tunnel` to
  [`lnk_pipeline_prepare()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_prepare.md)
  so the CABD dams step runs from local `cabd.dams`. Pass `FALSE` to
  skip dams entirely.

- cleanup_working:

  Logical. When `TRUE` (default), drop the `<schema>` working schema at
  the end, and on an error after the schema is set up too (link#159), so
  a failed group leaves no working tables. Pass `FALSE` for interactive
  debug / manual inspection, or to keep the schema after a failure
  (`data-raw/wsg_run_one.R` does).

- mapping_code:

  Logical. Gates only the mapping_code **token assembly** (phase 13) —
  when `TRUE`,
  [`lnk_mapping_code()`](https://newgraphenvironment.github.io/link/reference/lnk_mapping_code.md)
  runs and `<persist_schema>.streams_mapping_code` is produced for the
  WSG, consumed downstream by `data-raw/build_species_views.R --bcfp`
  (QGIS bcfp-shape symbology). Default `FALSE`, which leaves the group
  with no codes: an earlier build's are deleted with its segments
  (link#630), until a recompute or a build with `TRUE` writes them.
  **`streams_access` is built and persisted regardless of this flag**
  (phase 10a, link#218) — access is foundational, not
  mapping_code-specific. Methodology shift from pre-#187 compare_wsg:
  access uses link's own per-species barriers (via `blocks_species`
  predicate on `<schema>.barriers`), not bcfp's tunnel-staged tables.

- habitat_gate:

  Logical. When `TRUE` (default), settle the persisted habitat flags on
  `streams_access` with
  [`lnk_habitat_gate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_gate.md)
  (phase 12, link#349). `FALSE` keeps fresh's classify-time flags, for
  measuring what the gate changes; the log row's `habitat_gate_*`
  columns stay NULL.

- log:

  Logical. When `TRUE` (default), record run provenance into
  `<persist_schema>.log` and its companion tables (link#127) — which
  config produced this network, what that config actually said, which
  primitive vintage it read, and when. The open row is written before
  any modelling so `wsg_upstream` reflects the state the run started
  from; everything after it degrades to a warning rather than failing
  the run. Pass `FALSE` for throwaway runs.

- run_uid:

  Character. Identifies one *dispatch* — every host and every watershed
  group of a single `data-raw/study_area_run.sh` invocation share it, so
  "every row of that run" is one equality rather than a time window plus
  a host list (link#262). Defaults to the `LNK_RUN_UID` env var, which
  the driver exports to the local leg and into the cypher ssh string.
  `NA` for an ad-hoc single-WSG call is correct: there was no dispatch
  to belong to. Distinct from `run_id`, which is minted per call and is
  the log's PK.

- run_label:

  Character. Groups a campaign across hosts and WSGs (e.g.
  `"provincial_default_rearbreaks"`). Operator-supplied free text —
  never assume it is unique; `run_uid` is the machine identifier.
  Defaults to the `LNK_RUN_LABEL` env var so orchestrators can set it
  once.

- notes:

  Character. Free-form note stored on the run row.

## Value

`conn`, invisibly. Side effects are the writes into
`<persist_schema>.streams`, `streams_habitat_<sp>` (settled on
`streams_access`), `streams_access` and `barriers`.

## Details

This is the **modelling boundary** — the link package's deliverable.
Comparison against bcfishpass (or any future reference) lives in
[`lnk_compare_rollup()`](https://newgraphenvironment.github.io/link/reference/lnk_compare_rollup.md),
which reads the persisted state. The split lets re-running the pipeline
and re-running the comparison happen independently; an orchestrator
loop's resume check can probe PG state via `link:::.lnk_wsg_persisted()`
rather than the comparison RDS artifact.

### Phase order

Before any phase,
[`lnk_vocabulary_resolve()`](https://newgraphenvironment.github.io/link/reference/lnk_vocabulary_resolve.md)
names the output on its four axes (cut, access, gradient, flow). A
config the vocabulary has no live token for is refused before anything
is written, and the tokens go in the run's `<persist_schema>.log` row.

1.  [`lnk_pipeline_setup()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_setup.md)
    — create per-WSG working schema.

2.  [`lnk_pipeline_load()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_load.md)
    — stages the modelled crossing fixes, PSCIS status overrides and
    field assessments.

3.  [`lnk_pipeline_prepare()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_prepare.md)
    — falls, definite + control, habitat confirms, gradient barriers,
    natural barriers, barrier overrides, per-model minimal reduction,
    base segments. Passes `conn` as `conn_tunnel` when `dams = TRUE` so
    CABD dams flow through.

4.  [`lnk_pipeline_crossings()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_crossings.md)
    — match PSCIS to modelled crossings.

5.  [`lnk_pipeline_break()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_break.md)
    — observations, gradient minimal, definite, habitat endpoints,
    crossings — in config-defined order. 5a. **Parent gradient**
    (`pipeline: gradient: source: parent`, link#463). The working
    segments are mapped one to one onto `schema_full`'s by position and
    their `gradient` set to the parent's from
    `<schema_full>.streams_parent`, so classify, connect and the
    persisted `gradient` read it. Judged right after the vocabulary,
    before the log opens: the parent rows must come from the group's
    newest builds in `schema_full` and the minimal schema, and the
    persist schema must be neither. The log row's `notes` name the two
    runs.

6.  [`lnk_pipeline_species()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_species.md)
    — resolve the active species set for this AOI (cfg\$species ∩
    wsg_species_presence). Empty is a group where only species the
    bundle pauses are present: steps 7 and 8 and the habitat gate are
    skipped, and the group is persisted with its segments, barriers and
    access annotations but no habitat. A group where no rules species is
    present is an error.

7.  [`lnk_pipeline_classify()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_classify.md)
    — assemble `streams_breaks` and run `frs_habitat_classify()`.

8.  [`lnk_pipeline_connect()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_connect.md)
    — per-species cluster + connected_waterbody.

9.  [`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md)
    — create persistent target tables if absent.

10. [`lnk_barriers_unify()`](https://newgraphenvironment.github.io/link/reference/lnk_barriers_unify.md)
    — unify per-source barriers into a single working-schema table
    (always; promotes the mapping_code-only flag in
    [`lnk_compare_run()`](https://newgraphenvironment.github.io/link/reference/lnk_compare_run.md)
    to canonical PG state). 10a. **Access phase (always-on, link#218).**
    Runs between barriers_unify and persist: a pre-persist of the
    current WSG (so the next two steps see cross-WSG barriers),
    [`lnk_barriers_views()`](https://newgraphenvironment.github.io/link/reference/lnk_barriers_views.md)
    (tunnel-free, link-canonical per-species views over
    `<persist_schema>.barriers`), and
    [`lnk_pipeline_access()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_access.md)
    (writes working `streams_access`). Access is foundational —
    mapping_code depends on it — so it builds regardless of
    `mapping_code`. See link#187, \#196.

11. [`lnk_persist_write()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_write.md)
    — copy per-WSG streams + per-species habitat + barriers +
    streams_access into `<persist_schema>` (idempotent
    DELETE-WHERE-WSG + INSERT). The group's rows in the habitat tables
    of species not classified here (paused, or no longer present) are
    then deleted, so no earlier build's habitat outlives its segments,
    and so are its `streams_mapping_code` rows, which phase 13 writes
    anew (link#630).

12. [`lnk_habitat_gate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_gate.md)
    — settle the persisted habitat flags on `streams_access`: where
    `access_<sp>` is 0, `accessible`, `spawning`, `rearing`,
    `lake_rearing` and `wetland_rearing` go FALSE (link#349).

13. *Optional* mapping_code token assembly — gated by
    `mapping_code = TRUE`.
    [`lnk_mapping_code()`](https://newgraphenvironment.github.io/link/reference/lnk_mapping_code.md)
    reads the persisted `streams_access` and the settled habitat, and
    writes `<persist_schema>.streams_mapping_code`.

## See also

[`lnk_compare_rollup()`](https://newgraphenvironment.github.io/link/reference/lnk_compare_rollup.md),
[`lnk_compare_run()`](https://newgraphenvironment.github.io/link/reference/lnk_compare_run.md),
[`lnk_pipeline_setup()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_setup.md),
[`lnk_persist_write()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_write.md)

Other pipeline:
[`lnk_habitat_gate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_gate.md),
[`lnk_pipeline_access()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_access.md),
[`lnk_pipeline_break()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_break.md),
[`lnk_pipeline_classify()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_classify.md),
[`lnk_pipeline_connect()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_connect.md),
[`lnk_pipeline_crossings()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_crossings.md),
[`lnk_pipeline_load()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_load.md),
[`lnk_pipeline_mapping_code()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_mapping_code.md),
[`lnk_pipeline_prepare()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_prepare.md),
[`lnk_pipeline_setup()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_setup.md),
[`lnk_pipeline_species()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_species.md),
[`lnk_presence()`](https://newgraphenvironment.github.io/link/reference/lnk_presence.md),
[`lnk_working_schemas()`](https://newgraphenvironment.github.io/link/reference/lnk_working_schemas.md)

## Examples

``` r
if (FALSE) { # \dontrun{
conn <- lnk_db_conn()
cfg <- lnk_config("bcfishpass")
loaded <- lnk_load_overrides(cfg)

# Model one WSG end-to-end (~70s)
lnk_pipeline_run(conn = conn, aoi = "ADMS",
                 cfg = cfg, loaded = loaded)

# Verify PG state
DBI::dbGetQuery(conn,
  "SELECT count(*) FROM fresh.streams WHERE watershed_group_code = 'ADMS'")
} # }
```
