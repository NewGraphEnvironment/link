# Which groups the pre-run gate's new input picks (link#644, Phase 3): runs
# data-raw/pretest/lake_vertices.sql, then pretest_pick(per_input = 2) over
# the history the gate reads for `default` (fresh_default.log on this host).
# Writes gate_pick.csv (the top 25 values, with the pick marked).
#
#   Rscript data-raw/logs/kokanee_connect_636/gate_pick.R
here <- "data-raw/logs/kokanee_connect_636"
source(file.path(here, "stamp.R"))
source("data-raw/pretest.R")
conn <- kc_conn()
t0 <- Sys.time()
v <- DBI::dbGetQuery(conn, paste(readLines("data-raw/pretest/lake_vertices.sql"),
                                 collapse = "\n"))
sec <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
names(v) <- c("wsg", "value")
h <- DBI::dbGetQuery(conn, pretest_history_sql("fresh_default", "default"))
picks <- pretest_pick(list(lake_vertices = v), h, per_input = 2L)
cat(sprintf("query %.1f s; %d groups valued, %d with history\n", sec, nrow(v),
            sum(v$wsg %in% h$wsg)))
print(picks, row.names = FALSE)
top <- utils::head(v[order(-v$value, v$wsg), ], 25)
top$picked <- top$wsg %in% picks$wsg
top$has_history <- top$wsg %in% h$wsg
utils::write.csv(top, file.path(here, "gate_pick.csv"), row.names = FALSE)
DBI::dbDisconnect(conn)
