#!/usr/bin/env Rscript
# timing.R — seconds lnk_pipeline_load() alone takes for one group, from a
# link tree, into a scratch schema it drops. The config and overrides are
# loaded once, outside the clock.
#
# Usage: R_LIBS=<lib> Rscript timing.R <link worktree> <arm> <reps> <out csv>
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 4L, dir.exists(args[1]))
suppressPackageStartupMessages(pkgload::load_all(args[1], quiet = TRUE))
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg", host = "localhost",
                       port = 5432L, user = "postgres", password = "postgres")
cfg <- lnk_config("default")
loaded <- lnk_load_overrides(cfg)
s <- "zz609_timing"
res <- do.call(rbind, lapply(seq_len(as.integer(args[3])), function(i) {
  invisible(DBI::dbExecute(conn, paste("DROP SCHEMA IF EXISTS", s, "CASCADE")))
  invisible(DBI::dbExecute(conn, paste("CREATE SCHEMA", s)))
  t <- system.time(lnk_pipeline_load(conn, "BULK", cfg, loaded, s))[["elapsed"]]
  data.frame(arm = args[2], rep = i, seconds = round(t, 3),
             load1 = as.numeric(strsplit(system("sysctl -n vm.loadavg", intern = TRUE), " ")[[1]][2]))
}))
invisible(DBI::dbExecute(conn, paste("DROP SCHEMA", s, "CASCADE")))
DBI::dbDisconnect(conn)
utils::write.table(res, args[4], sep = ",", row.names = FALSE, append = file.exists(args[4]),
                   col.names = !file.exists(args[4]))
print(res, row.names = FALSE)
