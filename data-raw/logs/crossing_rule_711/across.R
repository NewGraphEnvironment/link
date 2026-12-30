# across.R — the four builds of BULK and MORR against each other, the last trial
# and the current default_tuned (link#711).
#
#   across.csv      rows of one build with no equal row in the other, each way:
#                   segments, access, placements and PSCIS barriers between
#                   `default` and `default_tuned`, and between their scenarios.
#                   All 0: the two pairs share a network, and a rule set counts
#                   the same crossings under either
#   moved_since.csv crossings that changed at the 2026-12-19 trial or change now
#                   and not both, with the values each read; none when the
#                   inputs behind them did not move
#   main_stems.csv  rearing km by species on the two stream lines that carry the
#                   names Bulkley River and Morice River, each whole (the
#                   Morice's runs on through Morice Lake): km_711 in
#                   zz711_default_tuned, km_current in fresh_default_tuned's
#                   newest build, km_both in both, km_differ in one only
#
# Exits 1 when across.csv holds a difference, or either river has no rearing for
# chinook, coho or steelhead, the three whose upper flow limits #690 opened.
#
# From the repository root, after measure.R has written both pairs:
#   Rscript data-raw/logs/crossing_rule_711/across.R <out dir>
# where <out dir>/default/crossings.csv is measure.R's.

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 1L, dir.exists(a))
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L, user = "postgres",
                       password = "postgres", bigint = "numeric")
q <- function(...) DBI::dbGetQuery(conn, sprintf(...))
wr <- function(x, f) utils::write.csv(x, file.path(a, f), row.names = FALSE, na = "")
two <- "watershed_group_code IN ('BULK','MORR')"

one <- function(x, y, what, table, cols, where = two) {
  n <- q("WITH a AS (SELECT %1$s FROM %2$s.%4$s WHERE %5$s),
               b AS (SELECT %1$s FROM %3$s.%4$s WHERE %5$s)
          SELECT (SELECT count(*) FROM a) AS n_a, (SELECT count(*) FROM b) AS n_b,
                 (SELECT count(*) FROM (SELECT * FROM a EXCEPT ALL SELECT * FROM b) d) AS a_only,
                 (SELECT count(*) FROM (SELECT * FROM b EXCEPT ALL SELECT * FROM a) d) AS b_only",
         cols, x, y, table, where)
  cbind(a = x, b = y, what = what, n)
}
quoted <- function(s, t, but = character(0)) {
  k <- setdiff(q("SELECT column_name FROM information_schema.columns
                   WHERE table_schema = '%s' AND table_name = '%s'
                   ORDER BY ordinal_position", s, t)$column_name, but)
  sub('"geom"', "md5(ST_AsEWKB(geom)) AS geom",
      paste(sprintf('"%s"', k), collapse = ", "), fixed = TRUE)
}
res <- do.call(rbind, lapply(list(
  c("zz711_default", "zz711_default_tuned"),
  c("zz711_default_xing", "zz711_default_tuned_xing")), function(p) {
    rbind(
      one(p[1], p[2], "segments", "streams", quoted(p[1], "streams")),
      one(p[1], p[2], "access and marks", "streams_access",
          quoted(p[1], "streams_access")),
      one(p[1], p[2], "placements", "pscis", quoted(p[1], "pscis")),
      one(p[1], p[2], "PSCIS barriers", "barriers", quoted(p[1], "barriers"),
          paste(two, "AND barrier_source = 'PSCIS'")))
  }))
wr(res, "across.csv")
print(res, row.names = FALSE)

old <- utils::read.csv("data-raw/logs/crossing_rule_630/measure/crossings.csv")
new <- utils::read.csv(file.path(a, "default", "crossings.csv"))
pick <- function(x) x[x$watershed_group_code %in% c("BULK", "MORR"), ]
m <- merge(pick(old), pick(new), by = c("id_barrier", "watershed_group_code"),
           all = TRUE, suffixes = c("_trial", "_now"))
moved <- m[is.na(m$change_trial) | is.na(m$change_now) |
             !mapply(identical, m$change_trial, m$change_now), ]
wr(moved, "moved_since.csv")
cat(sprintf("\ncrossings that change: %d at the last trial, %d now, %d not in both\n",
            nrow(pick(old)), nrow(pick(new)), nrow(moved)))
print(moved, row.names = FALSE)

sp <- c("bt", "ch", "co", "ko", "rb", "sk", "st")
stem <- do.call(rbind, lapply(sp, function(x) q(
  "WITH l AS (SELECT DISTINCT blue_line_key, gnis_name FROM zz711_default_tuned.streams
               WHERE gnis_name IN ('Bulkley River', 'Morice River')
                 AND blue_line_key = watershed_key AND %2$s),
        r AS (SELECT s.b, l.gnis_name, s.downstream_route_measure AS d,
                     s.upstream_route_measure AS u, l.blue_line_key AS k
                FROM l JOIN (
              SELECT '711' AS b, s.* FROM zz711_default_tuned.streams s
                JOIN zz711_default_tuned.streams_habitat_%1$s h
               USING (id_segment, watershed_group_code) WHERE h.rearing
              UNION ALL
              SELECT 'current', s.* FROM fresh_default_tuned.streams s
                JOIN fresh_default_tuned.streams_habitat_%1$s h
               USING (id_segment, watershed_group_code) WHERE h.rearing) s
                  ON s.blue_line_key = l.blue_line_key AND s.%2$s)
   SELECT '%1$s' AS species, l.gnis_name,
          coalesce((SELECT sum(u - d) FROM r WHERE b = '711' AND r.gnis_name = l.gnis_name), 0) / 1000 AS km_711,
          coalesce((SELECT sum(u - d) FROM r WHERE b = 'current' AND r.gnis_name = l.gnis_name), 0) / 1000 AS km_current,
          coalesce((SELECT sum(least(x.u, y.u) - greatest(x.d, y.d)) FROM r x JOIN r y
                      ON x.b = '711' AND y.b = 'current' AND x.k = y.k AND x.u > y.d AND y.u > x.d
                   WHERE x.gnis_name = l.gnis_name), 0) / 1000 AS km_both
     FROM (SELECT DISTINCT gnis_name FROM l) l ORDER BY 2", x, two)))
stem$km_differ <- round(stem$km_711 + stem$km_current - 2 * stem$km_both, 3)
for (k in c("km_711", "km_current", "km_both")) stem[[k]] <- round(stem[[k]], 3)
wr(stem, "main_stems.csv")
print(stem, row.names = FALSE)
DBI::dbDisconnect(conn)
ok <- all(res$n_a > 0 & res$a_only == 0 & res$b_only == 0) &&
  setequal(stem$gnis_name, c("Bulkley River", "Morice River")) &&
  all(stem$km_711[stem$species %in% c("ch", "co", "st")] > 0)
cat(if (ok) "\nOK\n" else "\nFAIL\n")
if (!ok) quit(status = 1L)
