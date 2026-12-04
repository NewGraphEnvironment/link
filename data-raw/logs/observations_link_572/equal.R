#!/usr/bin/env Rscript
# equal.R — DUNC under default, branch against main (link#572): every
# persisted model table (all but the log tables) digested per group as
# ROW(columns)::text sorted on both sides (zz572_default_{main,branch}), then
# what the Duncan WCT row moved: segments cut, WCT access changes (by km),
# barriers, WCT habitat, and every other species' access.
#
# Usage: Rscript equal.R <out prefix>
args <- commandArgs(trailingOnly = TRUE); out <- args[[1]]
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L, user = "postgres",
                       password = "postgres")
q <- function(sql) DBI::dbGetQuery(conn, sql)
sm <- "zz572_default_main"; sb <- "zz572_default_branch"
tables <- q(sprintf(
  "SELECT table_name FROM information_schema.tables
    WHERE table_schema = '%s' AND table_type = 'BASE TABLE'
      AND table_name NOT LIKE 'log%%' ORDER BY 1", sm))$table_name
cols_of <- function(s, t) q(sprintf(
  "SELECT column_name FROM information_schema.columns
    WHERE table_schema = '%s' AND table_name = '%s' ORDER BY ordinal_position",
  s, t))$column_name
dig <- function(s, t, cols) q(sprintf(
  "SELECT md5(coalesce(string_agg(r, E'\\n' ORDER BY r), '')) AS d, count(*)::int AS n
     FROM (SELECT ROW(%s)::text AS r FROM %s.%s
            WHERE watershed_group_code = 'DUNC') t",
  paste(cols, collapse = ", "), s, t))
rows <- list()
for (t in tables) {
  cols <- cols_of(sm, t)
  stopifnot(identical(cols, cols_of(sb, t)))
  if (!"watershed_group_code" %in% cols) next
  a <- dig(sm, t, cols); b <- dig(sb, t, cols)
  rows[[length(rows) + 1L]] <- data.frame(table = t, n_main = a$n,
    n_branch = b$n, equal = a$d == b$d)
}
res <- do.call(rbind, rows)
write.csv(res, paste0(out, "_digests.csv"), row.names = FALSE)
print(res)
cat(sprintf("%d table digests, %d equal\n", nrow(res), sum(res$equal)))
