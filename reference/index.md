# Package index

## All functions

- [`lnk_access()`](https://newgraphenvironment.github.io/link/reference/lnk_access.md)
  : Build per-segment per-species access from schema tables (portable)

- [`lnk_aggregate()`](https://newgraphenvironment.github.io/link/reference/lnk_aggregate.md)
  : Habitat upstream of each crossing, per species

- [`lnk_artifact_probe()`](https://newgraphenvironment.github.io/link/reference/lnk_artifact_probe.md)
  : Probe the FWA primitives' artifacts and record what is current now

- [`lnk_artifact_read()`](https://newgraphenvironment.github.io/link/reference/lnk_artifact_read.md)
  : Read the recorded source artifacts, one row per expected artifact

- [`lnk_artifact_record()`](https://newgraphenvironment.github.io/link/reference/lnk_artifact_record.md)
  : Record source-artifact identity for DB primitives

- [`lnk_barrier_overrides()`](https://newgraphenvironment.github.io/link/reference/lnk_barrier_overrides.md)
  : Build barrier override list from evidence sources

- [`lnk_barriers_emit()`](https://newgraphenvironment.github.io/link/reference/lnk_barriers_emit.md)
  : Emit slim crossings_lookup + per-source barriers\_\* tables

- [`lnk_barriers_unify()`](https://newgraphenvironment.github.io/link/reference/lnk_barriers_unify.md)
  :

  Unify per-WSG barrier sources into the working-schema
  `<schema>.barriers`

- [`lnk_barriers_views()`](https://newgraphenvironment.github.io/link/reference/lnk_barriers_views.md)
  :

  Create working-schema views over `<persist_schema>.barriers`

- [`lnk_baseline_append()`](https://newgraphenvironment.github.io/link/reference/lnk_baseline_append.md)
  : Append a row to the run-tracking baseline ledger

- [`lnk_baseline_current()`](https://newgraphenvironment.github.io/link/reference/lnk_baseline_current.md)
  : Is this host's baseline already current at the supplied upstream?

- [`lnk_baseline_read()`](https://newgraphenvironment.github.io/link/reference/lnk_baseline_read.md)
  : Read the run-tracking baseline ledger

- [`lnk_bucket_get()`](https://newgraphenvironment.github.io/link/reference/lnk_bucket_get.md)
  : Download a single artifact from a public S3 bucket prefix

- [`lnk_bucket_log()`](https://newgraphenvironment.github.io/link/reference/lnk_bucket_log.md)
  :

  Read the build-identifier `log.json` from a bucket prefix

- [`lnk_catalog()`](https://newgraphenvironment.github.io/link/reference/lnk_catalog.md)
  : Read a habitat export's manifest

- [`lnk_compare_mapping_code()`](https://newgraphenvironment.github.io/link/reference/lnk_compare_mapping_code.md)
  : Compare one watershed group's persisted mapping_code tokens against
  a reference

- [`lnk_compare_rollup()`](https://newgraphenvironment.github.io/link/reference/lnk_compare_rollup.md)
  : Compare one watershed group's persisted state against a reference

- [`lnk_compare_run()`](https://newgraphenvironment.github.io/link/reference/lnk_compare_run.md)
  : Compare one watershed group against a reference dataset

- [`lnk_config()`](https://newgraphenvironment.github.io/link/reference/lnk_config.md)
  : Load a Pipeline Config Bundle (Manifest)

- [`lnk_config_verify()`](https://newgraphenvironment.github.io/link/reference/lnk_config_verify.md)
  : Verify Config Bundle File Checksums and Shape

- [`lnk_db_conn()`](https://newgraphenvironment.github.io/link/reference/lnk_db_conn.md)
  : Connect to FWA PostgreSQL database

- [`lnk_db_load()`](https://newgraphenvironment.github.io/link/reference/lnk_db_load.md)
  : Load a habitat export into PostgreSQL

- [`lnk_downstream_files()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_files.md)
  : Which export files a one-group run needs from the groups downstream
  of it

- [`lnk_downstream_load()`](https://newgraphenvironment.github.io/link/reference/lnk_downstream_load.md)
  : Load the downstream groups' barriers into a persist schema

- [`lnk_fanout_judge()`](https://newgraphenvironment.github.io/link/reference/lnk_fanout_judge.md)
  : Judge the outcome of a parallel fan-out

- [`lnk_habitat_gate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_gate.md)
  : Settle persisted habitat flags on link's access

- [`lnk_habitat_validate()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_validate.md)
  : Validate modelled habitat against fish observations

- [`lnk_habitat_validate_band()`](https://newgraphenvironment.github.io/link/reference/lnk_habitat_validate_band.md)
  : Score the habitat one threshold step adds or removes

- [`lnk_inputs_verify()`](https://newgraphenvironment.github.io/link/reference/lnk_inputs_verify.md)
  : Verify that required Postgres tables exist in a connection

- [`lnk_load()`](https://newgraphenvironment.github.io/link/reference/lnk_load.md)
  : Load override CSVs into a database table

- [`lnk_load_overrides()`](https://newgraphenvironment.github.io/link/reference/lnk_load_overrides.md)
  : Materialize the Tabular Data Files Declared in a Config Bundle

- [`lnk_log_read()`](https://newgraphenvironment.github.io/link/reference/lnk_log_read.md)
  : Read the run-provenance log from a persist schema

- [`lnk_mapping_code()`](https://newgraphenvironment.github.io/link/reference/lnk_mapping_code.md)
  : Build per-segment per-species mapping_code tokens from schema tables

- [`lnk_match()`](https://newgraphenvironment.github.io/link/reference/lnk_match.md)
  : Match crossing records across data systems

- [`lnk_override()`](https://newgraphenvironment.github.io/link/reference/lnk_override.md)
  : Validate and apply overrides to a table

- [`lnk_parity_annotate()`](https://newgraphenvironment.github.io/link/reference/lnk_parity_annotate.md)
  : Annotate a parity rollup against the bcfp divergence taxonomy

- [`lnk_persist_init()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_init.md)
  : Initialize persistent province-wide habitat tables

- [`lnk_persist_write()`](https://newgraphenvironment.github.io/link/reference/lnk_persist_write.md)
  : Persist per-WSG output into the province-wide habitat tables

- [`lnk_pipeline_access()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_access.md)
  : Build per-segment access codes + downstream-barrier indicators

- [`lnk_pipeline_break()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_break.md)
  : Segment the Stream Network at Configured Break Positions

- [`lnk_pipeline_classify()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_classify.md)
  : Classify Stream Segments into Habitat per Species

- [`lnk_pipeline_connect()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_connect.md)
  : Apply Rearing-Spawning and Waterbody Connectivity

- [`lnk_pipeline_crossings()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_crossings.md)
  : Build crossings + barriers\_\* tables from primitives

- [`lnk_pipeline_load()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_load.md)
  : Stage Crossing-Level Overrides

- [`lnk_pipeline_mapping_code()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_mapping_code.md)
  : Build per-segment per-species mapping_code strings (bcfp parity)

- [`lnk_pipeline_prepare()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_prepare.md)
  : Prepare the Network and Barrier Inputs for a Pipeline Run

- [`lnk_pipeline_run()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_run.md)
  : Run the link pipeline end-to-end for one watershed group

- [`lnk_pipeline_setup()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_setup.md)
  : Set Up the Working Schema for a Pipeline Run

- [`lnk_pipeline_species()`](https://newgraphenvironment.github.io/link/reference/lnk_pipeline_species.md)
  : Resolve the Species Set for an AOI

- [`lnk_points_snap()`](https://newgraphenvironment.github.io/link/reference/lnk_points_snap.md)
  : Snap a Postgres table of points to the FWA stream network

- [`lnk_preflight_discharge()`](https://newgraphenvironment.github.io/link/reference/lnk_preflight_discharge.md)
  : Is the discharge a config reads loaded in this database?

- [`lnk_preflight_fresh()`](https://newgraphenvironment.github.io/link/reference/lnk_preflight_fresh.md)
  : Does the installed 'fresh' provide what the pipeline calls?

- [`lnk_preflight_parity()`](https://newgraphenvironment.github.io/link/reference/lnk_preflight_parity.md)
  : Do all hosts' pre-flight stamps agree?

- [`lnk_preflight_stamp()`](https://newgraphenvironment.github.io/link/reference/lnk_preflight_stamp.md)
  : One-line provenance stamp for cross-host pre-flight parity

- [`lnk_preflight_vintage()`](https://newgraphenvironment.github.io/link/reference/lnk_preflight_vintage.md)
  : Are this host's DB primitives fresh enough to model against?

- [`lnk_presence()`](https://newgraphenvironment.github.io/link/reference/lnk_presence.md)
  : Per-AOI species presence with bcfp species-group expansion

- [`lnk_review_build()`](https://newgraphenvironment.github.io/link/reference/lnk_review_build.md)
  : Write the habitat review set

- [`lnk_review_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_review_tiles_build.md)
  : Build map tiles of the habitat review set

- [`lnk_rollup_wsg()`](https://newgraphenvironment.github.io/link/reference/lnk_rollup_wsg.md)
  : Roll up per-(WSG, species) length metrics from persisted state

- [`lnk_rules_build()`](https://newgraphenvironment.github.io/link/reference/lnk_rules_build.md)
  : Build habitat eligibility rules YAML from dimensions CSV

- [`lnk_scenario_export()`](https://newgraphenvironment.github.io/link/reference/lnk_scenario_export.md)
  : Publish link's habitat flags per config as Parquet + manifest

- [`lnk_scenario_rollup()`](https://newgraphenvironment.github.io/link/reference/lnk_scenario_rollup.md)
  : Write a habitat export's roll-up table

- [`lnk_species_pooling()`](https://newgraphenvironment.github.io/link/reference/lnk_species_pooling.md)
  : Resolve which observation species count as each model species, per
  WSG

- [`lnk_stamp()`](https://newgraphenvironment.github.io/link/reference/lnk_stamp.md)
  : Capture a Pipeline Run Stamp

- [`lnk_stamp_finish()`](https://newgraphenvironment.github.io/link/reference/lnk_stamp_finish.md)
  : Finalize an in-progress run stamp

- [`lnk_streams_parent()`](https://newgraphenvironment.github.io/link/reference/lnk_streams_parent.md)
  : Join each full segment to the minimal segment it was cut from

- [`lnk_tiles_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_build.md)
  : Build a config's habitat tiles from a published export

- [`lnk_tiles_diff_build()`](https://newgraphenvironment.github.io/link/reference/lnk_tiles_diff_build.md)
  : Build habitat change tiles: one config against another

- [`lnk_vocabulary_read()`](https://newgraphenvironment.github.io/link/reference/lnk_vocabulary_read.md)
  : Read link's output vocabulary

- [`lnk_vocabulary_resolve()`](https://newgraphenvironment.github.io/link/reference/lnk_vocabulary_resolve.md)
  : Name a config's output in the vocabulary

- [`lnk_working_schemas()`](https://newgraphenvironment.github.io/link/reference/lnk_working_schemas.md)
  : List the working and scratch schemas link leaves in a database

- [`lnk_wsg_downstream_check()`](https://newgraphenvironment.github.io/link/reference/lnk_wsg_downstream_check.md)
  : Verify downstream state before modelling a watershed group

- [`lnk_wsg_resolve()`](https://newgraphenvironment.github.io/link/reference/lnk_wsg_resolve.md)
  : Resolve the Set of Watershed Groups to Model
