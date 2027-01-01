#!/usr/bin/env Rscript
# data-raw/thresholds_knowledge_fill.R
#
# Write default_tuned's parameters_habitat_thresholds.csv from knowledge's
# published thresholds table (data/thresholds.csv), on top of default's file
# (link#346, link#480).
#
# knowledge tunes the flow, size, gradient and near-river numbers against fish
# observations and publishes one row per rule component, with its status. This
# script copies each `fitted` component into the column the row names
# (`link_parameter`) and leaves every other cell at default's value: an
# `underpowered`, `no_response`, `no_stream_rule` or `not_modelled` row fills
# nothing (link#480, decision 4). Within a fitted rule:
#
# - `size` and `gradient` rows set their column to `value`;
# - an `exception_q` row with a value sets `<stage>_river_measure` to the
#   row's `river_measure` (`discharge`), `<stage>_river_discharge_min` to the
#   value, and clears `<stage>_river_channel_width_min` (the published pair is
#   measured by discharge; a blank measure is fresh's `model`, which reads the
#   width too); an `exception_d` row sets `<stage>_river_distance_max`;
# - an exception with no value means the published rule has no near-river pair
#   (its `rule` ends `|none`), so the stage's five `<stage>_river_*` cells are
#   cleared.
#
# keep_cells lists cells whose published value the owner chose not to take, each with
# its reason; they keep default's value. open_cells lists maxima the owner opened
# because no fish record set them, each with its reason; they read 9999, the
# table's open value (link#690).
#
# --underpowered=<SPECIES>_<stage> fills one `underpowered` key as well, as if it
# were fitted, and opens its stage's discharge maximum, since the published rule
# has none (link#700); one the base already has open is left as it is. It is for
# a bundle that only shows the rule beside `default`, the habitat review map's
# default_tuned_review; default_tuned adopts no underpowered rule, so its file is
# refused as the output.
#
# The table is read at a pinned tag, and its md5 must match the one pinned here:
# a moved tag refuses rather than writing other numbers under the same name.
#
# Usage:
#   Rscript data-raw/thresholds_knowledge_fill.R
#   Rscript data-raw/thresholds_knowledge_fill.R --underpowered=WCT_rear \
#     --out=inst/extdata/configs/default_tuned_review/parameters_habitat_thresholds.csv
#   Rscript data-raw/thresholds_knowledge_fill.R --table=<path or URL> \
#     --base=<default csv> --out=<csv> [--md5=<md5>|--md5=none]

table_tag <- "v0.7.0"
table_url <- sprintf(
  "https://raw.githubusercontent.com/NewGraphEnvironment/knowledge/%s/data/thresholds.csv",
  table_tag)
table_md5 <- "fe144782de25d74d76864992b12c643d"

# Cells kept at default's value, as "<species>:<link_parameter>" = reason.
keep_cells <- c(
  "BT:spawn_gradient_max" = paste(
    "the 0.25 pick is to be refit in knowledge; default's 0.0549 kept",
    "(owner, link#480 plan gate, 2026-12-04)")
)

# Discharge maxima opened, as "<species>:<column>" = reason. default's limits
# came with its table; the published rules carry no maximum. WCT:rear_mad_max is
# not here because default's own is open (link#717): if default's limit comes
# back, so does default_tuned's.
open_value <- 9999
open_cells <- c(
  "CH:rear_mad_max" = paste(
    "default's 100 m3/s was set by no fish record, and chinook juveniles were",
    "caught on larger rivers (owner, link#690, 2026-12-28)"),
  "CO:rear_mad_max" =
    "default's 40 m3/s was set by no fish record (owner, link#690, 2026-12-28)",
  "ST:rear_mad_max" =
    "default's 60 m3/s was set by no fish record (owner, link#690, 2026-12-28)"
)

status_known <- c("fitted", "underpowered", "no_response", "no_stream_rule",
                  "not_modelled")
component_known <- c("size", "gradient", "exception_q", "exception_d")

args <- commandArgs(trailingOnly = TRUE)
arg <- function(name, default) {
  hit <- grep(paste0("^--", name, "="), args, value = TRUE)
  if (length(hit) == 0L) return(default)
  sub(paste0("^--", name, "="), "", hit[length(hit)])
}
unknown <- args[!grepl("^--(table|base|out|md5|underpowered)=", args)]
if (length(unknown) > 0L) {
  stop("unknown argument(s): ", paste(unknown, collapse = " "), call. = FALSE)
}

table_src <- arg("table", table_url)
base_csv <- arg("base", "inst/extdata/configs/default/parameters_habitat_thresholds.csv")
tuned_csv <- "inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv"
out_csv <- arg("out", tuned_csv)
under <- arg("underpowered", NULL)
if (!is.null(under) && basename(dirname(normalizePath(out_csv, mustWork = FALSE))) == "default_tuned") {
  stop("default_tuned adopts no underpowered rule; give --out= another bundle's file with ",
       "--underpowered", call. = FALSE)
}
md5_want <- arg("md5", if (identical(table_src, table_url)) table_md5 else "none")

# The table, read from a local copy so its md5 is the bytes parsed.
local_table <- if (grepl("^https?://", table_src)) {
  f <- tempfile(fileext = ".csv")
  ok <- tryCatch(utils::download.file(table_src, f, quiet = TRUE, mode = "wb"),
                 error = function(e) 1L)
  if (!identical(ok, 0L) || !file.exists(f) || file.size(f) == 0) {
    stop("could not download ", table_src, call. = FALSE)
  }
  f
} else {
  if (!file.exists(table_src)) stop("no such table: ", table_src, call. = FALSE)
  table_src
}
md5_got <- unname(tools::md5sum(local_table))
if (!identical(md5_want, "none") && !identical(md5_got, md5_want)) {
  stop("table md5 ", md5_got, " is not the pinned ", md5_want,
       " (", table_src, "); the tag moved or the file is not the published one",
       call. = FALSE)
}

tbl <- utils::read.csv(local_table, colClasses = "character", na.strings = character(),
                       check.names = FALSE)
need <- c("species_code", "stage", "status", "component", "link_parameter",
          "river_measure", "value", "config")
miss <- setdiff(need, names(tbl))
if (length(miss) > 0L) {
  stop("table lacks column(s): ", paste(miss, collapse = ", "), call. = FALSE)
}

base <- utils::read.csv(base_csv, check.names = FALSE, stringsAsFactors = FALSE)

# write(read(base)) must reproduce base's bytes, so the only differences in the
# output are the filled cells.
write_thresholds <- function(x, path) {
  utils::write.csv(x, path, row.names = FALSE, na = "NA", quote = TRUE)
}
round_trip <- tempfile(fileext = ".csv")
write_thresholds(base, round_trip)
if (!identical(unname(tools::md5sum(round_trip)), unname(tools::md5sum(base_csv)))) {
  stop(base_csv, " does not survive a read and write unchanged; refusing to fill it",
       call. = FALSE)
}

bad_status <- setdiff(unique(tbl$status), status_known)
if (length(bad_status) > 0L) {
  stop("unknown status: ", paste(bad_status, collapse = ", "), call. = FALSE)
}
bad_config <- setdiff(unique(tbl$config[nzchar(tbl$config)]), "default")
if (length(bad_config) > 0L) {
  stop("rows given for config ", paste(bad_config, collapse = ", "),
       "; only `default`'s parameter names are read here", call. = FALSE)
}

fill <- tbl[tbl$status == "fitted", , drop = FALSE]
if (!is.null(under)) {
  key <- paste0(tbl$species_code, "_", tbl$stage) == under
  if (!any(key) || !all(tbl$status[key] == "underpowered")) {
    stop("--underpowered names `", under, "`, which is not an underpowered key of the table",
         call. = FALSE)
  }
  fill <- rbind(fill, tbl[key, , drop = FALSE])
  under_col <- paste0(tbl$stage[key][1], "_mad_max")
  opened <- paste0(tbl$species_code[key][1], ":", under_col)
  # Open in the base already (WCT rearing's, link#717): nothing to open. A blank
  # one, which fresh also reads as open, still refuses below, so that an open
  # limit is always written 9999.
  under_max <- base[[under_col]][base$species_code == tbl$species_code[key][1]]
  under_open <- length(under_max) == 1L && !is.na(under_max) && under_max >= open_value
  if (!under_open) {
    open_cells[[opened]] <- paste(
      "the published rule has no upper discharge limit; drawn for review, not adopted",
      "(link#700, 2026-12-28)")
  }
}
if (any(!nzchar(fill$config))) {
  stop("a row to fill names no config", call. = FALSE)
}
bad_comp <- setdiff(unique(fill$component), component_known)
if (length(bad_comp) > 0L) {
  stop("unknown component: ", paste(bad_comp, collapse = ", "), call. = FALSE)
}
bad_param <- setdiff(fill$link_parameter, names(base))
if (length(bad_param) > 0L) {
  stop("link_parameter not a column of ", base_csv, ": ",
       paste(unique(bad_param), collapse = ", "), call. = FALSE)
}
bad_stage <- setdiff(unique(fill$stage), c("spawn", "rear"))
if (length(bad_stage) > 0L) {
  stop("unknown stage: ", paste(bad_stage, collapse = ", "), call. = FALSE)
}
bad_sp <- setdiff(unique(fill$species_code), base$species_code)
if (length(bad_sp) > 0L) {
  stop("species not in ", base_csv, ": ", paste(bad_sp, collapse = ", "), call. = FALSE)
}
pfx_ok <- startsWith(fill$link_parameter, paste0(fill$stage, "_"))
if (!all(pfx_ok)) {
  stop("link_parameter of another stage: ",
       paste(fill$link_parameter[!pfx_ok], collapse = ", "), call. = FALSE)
}

out <- base
set_cell <- function(sp, col, val) {
  i <- which(out$species_code == sp)
  if (is.character(val) && !is.character(out[[col]])) {
    out[[col]] <<- as.character(out[[col]])
  }
  out[[col]][i] <<- val
}
log_rows <- if (!is.null(under) && under_open) {
  sprintf("%s already open in %s", opened, base_csv)
} else {
  character()
}
kept <- character()

for (sp in unique(fill$species_code)) {
  for (st in unique(fill$stage[fill$species_code == sp])) {
    rule <- fill[fill$species_code == sp & fill$stage == st, , drop = FALSE]
    river <- paste0(st, c("_river_measure", "_river_discharge_min",
                          "_river_channel_width_min", "_river_stream_order_min",
                          "_river_distance_max"))
    exc <- rule[rule$component %in% c("exception_q", "exception_d"), , drop = FALSE]
    if (nrow(exc) > 0L && all(!nzchar(exc$value))) {
      for (col in river) set_cell(sp, col, NA)
      log_rows <- c(log_rows, sprintf("%s %s: no near-river pair (cleared)", sp, st))
    } else if (nrow(exc) > 0L) {
      if (!all(c("exception_q", "exception_d") %in% exc$component) ||
          any(!nzchar(exc$value))) {
        stop(sp, " ", st, ": a near-river pair needs both a discharge and a distance",
             call. = FALSE)
      }
      measure <- unique(exc$river_measure)
      if (!identical(measure, "discharge")) {
        stop(sp, " ", st, ": near-river measure ", paste(measure, collapse = "/"),
             " is not `discharge`", call. = FALSE)
      }
      set_cell(sp, river[1], "discharge")
      set_cell(sp, river[3], NA)
    }
    for (k in seq_len(nrow(rule))) {
      r <- rule[k, ]
      if (r$component %in% c("exception_q", "exception_d") && !nzchar(r$value)) next
      key <- paste0(sp, ":", r$link_parameter)
      if (key %in% names(keep_cells)) {
        kept <- c(kept, key)
        log_rows <- c(log_rows, sprintf("%s kept at %s: %s", key,
                                        format(out[[r$link_parameter]][out$species_code == sp]),
                                        keep_cells[[key]]))
        next
      }
      v <- suppressWarnings(as.numeric(r$value))
      if (is.na(v)) {
        stop(key, ": value `", r$value, "` is not a number", call. = FALSE)
      }
      set_cell(sp, r$link_parameter, v)
      log_rows <- c(log_rows, sprintf("%s = %s", key, r$value))
    }
  }
}

# A keep_cells entry the table no longer fits is stale: refuse rather than carry it.
stale <- setdiff(names(keep_cells), kept)
if (length(stale) > 0L) {
  stop("keep_cells names cells no fitted row fills: ", paste(stale, collapse = ", "),
       call. = FALSE)
}

# An open_cells entry that a fitted row fills, or that default already leaves
# open, is stale: refuse rather than overwrite a published value or say nothing.
filled <- intersect(names(open_cells), paste0(fill$species_code, ":", fill$link_parameter))
if (length(filled) > 0L) {
  stop("open_cells names cells a fitted row fills: ", paste(filled, collapse = ", "),
       call. = FALSE)
}
open_sp <- sub(":.*$", "", names(open_cells))
open_col <- sub("^[^:]*:", "", names(open_cells))
absent <- !(open_sp %in% base$species_code & open_col %in% names(base))
if (any(absent)) {
  stop("open_cells names cells not in ", base_csv, ": ",
       paste(names(open_cells)[absent], collapse = ", "), call. = FALSE)
}
limit <- mapply(function(sp, col) as.numeric(base[[col]][base$species_code == sp]),
                open_sp, open_col)
already <- is.na(limit) | limit >= open_value
if (any(already)) {
  stop("open_cells names cells already open in ", base_csv, ": ",
       paste(names(open_cells)[already], collapse = ", "), call. = FALSE)
}
for (i in seq_along(open_cells)) {
  set_cell(open_sp[i], open_col[i], open_value)
  log_rows <- c(log_rows, sprintf("%s opened (%s, was %s): %s", names(open_cells)[i],
                                  format(open_value), format(limit[[i]]), open_cells[[i]]))
}

write_thresholds(out, out_csv)
cat(sprintf("[thresholds_knowledge_fill] %s (md5 %s) onto %s -> %s\n",
            table_src, md5_got, base_csv, out_csv))
cat(paste0("  ", log_rows, "\n"), sep = "")
