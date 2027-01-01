#' Load a Pipeline Config Bundle (Manifest)
#'
#' Reads a config bundle manifest (`config.yaml`) and returns a single
#' list object describing what a pipeline variant does — paths, file
#' declarations, pipeline knobs, provenance — but **no parsed data**.
#'
#' Tabular data (override CSVs, habitat classifications, parameters)
#' is loaded by [lnk_load_overrides()], which dispatches each declared
#' file through [crate::crt_ingest()] for source-registered entries
#' and falls through to local reads otherwise. This split keeps
#' `lnk_config()` cheap to call (no CSV parsing) and lets
#' provenance-only consumers like [lnk_config_verify()] and
#' [lnk_stamp()] work without touching data.
#'
#' A config bundle is a directory under `inst/extdata/configs/<name>/`
#' (for bundled variants) or an arbitrary directory path (for custom
#' variants) containing `config.yaml` plus the files the manifest
#' references. All file paths in the manifest are resolved relative to
#' the bundle directory.
#'
#' Configs may declare `extends: <parent>` to inherit from another
#' config. The parent is resolved (recursively, if it also extends)
#' and merged shallowly: child entries override parent entries with
#' the same key in `files:`, `pipeline:`, and `provenance:`; top-level
#' scalars (`description`, `rules`, `dimensions`) override directly.
#'
#' @param name_or_path Character. Either a bundled config name
#'   (`"bcfishpass"`, `"default"`) or an absolute path to a config
#'   directory. Bundled names resolve to `system.file("extdata",
#'   "configs", name, package = "link")`.
#'
#' @return An `lnk_config` S3 list with these slots:
#'
#'   - `name` — config name from the manifest
#'   - `dir` — absolute path to the config directory
#'   - `description` — manifest's free-text description (or `NULL`)
#'   - `rules` — absolute path to the rules YAML (consumed by
#'     `fresh::frs_habitat_classify()`)
#'   - `dimensions` — absolute path to the dimensions CSV (input to
#'     [lnk_rules_build()])
#'   - `species` — character vector of species the rules YAML
#'     classifies (parsed from `rules.yaml` top-level keys)
#'   - `files` — named list of file declarations. Each entry is a list
#'     with `path` (resolved absolute path) and optionally `source`
#'     (free-text provenance label) and `canonical_schema`
#'     (`"<source>/<file_name>"` — keys into crate's registry to
#'     dispatch ingest via [crate::crt_ingest()]). An entry may also carry
#'     `overlay`, a file of cell changes that [lnk_load_overrides()] applies
#'     to the loaded table. One on a file the model reads by its path
#'     (`parameters_habitat_thresholds`, `parameters_habitat_method`,
#'     `parameters_mapping_code_rules`, `species_modelled`) is an error at
#'     load, since the model would never see it
#'   - `pipeline` — named list of pipeline knobs
#'     (`apply_habitat_overlay`, `break_order`, `observation_breaks`,
#'     `observation_upstream`, `observation_record_date`, `cluster`,
#'     `spawn_connected`,
#'     `discharge_fill`, `discharge_source`, `gradient`,
#'     `habitat_range_mode`, `known_spawning_connect`). A
#'     `discharge_source` other than `fwapg` or `wet`, an
#'     `observation_breaks` other than `all` or `top_per_species`, an
#'     `observation_upstream` other than `province` or `group_gated`, an
#'     `observation_record_date` other than `any` or `lift_floor`, or a
#'     `gradient` map whose `source` is not `segment` or `parent` (or with
#'     an unknown key, or for `parent` without `minimal_config` and
#'     `schema_full`), is an error at load. So is a `habitat_range_mode`
#'     other than `contain`, `contain_round` or `overlap` (how a segment is
#'     matched to a range of the known-habitat table, in the overlay, the
#'     habitat gate and the connectivity step; absent means `contain`), and
#'     a `known_spawning_connect` that is not a map of `species:` (the
#'     species whose rearing cluster takes known spawning as a trigger) and
#'     an optional `upstream:` (those of them whose upstream check takes
#'     it; absent means all of them), each a list of distinct upper-case species
#'     codes with `upstream:` within `species:`, or that a bundle declaring
#'     no `user_habitat_classification` file sets.
#'   - `provenance` — named list of per-file provenance metadata,
#'     keyed by file path relative to `dir`. Drift detection against
#'     these checksums lives in [lnk_config_verify()].
#'   - `extends` — character or `NULL`, the parent config name/path
#'     this manifest declared (post-resolution; not used by callers
#'     beyond audit)
#'   - `chain` — character vector of bundle directories along the
#'     `extends:` chain, leaf first (just `dir` when nothing is
#'     extended). Inherited `provenance` entries carry the directory
#'     they are relative to in `.dir`.
#'
#' @export
#'
#' @examples
#' cfg <- lnk_config("bcfishpass")
#' cfg$name
#' cfg$rules
#' names(cfg$files)
#' cfg$files$user_habitat_classification
#' cfg$pipeline$break_order
#'
#' \dontrun{
#' # Custom config: point at any directory containing config.yaml
#' my_cfg <- lnk_config("/path/to/my/variant")
#'
#' # Materialize the data tables declared in the manifest
#' loaded <- lnk_load_overrides(my_cfg)
#' loaded$user_habitat_classification
#' }
lnk_config <- function(name_or_path) {
  if (!is.character(name_or_path) || length(name_or_path) != 1L) {
    stop("name_or_path must be a single string", call. = FALSE)
  }

  resolved <- .lnk_config_resolve(name_or_path, seen = character(0))
  manifest <- resolved$manifest
  dir <- resolved$dir

  required_top <- c("name", "rules", "dimensions", "files")
  missing_top <- setdiff(required_top, names(manifest))
  if (length(missing_top) > 0L) {
    stop("config.yaml missing required keys: ",
         paste(missing_top, collapse = ", "), call. = FALSE)
  }

  rules_path <- if (.lnk_path_is_absolute(manifest$rules)) {
    manifest$rules
  } else {
    file.path(dir, manifest$rules)
  }
  if (!file.exists(rules_path)) {
    stop("config.yaml `rules:` references missing file: ", rules_path,
         call. = FALSE)
  }

  dimensions_path <- if (.lnk_path_is_absolute(manifest$dimensions)) {
    manifest$dimensions
  } else {
    file.path(dir, manifest$dimensions)
  }
  if (!file.exists(dimensions_path)) {
    stop("config.yaml `dimensions:` references missing file: ",
         dimensions_path, call. = FALSE)
  }

  files <- .lnk_config_resolve_files(manifest$files, dir)
  # The trigger reads the bundle's known table, so a bundle without one
  # cannot ask for it (the pipeline check below never sees `files`).
  if (!is.null(manifest$pipeline[["known_spawning_connect"]]) &&
      is.null(files[["user_habitat_classification"]])) {
    stop("config '", manifest$name, "': pipeline: known_spawning_connect ",
         "needs a user_habitat_classification file, and the bundle declares ",
         "none", call. = FALSE)
  }
  rules_species <- names(.lnk_yaml_read(rules_path))
  modelled <- .lnk_species_modelled(files$species_modelled$path, rules_species)

  out <- list(
    name = manifest$name,
    dir = dir,
    description = manifest$description,
    rules = rules_path,
    dimensions = dimensions_path,
    species = modelled$species,
    species_paused = modelled$paused,
    files = files,
    pipeline = .lnk_config_pipeline_check(manifest$pipeline %||% list(),
                                          manifest$name),
    provenance = manifest$provenance,
    extends = manifest$extends,
    chain = resolved$chain
  )
  class(out) <- c("lnk_config", "list")
  out
}

#' @export
print.lnk_config <- function(x, ...) {
  cat("<lnk_config> ", x$name, "\n", sep = "")
  cat("  dir:        ", x$dir, "\n", sep = "")
  cat("  rules:      ", basename(x$rules), "\n", sep = "")
  cat("  dimensions: ", basename(x$dimensions), "\n", sep = "")
  if (!is.null(x$species)) {
    cat("  species:    ", paste(x$species, collapse = ", "), "\n", sep = "")
  }
  if (length(x$species_paused) > 0L) {
    cat("  paused:     ", paste(x$species_paused, collapse = ", "), "\n",
        sep = "")
  }
  if (length(x$files) > 0L) {
    cat("  files:      ", length(x$files), " declared (", sep = "")
    crate_n <- sum(vapply(x$files,
                          function(f) !is.null(f$canonical_schema),
                          logical(1)))
    cat(crate_n, " via crate)\n", sep = "")
  }
  if (length(x$pipeline) > 0L) {
    cat("  pipeline:  ", paste(names(x$pipeline), collapse = ", "),
        "\n", sep = "")
  }
  if (!is.null(x$provenance)) {
    cat("  provenance:", length(x$provenance), "files tracked\n", sep = " ")
  }
  if (!is.null(x$extends)) {
    cat("  extends:   ", x$extends, "\n", sep = "")
  }
  invisible(x)
}

# Resolve manifest YAML, following `extends:` chains. Returns a list
# with `manifest` (merged) and `dir` (the leaf config's directory —
# which is what file paths resolve relative to).
.lnk_config_resolve <- function(name_or_path, seen) {
  dir <- .lnk_config_resolve_dir(name_or_path)
  if (dir %in% seen) {
    stop("Circular `extends:` chain detected: ",
         paste(c(seen, dir), collapse = " -> "), call. = FALSE)
  }

  manifest_path <- file.path(dir, "config.yaml")
  if (!file.exists(manifest_path)) {
    stop("config.yaml not found in ", dir, call. = FALSE)
  }
  manifest <- .lnk_yaml_read(manifest_path)

  if (is.null(manifest$extends)) {
    return(list(manifest = manifest, dir = dir, chain = dir))
  }

  # A relative path in `extends:` is relative to this bundle, like every other
  # path in its manifest — not to whatever directory R happens to be in. A bare
  # name (no separator) is still a bundled config.
  parent_ref <- manifest$extends
  if (grepl("[/\\\\]", parent_ref) && !.lnk_path_is_absolute(parent_ref)) {
    parent_ref <- file.path(dir, parent_ref)
  }
  parent <- .lnk_config_resolve(parent_ref, seen = c(seen, dir))
  list(
    manifest = .lnk_config_merge(parent$manifest, manifest, parent$dir, dir),
    dir = dir,
    chain = c(dir, parent$chain)
  )
}

# Merge a child manifest onto a parent. `files:`, `pipeline:`, and
# `provenance:` are shallow-merged (child entries override same-key
# parent entries; parent-only entries kept). Top-level scalars and
# `description` are direct-overridden by child when present. Paths
# inherited from the parent are rewritten to absolute paths against
# the parent dir, so the leaf config's resolver can keep them stable
# regardless of which dir is "current".
.lnk_config_merge <- function(parent, child, parent_dir, child_dir) {
  parent_files <- .lnk_config_absolutize_files(parent$files, parent_dir)
  child_files <- child$files %||% list()
  for (key in names(child_files)) {
    parent_files[[key]] <- child_files[[key]]
  }

  # Provenance keys are paths relative to the bundle that declared them, so an
  # inherited entry keeps the parent's dir (`.dir`) — resolved against the
  # child's dir it names a file that does not exist there. Deeper ancestors
  # already carry theirs.
  parent_prov <- lapply(parent$provenance %||% list(), function(entry) {
    if (is.null(entry[[".dir"]])) entry[[".dir"]] <- parent_dir
    entry
  })
  child_prov <- child$provenance %||% list()
  for (key in names(child_prov)) {
    parent_prov[[key]] <- child_prov[[key]]
  }

  parent_pipe <- parent$pipeline %||% list()
  child_pipe <- child$pipeline %||% list()
  # `break_order: ~` would delete the parent's list, and .lnk_break_order()
  # would then fall back to its six defaults: the opposite of what it reads as.
  if ("break_order" %in% names(child_pipe) &&
      is.null(child_pipe[["break_order"]])) {
    stop("`pipeline: break_order: ~` in '", child$name %||% child_dir,
         "' would fall back to the default break sources. List them, or ",
         "leave the key out to inherit the parent's.", call. = FALSE)
  }
  for (key in names(child_pipe)) {
    parent_pipe[[key]] <- child_pipe[[key]]
  }

  list(
    name = child$name %||% parent$name,
    description = child$description %||% parent$description,
    rules = child$rules %||% .lnk_config_absolutize(parent$rules, parent_dir),
    dimensions = child$dimensions %||%
      .lnk_config_absolutize(parent$dimensions, parent_dir),
    files = parent_files,
    pipeline = parent_pipe,
    provenance = parent_prov,
    extends = child$extends
  )
}

# A parent's rules/dimensions are already absolute when the parent itself
# extends something (a chain of three or more); prefixing them again names a
# path that does not exist.
.lnk_config_absolutize <- function(path, dir) {
  if (is.null(path) || .lnk_path_is_absolute(path)) path else file.path(dir, path)
}

# Rewrite `files:` entry paths to absolute (against the given dir).
# Used during extends merge so inherited entries don't get re-resolved
# against the child dir.
.lnk_config_absolutize_files <- function(files, dir) {
  if (is.null(files)) return(list())
  lapply(files, function(entry) {
    if (!is.null(entry$path) && !.lnk_path_is_absolute(entry$path)) {
      entry$path <- file.path(dir, entry$path)
    }
    if (!is.null(entry$overlay) && !.lnk_path_is_absolute(entry$overlay)) {
      entry$overlay <- file.path(dir, entry$overlay)
    }
    entry
  })
}

.lnk_path_is_absolute <- function(p) {
  grepl("^([A-Za-z]:)?[/\\\\]", p)
}

# The files the model reads from their own path, not from the table
# lnk_load_overrides() returns, which is where an overlay is applied. One on any
# of them would change the loaded table, and for the thresholds the run log, but
# never the model (#725).
.lnk_files_by_path <- c("parameters_habitat_thresholds",
                        "parameters_habitat_method",
                        "parameters_mapping_code_rules", "species_modelled")

# Resolve each `files:` entry's path. Already-absolute paths (e.g.
# inherited via extends) are kept; relative paths are resolved
# against `dir`. Runs on the merged manifest, so a parent's overlay on a file
# read by path is refused through its child too.
.lnk_config_resolve_files <- function(files, dir) {
  if (is.null(files)) return(list())
  lapply(names(files), function(key) {
    entry <- files[[key]]
    if (is.null(entry$path)) {
      stop("config.yaml `files$", key, "` missing required `path`",
           call. = FALSE)
    }
    if (!.lnk_path_is_absolute(entry$path)) {
      entry$path <- file.path(dir, entry$path)
    }
    if (!file.exists(entry$path)) {
      stop("config.yaml `files$", key, "$path` references missing file: ",
           entry$path, call. = FALSE)
    }
    # An overlay is link's cell changes on a copied file (#429), resolved
    # like the path it changes.
    if (!is.null(entry$overlay)) {
      if (key %in% .lnk_files_by_path) {
        stop("config.yaml `files$", key, "` declares an overlay (",
             entry$overlay, "), and the model reads ", entry$path, " itself, ",
             "so the overlay would change nothing it does. Put the change in ",
             "the bundle's own copy of the file.", call. = FALSE)
      }
      if (!.lnk_path_is_absolute(entry$overlay)) {
        entry$overlay <- file.path(dir, entry$overlay)
      }
      if (!file.exists(entry$overlay)) {
        stop("config.yaml `files$", key, "$overlay` references missing ",
             "file: ", entry$overlay, call. = FALSE)
      }
    }
    entry
  }) |> stats::setNames(names(files))
}

.lnk_config_resolve_dir <- function(name_or_path) {
  # Heuristic: inputs containing a path separator are treated as
  # filesystem paths; bare identifiers are looked up as bundled names
  # first. Without this, a `bcfishpass/` directory in the current
  # working directory would silently shadow the bundled config.
  looks_like_path <- grepl("[/\\\\]", name_or_path)

  if (looks_like_path) {
    if (!dir.exists(name_or_path)) {
      stop("No config directory found at path: ", name_or_path,
           call. = FALSE)
    }
    return(normalizePath(name_or_path, mustWork = TRUE))
  }

  bundled <- system.file("extdata", "configs", name_or_path, package = "link")
  if (nzchar(bundled) && dir.exists(bundled)) {
    return(normalizePath(bundled, mustWork = TRUE))
  }

  stop("No config bundle found for name: ", name_or_path,
       "\n  Bundled configs are in: ",
       system.file("extdata", "configs", package = "link"),
       "\n  To load a custom config, pass an absolute or relative path",
       " (must contain '/').",
       call. = FALSE)
}

# Path to the habitat thresholds CSV a config runs with.
#
# A bundle declares its own under `files: parameters_habitat_thresholds:`
# (#282), so a tuned bundle can move a species' gradient or channel-width
# cutoff without moving the `bcfishpass` parity reference. A config that
# declares none falls back to fresh's shipped copy — the pre-#282 behaviour
# for every bundle — and says so, because that copy is outside the config's
# provenance and changes whenever fresh is upgraded.
.lnk_habitat_thresholds_csv <- function(cfg) {
  path <- cfg$files$parameters_habitat_thresholds$path
  if (!is.null(path)) {
    return(path)
  }
  fresh_path <- system.file("extdata", "parameters_habitat_thresholds.csv",
                            package = "fresh")
  message("config '", cfg$name %||% "<unnamed>", "' declares no ",
          "files$parameters_habitat_thresholds; using fresh's copy: ",
          fresh_path)
  fresh_path
}

# Path to the per-watershed-group habitat model table (`cw` or `mad`) a
# config runs with (#286). Same contract as the thresholds CSV above: the
# bundle's own `files: parameters_habitat_method:`, else fresh's shipped copy
# (all `cw`), with a message because that copy sits outside the config's
# provenance.
.lnk_habitat_method_csv <- function(cfg) {
  path <- cfg$files$parameters_habitat_method$path
  if (!is.null(path)) {
    return(path)
  }
  fresh_path <- system.file("extdata", "parameters_habitat_method.csv",
                            package = "fresh")
  message("config '", cfg$name %||% "<unnamed>", "' declares no ",
          "files$parameters_habitat_method; using fresh's copy: ",
          fresh_path)
  fresh_path
}

# A habitat method table read as classify hands it to fresh: every column
# character, and no `na.strings`, so a group coded "NA" stays a code rather
# than becoming a missing value that fresh would then resolve to cw.
.lnk_habitat_method_read <- function(path) {
  utils::read.csv(path, stringsAsFactors = FALSE, colClasses = "character",
                  na.strings = character(0))
}

# The model (`cw` or `mad`) each watershed group classifies on, resolved by
# fresh's own rule so classify and the validator cannot disagree with it:
# an unlisted group is cw, and a model other than cw/mad or a duplicated
# group code is an error. Unnamed, one per `wsg`.
.lnk_wsg_model <- function(params_method, wsg) {
  unname(fresh::frs_habitat_models(wsg_codes = wsg,
                                   params_method = params_method))
}

# Absolute path of a provenance entry. Keys are relative to the bundle that
# declared them: the leaf for its own entries, `.dir` for inherited ones.
.lnk_provenance_path <- function(cfg, rel) {
  file.path(cfg$provenance[[rel]][[".dir"]] %||% cfg$dir, rel)
}

# Pipeline knobs with a closed set of values are checked when the manifest
# loads, so a bad value fails here, not at the first prepare (#331).
.lnk_config_pipeline_check <- function(pipeline, name) {
  if (!is.null(pipeline$discharge_source)) {
    .lnk_discharge_source_check(pipeline$discharge_source,
                                paste0("config '", name, "'"))
  }
  if (!is.null(pipeline[["observation_breaks"]])) {
    .lnk_observation_breaks_check(pipeline[["observation_breaks"]],
                                  paste0("config '", name, "'"))
  }
  if (!is.null(pipeline[["observation_upstream"]])) {
    .lnk_observation_upstream_check(pipeline[["observation_upstream"]],
                                    paste0("config '", name, "'"))
  }
  if (!is.null(pipeline[["observation_record_date"]])) {
    .lnk_record_date_check(pipeline[["observation_record_date"]],
                                       paste0("config '", name, "'"))
  }
  if (!is.null(pipeline[["gradient"]])) {
    .lnk_gradient_check(pipeline[["gradient"]], paste0("config '", name, "'"))
  }
  if (!is.null(pipeline[["habitat_range_mode"]])) {
    .lnk_range_mode_check(pipeline[["habitat_range_mode"]],
                          paste0("config '", name, "'"))
  }
  if (!is.null(pipeline[["known_spawning_connect"]])) {
    pipeline[["known_spawning_connect"]] <- .lnk_known_spawning_connect_check(
      pipeline[["known_spawning_connect"]], paste0("config '", name, "'"))
  }
  v <- pipeline$cabd_additions_barriers
  if (!is.null(v) && !(is.logical(v) && length(v) == 1L && !is.na(v))) {
    stop("config '", name, "': pipeline: cabd_additions_barriers must be ",
         "true or false", call. = FALSE)
  }
  pipeline
}

# How a segment is matched to a known-habitat range (#573): fresh's three
# modes (frs_habitat_overlay(range_mode), fresh 0.59.0). One key serves the
# overlay, the habitat gate and the connectivity step's known spawning, which
# fresh reads with the same test.
.lnk_range_modes <- function() c("contain", "contain_round", "overlap")

.lnk_range_mode_check <- function(x, where) {
  if (!is.character(x) || length(x) != 1L || !x %in% .lnk_range_modes()) {
    stop(where, ": pipeline: habitat_range_mode must be one of ",
         paste(.lnk_range_modes(), collapse = ", "), "; got ",
         paste(format(x), collapse = " "), call. = FALSE)
  }
  invisible(x)
}

# The range rule a bundle reads: its key, else `contain` (exact containment,
# what link did before #573).
.lnk_range_mode <- function(cfg) {
  cfg$pipeline[["habitat_range_mode"]] %||% "contain"
}

# Known spawning as a rearing trigger in the connectivity step (#132):
# `species:` (whose rearing cluster takes it) and `upstream:` (those of them
# whose upstream check takes it; absent means all). Returned with both as
# character vectors (`upstream` NULL when absent), as fresh's
# frs_habitat_connect(known_species, known_upstream) reads them.
.lnk_known_spawning_connect_check <- function(x, where) {
  bad <- function(msg) {
    stop(where, ": pipeline: known_spawning_connect ", msg, call. = FALSE)
  }
  if (!is.list(x) || is.null(names(x)) || any(!nzchar(names(x)))) {
    bad("must be a map with `species:` and optionally `upstream:`")
  }
  extra <- setdiff(names(x), c("species", "upstream"))
  if (length(extra) > 0L) {
    bad(paste0("has unknown key(s): ", paste(extra, collapse = ", ")))
  }
  codes <- function(v, key, empty_ok) {
    if (is.list(v) && length(v) == 0L) v <- character(0)
    if (!is.character(v) || anyNA(v) || (!empty_ok && length(v) == 0L) ||
        !all(grepl("^[A-Z]+$", v)) || anyDuplicated(v)) {
      bad(paste0("`", key, ":` must be a list of distinct upper-case ",
                 "species codes"))
    }
    v
  }
  if (is.null(x[["species"]])) bad("needs `species:`")
  sp <- codes(x[["species"]], "species", empty_ok = FALSE)
  up <- if ("upstream" %in% names(x)) {
    codes(x[["upstream"]], "upstream", empty_ok = TRUE)
  }
  out_of <- setdiff(up, sp)
  if (length(out_of) > 0L) {
    bad(paste0("`upstream:` names species not in `species:`: ",
               paste(out_of, collapse = ", ")))
  }
  list(species = sp, upstream = up)
}

# The species a bundle models: its rules species less those its
# `species_modelled.csv` marks `f` (#432). A paused species keeps its rules and
# thresholds but is not classified and adds no gradient breaks (#433). The file
# is the record of why: a paused row carries its reason and date. A bundle that
# declares no file models every rules species.
.lnk_species_modelled <- function(path, rules_species) {
  none <- list(species = rules_species, paused = character(0))
  if (is.null(path)) return(none)
  d <- utils::read.csv(path, colClasses = "character", na.strings = character(),
                       strip.white = FALSE, check.names = FALSE)
  need <- c("species_code", "modelled", "reason", "date", "issue")
  miss <- setdiff(need, names(d))
  if (length(miss) > 0L) {
    stop("species_modelled.csv is missing column(s): ",
         paste(miss, collapse = ", "), " (", path, ")", call. = FALSE)
  }
  dup <- unique(d$species_code[duplicated(d$species_code)])
  if (length(dup) > 0L) {
    stop("species_modelled.csv has a duplicate species_code: ",
         paste(dup, collapse = ", "), call. = FALSE)
  }
  extra <- setdiff(d$species_code, rules_species)
  if (length(extra) > 0L) {
    stop("species_modelled.csv names species with no rules entry: ",
         paste(extra, collapse = ", "), call. = FALSE)
  }
  absent <- setdiff(rules_species, d$species_code)
  if (length(absent) > 0L) {
    stop("species_modelled.csv has no row for rules species: ",
         paste(absent, collapse = ", "), call. = FALSE)
  }
  # Exactly t or f, as the presence table reads its cells: a near spelling
  # (" t", "TRUE") would otherwise pause or run a species by accident.
  bad <- !d$modelled %in% c("t", "f")
  if (any(bad)) {
    stop("species_modelled.csv `modelled` must be t or f; got ",
         paste(sprintf("'%s' for %s", d$modelled[bad], d$species_code[bad]),
               collapse = ", "), call. = FALSE)
  }
  off <- d$modelled == "f"
  no_reason <- off & !nzchar(trimws(d$reason))
  if (any(no_reason)) {
    stop("species_modelled.csv: a paused species needs its reason: ",
         paste(d$species_code[no_reason], collapse = ", "), call. = FALSE)
  }
  bad_date <- off & !grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$", d$date)
  if (any(bad_date)) {
    stop("species_modelled.csv: a paused species needs its date ",
         "(YYYY-MM-DD): ", paste(d$species_code[bad_date], collapse = ", "),
         call. = FALSE)
  }
  paused <- rules_species[rules_species %in% d$species_code[off]]
  if (length(paused) == length(rules_species)) {
    stop("species_modelled.csv pauses every species in the rules",
         call. = FALSE)
  }
  list(species = setdiff(rules_species, paused), paused = paused)
}
