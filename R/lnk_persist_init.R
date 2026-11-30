#' Column shape for the persistent province-wide tables.
#'
#' Single source of truth referenced by both `lnk_persist_init()` (DDL)
#' and `lnk_persist_write()` (INSERT projection). Mirrors bcfp's
#' `bcfishpass.streams` + `bcfishpass.habitat_linear_<sp>` for query
#' familiarity, with link's `id_segment` joining `watershed_group_code`
#' as primary-key partner.
#'
#' Modify here to change shape — both DDL and INSERT pick up the change.
#' @noRd
cols_streams <- c(
  id_segment               = "integer NOT NULL",
  watershed_group_code     = "varchar(4) NOT NULL",
  linear_feature_id        = "bigint",
  edge_type                = "integer",
  blue_line_key            = "integer",
  watershed_key            = "integer",
  gnis_name                = "varchar(80)",
  stream_order             = "integer",
  stream_magnitude         = "integer",
  waterbody_key            = "integer",
  feature_code             = "varchar(10)",
  wscode_ltree             = "ltree",
  localcode_ltree          = "ltree",
  channel_width            = "double precision",
  channel_width_source     = "text",
  stream_order_parent      = "integer",
  gradient                 = "double precision",
  downstream_route_measure = "double precision",
  upstream_route_measure   = "double precision",
  length_metre             = "double precision",
  geom                     = "geometry(MultiLineStringZM, 3005)"
)

#' @noRd
cols_habitat <- c(
  id_segment           = "integer NOT NULL",
  watershed_group_code = "varchar(4) NOT NULL",
  accessible           = "boolean",
  spawning             = "boolean",
  rearing              = "boolean",
  lake_rearing         = "boolean",
  wetland_rearing      = "boolean"
)

#' Column shape for the per-segment per-species access table.
#'
#' Persist mirror of `lnk_pipeline_access()`'s scalar output projection.
#' Per-species columns generated dynamically at DDL/INSERT time from the
#' bundle's `species` arg — `has_barriers_<sp>_dnstr` (boolean) and
#' `access_<sp>` (integer code per `lnk_pipeline_access` doc:
#' -9=absent / 0=blocked / 1=modelled-accessible / 2=observed-upstream).
#' Array columns (`barriers_<sp>_dnstr`, `obsrvtn_species_codes_upstr`)
#' stay in-memory on the returned tibble; not persisted.
#'
#' See `R/lnk_pipeline_access.R` for the source projection. See link#187
#' for the persist-this-and-mapping_code design.
#' @noRd
cols_streams_access_base <- c(
  id_segment                = "integer NOT NULL",
  watershed_group_code      = "varchar(4) NOT NULL"
)
#' Per-source flag column generator for `streams_access` (link#196).
#'
#' Returns a named character vector keyed by column-name → DDL type for
#' the per-barrier-source downstream flags + the indicator columns.
#' These columns are consumed by `lnk_pipeline_mapping_code` for the
#' second-token classification (DAM / MODELLED / ASSESSED / REMEDIATED /
#' NONE). Without them persisted, `lnk_mapping_code` reads the persist
#' table and finds the flags absent → all second tokens default to
#' NONE (the v0.40.2 PARS BT bug).
#'
#' Hardcoded source classes (anthropogenic / pscis / dams /
#' remediations) match the keys `lnk_pipeline_run` passes as
#' `barrier_sources` to `lnk_pipeline_access`. Data-driving these per
#' bundle is link#197 territory.
#' @noRd
.lnk_cols_streams_access_source_flags <- function() {
  c(
    has_barriers_anthropogenic_dnstr = "boolean",
    has_barriers_pscis_dnstr         = "boolean",
    has_barriers_dams_dnstr          = "boolean",
    has_barriers_remediations_dnstr  = "boolean",
    dam_dnstr_ind                    = "boolean",
    remediated_dnstr_ind             = "boolean"
  )
}

# `has_observation_key_upstr` is observations-conditional; still
# omitted from the persist base shape until a consumer requires it.

#' Per-species column generator for `streams_access`.
#'
#' Returns a named character vector keyed by column-name → DDL type,
#' two columns per species (`has_barriers_<sp>_dnstr` boolean,
#' `access_<sp>` integer). Combined with `cols_streams_access_base` at
#' DDL/INSERT time.
#' @noRd
.lnk_cols_streams_access_per_sp <- function(species) {
  sp <- tolower(species)
  # paste0() over no species is one name, not none (a paused-only group, #432).
  if (length(sp) == 0L) return(stats::setNames(character(0), character(0)))
  c(
    setNames(rep("boolean", length(sp)),
             paste0("has_barriers_", sp, "_dnstr")),
    setNames(rep("integer", length(sp)),
             paste0("access_", sp))
  )
}

#' Column shape for the per-segment per-species mapping_code table.
#'
#' Persist mirror of `lnk_pipeline_mapping_code()`'s output. Per-species
#' columns generated dynamically — `mapping_code_<sp>` text. QGIS bcfp-
#' shape symbology consumer (`data-raw/build_species_views.R --bcfp`).
#'
#' See `R/lnk_pipeline_mapping_code.R` for the source projection.
#' See link#187 for the persist-and-decouple design.
#' @noRd
cols_streams_mapping_code_base <- c(
  id_segment           = "integer NOT NULL",
  watershed_group_code = "varchar(4) NOT NULL"
)

#' Per-species column generator for `streams_mapping_code`.
#' @noRd
.lnk_cols_streams_mapping_code_per_sp <- function(species) {
  sp <- tolower(species)
  if (length(sp) == 0L) return(stats::setNames(character(0), character(0)))
  setNames(rep("text", length(sp)), paste0("mapping_code_", sp))
}

#' Column shape for the unified province-wide barriers table.
#'
#' `<persist_schema>.barriers` holds all access-time barriers across all
#' source families with a pre-computed `blocks_species text[]` predicate.
#' Cross-WSG dnstr lookups in [lnk_pipeline_access()] resolve correctly
#' regardless of which WSG a barrier physically lives in — fixes the
#' PARS BT 60% defect (PARS drains through dams in PCEA / UPCE WSGs)
#' and unblocks any regional run that crosses WSG boundaries.
#'
#' See link#152.
#' @noRd
cols_barriers <- c(
  id_barrier               = "text NOT NULL",
  watershed_group_code     = "varchar(4) NOT NULL",
  barrier_source           = "varchar(20) NOT NULL",
  barrier_subtype          = "varchar(50)",
  passability              = "varchar(20)",
  blocks_species           = "text[]",
  linear_feature_id        = "bigint",
  blue_line_key            = "integer",
  watershed_key            = "integer",
  downstream_route_measure = "double precision",
  wscode_ltree             = "ltree",
  localcode_ltree          = "ltree",
  geom                     = "geometry(Point, 3005)"
)

#' Column shape for the province-wide barrier-overrides table.
#'
#' `<persist_schema>.barrier_overrides` holds the per-(segment x species)
#' observation/habitat barrier-skip list (`lnk_barrier_overrides` output)
#' accumulated across all WSGs. Persisted province-wide so the per-species
#' access view (`barriers_<sp>_access`, [lnk_barriers_views()]) can
#' anti-join it for natural barriers in ANY WSG a downstream walk crosses —
#' the cross-WSG twin of the link#152 barriers fix. One named vector drives
#' both the DDL ([lnk_persist_init()]) and the INSERT projection
#' ([lnk_persist_write()]). link#200.
#' @noRd
cols_barrier_overrides <- c(
  blue_line_key            = "integer NOT NULL",
  downstream_route_measure = "double precision NOT NULL",
  species_code             = "text NOT NULL",
  watershed_group_code     = "varchar(4) NOT NULL"
)

#' Column shape for what each lift rests on (link#434).
#'
#' `<persist_schema>.barrier_override_evidence`: one row per barrier a group's
#' build lifted, species and evidence record, from
#' [lnk_barrier_overrides()]'s `evidence` table. An observation lift lists
#' each record that met the rule (`evidence_key` its `observation_key`,
#' `species_code_recorded` the code it is filed under, `evidence_wsg` its own
#' group, which can be another group upstream); a habitat lift lists each
#' confirming habitat row. Every observation row carries the rule as applied.
#' `lift_rule` names the rule the row counted under (link#236): a species'
#' `own` rule, a further rule's name, or `habitat`. One record can count under
#' two rules of one lift, so it is part of the key.
#' Its (barrier, species) set equals the group's `barrier_overrides` rows,
#' which `study_area_verify.sql` checks. One named vector drives the DDL and
#' the INSERT projection.
#' @noRd
cols_barrier_override_evidence <- c(
  blue_line_key            = "integer NOT NULL",
  downstream_route_measure = "double precision NOT NULL",
  species_code             = "text NOT NULL",
  evidence                 = "text NOT NULL",
  evidence_key             = "text NOT NULL",
  species_code_recorded    = "text",
  observation_date         = "date",
  evidence_wsg             = "text",
  observation_threshold    = "integer",
  observation_date_min     = "date",
  observation_species      = "text",
  observation_buffer_m     = "double precision",
  lift_rule                = "text NOT NULL",
  watershed_group_code     = "varchar(4) NOT NULL"
)

#' Column shape for the persisted near-river distances (#364).
#'
#' `<persist_schema>.streams_near_river` mirrors the table fresh's
#' `frs_habitat_classify()` writes to `<working>.streams_habitat_near_river`
#' when a rule has a near_river pair (fresh 0.42.0): one row per segment that
#' found a river within the pair's distance, per pair. Persisted so the
#' validator re-tests the near_river predicates against the distances the
#' build used, rather than walking again. One named vector drives the DDL
#' ([lnk_persist_init()]) and the INSERT projection
#' ([lnk_persist_write()]).
#'
#' `linear_feature_id` is the segment's parent FWA line, which fresh 0.54.0
#' (fresh#293) adds to its table and keys the predicate's match on (#452).
#' It sits outside the primary key: the persist holds one build per group, so
#' `(id_segment, watershed_group_code)` names one segment. A table created
#' before it gains the column in [lnk_persist_init()].
#' @noRd
cols_streams_near_river <- c(
  id_segment           = "integer NOT NULL",
  watershed_group_code = "varchar(4) NOT NULL",
  measure              = "text NOT NULL",
  threshold            = "double precision NOT NULL",
  distance_max         = "double precision NOT NULL",
  dist_m               = "double precision",
  linear_feature_id    = "bigint"
)

#' Column shape for where link placed each PSCIS assessment (link#529).
#'
#' `<persist_schema>.pscis` keeps, per group, the placement
#' `.lnk_pipeline_pscis_build()` made in `<working>.pscis`: the FWA line,
#' blue line and measure each assessment sits at, its snap distance, the
#' modelled crossing it matched and the two scores of the pick.
#' `match_source` is `snap` for a row the pick placed and `xref` for a row
#' the bundle's `pscis_modelledcrossings_streams_xref.csv` placed, which
#' carries no scores. Assessments that are not barriers are kept too. The
#' primary key is the assessment's id with `watershed_group_code`, as
#' `streams` and `barriers` key theirs. One named vector drives the
#' DDL ([lnk_persist_init()]) and the INSERT projection
#' ([lnk_persist_write()]).
#' @noRd
cols_pscis <- c(
  stream_crossing_id       = "integer NOT NULL",
  watershed_group_code     = "varchar(4) NOT NULL",
  linear_feature_id        = "bigint",
  blue_line_key            = "integer",
  downstream_route_measure = "double precision",
  distance_to_stream       = "double precision",
  modelled_crossing_id     = "integer",
  name_score               = "integer",
  width_order_score        = "integer",
  match_source             = "text"
)

#' Validate that an existing target table doesn't carry stale DDL
#' (unexpected `GENERATED ALWAYS` columns).
#'
#' `lnk_persist_init` uses `CREATE TABLE IF NOT EXISTS` — idempotent
#' but oblivious to DDL drift. When a host's fwapg volume carries a
#' table whose schema differs from what we expect (e.g. cypher snapshots
#' baked when `fresh::frs_col_generate()` had been run on `fresh.streams`,
#' leaving `gradient` as `GENERATED ALWAYS`), the CREATE is a no-op,
#' the stale DDL survives, and `lnk_persist_write`'s INSERT fails
#' downstream with `cannot insert a non-DEFAULT value into column ...`.
#'
#' This helper detects that case at init time:
#' - Table doesn't exist: no-op (CREATE IF NOT EXISTS will handle it).
#' - Table exists with no unexpected GENERATED columns: no-op.
#' - Table exists with unexpected GENERATED columns + `force_recreate = FALSE`:
#'   stop with a clear error pointing at the offending columns + how to fix.
#' - Table exists with unexpected GENERATED columns + `force_recreate = TRUE`:
#'   DROP CASCADE so the subsequent CREATE re-runs with the correct DDL.
#'
#' @noRd
.lnk_validate_persist_table <- function(conn, schema, table, force_recreate) {
  # Does the table exist?
  exists_row <- DBI::dbGetQuery(conn, sprintf(
    "SELECT 1 FROM information_schema.tables
     WHERE table_schema = '%s' AND table_name = '%s'",
    schema, table))
  if (nrow(exists_row) == 0L) return(invisible())

  # Any GENERATED columns? lnk_persist_init's target tables don't use
  # GENERATED — any present is a drift signal worth surfacing.
  gen_rows <- DBI::dbGetQuery(conn, sprintf(
    "SELECT column_name
     FROM information_schema.columns
     WHERE table_schema = '%s' AND table_name = '%s'
       AND is_generated = 'ALWAYS'",
    schema, table))
  if (nrow(gen_rows) == 0L) return(invisible())

  unexpected <- gen_rows$column_name
  if (isTRUE(force_recreate)) {
    message(sprintf(
      "[lnk_persist_init] %s.%s has unexpected GENERATED columns (%s); DROPping per force_recreate=TRUE",
      schema, table, paste(unexpected, collapse = ",")))
    .lnk_db_execute(conn, sprintf(
      "DROP TABLE %s.%s CASCADE", schema, table))
    return(invisible())
  }

  stop(sprintf(
    "DDL drift in %s.%s: %d GENERATED ALWAYS column(s) found (%s) that lnk_persist_init does not expect.\n",
    schema, table, length(unexpected), paste(unexpected, collapse = ", ")),
    "Subsequent lnk_persist_write INSERTs would fail with ",
    "'cannot insert a non-DEFAULT value into column ...'.\n",
    "This commonly affects droplets spun from snapshots whose ",
    "`fresh.streams` was baked after `fresh::frs_col_generate()` ran on ",
    "it. Fix one of two ways:\n",
    "  - lnk_persist_init(conn, cfg, species, force_recreate = TRUE) ",
    "to DROP+recreate the offending table(s) with correct DDL\n",
    "  - or manually: DROP TABLE ", schema, ".", table, " CASCADE",
    call. = FALSE)
}


#' Build a CREATE TABLE column-list clause from a `cols_*` vector.
#'
#' Returns the inner body — caller wraps with `CREATE TABLE … (…)`.
#' @noRd
.lnk_cols_clause <- function(cols, pk) {
  defs <- paste(names(cols), unname(cols), sep = " ")
  body <- paste(defs, collapse = ",\n  ")
  paste0(body, ",\n  PRIMARY KEY (", paste(pk, collapse = ", "), ")")
}


#' Names of the indexes that already exist in a schema.
#'
#' Read from the `pg_indexes` catalog view, which locks no table.
#' `CREATE INDEX IF NOT EXISTS` does: it takes a SHARE lock on its table
#' before it finds the index there, so on a table another session is
#' writing (a consolidate's `COPY`, which the driver now runs while the
#' dispatcher models, link#369) the no-op waits for that write to commit,
#' and the wait counts toward the statement bound. A read that fails or
#' returns nothing names no index, so every index is issued with
#' `IF NOT EXISTS`, as before.
#'
#' @return Character vector of index names.
#' @noRd
.lnk_schema_indexes <- function(conn, schema) {
  out <- tryCatch(DBI::dbGetQuery(conn, sprintf(
    "SELECT indexname FROM pg_indexes WHERE schemaname = '%s'", schema)),
    error = function(e) NULL)
  if (!is.data.frame(out) || !"indexname" %in% names(out)) return(character(0))
  as.character(out$indexname)
}


#' Create an index unless `have` (from [.lnk_schema_indexes()]) names it.
#'
#' @param on The `ON` clause: table and column spec.
#' @return `TRUE` invisibly when the statement was issued.
#' @noRd
.lnk_index_create <- function(conn, have, name, on) {
  if (name %in% have) return(invisible(FALSE))
  .lnk_db_execute(conn, sprintf("CREATE INDEX IF NOT EXISTS %s ON %s", name, on))
  invisible(TRUE)
}

#' The definition key a view carries in its comment (link#374)
#'
#' Two digests: of the statement that made the view, and of the definition
#' Postgres holds for it (`pg_get_viewdef()`). A comment survives a later
#' `CREATE OR REPLACE VIEW`, so the second one is what notices a replace by
#' another writer (an older checkout, a hand edit) that left the comment alone.
#'
#' @param sql The view's `CREATE OR REPLACE VIEW` statement.
#' @param def The view's definition as `pg_get_viewdef()` returns it.
#' @return `"lnk_def:<md5 of sql>:<md5 of def>"`.
#' @noRd
.lnk_view_def_key <- function(sql, def) {
  md5 <- function(x) digest::digest(x, algo = "md5", serialize = FALSE)
  paste0("lnk_def:", md5(sql), ":", md5(def))
}

#' A view's comment and definition, read from the catalog
#'
#' `pg_get_viewdef()` reads the view's rewrite rule from the catalog and takes
#' no lock that a reader's AccessShareLock would block.
#'
#' @return A one-row data frame (`description`, `def`), or zero rows when the
#'   view is absent or the catalog cannot be read.
#' @noRd
.lnk_view_state <- function(conn, schema, name) {
  sql <- sprintf(
    "SELECT d.description, pg_get_viewdef(c.oid) AS def FROM pg_catalog.pg_class c
     JOIN pg_catalog.pg_namespace n ON n.oid = c.relnamespace
     LEFT JOIN pg_catalog.pg_description d ON d.objoid = c.oid
       AND d.classoid = 'pg_catalog.pg_class'::regclass AND d.objsubid = 0
     WHERE n.nspname = %s AND c.relname = %s AND c.relkind = 'v'",
    .lnk_quote_literal(schema), .lnk_quote_literal(name)
  )
  none <- data.frame(description = character(0), def = character(0))
  tryCatch(DBI::dbGetQuery(conn, sql), error = function(e) none)
}

#' Create or replace a view only when its definition changed (link#374)
#'
#' `CREATE OR REPLACE VIEW` takes an AccessExclusiveLock even when nothing
#' changes, so it waits behind every reader of the view and every new reader
#' waits behind it. The view's comment carries [.lnk_view_def_key()]; a view
#' whose comment matches both this statement and the definition it now holds
#' is left alone. An absent view, a missing or stale comment, or an unreadable
#' catalog issues the statement, as `.lnk_index_create()` does.
#'
#' @param sql The `CREATE OR REPLACE VIEW` statement.
#' @return Invisibly, whether it was issued.
#' @noRd
.lnk_view_replace <- function(conn, schema, name, sql) {
  have <- .lnk_view_state(conn, schema, name)
  current <- nrow(have) == 1L && !is.na(have$description) &&
    identical(have$description, .lnk_view_def_key(sql, have$def))
  if (current) {
    return(invisible(FALSE))
  }
  .lnk_db_execute(conn, sql)
  # A definition that cannot be read back gets no key, so the next call
  # replaces the view again: a lock taken once more, never a view skipped.
  now <- .lnk_view_state(conn, schema, name)
  if (nrow(now) == 1L && !is.na(now$def)) {
    .lnk_db_execute(conn, sprintf("COMMENT ON VIEW %s.%s IS %s", schema, name,
                                  .lnk_quote_literal(.lnk_view_def_key(sql, now$def))))
  }
  invisible(TRUE)
}


#' Initialize persistent province-wide habitat tables
#'
#' Creates `<schema>.streams` and `<schema>.streams_habitat_<sp>` (one
#' per species) with `IF NOT EXISTS`, beside the barriers, overrides,
#' access, mapping-code, near-river and log tables, and `<schema>.pscis`:
#' where link placed each PSCIS assessment, and whether the snap or the
#' bundle's xref CSV placed it (`match_source`, `snap` or `xref`). Idempotent — safe to call before
#' every per-WSG run, and safe under concurrent first-time provisioning
#' (multiple workers can race; only one CREATE wins).
#'
#' Per-WSG data accumulates into these tables via [lnk_persist_write()]
#' after each run. Queryable cross-WSG for cartography, intrinsic
#' potential maps, and per-crossing upstream rollups.
#'
#' Column shape mirrors bcfp's `bcfishpass.streams` +
#' `bcfishpass.habitat_linear_<sp>` for familiarity. Driven by the
#' `cols_streams` / `cols_habitat` vectors at the top of this file —
#' single source of truth shared with [lnk_persist_write()].
#'
#' @param conn DBI connection.
#' @param cfg An `lnk_config` object with `cfg$pipeline$schema` set.
#' @param species Character vector of species codes (uppercased) to
#'   create `streams_habitat_<sp>` tables for. Typically derived via
#'   [lnk_pipeline_species()] or `unique(loaded$parameters_fresh$species_code)`.
#'   The species `cfg` pauses (`cfg$species_paused`) are always added, so the
#'   schema's tables and columns do not change when a species is paused: every
#'   host builds the same shape, and a consolidate's per-group replace reaches
#'   a paused species' tables too, clearing the rows an earlier build left.
#' @param force_recreate Logical. When `TRUE`, drop any existing target
#'   tables whose DDL doesn't match the expected shape — specifically,
#'   tables that have unexpected `GENERATED ALWAYS` columns. Default
#'   `FALSE` errors loud instead so the operator can audit before the
#'   destructive recreate. Use when spinning a new host from a snapshot
#'   whose fwapg volume carries stale `fresh.streams` DDL (e.g. cypher
#'   snapshots baked when `frs_col_generate()` had been run on the
#'   persist schema). See link#162 Phase 7 hardening.
#'
#' @return `conn` invisibly.
#'
#' @examples
#' \dontrun{
#' conn <- lnk_db_conn()
#' cfg <- lnk_config("bcfishpass")
#' loaded <- lnk_load_overrides(cfg)
#' species <- unique(loaded$parameters_fresh$species_code)
#'
#' # First-time setup or healthy state: idempotent CREATE IF NOT EXISTS.
#' lnk_persist_init(conn, cfg, species)
#'
#' # If a snapshot-baked DB has stale GENERATED columns on fresh.streams:
#' lnk_persist_init(conn, cfg, species, force_recreate = TRUE)
#' }
#' @export
lnk_persist_init <- function(conn, cfg, species, force_recreate = FALSE) {
  if (!inherits(cfg, "lnk_config")) {
    stop("cfg must be an lnk_config object", call. = FALSE)
  }
  if (!is.character(species) || length(species) == 0L) {
    stop("species must be a non-empty character vector", call. = FALSE)
  }
  # A pause (#432) changes what is classified, never the schema's shape.
  species <- union(species, cfg$species_paused)
  if (any(!nzchar(species))) {
    stop("species must not contain empty strings", call. = FALSE)
  }
  if (!is.logical(force_recreate) || length(force_recreate) != 1L) {
    stop("force_recreate must be a single logical", call. = FALSE)
  }

  tn <- .lnk_table_names(cfg)
  schema <- tn$schema
  pk <- c("id_segment", "watershed_group_code")

  .lnk_db_execute(conn, sprintf(
    "CREATE SCHEMA IF NOT EXISTS %s", schema))

  # DDL drift check BEFORE CREATE IF NOT EXISTS. `CREATE TABLE IF NOT
  # EXISTS` is a no-op when the table exists — even if the existing
  # DDL is wrong. That hides snapshot drift (e.g. cypher's `fresh.streams`
  # baked with `gradient` as GENERATED ALWAYS) until INSERT fails 80 min
  # later. Validate explicitly:
  .lnk_validate_persist_table(conn, schema = schema, table = "streams",
                              force_recreate = force_recreate)
  for (sp in species) {
    .lnk_validate_persist_table(conn, schema = schema,
                                table = paste0("streams_habitat_", tolower(sp)),
                                force_recreate = force_recreate)
  }
  .lnk_validate_persist_table(conn, schema = schema, table = "barriers",
                              force_recreate = force_recreate)
  .lnk_validate_persist_table(conn, schema = schema, table = "barrier_overrides",
                              force_recreate = force_recreate)
  .lnk_validate_persist_table(conn, schema = schema,
                              table = "barrier_override_evidence",
                              force_recreate = force_recreate)
  .lnk_validate_persist_table(conn, schema = schema, table = "streams_access",
                              force_recreate = force_recreate)
  .lnk_validate_persist_table(conn, schema = schema,
                              table = "streams_mapping_code",
                              force_recreate = force_recreate)
  .lnk_validate_persist_table(conn, schema = schema, table = "pscis",
                              force_recreate = force_recreate)
  .lnk_validate_persist_table(conn, schema = schema,
                              table = "streams_near_river",
                              force_recreate = force_recreate)
  for (tbl in c("log", "log_input", "log_parameters_fresh",
                "log_parameters_habitat_thresholds", "log_dimensions",
                "log_parameters_barrier_lifts",
                "log_parameters_barrier_rules")) {
    .lnk_validate_persist_table(conn, schema = schema, table = tbl,
                                force_recreate = force_recreate)
  }

  # Read once: an index that exists is not re-issued, so it takes no lock
  # on a table another session is writing (link#369).
  have_idx <- .lnk_schema_indexes(conn, schema)

  # Persistent streams.
  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE IF NOT EXISTS %s.streams (\n  %s\n)",
    schema, .lnk_cols_clause(cols_streams, pk)))

  # Indexes for the dominant access patterns: WSG-scan filtering,
  # blue_line_key joins, spatial queries, lake/wetland joins.
  idx_specs <- list(
    streams_wsg_idx  = "(watershed_group_code)",
    streams_blk_idx  = "(blue_line_key)",
    streams_geom_idx = "USING GIST (geom)",
    streams_wbk_idx  = "(waterbody_key)",
    # ltree GiST/btree — fresh::frs_network_features's downstream walk needs
    # these for ltree-containment traversal (fresh/R/utils.R:416-431,
    # frs_network.R:450). Without them an ad-hoc persist-schema access recompute
    # (lnk_access, link#205) times out — the full pipeline is fast only because
    # its working streams carry these indexes.
    streams_wscode_gist_idx     = "USING GIST (wscode_ltree)",
    streams_wscode_btree_idx    = "(wscode_ltree)",
    streams_localcode_gist_idx  = "USING GIST (localcode_ltree)",
    streams_localcode_btree_idx = "(localcode_ltree)"
  )
  for (idx_name in names(idx_specs)) {
    .lnk_index_create(conn, have_idx, idx_name,
      sprintf("%s.streams %s", schema, idx_specs[[idx_name]]))
  }

  # Per-species habitat tables (wide-per-species, bcfp pattern).
  for (sp in species) {
    sp_table <- tn$habitat_for(sp)
    .lnk_db_execute(conn, sprintf(
      "CREATE TABLE IF NOT EXISTS %s (\n  %s\n)",
      sp_table, .lnk_cols_clause(cols_habitat, pk)))
    .lnk_index_create(conn, have_idx,
      sprintf("streams_habitat_%s_wsg_idx", tolower(sp)),
      sprintf("%s (watershed_group_code)", sp_table))
  }

  # Unified province-wide barriers table (link#152). Primary key on
  # (id_barrier, watershed_group_code) — `id_barrier` is namespaced per
  # source-family inside lnk_barriers_unify so it stays unique across
  # rows in a WSG.
  barriers_pk <- c("id_barrier", "watershed_group_code")
  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE IF NOT EXISTS %s.barriers (\n  %s\n)",
    schema, .lnk_cols_clause(cols_barriers, barriers_pk)))

  # Indexes for the dominant access patterns:
  # - WSG-scan filtering (per-WSG runs DELETE then INSERT here).
  # - blocks_species @> ARRAY['BT'] (per-species access queries).
  # - barrier_source filtering (anthropogenic / dams / remediations
  #   source-typed dnstr arrays in lnk_pipeline_access).
  # - blue_line_key + downstream_route_measure (FWA topology walks
  #   inside fresh::frs_network_features).
  # - geom (spatial visualization).
  barriers_idx_specs <- list(
    barriers_wsg_idx        = "(watershed_group_code)",
    barriers_blocks_idx     = "USING GIN (blocks_species)",
    barriers_source_idx     = "(barrier_source)",
    barriers_blk_drm_idx    = "(blue_line_key, downstream_route_measure)",
    barriers_geom_idx       = "USING GIST (geom)",
    # ltree GiST/btree — same rationale as streams: frs_network_features walks
    # the barrier (feature) side by ltree containment too (link#205).
    barriers_wscode_gist_idx     = "USING GIST (wscode_ltree)",
    barriers_wscode_btree_idx    = "(wscode_ltree)",
    barriers_localcode_gist_idx  = "USING GIST (localcode_ltree)",
    barriers_localcode_btree_idx = "(localcode_ltree)"
  )
  for (idx_name in names(barriers_idx_specs)) {
    .lnk_index_create(conn, have_idx, idx_name,
      sprintf("%s.barriers %s", schema, barriers_idx_specs[[idx_name]]))
  }

  # Province-wide barrier-overrides table (link#200). The per-(segment x
  # species) observation/habitat barrier-skip list, accumulated per-WSG so
  # the per-species access view can anti-join it cross-WSG. PK includes
  # watershed_group_code (mirrors cols_barriers' (id_barrier, wsg) PK):
  # the SAME override position can be computed by two adjacent WSG runs
  # (boundary streams whose blue_line_key spans WSGs), so (blk, drm,
  # species) is NOT unique across WSGs. Per-WSG DELETE-WHERE-WSG + INSERT
  # stays clean; the access anti-join is WSG-agnostic so duplicates are
  # harmless.
  barrier_overrides_pk <- c("blue_line_key", "downstream_route_measure",
                            "species_code", "watershed_group_code")
  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE IF NOT EXISTS %s.barrier_overrides (\n  %s\n)",
    schema, .lnk_cols_clause(cols_barrier_overrides, barrier_overrides_pk)))
  .lnk_index_create(conn, have_idx, "barrier_overrides_wsg_idx",
    sprintf("%s.barrier_overrides (watershed_group_code)", schema))
  .lnk_index_create(conn, have_idx, "barrier_overrides_blk_drm_idx",
    sprintf("%s.barrier_overrides (blue_line_key, downstream_route_measure)", schema))

  # What each lift rests on (link#434): keyed as barrier_overrides is, plus
  # the evidence record and the rule it counted under (link#236).
  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE IF NOT EXISTS %s.barrier_override_evidence (\n  %s\n)",
    schema, .lnk_cols_clause(cols_barrier_override_evidence,
                             .lnk_evidence_pk)))
  .lnk_evidence_rule_migrate(conn, schema)
  .lnk_index_create(conn, have_idx, "barrier_override_evidence_wsg_idx",
    sprintf("%s.barrier_override_evidence (watershed_group_code)", schema))

  # Per-segment per-species access table (link#187). Wide shape (one
  # row per segment, all species columns inline) — matches the QGIS-
  # consumer expectation + bcfp's `bcfishpass.streams_access` shape.
  # Generated DDL: base cols + dynamic per-species (has_barriers + access).
  cols_streams_access <- c(cols_streams_access_base,
                           .lnk_cols_streams_access_source_flags(),
                           .lnk_cols_streams_access_per_sp(species))
  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE IF NOT EXISTS %s.streams_access (\n  %s\n)",
    schema, .lnk_cols_clause(cols_streams_access, pk)))
  .lnk_index_create(conn, have_idx, "streams_access_wsg_idx",
    sprintf("%s.streams_access (watershed_group_code)", schema))

  # Per-segment per-species mapping_code table (link#187). Same wide
  # shape. Consumed by `data-raw/build_species_views.R --bcfp` to build
  # `streams_<sp>_bcfp_vw` views for QGIS symbology.
  cols_streams_mapping_code <- c(cols_streams_mapping_code_base,
                                 .lnk_cols_streams_mapping_code_per_sp(species))
  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE IF NOT EXISTS %s.streams_mapping_code (\n  %s\n)",
    schema, .lnk_cols_clause(cols_streams_mapping_code, pk)))
  .lnk_index_create(conn, have_idx, "streams_mapping_code_wsg_idx",
    sprintf("%s.streams_mapping_code (watershed_group_code)", schema))
  # A wide table built for another species set keeps its shape under CREATE
  # TABLE IF NOT EXISTS; bring its species columns up to this set (#204).
  .lnk_wide_species_align(conn, schema, species)

  # Near-river distances (#364), for every schema: a build with no
  # near_river pair persists no rows, which the validator reads as "no
  # pair walked". Keyed per pair, as fresh's walk writes one row per
  # segment per (measure, threshold, distance_max).
  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE IF NOT EXISTS %s.streams_near_river (\n  %s\n)",
    schema, .lnk_cols_clause(cols_streams_near_river,
      c("id_segment", "watershed_group_code", "measure", "threshold",
        "distance_max"))))
  .lnk_index_create(conn, have_idx, "streams_near_river_wsg_idx",
    sprintf("%s.streams_near_river (watershed_group_code)", schema))
  .lnk_near_river_lfid_migrate(conn, schema)

  # Where link placed each PSCIS assessment (link#529), one row per
  # assessment per group.
  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE IF NOT EXISTS %s.pscis (\n  %s\n)",
    schema, .lnk_cols_clause(cols_pscis,
      c("stream_crossing_id", "watershed_group_code"))))
  .lnk_index_create(conn, have_idx, "pscis_wsg_idx",
    sprintf("%s.pscis (watershed_group_code)", schema))

  # Long-form habitat view (link#187). UNION ALL across per-species
  # `streams_habitat_<sp>` tables — emits (id_segment, watershed_group_code,
  # species_code, spawning, rearing) for any consumer that prefers long
  # form (e.g. `lnk_mapping_code()` queries this shape). VIEW not table:
  # the data already lives in the per-species split; materializing would
  # 100% duplicate.
  view_unions <- vapply(species, function(sp) sprintf(
    "SELECT id_segment, watershed_group_code, '%s'::text AS species_code, spawning, rearing FROM %s.streams_habitat_%s",
    tolower(sp), schema, tolower(sp)),
    character(1))
  # Replaced only when its definition changed (link#374): a recompute job
  # reads this view, and CREATE OR REPLACE takes an exclusive lock on it, so an
  # unconditional replace per dispatcher group queued behind running jobs and
  # every new reader queued behind it.
  .lnk_view_replace(conn, schema, "streams_habitat_long_vw", sprintf(
    "CREATE OR REPLACE VIEW %s.streams_habitat_long_vw AS\n%s",
    schema, paste(view_unions, collapse = "\nUNION ALL\n")))

  # Run-provenance sidecars (link#127): `log`, `log_input`,
  # `log_parameters_fresh`, `log_parameters_habitat_thresholds` (#282),
  # `log_dimensions`. Kept in R/lnk_log.R so the
  # column vectors sit beside the writers that populate them.
  .lnk_log_create_tables(conn, schema)

  invisible(conn)
}


#' The evidence table's primary key (link#434, link#236)
#' @noRd
.lnk_evidence_pk <- c("blue_line_key", "downstream_route_measure",
                      "species_code", "watershed_group_code", "evidence",
                      "evidence_key", "lift_rule")

#' Give an existing evidence table its `lift_rule` column and key (link#236)
#'
#' `CREATE TABLE IF NOT EXISTS` leaves a table built before 0.93.0 as it is,
#' so this adds `lift_rule`, fills it from `evidence` (`habitat` for a habitat
#' row, `own` for an observation row: before 0.93.0 a species had one rule),
#' sets it not null and replaces the primary key with one that includes it,
#' in one transaction. Each step is skipped when the catalog shows it done, so
#' an up-to-date table takes no lock (#369). The first call on a large schema
#' takes an ACCESS EXCLUSIVE lock, so it is run on its own at a quiet time.
#' A catalog naming none of the table's columns leaves it alone.
#' @return Invisibly, TRUE when anything was changed.
#' @noRd
.lnk_evidence_rule_migrate <- function(conn, schema) {
  have <- .lnk_schema_columns(conn, schema)
  have <- have$column_name[have$table_name == "barrier_override_evidence"]
  if (length(have) == 0L) return(invisible(FALSE))
  pk <- DBI::dbGetQuery(conn, sprintf(
    "SELECT c.conname, a.attname
       FROM pg_constraint c
       JOIN pg_class t ON t.oid = c.conrelid
       JOIN pg_namespace n ON n.oid = t.relnamespace
       JOIN pg_attribute a ON a.attrelid = t.oid AND a.attnum = ANY (c.conkey)
      WHERE n.nspname = %s AND t.relname = 'barrier_override_evidence'
        AND c.contype = 'p'",
    .lnk_quote_literal(schema)))
  nullable <- DBI::dbGetQuery(conn, sprintf(
    "SELECT is_nullable FROM information_schema.columns
      WHERE table_schema = %s AND table_name = 'barrier_override_evidence'
        AND column_name = 'lift_rule'", .lnk_quote_literal(schema)))$is_nullable
  need_col <- !"lift_rule" %in% have
  need_null <- need_col || identical(nullable, "YES")
  need_pk <- !"lift_rule" %in% pk$attname
  if (!need_col && !need_null && !need_pk) return(invisible(FALSE))
  tbl <- paste0(schema, ".barrier_override_evidence")
  .lnk_db_transaction(conn, {
    if (need_col) {
      .lnk_db_execute(conn, sprintf(
        "ALTER TABLE %s ADD COLUMN lift_rule text", tbl))
    }
    if (need_null) {
      .lnk_db_execute(conn, sprintf(
        "UPDATE %s SET lift_rule = CASE WHEN evidence = 'habitat'
                                        THEN 'habitat' ELSE 'own' END
          WHERE lift_rule IS NULL", tbl))
      .lnk_db_execute(conn, sprintf(
        "ALTER TABLE %s ALTER COLUMN lift_rule SET NOT NULL", tbl))
    }
    if (need_pk) {
      if (nrow(pk) > 0L) {
        .lnk_db_execute(conn, sprintf(
          "ALTER TABLE %s DROP CONSTRAINT %s", tbl,
          DBI::dbQuoteIdentifier(conn, pk$conname[1])))
      }
      .lnk_db_execute(conn, sprintf(
        "ALTER TABLE %s ADD PRIMARY KEY (%s)", tbl,
        paste(.lnk_evidence_pk, collapse = ", ")))
    }
  })
  invisible(TRUE)
}

#' Give a near-river table built before fresh 0.54.0 its `linear_feature_id`
#'
#' A `streams_near_river` created before the column (#452) gains it once,
#' filled from `<schema>.streams` on `(id_segment, watershed_group_code)`.
#' That is sound because a build's persist replaces a group's near-river rows
#' together with its streams, so each row's segment is the streams row at the
#' same key. The add and the fill run in one transaction, so a failed fill
#' leaves no half-migrated table. A table that already holds the column, as
#' the catalog reports it, is not touched and takes no lock (#369); the first
#' call on a large schema takes an ACCESS EXCLUSIVE lock and rewrites every
#' row, so it is run on its own at a quiet time, not left to a modelling
#' worker's first group. A row whose segment is missing from `streams` stays
#' NULL, and the validator refuses a scored group holding one.
#'
#' A catalog that names none of the table's columns (an unreadable read,
#' [.lnk_schema_columns()]) leaves the table as it is: a persist then names
#' the column in its INSERT and fails loudly if it is missing.
#'
#' @return Invisibly, the number of rows filled (0 when nothing was done).
#' @noRd
.lnk_near_river_lfid_migrate <- function(conn, schema) {
  have <- .lnk_schema_columns(conn, schema)
  have <- have$column_name[have$table_name == "streams_near_river"]
  if (length(have) == 0L || "linear_feature_id" %in% have) {
    return(invisible(0L))
  }
  n <- 0L
  .lnk_db_transaction(conn, {
    .lnk_log_align_columns(conn, schema, "streams_near_river",
                           cols_streams_near_river["linear_feature_id"], have)
    n <- .lnk_db_execute(conn, sprintf(
      "UPDATE %1$s.streams_near_river nr
          SET linear_feature_id = st.linear_feature_id
         FROM %1$s.streams st
        WHERE st.id_segment = nr.id_segment
          AND st.watershed_group_code = nr.watershed_group_code
          AND nr.linear_feature_id IS NULL", schema))
  })
  invisible(as.integer(n))
}


# Extra species columns already named this session, so a provincial run's
# per-group init names them once (#204).
.lnk_wide_species_seen <- new.env(parent = emptyenv())

#' Bring the wide tables' species columns up to the species set
#'
#' `streams_access` and `streams_mapping_code` carry one column set per
#' species, fixed when the table was created, and `CREATE TABLE IF NOT EXISTS`
#' leaves an existing table's shape as it is (#204). This adds each missing
#' `has_barriers_<sp>_dnstr`, `access_<sp>` or `mapping_code_<sp>` column
#' (`ADD COLUMN IF NOT EXISTS`, NULL in every existing row) and names, once
#' per session, the species columns the set does not hold, which are kept:
#' they hold other builds' values, and consolidate copies by column name.
#'
#' The columns are read from the catalog first, so an up-to-date table takes
#' no lock (#369), and a table the catalog does not list (absent, or an
#' unreadable read) is left alone. An add takes an ACCESS EXCLUSIVE lock; it
#' waits at most 30 s (`lock_timeout`) and then stops, naming the remedy: run
#' `lnk_persist_init()` once at a quiet time. Independent of the GENERATED
#' check ([.lnk_validate_persist_table()]), which #169 may remove.
#'
#' @param species The species set, paused species included.
#' @return Invisibly, the names of the columns added.
#' @noRd
.lnk_wide_species_align <- function(conn, schema, species) {
  have <- .lnk_schema_columns(conn, schema)
  want <- list(
    streams_access = .lnk_cols_streams_access_per_sp(species),
    streams_mapping_code = .lnk_cols_streams_mapping_code_per_sp(species))
  per_sp <- list(
    streams_access = "^(access_[a-z]+|has_barriers_[a-z]+_dnstr)$",
    streams_mapping_code = "^mapping_code_[a-z]+$")
  flags <- names(.lnk_cols_streams_access_source_flags())
  added <- character(0)
  for (tbl in names(want)) {
    cols <- have$column_name[have$table_name == tbl]
    if (length(cols) == 0L) next
    miss <- want[[tbl]][setdiff(names(want[[tbl]]), cols)]
    if (length(miss)) {
      tryCatch(.lnk_db_transaction(conn, {
        .lnk_db_execute(conn, "SET LOCAL lock_timeout = '30s'")
        for (col in names(miss)) {
          .lnk_db_execute(conn, sprintf(
            "ALTER TABLE %s.%s ADD COLUMN IF NOT EXISTS %s %s",
            schema, tbl, col, miss[[col]]))
        }
      }), error = function(e) {
        stop(sprintf(paste0(
          "lnk_persist_init: could not add %s to %s.%s (%s). Another session ",
          "holds the table; run lnk_persist_init() once at a quiet time."),
          paste(names(miss), collapse = ", "), schema, tbl,
          conditionMessage(e)), call. = FALSE)
      })
      message(sprintf("[lnk_persist_init] %s.%s: added %s", schema, tbl,
                      paste(names(miss), collapse = ", ")))
      added <- c(added, paste0(tbl, ".", names(miss)))
    }
    extra <- setdiff(grep(per_sp[[tbl]], cols, value = TRUE),
                     c(names(want[[tbl]]), flags))
    key <- paste(schema, tbl, paste(sort(extra), collapse = ","))
    if (length(extra) && is.null(.lnk_wide_species_seen[[key]])) {
      assign(key, TRUE, envir = .lnk_wide_species_seen)
      message(sprintf(paste(
        "[lnk_persist_init] %s.%s holds species columns this set does not:",
        "%s (kept)"), schema, tbl, paste(sort(extra), collapse = ", ")))
    }
  }
  invisible(added)
}
