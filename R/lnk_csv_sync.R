# Helpers for the weekly bcfishpass CSV sync (data-raw/sync_bcfishpass_csvs.R,
# #429). A bundle file whose provenance names the bcfishpass repo is a copy
# the sync keeps byte for byte; link's own changes to it live in an overlay
# (R/lnk_overlay.R). None of this runs in a model.

.lnk_sync_bcfp_source <- "https://github.com/smnorris/bcfishpass"

# Provenance keys (bundle-relative paths) the sync keeps as copies.
.lnk_sync_targets <- function(provenance) {
  if (is.null(provenance)) return(character(0))
  keep <- vapply(provenance, function(e) {
    identical(e$source, .lnk_sync_bcfp_source)
  }, logical(1))
  names(provenance)[keep]
}

# The weekly workflow's gate. `shape` (a header moved, or a canonical schema
# refused it) needs a coordinated change; `review` (an output token's spec
# moved, the bundle no longer loads, or a copy lost more than a few rows) needs
# a person to read it; `byte` merges by itself. The worst kind present wins.
.lnk_sync_drift_kind <- function(byte, shape, review) {
  if (isTRUE(shape)) return("shape")
  if (isTRUE(review)) return("review")
  if (isTRUE(byte)) return("byte")
  "none"
}

# Data rows a copy may lose in one week and still merge by itself.
# data-raw/sync_bcfishpass_csvs_verify.py applies the same limit.
.lnk_sync_rows_max_lost <- 5L

# Data rows of the CSV at `path`, as CSV records: a quoted field holding a
# newline is one row, a blank line none. A file read.csv() refuses, an empty
# one among them, holds 0 rows.
.lnk_sync_rows <- function(path) {
  # A copy with no final newline only warns, and is ordinary.
  tryCatch(
    nrow(suppressWarnings(utils::read.csv(path, colClasses = "character",
                                          stringsAsFactors = FALSE))),
    error = function(e) 0L)
}

# Rows of the copy at `old_path` and of the bytes that would replace it, and
# whether the change is held for a person: no rows left, or more than
# `.lnk_sync_rows_max_lost` fewer.
.lnk_sync_rows_lost <- function(old_path, new_bytes) {
  tmp <- tempfile(fileext = ".csv")
  on.exit(unlink(tmp), add = TRUE)
  writeBin(new_bytes, tmp)
  old <- .lnk_sync_rows(old_path)
  new <- .lnk_sync_rows(tmp)
  list(old = old, new = new,
       held = new == 0L || old - new > .lnk_sync_rows_max_lost)
}

# Are these bytes UTF-8 text? A NUL or a byte from another encoding is not.
.lnk_sync_is_text <- function(bytes) {
  !any(bytes == as.raw(0L)) && validUTF8(rawToChar(bytes))
}

# Token specs of the bundle at `dir`, loaded by path (never by name, which
# would read the installed package). NULL specs with the error message when
# the bundle does not load. A warning while loading counts as not loading:
# read.csv() truncates a file at a stray quote with only a warning, and
# crate reads a value that no longer parses as NA with only a warning, so a
# copy that loads short would otherwise pass as clean.
.lnk_sync_specs <- function(dir) {
  warned <- character(0)
  out <- tryCatch(withCallingHandlers({
    cfg <- lnk_config(dir)
    specs <- .lnk_vocabulary_specs(cfg, lnk_load_overrides(cfg))
    list(specs = specs, error = NULL)
  }, warning = function(w) {
    warned <<- c(warned, conditionMessage(w))
    invokeRestart("muffleWarning")
  }), error = function(e) list(specs = NULL, error = conditionMessage(e)))
  if (length(warned) > 0L) {
    out$error <- paste(c(out$error, paste("warned:",
                                          paste(unique(warned),
                                                collapse = " | "))),
                       collapse = "; ")
  }
  out
}

# Write `files` (named list: bundle-relative path -> raw bytes) into a copy
# of the bundle at `dir` and compare token specs before and after. The
# bundle itself is never touched. Returns `before`, `after` (named spec
# vectors), `moved` (axes whose spec changed) and `error` (the copy failed
# to load, or NULL).
.lnk_sync_trial <- function(dir, files) {
  before <- .lnk_sync_specs(dir)
  if (!is.null(before$error)) {
    stop("bundle at ", dir, " does not load before the sync: ",
         before$error, call. = FALSE)
  }
  tmp <- tempfile("lnk_sync_trial_")
  dir.create(tmp)
  on.exit(unlink(tmp, recursive = TRUE), add = TRUE)
  if (!file.copy(dir, tmp, recursive = TRUE)) {
    stop("could not copy ", dir, " for the trial write", call. = FALSE)
  }
  trial <- file.path(tmp, basename(dir))
  for (rel in names(files)) {
    writeBin(files[[rel]], file.path(trial, rel))
  }
  after <- .lnk_sync_specs(trial)
  moved <- if (is.null(after$error)) {
    axes <- names(before$specs)
    axes[before$specs[axes] != after$specs[axes]]
  } else {
    character(0)
  }
  list(before = before$specs, after = after$specs, moved = moved,
       error = after$error)
}

# Overlay rows whose cell the copy already holds: upstream has adopted the
# change, so the row can be retired. Returns those overlay rows.
.lnk_sync_overlay_redundant <- function(base_path, overlay_path) {
  ovl <- utils::read.csv(overlay_path, colClasses = "character",
                         stringsAsFactors = FALSE,
                         na.strings = character(0))
  # A copy with no rows holds nothing, and read.csv() refuses an empty one.
  if (nrow(ovl) == 0L || .lnk_sync_rows(base_path) == 0L) {
    return(ovl[0L, , drop = FALSE])
  }
  base <- utils::read.csv(base_path, colClasses = "character",
                          stringsAsFactors = FALSE)
  key_col <- names(ovl)[[1]]
  rows <- match(ovl[[key_col]], base[[key_col]])
  same <- vapply(seq_len(nrow(ovl)), function(i) {
    col <- ovl$column[[i]]
    !is.na(rows[[i]]) && col %in% names(base) &&
      identical(base[[col]][[rows[[i]]]], ovl$value[[i]])
  }, logical(1))
  ovl[same, , drop = FALSE]
}

# The bundle's own exclusion keys (`observation_exclusions_link`, #436) that
# the copy of bcfishpass's observation_exclusions.csv now lists too: upstream
# has adopted them, so the link rows can be retired. Returns those keys.
.lnk_sync_exclusions_redundant <- function(base_path, own_path) {
  rd <- function(p) {
    utils::read.csv(p, colClasses = "character", stringsAsFactors = FALSE,
                    na.strings = character(0), fileEncoding = "UTF-8-BOM")
  }
  if (.lnk_sync_rows(base_path) == 0L) return(character(0))
  own <- rd(own_path)$observation_key
  intersect(own, rd(base_path)$observation_key)
}
