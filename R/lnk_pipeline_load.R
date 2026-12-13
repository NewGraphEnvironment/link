#' Stage Crossing-Level Overrides
#'
#' Second phase of the habitat classification pipeline. Stages, in the
#' working schema, the config bundle's crossing-level corrections for an
#' AOI. It builds no crossings table: [lnk_pipeline_crossings()] builds
#' `<schema>.crossings` from the database primitives (PSCIS assessments,
#' CABD dams, modelled stream crossings) and applies them there:
#'
#' 1. **Modelled crossing fixes** — imagery/field corrections of modelled
#'    crossings (`structure`). A modelled crossing with a structure other
#'    than `"OBS"` is left out of the crossings table; an `"OBS"` one is
#'    set `"PASSABLE"`.
#' 2. **PSCIS barrier status overrides** — expert-curated
#'    `user_barrier_status` values replace the assessed `barrier_status`
#'    of a PSCIS crossing.
#'
#' The `barrier_status` column on `<schema>.crossings` is the
#' bcfishpass-parity label — `{PASSABLE, POTENTIAL, BARRIER, UNKNOWN}`
#' — from the crossing's source and these overrides. Which crossings count
#' as human-made barriers is a separate question, answered by the bundle's
#' barrier rules (`parameters_barrier_rules.csv`, link#341), which may read
#' this status or the assessment's measurements.
#'
#' Falls, user-identified definite barriers, observation exclusions,
#' and habitat classification CSVs are loaded by
#' [lnk_pipeline_prepare()] where they are consumed, not here.
#'
#' Writes to these tables under the caller's working schema:
#'   - `<schema>.crossing_fixes` — modelled fixes for the AOI (only
#'     when the config bundle has fixes matching this AOI)
#'   - `<schema>.pscis_fixes` — PSCIS status overrides for the AOI
#'     (only when the config bundle has entries matching this AOI)
#'   - `<schema>.crossing_assessments_link` — the bundle's own field
#'     assessments of crossings, typed (whenever the bundle declares
#'     `crossing_assessments_link`, rows or none; link#557), which a barrier
#'     rule reads as `field_assessment`
#'
#' @param conn A [DBI::DBIConnection-class] object (localhost fwapg,
#'   typically from [lnk_db_conn()]).
#' @param aoi Character. Today accepts a watershed group code (e.g.
#'   `"BULK"`). Filtering against `watershed_group_code` columns in the
#'   CSVs means polygon / ltree AOIs are not yet supported here; those
#'   will come as a follow-up.
#' @param cfg An `lnk_config` object from [lnk_config()].
#' @param loaded Named list of tibbles from [lnk_load_overrides()].
#'   Carries the override CSVs (`user_modelled_crossing_fixes`,
#'   `user_pscis_barrier_status`, `crossing_assessments_link`) this phase
#'   stages.
#' @param schema Character. Working schema name (validated). Must
#'   already exist — call [lnk_pipeline_setup()] first.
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
#'
#' schema <- "working_bulk"
#' lnk_pipeline_setup(conn, schema)
#' lnk_pipeline_load(conn, aoi = "BULK", cfg = cfg, loaded = loaded,
#'                   schema = schema)
#'
#' # Inspect what was staged
#' DBI::dbGetQuery(conn, sprintf(
#'   "SELECT structure, count(*) FROM %s.crossing_fixes GROUP BY 1", schema))
#'
#' DBI::dbDisconnect(conn)
#' }
lnk_pipeline_load <- function(conn, aoi, cfg, loaded, schema) {
  .lnk_validate_identifier(schema, "schema")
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

  .lnk_pipeline_stage_fixes(conn, aoi, loaded, schema)
  .lnk_pipeline_stage_pscis(conn, aoi, loaded, schema)
  # The bundle's own field assessments (link#557), for the barrier rules.
  .lnk_crossing_assessments_link_stage(conn, schema, loaded)

  invisible(conn)
}


#' Stage the AOI's modelled crossing fixes in `<schema>.crossing_fixes`
#' @noRd
.lnk_pipeline_stage_fixes <- function(conn, aoi, loaded, schema) {
  fixes_all <- loaded$user_modelled_crossing_fixes
  if (is.null(fixes_all) || nrow(fixes_all) == 0) return(invisible(NULL))

  fixes <- fixes_all[fixes_all$watershed_group_code == aoi, ]
  if (nrow(fixes) == 0) return(invisible(NULL))

  names(fixes)[names(fixes) == "modelled_crossing_id"] <-
    "aggregated_crossings_id"
  fixes$aggregated_crossings_id <- as.character(
    fixes$aggregated_crossings_id)

  DBI::dbWriteTable(conn,
    DBI::Id(schema = schema, table = "crossing_fixes"),
    fixes, overwrite = TRUE)

  invisible(NULL)
}


#' Stage the AOI's PSCIS status overrides in `<schema>.pscis_fixes`
#' @noRd
.lnk_pipeline_stage_pscis <- function(conn, aoi, loaded, schema) {
  pscis_all <- loaded$user_pscis_barrier_status
  if (is.null(pscis_all) || nrow(pscis_all) == 0) return(invisible(NULL))

  pscis <- pscis_all[pscis_all$watershed_group_code == aoi, ]
  if (nrow(pscis) == 0) return(invisible(NULL))

  names(pscis)[names(pscis) == "stream_crossing_id"] <-
    "aggregated_crossings_id"
  names(pscis)[names(pscis) == "user_barrier_status"] <- "barrier_status"
  pscis$aggregated_crossings_id <- as.character(
    pscis$aggregated_crossings_id)

  DBI::dbWriteTable(conn,
    DBI::Id(schema = schema, table = "pscis_fixes"),
    pscis, overwrite = TRUE)

  invisible(NULL)
}
