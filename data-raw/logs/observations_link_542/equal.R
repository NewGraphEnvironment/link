#!/usr/bin/env Rscript
# equal.R — the branch against main, per group, for link#552's empty-table
# proof (batches 37 and 40): every persisted model table (all but the log
# tables) digests per group as ROW(columns)::text sorted, on both sides. Under
# default it also reads the branch's kept working crossings
# (zz552_marks.crossings_<wsg>): the three barrier rules must mark exactly the
# crossings the status predicate selects, with only their names; those counts
# go to <out>_marks.csv.
#
# Usage: Rscript equal.R <config short: default|bcfp> "<WSG> ..." <out csv> [side]
# (side defaults to branch: zz552_<config>_<side> against zz552_<config>_main)
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) %in% 3:4)
short <- args[[1]]; groups <- strsplit(args[[2]], " ")[[1]]; out <- args[[3]]
side <- if (length(args) == 4L) args[[4]] else "branch"
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L, user = "postgres",
                       password = "postgres")
q <- function(sql) DBI::dbGetQuery(conn, sql)
sm <- paste0("zz552_", short, "_main"); sb <- paste0("zz552_", short, "_", side)
tables <- q(sprintf(
  "SELECT table_name FROM information_schema.tables
    WHERE table_schema = '%s' AND table_type = 'BASE TABLE'
      AND table_name NOT LIKE 'log%%' ORDER BY 1", sm))$table_name
cols_of <- function(s, t) q(sprintf(
  "SELECT column_name FROM information_schema.columns
    WHERE table_schema = '%s' AND table_name = '%s' ORDER BY ordinal_position",
  s, t))$column_name
dig <- function(s, t, w, cols) q(sprintf(
  "SELECT md5(coalesce(string_agg(r, E'\\n' ORDER BY r), '')) AS d,
          count(*)::int AS n
     FROM (SELECT ROW(%s)::text AS r FROM %s.%s
            WHERE watershed_group_code = '%s') t",
  paste(cols, collapse = ", "), s, t, w))
rows <- list()
for (t in tables) {
  cols <- cols_of(sm, t)
  stopifnot(identical(cols, cols_of(sb, t)))
  if (!"watershed_group_code" %in% cols) next
  for (w in groups) {
    a <- dig(sm, t, w, cols); b <- dig(sb, t, w, cols)
    rows[[length(rows) + 1L]] <- data.frame(
      config = short, table = t, wsg = w, n_main = a$n, n_branch = b$n,
      equal = a$d == b$d)
  }
}
res <- do.call(rbind, rows)
write.csv(res, out, row.names = FALSE)
cat(sprintf("%s: %d table-group digests, %d equal, %d rows on the main side\n",
            short, nrow(res), sum(res$equal), sum(res$n_main)))
if (identical(short, "default") && identical(side, "branch")) {
  marks <- list()
  for (w in groups) {
    m <- q(sprintf(
      "SELECT count(*)::int AS crossings,
              count(*) FILTER (WHERE barrier_rule_id IS NOT NULL)::int AS marked,
              count(*) FILTER (WHERE (barrier_rule_id IS NOT NULL) IS DISTINCT FROM
                                     (barrier_status IN ('BARRIER', 'POTENTIAL')))::int AS disagree,
              string_agg(DISTINCT barrier_rule_id, ',' ORDER BY barrier_rule_id) AS names
         FROM zz552_marks.crossings_%s", tolower(w)))
    cat(sprintf("%s crossings %d, marked %d, disagreeing with status %d, rules %s\n",
                w, m$crossings, m$marked, m$disagree, m$names))
    marks[[w]] <- data.frame(wsg = w, m)
  }
  write.csv(do.call(rbind, marks), sub("\\.csv$", "_marks.csv", out),
            row.names = FALSE)
}
DBI::dbDisconnect(conn)
