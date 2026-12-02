#' Prepare the Network and Barrier Inputs for a Pipeline Run
#'
#' Third phase of the habitat classification pipeline. Loads the
#' evidence and network data that downstream phases (`break`,
#' `classify`, `connect`) consume:
#'
#' - Falls (from the `fresh` package), user-identified definite
#'   barriers, user barriers-definite control table, and expert
#'   habitat confirmation CSVs from the config bundle
#' - Gradient barriers detected on the raw FWA network via
#'   [fresh::frs_break_find()], pruned against the control table,
#'   enriched with `wscode_ltree` and `localcode_ltree` for
#'   `fwa_upstream()` joins
#' - A natural-barriers table (gradient + falls) used by
#'   `lnk_barrier_overrides()` to compute the per-species skip list.
#'   User-definite barriers are intentionally excluded here and
#'   consumed by later phases directly — bcfishpass parity.
#' - Per-species post-lift barrier tables, one per configured species
#'   present in the AOI (gradient at the species' classes + falls + opt-in
#'   subsurface flow, minus that species' overrides, plus user-definite),
#'   each reduced to the downstream-most position per flow path and
#'   unioned into `gradient_barriers_minimal`: streams break only where a
#'   present species' access changes, as bcfishpass does (#326). The lift
#'   comes before the reduction, so a lifted barrier never prunes a real
#'   frontier above it (#223)
#' - Base stream segments (`fresh.streams`) loaded from FWA with
#'   channel width, stream order parent, GENERATED gradient / measures
#'   / length columns, and a unique `id_segment`
#'
#' Writes to (under the caller's working schema unless noted):
#'   - `<schema>.falls`, `<schema>.barriers_definite`,
#'     `<schema>.barriers_definite_control`,
#'     `<schema>.user_habitat_classification`
#'   - `<schema>.observations` (the group's own records, which the breaks
#'     read) and `<schema>.observations_province` (every group's, ~200 MB,
#'     which the lifts and the access walk read). prepare leaves the province
#'     table in place for the access walk; dropping it is the caller's job
#'     (`lnk_pipeline_run()` does, on exit)
#'   - `<schema>.gradient_barriers_raw` (with ltree)
#'   - `<schema>.natural_barriers` (gradient + falls + opt-in subsurfaceflow)
#'   - `<schema>.barriers_subsurfaceflow` (only when subsurfaceflow opted in
#'     via `cfg$pipeline$break_order`)
#'   - `<schema>.barrier_overrides`
#'   - `<schema>.barriers_<sp>` — a present species' post-lift positions
#'   - `<schema>.barriers_<sp>_min` — the same, reduced to the
#'     downstream-most per flow path
#'   - `<schema>.gradient_barriers_minimal` (union of the `_min` tables and
#'     any orphan-class positions)
#'   - `fresh.streams` (base segments — not namespaced by AOI; fresh
#'     owns its output schema)
#'   - `<schema>.dams` (only when `conn_tunnel` is supplied) — pulled
#'     from `bcfishpass.dams` filtered to AOI. Parallel reporting layer;
#'     NOT consumed by habitat classification.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param aoi Character. Watershed group code today; extends to ltree
#'   filters / sf polygons later (same AOI abstraction fresh uses).
#' @param cfg An `lnk_config` object from [lnk_config()].
#' @param loaded Named list of tibbles from [lnk_load_overrides()].
#'   Carries `user_barriers_definite`, `user_barriers_definite_control`,
#'   `user_habitat_classification`, and `parameters_fresh`.
#' @param schema Character. Working schema name (must already exist —
#'   call [lnk_pipeline_setup()] first).
#' @param observations Character. Schema-qualified observations table
#'   used for building barrier overrides. Default
#'   `"bcfishobs.observations"` — matches bcfishpass's reference data
#'   on both M4 and M1 fwapg instances (see `rtj/docs/distributed-fwapg.md`).
#' @param conn_tunnel A [DBI::DBIConnection-class] object pointed at
#'   `db_newgraph` (the tunnel-DB carrying bcfp's pre-built tables).
#'   Optional. When supplied, `<schema>.dams` is populated from
#'   `bcfishpass.dams` filtered to the AOI — parallel reporting layer
#'   for downstream consumers, NOT consumed by habitat classification.
#'   When `NULL`, any existing `<schema>.dams` is dropped and the dams
#'   step is a no-op.
#' @param classes Optional named numeric vector of gradient class
#'   thresholds passed to [fresh::frs_break_find()]. Names are the
#'   integer-encoded class labels (gradient × 10000, zero-padded to
#'   width 4 — e.g. `"1500"` for 0.15); values are the gradient
#'   fractions. When `NULL`, falls back to `cfg$pipeline$gradient_classes`
#'   if set in the config bundle, otherwise to the bcfishpass default
#'   `c("1500" = 0.15, "2000" = 0.20, "2500" = 0.25, "3000" = 0.30)`.
#'   Per-species access barrier filters in `prep_minimal` are derived
#'   from `loaded$parameters_fresh$access_gradient_max`: a class is a
#'   barrier for species `s` when its value is ≥ `s$access_gradient_max`.
#'
#' @return `conn` invisibly, for pipe chaining.
#'
#' @family pipeline
#'
#' @export
#'
#' @examples
#' \dontrun{
#' conn   <- lnk_db_conn()
#' cfg    <- lnk_config("bcfishpass")
#' loaded <- lnk_load_overrides(cfg)
#' schema <- "working_bulk"
#'
#' lnk_pipeline_setup(conn, schema)
#' lnk_pipeline_load(conn, "BULK", cfg, loaded, schema)
#' lnk_pipeline_prepare(conn, "BULK", cfg, loaded, schema)
#'
#' # Override break vector for an experimental scenario:
#' lnk_pipeline_prepare(conn, "BULK", cfg, loaded, schema,
#'   classes = c("0500" = 0.05, "1000" = 0.10, "1500" = 0.15))
#'
#' DBI::dbGetQuery(conn, sprintf(
#'   "SELECT count(*) FROM %s.gradient_barriers_minimal", schema))
#'
#' DBI::dbDisconnect(conn)
#' }
lnk_pipeline_prepare <- function(conn, aoi, cfg, loaded, schema,
                                 observations = "bcfishobs.observations",
                                 conn_tunnel = NULL,
                                 classes = NULL) {
  .lnk_validate_identifier(schema, "schema")
  .lnk_validate_identifier(observations, "observations table")
  if (!is.character(aoi) || length(aoi) != 1L || !nzchar(aoi)) {
    stop("aoi must be a single non-empty string (watershed group code)",
         call. = FALSE)
  }
  if (!inherits(cfg, "lnk_config")) {
    stop("cfg must be an lnk_config object (from lnk_config())",
         call. = FALSE)
  }
  if (!is.list(loaded)) {
    stop("loaded must be a named list (from lnk_load_overrides())",
         call. = FALSE)
  }

  classes <- .lnk_resolve_classes(classes, cfg)

  .lnk_pipeline_prep_load_aux(conn, aoi, loaded, schema)
  .lnk_pipeline_prep_observations(conn, aoi, loaded, schema, observations,
                                  cfg = cfg)
  .lnk_pipeline_prep_gradient(conn, aoi, loaded, schema, classes)
  .lnk_pipeline_prep_natural(conn, aoi, cfg, loaded, schema)
  .lnk_pipeline_prep_overrides(conn, cfg, loaded, schema)
  .lnk_pipeline_prep_minimal(conn, aoi, cfg, loaded, schema, classes)
  .lnk_pipeline_prep_network(conn, aoi, schema,
                             fill = .lnk_discharge_fill_applied(cfg, aoi),
                             source = .lnk_discharge_source(cfg))
  .lnk_pipeline_prep_dams(conn, conn_tunnel, aoi, schema, loaded, cfg)

  invisible(conn)
}


#' Default gradient class vector — bcfishpass parity
#'
#' The historical bcfishpass break thresholds (0.05-step bins from 0.15
#' to 0.30). Used as the fallback when neither the caller nor the config
#' bundle supplies a `classes` vector. Exposed as a constant so test
#' assertions, alternative bundles, and future auto-derive helpers can
#' reference it.
#' @noRd
.lnk_classes_bcfp <- c(
  "1500" = 0.15,
  "2000" = 0.20,
  "2500" = 0.25,
  "3000" = 0.30
)


#' Resolve gradient class vector through caller arg → config → bcfp default
#'
#' YAML bundles encode `pipeline.gradient_classes` as a hash, which yaml::
#' read_yaml() returns as a named list of scalars. Coerce to named numeric
#' so downstream comparisons (`classes >= sp_amax`) work on a vector.
#' @noRd
.lnk_resolve_classes <- function(classes, cfg) {
  if (!is.null(classes)) return(classes)
  cfg_classes <- cfg$pipeline$gradient_classes
  if (is.null(cfg_classes)) return(.lnk_classes_bcfp)
  out <- vapply(cfg_classes, as.numeric, numeric(1))
  names(out) <- names(cfg_classes)
  out
}


#' Load auxiliary data: falls, definite barriers, control, habitat confirms
#' @noRd
.lnk_pipeline_prep_load_aux <- function(conn, aoi, loaded, schema) {
  # --- Falls (from fresh) ---
  falls_path <- system.file("extdata", "falls.csv", package = "fresh")
  if (!nzchar(falls_path)) {
    stop("fresh package falls.csv not found \u2014 is fresh installed?",
         call. = FALSE)
  }
  falls_all <- utils::read.csv(falls_path, stringsAsFactors = FALSE)
  falls <- falls_all[falls_all$watershed_group_code == aoi &
                       falls_all$barrier_ind == TRUE, ]
  DBI::dbWriteTable(conn, DBI::Id(schema = schema, table = "falls"),
    falls, overwrite = TRUE)

  # --- User definite barriers ---
  definite_all <- loaded$user_barriers_definite
  if (!is.null(definite_all)) {
    definite <- definite_all[definite_all$watershed_group_code == aoi, ]
  } else {
    definite <- data.frame()
  }
  if (nrow(definite) > 0) {
    DBI::dbWriteTable(conn,
      DBI::Id(schema = schema, table = "barriers_definite"),
      definite, overwrite = TRUE)
  } else {
    # Empty but schema-valid table so downstream JOINs don't fail
    .lnk_db_execute(conn, sprintf(
      "DROP TABLE IF EXISTS %s.barriers_definite", schema))
    .lnk_db_execute(conn, sprintf(
      "CREATE TABLE %s.barriers_definite (
         blue_line_key integer,
         downstream_route_measure double precision)", schema))
  }

  # --- Barriers-definite control: prunes gradient barriers and subsurface
  # flow (barrier_ind FALSE) and locks a position against observation lifts
  # (TRUE). Every row, whatever group it is filed under (link#386): the
  # gradient scan covers the whole of every line the group touches, and every
  # reader matches a control by position, so a row filed under a neighbour (7
  # in `default`) or a neighbour's copy of a position the owner controls (LSAL's
  # Salmon River row) applies wherever the position is scanned. bcfishpass
  # joins its control table the same way, with no group filter
  # (`barriers_gradient.sql`, smnorris/bcfishpass@3bd2824). Whenever the
  # manifest declares the key a schema-valid table exists, so downstream steps
  # gate on the manifest field rather than probing the DB.
  ctrl_all <- loaded$user_barriers_definite_control
  if (!is.null(ctrl_all)) {
    ctrl <- ctrl_all
    if (nrow(ctrl) > 0) {
      DBI::dbWriteTable(conn,
        DBI::Id(schema = schema, table = "barriers_definite_control"),
        ctrl, overwrite = TRUE)
    } else {
      .lnk_db_execute(conn, sprintf(
        "DROP TABLE IF EXISTS %s.barriers_definite_control", schema))
      .lnk_db_execute(conn, sprintf(
        "CREATE TABLE %s.barriers_definite_control (
           blue_line_key integer,
           downstream_route_measure double precision,
           barrier_ind text)", schema))
    }
  }

  # --- Expert habitat confirmations (for barrier skip list) ---
  # Mirrors the `user_barriers_definite_control` pattern above — whenever
  # the manifest declares `user_habitat_classification`, write a
  # schema-valid table (populated or empty).
  # `.lnk_pipeline_prep_overrides()` gates on the manifest key directly;
  # creating an empty stub here keeps that gate safe for edge-case
  # manifests that declare a header-only CSV.
  hab_df <- loaded$user_habitat_classification
  if (!is.null(hab_df)) {
    if (nrow(hab_df) > 0) {
      DBI::dbWriteTable(conn,
        DBI::Id(schema = schema, table = "user_habitat_classification"),
        hab_df, overwrite = TRUE)
    } else {
      .lnk_db_execute(conn, sprintf(
        "DROP TABLE IF EXISTS %s.user_habitat_classification", schema))
      .lnk_db_execute(conn, sprintf(
        "CREATE TABLE %s.user_habitat_classification (
           blue_line_key integer,
           downstream_route_measure double precision,
           upstream_route_measure double precision,
           watershed_group_code text,
           species_code text,
           spawning integer,
           rearing integer)", schema))
    }
  }

  invisible(NULL)
}


#' Build per-AOI filtered observations table.
#'
#' Mirrors bcfishpass `model/01_access/sql/load_observations.sql`:
#' filters `bcfishobs.observations` by (a) AOI's species set from
#' `loaded$wsg_species_presence` (only observations of species marked
#' present in the WSG count) and (b) `loaded$observation_exclusions`
#' (rows with `data_error = TRUE` or `release_exclude = TRUE` removed,
#' keyed on `observation_key`). Result: `<schema>.observations`,
#' consumed by `lnk_pipeline_break`'s observation break-source step.
#'
#' Without this filter, link's barrier-override lift counts QA-flagged
#' observations and observations of species not present in the WSG —
#' lifting natural barriers that bcfishpass correctly retains. Surfaced
#' in TWAC BT over-credit (link#92): a 1987 ST observation upstream of
#' the outlet falls lifts the fall in link but bcfishpass excludes it
#' because TWAC has no ST in `wsg_species_presence`.
#'
#' Which records count, and as which species, is the record rule
#' (`.lnk_observation_species_map()`, link#470): each species' own code, the
#' codes the bundle's pooling tracker counts as it (alias codes such as `CCT`
#' or `SST`, and pooled species), and under `pipeline: observation_record_date:
#' lift_floor` only records on or after the species' lift floor. A bundle with
#' no tracker counts each species' own code only, as bcfishpass's filter does.
#' `species_code` holds the model species; `species_code_recorded` the code the
#' record is filed under.
#'
#' The records are bcfishobs's and the bundle's own
#' (`overrides/observations_link.csv`, link#542), one relation built by
#' `.lnk_observation_source()`, so a link record cuts, makes code 2 and lifts
#' as a provincial one does.
#'
#' Also builds `<schema>.observations_province`: every group's observations,
#' each kept when ITS OWN group's presence row admits the species, minus the
#' same exclusions, indexed on the ltrees. That is the table bcfishpass counts
#' barrier lifts over (`bcfishpass.observations`, joined to each barrier with
#' `fwa_upstream()` in `model_access_*.sql`, `smnorris/bcfishpass@620dbe4`):
#' a barrier on a line several groups share is lifted by observations upstream
#' of it wherever they are, not only those inside the group that holds it
#' (link#349). The access walk reads it too, for code 2: bcfishpass's own walk
#' joins `bcfishpass.observations` with no group filter
#' (`load_streams_upstr_observations.sql`), so a segment reads "observed
#' upstream" from a record in any group (link#401). [lnk_pipeline_run()] drops
#' it when the run ends. `<schema>.observations` stays AOI-scoped for the break
#' source.
#' @noRd
.lnk_pipeline_prep_observations <- function(conn, aoi, loaded, schema,
                                            observations = "bcfishobs.observations",
                                            cfg) {
  # Required, so a caller cannot build default's tables under `any` by leaving
  # the bundle out (the date rule is cfg$pipeline$observation_record_date).
  if (missing(cfg)) {
    stop(".lnk_pipeline_prep_observations() needs cfg: the record rule's ",
         "date floor is the bundle's pipeline: observation_record_date",
         call. = FALSE)
  }
  .lnk_validate_identifier(observations, "observations table")

  if (is.null(loaded$wsg_species_presence)) {
    stop("loaded$wsg_species_presence not present \u2014 required for the ",
         "per-AOI observations filter (mirrors bcfishpass parity)",
         call. = FALSE)
  }

  excl_filter <- ""
  keys <- .lnk_observation_exclusion_keys(loaded)
  if (length(keys) > 0) {
    keys_sql <- paste0(
      vapply(keys, .lnk_quote_literal, character(1)),
      collapse = ", ")
    excl_filter <- sprintf(
      "AND o.observation_key NOT IN (%s)", keys_sql)
  }

  map <- .lnk_observation_species_map(
    cfg, loaded, loaded$wsg_species_presence$watershed_group_code)
  # The provincial records and the bundle's own (link#542), one relation: the
  # plain table name when the bundle has no row that counts.
  src <- .lnk_observation_source(conn, schema, observations, loaded)
  .lnk_pipeline_prep_obs_province(conn, schema, src, map,
                                  excl_filter)
  .lnk_observation_table_build(
    conn, paste0(schema, ".observations"), src,
    map[map$watershed_group_code == toupper(aoi), , drop = FALSE],
    where = sprintf("AND o.watershed_group_code = %s",
                    .lnk_quote_literal(aoi)),
    excl_filter = excl_filter)

  invisible(NULL)
}


#' Observation keys `observation_exclusions` removes from every count
#'
#' Rows with `data_error` or `release_exclude` set (`TRUE` or `"t"`). One rule
#' for the pipeline's observation tables, the validator and the presence check
#' (`.lnk_presence_check()`), so they cannot count different records.
#' @noRd
.lnk_observation_exclusion_keys <- function(loaded) {
  excl_df <- .lnk_observation_exclusion_rows(loaded)
  if (is.null(excl_df) || nrow(excl_df) == 0) return(character(0))
  is_excl <- excl_df$data_error %in% c(TRUE, "t") |
             excl_df$release_exclude %in% c(TRUE, "t")
  unique(excl_df$observation_key[is_excl])
}

#' Observation keys `observation_exclusions` marks as releases to keep
#'
#' Rows with `release_include` set, from the same rows as
#' `.lnk_observation_exclusion_keys()`.
#' @noRd
.lnk_observation_release_include_keys <- function(loaded) {
  excl_df <- .lnk_observation_exclusion_rows(loaded)
  if (is.null(excl_df) || nrow(excl_df) == 0) return(character(0))
  unique(excl_df$observation_key[excl_df$release_include %in% c(TRUE, "t")])
}

#' Every exclusion row a bundle declares
#'
#' bcfishpass's copy (`observation_exclusions`) and the bundle's own rows
#' (`observation_exclusions_link`: records the copy does not list, #436), as
#' text in the columns the readers use (`observation_key`, `data_error`,
#' `release_exclude`, `release_include`, `notes`). The bundle's own table
#' must carry the first three, with its keys loaded as text (`read_as: text`
#' on its entry; a key typed as a number has already lost digits, so a
#' non-text key refuses); a column either table lacks reads as `NA`. `NULL`
#' when the bundle has neither. Bound as text because the copy's empty columns
#' read as logical.
#' @noRd
.lnk_observation_exclusion_rows <- function(loaded) {
  cols <- c("observation_key", "data_error", "release_exclude",
            "release_include", "notes")
  # [[ ]], not $: `$observation_exclusions` would partial-match the link
  # table when a bundle declares only that one.
  own <- loaded[["observation_exclusions_link"]]
  if (!is.null(own)) {
    miss <- setdiff(cols[1:3], names(own))
    if (length(miss) > 0L) {
      stop("observation_exclusions_link lacks column(s): ",
           paste(miss, collapse = ", "), call. = FALSE)
    }
    # A key typed as a number has already lost leading zeros or digits; the
    # entry must say `read_as: text`.
    if (!is.character(own$observation_key)) {
      stop("observation_exclusions_link's observation_key was read as ",
           class(own$observation_key)[1], ", which can drop a key's leading ",
           "zeros or digits; declare the files: entry with `read_as: text`",
           call. = FALSE)
    }
  }
  tabs <- Filter(Negate(is.null), list(loaded[["observation_exclusions"]], own))
  if (length(tabs) == 0L) return(NULL)
  as_text <- function(t) {
    out <- lapply(cols, function(c) {
      if (c %in% names(t)) as.character(t[[c]]) else rep(NA_character_, nrow(t))
    })
    as.data.frame(stats::setNames(out, cols), stringsAsFactors = FALSE)
  }
  do.call(rbind, lapply(tabs, as_text))
}


#' Province-wide observations, each filtered by its own group's presence
#'
#' See [.lnk_pipeline_prep_observations()]. The record rule reaches SQL as a
#' `VALUES` list, so nothing is written but the table itself.
#' @noRd
.lnk_pipeline_prep_obs_province <- function(conn, schema, observations, map,
                                            excl_filter = "") {
  to <- paste0(schema, ".observations_province")
  .lnk_observation_table_build(conn, to, observations, map,
                               excl_filter = excl_filter)
  .lnk_db_execute(conn, sprintf("CREATE INDEX ON %s USING gist (wscode)", to))
  .lnk_db_execute(conn, sprintf("CREATE INDEX ON %s USING gist (localcode)", to))
  .lnk_db_execute(conn, sprintf("ANALYZE %s", to))
  invisible(NULL)
}


#' Detect gradient barriers, prune by control, enrich with ltree
#' @noRd
.lnk_pipeline_prep_gradient <- function(conn, aoi, loaded, schema,
                                        classes = .lnk_classes_bcfp) {
  .lnk_db_execute(conn, sprintf(
    "DROP TABLE IF EXISTS %s.streams_blk", schema))
  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE %s.streams_blk AS
     SELECT DISTINCT blue_line_key
     FROM whse_basemapping.fwa_stream_networks_sp
     WHERE watershed_group_code = %s
       AND edge_type != 6010",
    schema, .lnk_quote_literal(aoi)))

  fresh::frs_break_find(conn, paste0(schema, ".streams_blk"),
    attribute = "gradient",
    classes = classes,
    to = paste0(schema, ".gradient_barriers_raw"))

  # Prune passable controls. Manifest-driven gate — the loaded entry is
  # the direct contract for whether control semantics are active.
  # Previously this probed information_schema for the table name; that
  # worked because .lnk_pipeline_prep_load_aux() writes the table exactly
  # when the manifest declares the key, but the indirection made an
  # empty-table edge case easier to miss (see #44 asymmetric-gating fix).
  if (!is.null(loaded$user_barriers_definite_control)) {
    .lnk_db_execute(conn, sprintf(
      "DELETE FROM %s.gradient_barriers_raw g
       USING %s.barriers_definite_control c
       WHERE g.blue_line_key = c.blue_line_key
         AND abs(g.downstream_route_measure - c.downstream_route_measure) < 1
         AND c.barrier_ind::boolean = false",
      schema, schema))
  }

  # Enrich with ltree (needed by fwa_upstream() joins downstream)
  .lnk_db_execute(conn, sprintf(
    "ALTER TABLE %s.gradient_barriers_raw
       ADD COLUMN IF NOT EXISTS wscode_ltree ltree,
       ADD COLUMN IF NOT EXISTS localcode_ltree ltree",
    schema))
  .lnk_pipeline_prep_locate(conn, schema)

  invisible(NULL)
}


#' Give each gradient barrier its segment's codes and its owner
#'
#' Adds `wscode_ltree`, `localcode_ltree` and `watershed_group_code` to
#' `<schema>.gradient_barriers_raw` from the FWA segment each position sits on.
#' `watershed_group_code` is the position's OWNER, the one group that persists
#' it (link#386; `lnk_barriers_unify()`).
#'
#' A point in the ~1 mm overlap of two FWA segments matches both, and an
#' `UPDATE ... FROM` keeps whichever join row it meets first, so the lower
#' segment is picked by name (link#367): 3,513 gradient positions province-wide
#' match two, 1,530 of them with different localcodes. A point in the gap where
#' a segment's upstream measure misses the next one's start matches none: it
#' keeps NULL codes, as before, and takes the group of the line's segment
#' nearest the measure, in `.lnk_sql_locate()`'s order, so every position has
#' exactly one owner and every group scanning the line computes the same one.
#' @noRd
.lnk_pipeline_prep_locate <- function(conn, schema) {
  .lnk_db_execute(conn, sprintf(
    "ALTER TABLE %s.gradient_barriers_raw
       ADD COLUMN IF NOT EXISTS wscode_ltree ltree,
       ADD COLUMN IF NOT EXISTS localcode_ltree ltree,
       ADD COLUMN IF NOT EXISTS watershed_group_code text",
    schema))
  .lnk_db_execute(conn, sprintf(
    "UPDATE %s.gradient_barriers_raw g
     SET wscode_ltree = m.wscode_ltree, localcode_ltree = m.localcode_ltree,
         watershed_group_code = m.watershed_group_code
     FROM (
       SELECT DISTINCT ON (g2.ctid) g2.ctid AS row_ctid,
              s.wscode_ltree, s.localcode_ltree,
              s.watershed_group_code::text AS watershed_group_code
       FROM %s.gradient_barriers_raw g2
       JOIN whse_basemapping.fwa_stream_networks_sp s
         ON g2.blue_line_key = s.blue_line_key
        AND g2.downstream_route_measure >= s.downstream_route_measure
        AND g2.downstream_route_measure < s.upstream_route_measure
       ORDER BY g2.ctid, s.downstream_route_measure, s.linear_feature_id
     ) m
     WHERE g.ctid = m.row_ctid",
    schema, schema))
  .lnk_db_execute(conn, sprintf(
    "UPDATE %s.gradient_barriers_raw g
     SET watershed_group_code = (
       SELECT n.watershed_group_code::text
         FROM whse_basemapping.fwa_stream_networks_sp n
        WHERE n.blue_line_key = g.blue_line_key
        ORDER BY least(abs(g.downstream_route_measure - n.downstream_route_measure),
                       abs(g.downstream_route_measure - n.upstream_route_measure)),
                 n.linear_feature_id
        LIMIT 1)
     WHERE g.watershed_group_code IS NULL",
    schema))
  invisible(NULL)
}


#' Build natural-barriers table (gradient + falls + opt-in subsurfaceflow)
#'
#' Mirrors bcfishpass's per-species barrier union in
#' `model/01_access/sql/model_access_bt.sql` and
#' `model_access_ch_cm_co_pk_sk.sql`: the natural-barrier set those
#' models filter through `obs_upstr` / `hab_upstr` is gradient + falls +
#' subsurfaceflow. `lnk_barrier_overrides()` consumes
#' `<schema>.natural_barriers` to compute the per-species skip list, so
#' every position that should be liftable by observations or habitat
#' must land here.
#'
#' Subsurfaceflow is opt-in: built only when `cfg$pipeline$break_order`
#' includes `"subsurfaceflow"`. The bcfishpass bundle opts in for
#' parity; the default bundle leaves it out (no
#' `<schema>.barriers_subsurfaceflow` table, no rows in
#' `natural_barriers`, no `streams_breaks` rows downstream — zero
#' behaviour). Subsurfaceflow honours `barriers_definite_control` —
#' a control row with `barrier_ind = FALSE` skips the position
#' (operator override). Source: `whse_basemapping.fwa_stream_networks_sp`
#' filtered to `edge_type IN (1410, 1425)` on main blue lines.
#'
#' `barriers_definite` is intentionally NOT unioned in here.
#' bcfishpass appends user-definite post-filter in `model_access_*.sql`,
#' so upstream observations and habitat never re-open them. link
#' mirrors this by consuming `barriers_definite` separately in
#' `lnk_pipeline_break()` (segmentation) and `lnk_pipeline_classify()`
#' (access gating).
#' @noRd
.lnk_pipeline_prep_natural <- function(conn, aoi, cfg, loaded, schema) {
  .lnk_db_execute(conn, sprintf(
    "DROP TABLE IF EXISTS %s.natural_barriers", schema))
  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE %s.natural_barriers AS
     SELECT g.blue_line_key,
            round(g.downstream_route_measure) AS downstream_route_measure,
            g.label, s.wscode_ltree, s.localcode_ltree
     FROM %s.gradient_barriers_raw g
     JOIN whse_basemapping.fwa_stream_networks_sp s
       ON g.blue_line_key = s.blue_line_key
       AND g.downstream_route_measure >= s.downstream_route_measure
       AND g.downstream_route_measure < s.upstream_route_measure",
    schema, schema))
  .lnk_db_execute(conn, sprintf(
    "INSERT INTO %s.natural_barriers
     SELECT f.blue_line_key, round(f.downstream_route_measure),
            'blocked', s.wscode_ltree, s.localcode_ltree
     FROM %s.falls f
     JOIN whse_basemapping.fwa_stream_networks_sp s
       ON f.blue_line_key = s.blue_line_key
       AND f.downstream_route_measure >= s.downstream_route_measure
       AND f.downstream_route_measure < s.upstream_route_measure",
    schema, schema))

  if (!"subsurfaceflow" %in% (cfg$pipeline$break_order %||% character())) {
    return(invisible(NULL))
  }

  # Subsurfaceflow positions feed both `natural_barriers` (for the
  # per-species lift via lnk_barrier_overrides) and a standalone
  # `<schema>.barriers_subsurfaceflow` table that lnk_pipeline_break()
  # uses as a segmentation break source and lnk_pipeline_classify()
  # unions into fresh.streams_breaks.
  ctrl_join <- ""
  ctrl_filter <- ""
  if (!is.null(loaded$user_barriers_definite_control)) {
    ctrl_join <- sprintf(
      "LEFT OUTER JOIN %s.barriers_definite_control c
         ON s.blue_line_key = c.blue_line_key
         AND abs(s.downstream_route_measure - c.downstream_route_measure) < 1",
      schema)
    ctrl_filter <- "AND (c.barrier_ind IS NULL OR c.barrier_ind::boolean IS TRUE)"
  }

  .lnk_db_execute(conn, sprintf(
    "DROP TABLE IF EXISTS %s.barriers_subsurfaceflow", schema))
  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE %s.barriers_subsurfaceflow AS
     SELECT s.blue_line_key,
            round(s.downstream_route_measure) AS downstream_route_measure,
            s.wscode_ltree,
            s.localcode_ltree
     FROM whse_basemapping.fwa_stream_networks_sp s
     %s
     WHERE s.watershed_group_code = %s
       AND s.edge_type IN (1410, 1425)
       AND s.local_watershed_code IS NOT NULL
       AND s.blue_line_key = s.watershed_key
       AND s.fwa_watershed_code NOT LIKE '999%%'
       %s",
    schema, ctrl_join, .lnk_quote_literal(aoi), ctrl_filter))

  .lnk_db_execute(conn, sprintf(
    "INSERT INTO %s.natural_barriers
       (blue_line_key, downstream_route_measure, label,
        wscode_ltree, localcode_ltree)
     SELECT blue_line_key, downstream_route_measure,
            'blocked', wscode_ltree, localcode_ltree
     FROM %s.barriers_subsurfaceflow",
    schema, schema))

  invisible(NULL)
}


#' Compute barrier overrides via lnk_barrier_overrides
#'
#' Every lift rule the bundle applies (`.lnk_lift_rules()`, link#236): each
#' species' `parameters_fresh` row and any further rules from
#' `parameters_barrier_lifts.csv`.
#' @noRd
.lnk_pipeline_prep_overrides <- function(conn, cfg, loaded, schema) {
  # Manifest-driven gate. `.lnk_pipeline_prep_load_aux` writes
  # `<schema>.user_habitat_classification` exactly when the manifest
  # declares `user_habitat_classification`, so the loaded entry is the
  # direct contract. Consistent with the
  # `user_barriers_definite_control` gate below.
  habitat_arg <- if (!is.null(loaded$user_habitat_classification)) {
    paste0(schema, ".user_habitat_classification")
  } else {
    NULL
  }

  # Manifest-driven gating. `.lnk_pipeline_prep_load_aux` writes
  # `<schema>.barriers_definite_control` exactly when this manifest key
  # is declared on the config bundle, so the loaded entry itself is the
  # direct contract for whether control is in play — no DB probe needed.
  control_arg <- if (!is.null(loaded$user_barriers_definite_control)) {
    paste0(schema, ".barriers_definite_control")
  } else {
    NULL
  }

  # Use <schema>.observations_province (built by `prep_observations`): every
  # group's observations, each filtered by its own group's species presence,
  # minus the exclusions. Mirrors bcfishpass.observations, which bcfishpass
  # counts lifts over province-wide (link#92 for the filters, link#349 for
  # the scope: counting only the AOI's observations left a barrier on a line
  # several groups share un-lifted when its observations sat in another group).
  lnk_barrier_overrides(conn,
    barriers = paste0(schema, ".natural_barriers"),
    observations = paste0(schema, ".observations_province"),
    habitat = habitat_arg,
    control = control_arg,
    params = .lnk_lift_rules(cfg, loaded),
    to = paste0(schema, ".barrier_overrides"),
    evidence = paste0(schema, ".barrier_override_evidence"),
    verbose = FALSE)

  # Kept: lnk_pipeline_run()'s access walk reads it for code 2 (link#401),
  # and drops it when the run ends.
  invisible(NULL)
}


#' Per-present-species post-lift barrier sets, reduced, as break positions
#'
#' Breaks the network only where a present species' access changes, as
#' bcfishpass does (`01_model_access_natural.sh`: build each model's
#' barriers after its lifts, delete the non-minimal ones, break there).
#' For each species in `cfg$species` that `lnk_presence()` finds present in
#' `aoi` (group expansion applied), `<schema>.barriers_<sp>` holds that
#' species' post-lift set: gradient barriers at the species' classes, falls
#' and (when `break_order` opts in) subsurface flow, minus that species'
#' rows in `<schema>.barrier_overrides`, plus every user-definite barrier
#' (never lifted). `fresh::frs_barriers_minimal()` then keeps the
#' downstream-most position per flow path in `<schema>.barriers_<sp>_min`.
#' It is the same recipe as the persisted `barriers_<sp>_access` view
#' (`lnk_barriers_views()`), built from the working tables.
#'
#' Each species is reduced on its own table, never on the union: a pruned
#' position always has a barrier of the same species below it, so access is
#' unchanged (#326). #223 reduced the PRE-lift set, and a lifted main-stem
#' barrier pruned real tributary frontiers; reducing after the lift is what
#' keeps them.
#' @noRd
.lnk_pipeline_prep_minimal <- function(conn, aoi, cfg, loaded, schema,
                                       classes = .lnk_classes_bcfp) {
  params_fresh <- loaded$parameters_fresh
  species <- cfg$species %||% unique(params_fresh$species_code)
  # Presence decides which sets break. The SQL keeps the parameters_fresh
  # code (`'BT'`), which is what barrier_overrides.species_code holds;
  # lnk_presence() reports lowercase.
  pres <- lnk_presence(loaded$wsg_species_presence, aoi,
                       groups = .lnk_presence_groups(loaded))
  models <- list()
  for (sp in species) {
    if (!tolower(sp) %in% pres$present) next
    sp_amax <- params_fresh$access_gradient_max[
      params_fresh$species_code == sp]
    # Take first row defensively — duplicates in parameters_fresh would
    # otherwise trip R 4.3+ length-1 enforcement on `||`.
    sp_amax <- sp_amax[1L]
    if (length(sp_amax) == 0L || is.na(sp_amax) || sp_amax <= 0) next
    classes_for_sp <- as.integer(names(classes)[classes >= sp_amax])
    if (length(classes_for_sp) == 0L) next
    # lnk_barriers_unify() maps gradient classes to the species they block
    # from .lnk_classes_bcfp alone, and the access view reads that map. A
    # class at access level outside it would sit in this set, block nobody
    # in the view, and prune the view's real frontiers above it (#326
    # review round 3), so refuse it.
    bcfp_ids <- as.integer(names(.lnk_classes_bcfp))
    sp_values <- classes[match(classes_for_sp, as.integer(names(classes)))]
    same_value <- mapply(function(id, v) {
      isTRUE(all.equal(unname(.lnk_classes_bcfp[match(id, bcfp_ids)]), unname(v)))
    }, classes_for_sp, sp_values)
    off <- classes_for_sp[!classes_for_sp %in% bcfp_ids | !same_value]
    if (length(off) > 0L) {
      stop(sprintf(paste0(
        "gradient class(es) %s are at or above %s's access_gradient_max ",
        "(%s) but are not among the access classes lnk_barriers_unify() ",
        "maps to species (%s); a break-only class must sit below every ",
        "species' access_gradient_max"),
        paste(off, collapse = ", "), sp, sp_amax,
        paste(names(.lnk_classes_bcfp), collapse = ", ")), call. = FALSE)
    }
    sp_key <- tolower(sp)
    .lnk_validate_identifier(sp_key, sprintf("species code %s", sp))
    models[[sp_key]] <- list(code = sp, classes = classes_for_sp)
  }

  # prep_natural builds barriers_subsurfaceflow only when break_order opts
  # in; gate on the same test, not on the table existing (a kept working
  # schema can hold one from an earlier run).
  has_subsurface <- "subsurfaceflow" %in%
    (cfg$pipeline$break_order %||% character())
  subsurface_sql <- if (has_subsurface) {
    sprintf(
      "UNION ALL
         SELECT blue_line_key,
                downstream_route_measure::double precision,
                wscode_ltree, localcode_ltree
         FROM %s.barriers_subsurfaceflow", schema)
  } else {
    ""
  }

  # Lift by this group's own working barrier_overrides only, never by the
  # persisted province-wide table the access view reads: what that table holds
  # at prepare time depends on the host and on which groups have persisted so
  # far, so reading it would make segmentation depend on run order, and this
  # group's stale rows there would lift positions the current build does not
  # (#326 review round 2). The working table covers the whole of every line
  # the group touches, and since controls apply by position whatever group a
  # row is filed under (link#386), its lift at a position another group owns
  # equals the owner's: the same barriers, every group's records, the same
  # controls. Only the owner persists it.
  minimal_tbls <- character(0)
  for (model_name in names(models)) {
    m <- models[[model_name]]
    class_filter <- paste(m$classes, collapse = ", ")
    model_tbl <- paste0(schema, ".barriers_", model_name)
    min_tbl <- paste0(model_tbl, "_min")

    # Measures stay raw: the abs(...) < 1 anti-join already spans the gap to
    # the overrides' rounded measures, and rounding here could only change
    # which of two near-coincident positions survives.
    .lnk_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", model_tbl))
    .lnk_db_execute(conn, sprintf(
      "CREATE TABLE %1$s AS
       WITH n AS (
         SELECT blue_line_key,
                downstream_route_measure::double precision
                  AS downstream_route_measure,
                wscode_ltree, localcode_ltree
         FROM %2$s.gradient_barriers_raw
         WHERE gradient_class IN (%3$s)
         UNION ALL
         SELECT f.blue_line_key,
                f.downstream_route_measure::double precision,
                s.wscode_ltree, s.localcode_ltree
         FROM %2$s.falls f
         JOIN whse_basemapping.fwa_stream_networks_sp s
           ON f.blue_line_key = s.blue_line_key
           AND f.downstream_route_measure >= s.downstream_route_measure
           AND f.downstream_route_measure < s.upstream_route_measure
         WHERE s.watershed_group_code = %4$s
         %5$s
       )
       SELECT n.blue_line_key, n.downstream_route_measure,
              n.wscode_ltree, n.localcode_ltree
       FROM n
       WHERE n.wscode_ltree IS NOT NULL
         AND NOT EXISTS (
           SELECT 1 FROM %2$s.barrier_overrides o
           WHERE o.species_code = %6$s
             AND o.blue_line_key = n.blue_line_key
             AND abs(o.downstream_route_measure - n.downstream_route_measure) < 1
         )
       UNION ALL
       SELECT d.blue_line_key,
              d.downstream_route_measure::double precision,
              s.wscode_ltree, s.localcode_ltree
       FROM %2$s.barriers_definite d
       JOIN whse_basemapping.fwa_stream_networks_sp s
         ON d.blue_line_key = s.blue_line_key
         AND d.downstream_route_measure >= s.downstream_route_measure
         AND d.downstream_route_measure < s.upstream_route_measure
       WHERE s.wscode_ltree IS NOT NULL",
      model_tbl, schema, class_filter, .lnk_quote_literal(aoi),
      subsurface_sql, .lnk_quote_literal(m$code)))

    fresh::frs_barriers_minimal(conn, from = model_tbl, to = min_tbl)
    minimal_tbls <- c(minimal_tbls, min_tbl)
  }

  # Orphan classes: thresholds in `classes` that fall below every configured
  # species' access_gradient_max. No species would access-block on them, so
  # the per-species loop above filters them out — but a caller passing a
  # vector with low values (e.g. spawn / rear ceilings) wants those
  # positions in the break network for segmentation precision. Add a
  # shared `barriers_orphan` table so they enter `gradient_barriers_minimal`.
  # Access semantics are unaffected: the per-species access label filter at
  # classify time (fresh::.frs_access_label_filter) rejects any
  # `gradient_NNNN` label whose value is below the species's threshold.
  #
  # Never reduce the orphan set: orphans are segmentation positions only,
  # so every detected position splits the network.
  sp_amax_all <- params_fresh$access_gradient_max[
    params_fresh$species_code %in% species]
  sp_amax_all <- sp_amax_all[!is.na(sp_amax_all) & sp_amax_all > 0]
  if (length(sp_amax_all) > 0L) {
    orphan_classes <- as.integer(
      names(classes)[classes < min(sp_amax_all)])
    if (length(orphan_classes) > 0L) {
      orphan_tbl <- paste0(schema, ".barriers_orphan")
      class_filter <- paste(orphan_classes, collapse = ", ")
      .lnk_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s", orphan_tbl))
      .lnk_db_execute(conn, sprintf(
        "CREATE TABLE %s AS
         SELECT blue_line_key, downstream_route_measure,
                wscode_ltree, localcode_ltree
         FROM %s.gradient_barriers_raw
         WHERE gradient_class IN (%s)",
        orphan_tbl, schema, class_filter))
      minimal_tbls <- c(minimal_tbls, orphan_tbl)
    }
  }

  # Union the reduced per-species tables and the orphans. No species
  # present (or all skipped for NA / zero access_gradient_max) yields a
  # structurally valid empty table so downstream phases find the name.
  .lnk_db_execute(conn, sprintf(
    "DROP TABLE IF EXISTS %s.gradient_barriers_minimal", schema))
  if (length(minimal_tbls) == 0L) {
    .lnk_db_execute(conn, sprintf(
      "CREATE TABLE %s.gradient_barriers_minimal (
         blue_line_key bigint,
         downstream_route_measure double precision)",
      schema))
  } else {
    union_sql <- paste(sprintf(
      "SELECT DISTINCT blue_line_key, downstream_route_measure FROM %s",
      minimal_tbls), collapse = " UNION ")
    .lnk_db_execute(conn, sprintf(
      "CREATE TABLE %s.gradient_barriers_minimal AS %s",
      schema, union_sql))
  }

  invisible(NULL)
}


#' Load base segments into <schema>.streams with joined + generated columns
#'
#' Per-WSG staging in the `working_<wsg>` schema — `lnk_persist_write()`
#' upserts from here into the persistent `<persist_schema>.streams` after
#' classify+connect.
#' @noRd
.lnk_pipeline_prep_network <- function(conn, aoi, schema, fill = FALSE,
                                       source = "fwapg") {
  streams_tbl <- paste0(schema, ".streams")
  habitat_tbl <- paste0(schema, ".streams_habitat")

  .lnk_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", streams_tbl))
  .lnk_db_execute(conn, sprintf("DROP TABLE IF EXISTS %s CASCADE", habitat_tbl))

  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE %s AS
     SELECT *
     FROM whse_basemapping.fwa_stream_networks_sp
     WHERE watershed_group_code = %s
       AND localcode_ltree IS NOT NULL
       AND edge_type != 6010
       AND wscode_ltree <@ '999'::ltree IS FALSE",
    streams_tbl, .lnk_quote_literal(aoi)))

  fresh::frs_col_join(conn, streams_tbl,
    from = "whse_basemapping.fwa_stream_networks_channel_width",
    cols = c("channel_width", "channel_width_source"),
    by = "linear_feature_id")

  # Mean annual discharge, for watershed groups a bundle's
  # parameters_habitat_method puts on the `mad` model (#286). Joined for
  # every group so the column is always there; fresh reads it only for
  # `mad` groups. Working table only: the persist shape does not carry it.
  # With cfg$pipeline$discharge_fill, edge 1250 lines with no value are
  # filled along the network (#305; .lnk_discharge_sql()). Read from the
  # bundle's discharge_source (#331).
  .lnk_discharge_join(conn, streams_tbl, aoi, fill = fill, source = source)

  fresh::frs_col_join(conn, streams_tbl,
    from = "whse_basemapping.fwa_stream_networks_order_parent",
    cols = "stream_order_parent",
    by = "blue_line_key")

  fresh::frs_col_generate(conn, streams_tbl)

  .lnk_db_execute(conn, sprintf(
    "ALTER TABLE %s ADD COLUMN id_segment integer", streams_tbl))
  .lnk_db_execute(conn, sprintf(
    "WITH numbered AS (
       SELECT ctid, row_number() OVER
         (ORDER BY blue_line_key, downstream_route_measure) AS rn
       FROM %1$s
     )
     UPDATE %1$s s SET id_segment = numbered.rn
     FROM numbered WHERE s.ctid = numbered.ctid", streams_tbl))
  .lnk_db_execute(conn, sprintf(
    "CREATE UNIQUE INDEX ON %s (id_segment)", streams_tbl))

  invisible(NULL)
}


#' Materialize <schema>.dams from CABD source + 4 edit CSVs
#'
#' Parallel-to-bcfp design: link consumes CABD upstream the same way
#' bcfp does (`cabd.dams` source + the 4 edit CSVs `cabd_exclusions`,
#' `cabd_blkey_xref`, `cabd_passability_status_updates`,
#' `cabd_additions`), applies its own snap + transforms, and writes
#' the result to a local `<schema>.dams` table. Mirrors
#' `bcfp/model/01_access/sql/load_dams.sql` line-for-line at the
#' SQL level.
#'
#' The dams table is NOT used by link's habitat classification —
#' bcfp's per-species access + habitat_linear SQL are dam-blind, and
#' link mirrors that. The data lives here for downstream consumers
#' (memo authors, fish-passage planners, dam-impact analyses) who
#' compose dam awareness with the habitat output.
#'
#' Source paths considered:
#'   - tunnel `cabd.*` on db_newgraph (current default — `conn_tunnel`)
#'   - public CABD download (future, link#104)
#'   - cabd in s3 fwapg dump (future rtj follow-up)
#' All three produce identical local `<schema>.dams`; only the source
#' connection differs.
#'
#' The 4 edit CSVs (`cabd_exclusions`, `cabd_blkey_xref`,
#' `cabd_passability_status_updates`, `cabd_additions`) ship in the
#' bundle overrides directory and arrive via `lnk_load_overrides()`.
#' Each is filtered to the AOI's `feature_type='dams'` rows where
#' applicable (only `cabd_additions` carries the `feature_type` column).
#'
#' Short-circuits when `conn_tunnel` is NULL — drops any existing
#' `<schema>.dams` and returns. Zero-cost opt-out.
#' @noRd
.lnk_pipeline_prep_dams <- function(conn, conn_tunnel, aoi, schema, loaded,
                                    cfg = NULL) {
  if (is.null(conn_tunnel)) {
    .lnk_db_execute(conn, sprintf(
      "DROP TABLE IF EXISTS %s.dams", schema))
    return(invisible(NULL))
  }

  # 1. Stage the 4 edit CSVs into <schema> from `loaded`. All four are
  #    required — the load_dams.sql replication CTE references columns
  #    from each (`blk.blue_line_key`, `u.passability_status_code`,
  #    `a.feature_type`, etc.). Both shipped bundles declare them; a
  #    custom config that opts in to dam reporting must declare them too.
  cabd_keys <- c("cabd_exclusions", "cabd_blkey_xref",
                 "cabd_passability_status_updates", "cabd_additions")
  missing <- cabd_keys[!cabd_keys %in% names(loaded)]
  if (length(missing) > 0) {
    stop("conn_tunnel set but `loaded` is missing required CABD edit ",
         "CSV(s): ", paste(missing, collapse = ", "),
         ". Declare them in cfg$files or pass conn_tunnel = NULL to ",
         "skip dam ingestion.", call. = FALSE)
  }
  for (key in cabd_keys) {
    .lnk_db_execute(conn, sprintf(
      "DROP TABLE IF EXISTS %s.%s", schema, key))
    DBI::dbWriteTable(conn, DBI::Id(schema = schema, table = key),
      .lnk_cabd_additions_rows(loaded[[key]], key), overwrite = TRUE)
  }

  # 2. Pull `cabd.dams` from tunnel (raw upstream — NOT bcfp's processed output).
  cabd_dams <- DBI::dbGetQuery(conn_tunnel,
    "SELECT cabd_id, dam_name_en, height_m, owner, dam_use,
            operating_status, passability_status_code,
            ST_AsEWKB(ST_Transform(geom, 3005)) AS geom_ewkb
     FROM cabd.dams")

  # Stage cabd.dams locally so the lateral snap can run against
  # local fwa_stream_networks_sp without round-tripping the network.
  .lnk_db_execute(conn, sprintf(
    "DROP TABLE IF EXISTS %s.cabd_dams_raw", schema))
  DBI::dbWriteTable(conn,
    DBI::Id(schema = schema, table = "cabd_dams_raw"),
    cabd_dams, overwrite = TRUE)

  # 3. Apply the load_dams.sql logic locally:
  #    - drop excluded cabd_ids
  #    - LEFT JOIN blkey_xref to override blue_line_key when set
  #    - lateral snap to fwa_stream_networks_sp within 65 m
  #    - LEFT JOIN passability_status_updates for status override
  #    - UNION ALL with cabd_additions where feature_type='dams' (US placeholders)
  .lnk_db_execute(conn, sprintf(
    "DROP TABLE IF EXISTS %1$s.dams", schema))
  # The `cabd`, `matched` and `usa` CTE bodies are shared verbatim with the
  # link#227 downstream guard (`R/lnk_wsg_downstream_check.R`). A guard that
  # snapped or filtered differently would flag dams this pipeline treats as
  # passable, so the SQL is defined once and parameterized on its source
  # rather than copied. `usa` holds the cabd_additions placeholders, barriers
  # only under `pipeline: cabd_additions_barriers` (link#367).
  .lnk_db_execute(conn, sprintf(
    "CREATE TABLE %1$s.dams AS
     WITH cabd AS (
       %2$s
     ),
     matched AS (
       %3$s
     ),
     placed AS (
       SELECT m.dam_id,
              m.linear_feature_id,
              m.blue_line_key,
              m.downstream_route_measure,
              m.wscode_ltree,
              m.localcode_ltree,
              m.distance_to_stream,
              m.watershed_group_code,
              m.dam_name_en, m.height_m, m.owner, m.dam_use,
              m.operating_status, m.passability_status_code,
              ((ST_Dump(ST_Force2D(
                ST_LocateAlong(m.line_geom, m.downstream_route_measure)
              ))).geom)::geometry(Point, 3005) AS geom
       FROM matched m
     ),
     usa AS (
       %4$s
     )
     SELECT * FROM placed
     UNION ALL
     SELECT * FROM usa;",
    schema,
    .lnk_dams_cabd_sql(
      dams_expr = sprintf(
        "(SELECT cabd_id, passability_status_code, dam_name_en, height_m,
                 owner, dam_use, operating_status,
                 ST_GeomFromEWKB(geom_ewkb) AS geom
            FROM %s.cabd_dams_raw)", schema),
      excl_ref = sprintf("%s.cabd_exclusions", schema),
      xref_ref = sprintf("%s.cabd_blkey_xref", schema),
      upd_ref  = sprintf("%s.cabd_passability_status_updates", schema)),
    .lnk_dams_matched_sql(),
    .lnk_dams_usa_sql(sprintf("%s.cabd_additions", schema),
                      barrier = .lnk_cabd_additions_barriers(cfg))))

  # 4. Filter the local <schema>.dams to the AOI (per-WSG locality).
  .lnk_db_execute(conn, sprintf(
    "DELETE FROM %s.dams WHERE watershed_group_code <> %s",
    schema, .lnk_quote_literal(aoi)))

  # 5. Cleanup the cabd_dams_raw stage; keep the 4 edit-CSV tables for
  #    debugging visibility (they're small).
  .lnk_db_execute(conn, sprintf(
    "DROP TABLE %s.cabd_dams_raw", schema))

  invisible(NULL)
}
