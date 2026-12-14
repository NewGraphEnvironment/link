#' Resolve the Species Set for an AOI
#'
#' The species the config classifies, filtered to those present in the
#' AOI. Used by [lnk_pipeline_classify()] and [lnk_pipeline_connect()]
#' to pick which species to run, and exposed for callers that need to
#' derive the same list outside the pipeline (e.g. a custom
#' `compare_bcfishpass_wsg()` that queries bcfishpass reference tables
#' only for these species).
#'
#' The returned set is the intersection of:
#'
#'   - `cfg$species` — species the rules YAML classifies (parsed at
#'     `lnk_config()` load time)
#'   - species flagged present for `aoi` in `loaded$wsg_species_presence`
#'     — the wide-form presence table where each species column (`bt`,
#'     `ch`, `cm`, ...) holds `"t"` for present and `"f"` for absent
#'
#' When `loaded$wsg_species_presence` is not populated the function
#' returns `cfg$species` unfiltered. When the AOI is not found in the
#' table the function returns `character(0)`.
#'
#' A species the bundle pauses (`cfg$species_paused`, from its
#' `species_modelled.csv`) is not classified, so it is left out unless
#' `paused = TRUE`. That form answers whether a group is modelled at all: a
#' group where only paused species are present is still built for its
#' segments and barriers, which other groups' access reads, and gets no
#' habitat.
#'
#' It answers "which species does this build classify here", so it reads the
#' presence cells as written. [lnk_presence()] answers a wider question,
#' "which species count as present here", and promotes a whole species group
#' when any member is present (link#153): for ADMS under `bcfishpass` this
#' function gives BT, CH, CO and SK, and `lnk_presence()` also CM, CT, DV, PK
#' and RB. Mapping codes read `lnk_presence()`, and a species it holds that is
#' not classified reads 0 spawning and rearing, as bcfishpass's are.
#'
#' @param cfg An `lnk_config` object from [lnk_config()].
#' @param loaded Named list of tibbles from [lnk_load_overrides()].
#'   Carries `parameters_fresh` and `wsg_species_presence`.
#' @param aoi Character. AOI identifier — today a watershed group code
#'   (e.g. `"BULK"`) matched against
#'   `loaded$wsg_species_presence$watershed_group_code`.
#' @param paused Logical. Also count the species the bundle pauses.
#'   Default `FALSE`: the species classified.
#'
#' @return Character vector of species codes. Empty when neither
#'   config nor AOI carries species.
#'
#' @family pipeline
#'
#' @export
#'
#' @examples
#' cfg    <- lnk_config("bcfishpass")
#' loaded <- lnk_load_overrides(cfg)
#' lnk_pipeline_species(cfg, loaded, "BULK")
#'
#' # A paused species is left out unless paused = TRUE. default pauses none,
#' # so pause KO here by hand: KOTL's kokanee drops out of the first call.
#' cfg <- lnk_config("default")
#' loaded <- lnk_load_overrides(cfg)
#' cfg$species <- setdiff(cfg$species, "KO")
#' cfg$species_paused <- "KO"
#' lnk_pipeline_species(cfg, loaded, "KOTL")
#' lnk_pipeline_species(cfg, loaded, "KOTL", paused = TRUE)
lnk_pipeline_species <- function(cfg, loaded, aoi, paused = FALSE) {
  if (!inherits(cfg, "lnk_config")) {
    stop("cfg must be an lnk_config object (from lnk_config())",
         call. = FALSE)
  }
  if (!is.list(loaded)) {
    stop("loaded must be a named list (from lnk_load_overrides())",
         call. = FALSE)
  }
  if (!is.character(aoi) || length(aoi) != 1L || !nzchar(aoi)) {
    stop("aoi must be a single non-empty string", call. = FALSE)
  }
  if (!is.logical(paused) || length(paused) != 1L || is.na(paused)) {
    stop("paused must be TRUE or FALSE", call. = FALSE)
  }

  configured <- cfg$species %||%
    unique(loaded$parameters_fresh$species_code)
  if (paused) configured <- c(configured, cfg$species_paused)

  wsg_sp <- loaded$wsg_species_presence
  if (is.null(wsg_sp)) return(configured)

  row <- wsg_sp[wsg_sp$watershed_group_code == aoi, ]
  if (nrow(row) == 0) return(character(0))

  intersect(configured, .lnk_wsg_species_present(row))
}
