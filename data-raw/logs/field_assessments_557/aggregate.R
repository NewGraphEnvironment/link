#!/usr/bin/env Rscript
# aggregate.R — per-crossing totals for link#557's BULK stand-in proof.
#
# Runs lnk_aggregate() on the branch build (zz552_default_branch) and the
# stand-in build (zz552_default_standin) of BULK for the stand-in's crossing
# (modelled crossing 1800041, persisted as barrier 1001800041) and the PSCIS
# barrier below it on the same line (57793), with each build's persisted
# human-made barriers as the barrier set, and writes both totals beside each
# other so the move in the below-barrier totals can be read. Beside <out> it
# writes trace_BULK.csv (the segments above the crossing and the human-made
# barriers below it, in the branch build) and shared_modelled_ids.csv (modelled
# crossings the branch build's PSCIS matching gives two PSCIS crossings).
#
# Usage: Rscript data-raw/logs/field_assessments_557/aggregate.R <out csv>
out <- commandArgs(trailingOnly = TRUE)[[1]]
dir <- dirname(out)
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
tr <- DBI::dbGetQuery(conn,
  "SELECT 'segments above' AS what, NULL::bigint AS blue_line_key,
          NULL::text AS id_barrier,
          NULL::text AS barrier_source, NULL::text AS passability,
          NULL::numeric AS drm, count(*)::int AS n
     FROM zz552_default_branch.streams s, zz552_default_branch.barriers x
    WHERE x.id_barrier = '1001800041' AND x.watershed_group_code = 'BULK'
      AND s.watershed_group_code = 'BULK'
      AND whse_basemapping.fwa_upstream(x.blue_line_key,
            x.downstream_route_measure, x.wscode_ltree, x.localcode_ltree,
            s.blue_line_key, s.downstream_route_measure, s.wscode_ltree,
            s.localcode_ltree)
   UNION ALL
   SELECT 'human-made barrier below', b.blue_line_key, b.id_barrier,
          b.barrier_source,
          b.passability, round(b.downstream_route_measure::numeric, 1), 1
     FROM zz552_default_branch.barriers b, zz552_default_branch.barriers x
    WHERE x.id_barrier = '1001800041' AND x.watershed_group_code = 'BULK'
      AND b.watershed_group_code = 'BULK' AND b.id_barrier <> x.id_barrier
      AND b.barrier_source IN ('MODELLED_CROSSINGS', 'PSCIS', 'CABD')
      AND whse_basemapping.fwa_downstream(x.blue_line_key,
            x.downstream_route_measure, x.wscode_ltree, x.localcode_ltree,
            b.blue_line_key, b.downstream_route_measure, b.wscode_ltree,
            b.localcode_ltree)")
write.csv(tr, file.path(dir, "trace_BULK.csv"), row.names = FALSE)
sh <- DBI::dbGetQuery(conn,
  "SELECT p.watershed_group_code, p.modelled_crossing_id,
          p.stream_crossing_id, p.match_source
     FROM zz552_default_branch.pscis p
     JOIN (SELECT watershed_group_code, modelled_crossing_id
             FROM zz552_default_branch.pscis
            WHERE modelled_crossing_id IS NOT NULL
            GROUP BY 1, 2 HAVING count(*) > 1) d
    USING (watershed_group_code, modelled_crossing_id)
    ORDER BY 1, 2, 3")
write.csv(sh, file.path(dir, "shared_modelled_ids.csv"), row.names = FALSE)
on_exit()
