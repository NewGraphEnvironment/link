#!/usr/bin/env Rscript
# study_area_lines_check.R — before a study-area run spends anything, name the
# groups it leaves out that its recompute's downstream check will read.
#
# From 0.93.0 a gradient barrier is persisted only by the group owning its
# segment (link#386), so the recompute's post-condition refuses a group when
# a modelled group touching a line on its downstream paths (the line rule)
# holds no barrier rows in the persist schema (and, as before, when a
# blocking dam downstream is not persisted, or a downstream group has no FWA
# streams in this database). A run that lists only some
# groups into a schema that does not hold those groups fails every such
# recompute after the spend (link#527). This runs the post-condition's own
# check, in warn mode, on each run group against the schema as it stands, and
# keeps what the run cannot supply itself (link#531, `.lnk_wsg_run_unread()`).
#
# A closure run's added groups (link#546, the third argument) are in the run,
# so the other groups' checks may read them, and are not checked here: each
# one's recompute takes a narrow check (.lnk_wsg_check_added()).
#
# Usage: LNK_SCHEMA=<schema> [LNK_LOAD=loadall] \
#          Rscript study_area_lines_check.R <WSG1,WSG2,...> <config> [<ADDED1,ADDED2,...>]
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
added  <- if (length(args) >= 3L) toupper(strsplit(args[3], ",")[[1]]) else character(0)
added  <- added[nzchar(added)]
if (length(setdiff(added, wsgs))) {
  message("study_area_lines_check.R: added groups not in the run: ",
          paste(setdiff(added, wsgs), collapse = ","))
  quit(status = 2)
}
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
# getFromNamespace, not link:::, so a load_all run calls the source tree's.
run_unread <- utils::getFromNamespace(".lnk_wsg_run_unread", "link")
res <- suppressMessages(run_unread(conn, cfg, loaded, wsgs, added = added))
DBI::dbDisconnect(conn)
secs <- proc.time()[["elapsed"]] - t0
n_checked <- length(setdiff(wsgs, added))
if (length(added)) {
  cat(sprintf("  added by the line rule (link#546), not checked here, recomputed under a narrow check: %s\n",
              paste(added, collapse = ",")))
}

if (nrow(res) == 0L) {
  cat(sprintf(paste0("  post-condition: every group the %d checked run group(s)' ",
                     "recompute checks read is in the run or held in %s (%.1f s)\n"),
              n_checked, schema, secs))
  quit(status = 0)
}
cat(sprintf("  post-condition: %d run group(s)' recompute check would refuse against %s (%.1f s):\n",
            nrow(res), schema, secs))
named <- function(col) sort(unique(unlist(strsplit(res[[col]], ","), use.names = FALSE)))
for (col in c("unheld", "dams", "unloaded")) {
  g <- named(col)
  if (length(g) == 0L) next
  what <- switch(col,
    unheld = "line-rule groups the run leaves out holding no barrier rows (or no FWA streams) here",
    dams = "groups the run leaves out holding a blocking dam not persisted as a barrier",
    unloaded = "downstream groups with no FWA streams in this database")
  cat(sprintf("    %s: %s\n", what, paste(g, collapse = ",")))
}
for (i in seq_len(nrow(res))) {
  parts <- c(if (nzchar(res$unheld[i])) paste("reads", res$unheld[i]),
             if (nzchar(res$dams[i])) paste("dams in", res$dams[i]),
             if (nzchar(res$unloaded[i])) paste("unloaded", res$unloaded[i]))
  cat(sprintf("    %s: %s\n", res$wsg[i], paste(parts, collapse = "; ")))
}
quit(status = 3)
