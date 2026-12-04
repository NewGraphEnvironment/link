#!/usr/bin/env Rscript
# aggregate.R — one arm of #564's per-crossing comparison.
#
# Runs lnk_aggregate() from the current directory's link (load_all) on each
# before build's points (zz564_in.<config>_<wsg>_pts: the build's crossings
# and synthetic points at FWA overlap starts, copied by run.sh) against that
# build's persist schema (fresh_pin564_before or fresh_pin564_bcfp_before),
# with the build's human-made barriers (zz564_in.<config>_<wsg>_barriers), and
# writes zz564_out.<arm>_<config>_<wsg>. compare.R reads the tables. Every arm
# reads the same build, so only the code and fresh differ between arms:
#   A = 5c714fef (link's own segment restriction) on fresh 0.57.0;
#   B = this branch (fresh places the point) on fresh 0.58.0;
#   C = 5c714fef with the restriction removed, on fresh 0.57.0.
# Appends each call's seconds to <dir>/timing.csv.
#
# Usage (from the arm's link worktree, with R_LIBS on the arm's fresh):
#   Rscript <this branch>/data-raw/logs/fresh_pin_564/aggregate.R <A|B|C> <dir>
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L, args[1] %in% c("A", "B", "C"), dir.exists(args[2]))
arm <- args[1]
dir <- args[2]
pkgload::load_all(quiet = TRUE)
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
cases <- data.frame(config = c("default", "default", "default", "bcfishpass"),
                    wsg = c("ADMS", "BBAR", "BULK", "ADMS"))
DBI::dbExecute(conn, "CREATE SCHEMA IF NOT EXISTS zz564_out")
tm <- NULL
for (i in seq_len(nrow(cases))) {
  cfg <- cases$config[i]
  w <- tolower(cases$wsg[i])
  schema <- if (cfg == "default") "fresh_pin564_before" else "fresh_pin564_bcfp_before"
  t0 <- Sys.time()
  lnk_aggregate(conn,
    crossings = sprintf("zz564_in.%s_%s_pts", cfg, w), schema = schema,
    to = sprintf("zz564_out.%s_%s_%s", tolower(arm), cfg, w), config = cfg,
    col_id = "pt_id",
    barriers = sprintf("zz564_in.%s_%s_barriers", cfg, w),
    barriers_col_id = "barriers_anthropogenic_id", verbose = FALSE)
  tm <- rbind(tm, data.frame(
    arm = arm, config = cfg, wsg = cases$wsg[i],
    fresh = as.character(utils::packageVersion("fresh")),
    link_head = system("git rev-parse --short HEAD", intern = TRUE),
    link_dirty = length(system("git status --porcelain --untracked-files=no -- R",
                               intern = TRUE)) > 0L,
    seconds = round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1)))
  message(sprintf("[aggregate] arm %s %s %s: %.1f s", arm, cfg, cases$wsg[i],
                  tm$seconds[nrow(tm)]))
}
DBI::dbDisconnect(conn)
f <- file.path(dir, "timing.csv")
utils::write.table(tm, f, sep = ",", row.names = FALSE,
                   col.names = !file.exists(f), append = file.exists(f))
