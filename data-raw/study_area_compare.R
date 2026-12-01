#!/usr/bin/env Rscript
# study_area_compare.R — tunnel-free per-WSG mapping_code parity for a set of
# WSGs against the LOCAL bcfp snapshot (fresh.streams_vw_bcfp, loaded by
# snapshot_bcfp.sh --with-bcfp-views). Writes a long CSV
# (wsg, species, total_segs, match_pct, n_diffs, top_pattern,
# top_pattern_count). Run on the dispatcher AFTER consolidate. No tunnel,
# no PG_PASS_SHARE, no :63333 — a single local connection per WSG.
#
# Usage: [LNK_LOAD=loadall] Rscript study_area_compare.R <out.csv> <WSG1,WSG2,...> <config>

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2L) {
  stop("usage: study_area_compare.R <out.csv> <wsgs-csv> <config>", call. = FALSE)
}
out_csv <- args[1]
wsgs    <- toupper(strsplit(args[2], ",")[[1]])
wsgs    <- wsgs[nzchar(wsgs)]
config  <- if (length(args) >= 3L && nzchar(args[3])) args[3] else ""
if (!nzchar(config)) {
  message("study_area_compare.R: config is required. Name a bundle from inst/extdata/configs/ ",
          "(bcfishpass and default both resolve to schema 'fresh'; any bundle ",
          "but bcfishpass needs an explicit LNK_SCHEMA).")
  quit(status = 2)
}

if (identical(Sys.getenv("LNK_LOAD"), "loadall")) {
  suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
} else {
  suppressPackageStartupMessages(library(link))
}
suppressPackageStartupMessages({
  library(DBI); library(RPostgres)
})
source("data-raw/wsg_compare.R")

cfg <- lnk_config(config)
# LNK_SCHEMA env var (set by study_area_run.sh --schema=) overrides the
# config's YAML default persist schema. Compare must read from the schema
# the run/recompute wrote to.
.lnk_schema_env <- Sys.getenv("LNK_SCHEMA")
if (nzchar(.lnk_schema_env)) cfg$pipeline$schema <- .lnk_schema_env

# A group where only species the bundle pauses are present (#432) is built
# with no habitat and no mapping code, so there is nothing to compare.
loaded  <- lnk_load_overrides(cfg)
skipped <- wsgs[vapply(wsgs, function(w) {
  length(lnk_pipeline_species(cfg, loaded, w)) == 0L
}, logical(1))]
if (length(skipped) > 0L) {
  message(sprintf("[study_area_compare] NOTE: %d group(s) with no modelled species skipped: %s",
                  length(skipped), paste(skipped, collapse = ",")))
}
wsgs <- setdiff(wsgs, skipped)
if (length(wsgs) == 0L) {
  cat("[study_area_compare] no group with a modelled species; nothing compared\n")
  quit(status = 0)
}

# A group whose modelled species the reference does not model (rainbow trout
# or grayling alone under `default`) has no column pair to compare, so it is
# skipped and named, as a paused-only group is (link#527). Any other error is
# reported as before.
rows <- list()
no_ref <- character(0)
for (w in wsgs) {
  r <- tryCatch(
    wsg_compare_mapping_code(wsg = w, config = cfg),
    lnk_compare_no_shared_species = function(e) {
      no_ref[[w]] <<- sprintf("%s (%s)", w, paste(e$link_species, collapse = ","))
      NULL
    },
    error = function(e) {
      message(sprintf("[study_area_compare] %s ERROR: %s", w, conditionMessage(e)))
      NULL
    })
  if (!is.null(r)) rows[[w]] <- r
}
if (length(no_ref) > 0L) {
  message(sprintf("[study_area_compare] NOTE: %d group(s) with no species the reference models skipped: %s",
                  length(no_ref), paste(no_ref, collapse = ", ")))
}
if (length(rows) == 0L) {
  if (length(no_ref) == length(wsgs)) {
    cat("[study_area_compare] no group with a species the reference models; nothing compared\n")
    quit(status = 0)
  }
  stop("no WSG produced a compare result", call. = FALSE)
}
res <- do.call(rbind, rows)
write.csv(res, out_csv, row.names = FALSE)
cat(sprintf("[study_area_compare] %d rows across %d/%d WSGs -> %s\n",
            nrow(res), length(rows), length(wsgs), out_csv))
print(res)
