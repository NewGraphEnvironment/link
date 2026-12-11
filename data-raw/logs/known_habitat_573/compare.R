#!/usr/bin/env Rscript
# compare.R — two persisted builds of the same groups, table by table, keyed on
# each segment's line and start measure (never id_segment), stamps left out
# (they live only in log tables, which are not compared).
# Usage: Rscript compare.R <schema_a> <schema_b> <G1,G2,...> <out.csv>
# One row per group and table: rows in each, rows only in a, only in b, and
# rows on both sides whose values differ.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 4L)
a <- args[1]; b <- args[2]; groups <- toupper(strsplit(args[3], ",")[[1]]); out <- args[4]
suppressPackageStartupMessages(library(DBI))
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg", host = "localhost",
                       port = 5432L, user = "postgres", password = "postgres")
tabs <- function(s) DBI::dbGetQuery(conn, sprintf(
  "SELECT table_name FROM information_schema.tables WHERE table_schema = '%s'
     AND (table_name IN ('streams', 'streams_access', 'streams_mapping_code')
          OR table_name LIKE 'streams_habitat\\_%%') AND table_type = 'BASE TABLE'", s))[[1]]
tt <- sort(intersect(tabs(a), tabs(b)))
side <- function(s, t, g) {
  body <- if (t == "streams") {
    "(to_jsonb(t) - 'id_segment' - 'geom') || jsonb_build_object('geom_md5', md5(ST_AsEWKB(t.geom)))"
  } else {
    "to_jsonb(t) - 'id_segment'"
  }
  sprintf("SELECT s.blue_line_key, s.downstream_route_measure, %s AS v
           FROM %s.%s t JOIN %s.streams s USING (id_segment, watershed_group_code)
           WHERE t.watershed_group_code = '%s'", body, s, t, s, g)
}
res <- list()
for (g in groups) for (t in tt) {
  q <- sprintf(
    "WITH a AS (%s), b AS (%s)
     SELECT (SELECT count(*) FROM a) AS n_a, (SELECT count(*) FROM b) AS n_b,
            count(*) FILTER (WHERE b.v IS NULL) AS only_a,
            count(*) FILTER (WHERE a.v IS NULL) AS only_b,
            count(*) FILTER (WHERE a.v IS NOT NULL AND b.v IS NOT NULL AND a.v <> b.v) AS differ
     FROM a FULL JOIN b USING (blue_line_key, downstream_route_measure)",
    side(a, t, g), side(b, t, g))
  r <- DBI::dbGetQuery(conn, q)
  res[[length(res) + 1L]] <- data.frame(group = g, table = t, lapply(r, as.numeric))
}
res <- do.call(rbind, res)
utils::write.csv(res, out, row.names = FALSE)
bad <- res[res$only_a + res$only_b + res$differ > 0 | res$n_a != res$n_b, ]
cat(sprintf("%s vs %s: %d table-groups, %d differ\n", a, b, nrow(res), nrow(bad)))
if (nrow(bad)) print(bad)
DBI::dbDisconnect(conn)
