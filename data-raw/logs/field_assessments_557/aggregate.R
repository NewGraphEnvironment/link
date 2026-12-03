#!/usr/bin/env Rscript
# aggregate.R — per-crossing totals for link#557's BULK stand-in proof.
#
# Runs lnk_aggregate() on the branch build (zz552_default_branch) and the
# stand-in build (zz552_default_standin) of BULK for the stand-in's crossing
# (modelled crossing 1800041, persisted as barrier 1001800041) and the PSCIS
# barrier below it on the same line (57793), with each build's persisted
# human-made barriers as the barrier set, and writes both totals beside each
# other so the move in the below-barrier totals can be read.
#
# Usage: Rscript data-raw/logs/field_assessments_557/aggregate.R <out csv>
out <- commandArgs(trailingOnly = TRUE)[[1]]
pkgload::load_all(quiet = TRUE)
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
on_exit <- function() DBI::dbDisconnect(conn)
ids <- c("1001800041", "57793")
res <- list()
for (side in c("branch", "standin")) {
  s <- paste0("zz552_default_", side)
  DBI::dbExecute(conn, "CREATE SCHEMA IF NOT EXISTS zz552_marks")
  DBI::dbExecute(conn, sprintf(
    "DROP TABLE IF EXISTS zz552_marks.agg_x_%1$s, zz552_marks.agg_b_%1$s", side))
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE zz552_marks.agg_x_%s AS
       SELECT id_barrier AS crossing_id, blue_line_key, downstream_route_measure
         FROM %s.barriers
        WHERE watershed_group_code = 'BULK'
          AND id_barrier IN (%s)",
    side, s, paste0("'", ids, "'", collapse = ", ")))
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE zz552_marks.agg_b_%s AS
       SELECT id_barrier AS barrier_id, blue_line_key, downstream_route_measure
         FROM %s.barriers
        WHERE watershed_group_code = 'BULK'
          AND barrier_source IN ('MODELLED_CROSSINGS', 'PSCIS', 'CABD')",
    side, s))
  lnk_aggregate(conn,
    crossings = sprintf("zz552_marks.agg_x_%s", side), schema = s,
    to = sprintf("zz552_marks.agg_%s", side), config = "default",
    col_id = "crossing_id",
    barriers = sprintf("zz552_marks.agg_b_%s", side),
    barriers_col_id = "barrier_id")
  d <- DBI::dbGetQuery(conn, sprintf(
    "SELECT * FROM zz552_marks.agg_%s ORDER BY 1, species_code", side))
  d$side <- side
  res[[side]] <- d
}
res <- do.call(rbind, res)
num <- vapply(res, is.numeric, logical(1))
res[num] <- lapply(res[num], function(x) round(as.numeric(x), 3))
w <- merge(res[res$side == "branch", ], res[res$side == "standin", ],
           by = c("crossing_id", "config", "species_code"),
           suffixes = c("_branch", "_standin"))
w$side_branch <- NULL; w$side_standin <- NULL
write.csv(w, out, row.names = FALSE)
km <- grep("_km_branch$", names(w), value = TRUE)
moved <- vapply(km, function(k)
  sum(w[[k]] != w[[sub("_branch$", "_standin", k)]]), integer(1))
print(moved[moved > 0])
on_exit()
