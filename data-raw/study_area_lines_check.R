#!/usr/bin/env Rscript
# study_area_lines_check.R — before a study-area run spends anything, name the
# groups it leaves out that its recompute's downstream check will read.
#
# From 0.93.0 a gradient barrier is persisted only by the group owning its
# segment (link#386), so the recompute's post-condition refuses a group when
# a modelled group touching a line on its downstream paths (the line rule)
# holds no barrier rows in the persist schema. A run that lists only some
# groups into a schema that does not hold those groups fails every such
# recompute after the spend (link#527). This asks the same question of the
# run's whole list first (link#531), through `.lnk_wsg_run_unread()`.
#
# Usage: LNK_SCHEMA=<schema> [LNK_LOAD=loadall] \
#          Rscript study_area_lines_check.R <WSG1,WSG2,...> <config>
#
# Exit 0: nothing missing. Exit 3: groups missing, named on stdout (the
# driver refuses unless LNK_GUARD_DOWNSTREAM_NOTE gives a reason). Any other
# exit: the check itself failed.

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2L || !nzchar(args[1]) || !nzchar(args[2])) {
  message("usage: LNK_SCHEMA=<schema> Rscript study_area_lines_check.R <WSG1,WSG2,...> <config>")
  quit(status = 2)
}
wsgs   <- toupper(strsplit(args[1], ",")[[1]])
wsgs   <- wsgs[nzchar(wsgs)]
config <- args[2]
schema <- Sys.getenv("LNK_SCHEMA")
if (!nzchar(schema)) {
  message("study_area_lines_check.R: LNK_SCHEMA is required (the run's persist schema).")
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
conn <- DBI::dbConnect(RPostgres::Postgres(), host = "localhost", port = 5432,
                       dbname = "fwapg", user = "postgres", password = "postgres")

cfg <- lnk_config(config)
cfg$pipeline$schema <- schema
loaded <- lnk_load_overrides(cfg)

t0 <- proc.time()[["elapsed"]]
res <- link:::.lnk_wsg_run_unread(conn, cfg, loaded, wsgs)
DBI::dbDisconnect(conn)
secs <- proc.time()[["elapsed"]] - t0

u <- res$unread
if (nrow(u) == 0L && length(res$fwa_absent) == 0L) {
  cat(sprintf("  line rule: every group the %d run group(s) read is in the run or held in %s (%.1f s)\n",
              length(wsgs), schema, secs))
  quit(status = 0)
}
missing <- sort(unique(unlist(strsplit(u$groups, ","), use.names = FALSE)))
if (length(missing)) {
  cat(sprintf(paste0("  line rule: %d group(s) the run leaves out and %s does not hold are read by ",
                     "%d run group(s)' downstream checks (%.1f s):\n"),
              length(missing), schema, nrow(u), secs))
  cat(sprintf("    missing: %s\n", paste(missing, collapse = ",")))
  cat(sprintf("    %s reads %s\n", u$wsg, u$groups), sep = "")
}
if (length(res$fwa_absent)) {
  cat(sprintf("  modelled group(s) with no FWA streams in this database, which every recompute's check names: %s\n",
              paste(res$fwa_absent, collapse = ",")))
}
quit(status = 3)
