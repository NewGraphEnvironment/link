#' Apply Rearing-Spawning and Waterbody Connectivity
#'
#' Sixth and final phase of the habitat classification pipeline. Runs
#' the connectivity logic that `frs_habitat()` executes internally —
#' rearing-spawning clustering via [fresh::frs_cluster()] and
#' connected-waterbody rules via `fresh:::.frs_connected_waterbody()`
#' — configured by per-species flags in `loaded$parameters_fresh`:
#'
#'   - `cluster_rearing` — enables three-phase rearing-spawning
#'     clustering for the species
#'   - `cluster_direction`, `cluster_bridge_gradient`,
#'     `cluster_bridge_distance`, `cluster_confluence_m` — cluster
#'     parameters
#'   - `cluster_spawning` — enables spawn clustering for rules with
#'     `requires_connected: rearing` (e.g. SK spawning adjacent to
#'     rearing lakes)
#'
#' Mutates `<schema>.streams_habitat` in place, adjusting `spawning` /
#' `rearing` booleans per species based on connectivity.
#'
#' Calls [fresh::frs_habitat_connect()], the step [fresh::frs_habitat()]
#' runs. A bundle that sets `pipeline: known_spawning_connect:` also hands
#' it the bundle's known habitat (`<schema>.user_habitat_classification`,
#' written by [lnk_pipeline_prepare()]): a segment the table marks as known
#' spawning then counts as spawning when a rearing cluster is tested, for
#' the species the key lists under `species:` (each must have
#' `cluster_rearing` in `loaded$parameters_fresh`), in the upstream check
#' for those under `upstream:` (all of them when it is absent). Known
#' spawning never sets `spawning` here. Segments are matched to the
#' table's ranges by `pipeline: habitat_range_mode:` (`contain` when
#' absent). Under a bundle that applies the overlay
#' (`apply_habitat_overlay`), [lnk_pipeline_classify()] has already written
#' known spawning into `spawning` by the same range rule, so the trigger
#' adds nothing there.
#'
#' @param conn A [DBI::DBIConnection-class] object.
#' @param aoi Character. Watershed group code (kept for signature
#'   consistency with the other pipeline phases; not used in this
#'   phase — connectivity operates on the classified table which is
#'   already AOI-scoped).
#' @param cfg An `lnk_config` object from [lnk_config()].
#' @param loaded Named list of tibbles from [lnk_load_overrides()].
#'   Carries `parameters_fresh` and `wsg_species_presence`.
#' @param schema Character. Working schema name: connectivity reads
#'   `<schema>.streams` and `<schema>.user_habitat_classification`, and
#'   updates `<schema>.streams_habitat`.
#' @param species Character vector. Species to run connectivity for.
#'   Default derives the same way as [lnk_pipeline_classify()].
#' @param thresholds_csv Path to the habitat thresholds CSV. Default
#'   `NULL` uses the config's own `files$parameters_habitat_thresholds`,
#'   falling back (with a message) to the copy shipped with fresh when
#'   the config declares none.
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
#' lnk_pipeline_prepare(conn, "BULK", cfg, loaded, schema,
#'                      conn_tunnel = conn)  # writes <schema>.dams
#' lnk_pipeline_crossings(conn, "BULK", cfg, loaded, schema)
#' lnk_pipeline_break(conn, "BULK", cfg, loaded, schema)
#' lnk_pipeline_classify(conn, "BULK", cfg, loaded, schema)
#' lnk_pipeline_connect(conn, "BULK", cfg, loaded, schema)
#'
#' DBI::dbDisconnect(conn)
#' }
lnk_pipeline_connect <- function(conn, aoi, cfg, loaded, schema,
                                  species = NULL,
                                  thresholds_csv = NULL) {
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
  thresholds_csv <- thresholds_csv %||% .lnk_habitat_thresholds_csv(cfg)
  if (!nzchar(thresholds_csv) || !file.exists(thresholds_csv)) {
    stop("thresholds_csv not found: ", thresholds_csv, call. = FALSE)
  }

  species <- species %||% lnk_pipeline_species(cfg, loaded, aoi)
  if (length(species) == 0L) {
    stop("No species resolved for AOI '", aoi, "'. Either pass `species` ",
         "explicitly or ensure loaded$parameters_fresh and ",
         "loaded$wsg_species_presence cover this AOI.", call. = FALSE)
  }

  params <- fresh::frs_params(
    csv = thresholds_csv,
    rules_yaml = cfg$rules)

  # Known spawning as a rearing trigger (#132), when the bundle asks for it.
  ksc <- cfg$pipeline[["known_spawning_connect"]]
  known <- NULL
  if (!is.null(ksc)) {
    pf <- loaded$parameters_fresh
    clustered <- pf$species_code[
      vapply(pf$cluster_rearing, isTRUE, logical(1))]
    # fresh drops a listed species with no rearing cluster without a word.
    none <- setdiff(ksc$species, clustered)
    if (length(none) > 0L) {
      stop("config '", cfg$name, "': pipeline: known_spawning_connect lists ",
           paste(none, collapse = ", "), ", with no cluster_rearing in ",
           "parameters_fresh, so known spawning would never reach it",
           call. = FALSE)
    }
    known <- paste0(schema, ".user_habitat_classification")
  }

  fresh::frs_habitat_connect(conn,
    table = paste0(schema, ".streams"),
    habitat = paste0(schema, ".streams_habitat"),
    species = species,
    params = params,
    params_fresh = loaded$parameters_fresh,
    known = known,
    known_col = "spawning",
    known_species = ksc$species,
    known_upstream = ksc$upstream,
    range_mode = .lnk_range_mode(cfg),
    verbose = FALSE)

  invisible(conn)
}
