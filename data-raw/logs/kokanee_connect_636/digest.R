#!/usr/bin/env Rscript
# digest.R: digest every persisted table of zz644_before or zz644_after per
# group, for link#644's before/after comparison (fresh v0.60.1 against the
# fix). The method of data-raw/logs/fresh_pin_564/digest.R: every base table
# but the log tables, grouped by watershed_group_code, each row digested as
# the text of its columns in name order, in C order. Then, given both files,
# compare them.
#
# Usage (from the repo root; reads only the database):
#   Rscript data-raw/logs/kokanee_connect_636/digest.R <schema> <out csv> <WSG,...>
#   Rscript data-raw/logs/kokanee_connect_636/digest.R compare <before csv> <after csv> <out csv>
args <- commandArgs(trailingOnly = TRUE)

if (identical(args[1], "compare")) {
  stopifnot(length(args) == 4L)
  b <- utils::read.csv(args[2]); a <- utils::read.csv(args[3])
  m <- merge(b, a, by = c("table", "wsg"), all = TRUE,
             suffixes = c("_before", "_after"))
  m$equal <- !is.na(m$md5_before) & !is.na(m$md5_after) &
    m$md5_before == m$md5_after
  utils::write.csv(m, args[4], row.names = FALSE)
  message(sprintf("[digest] %d table-group pairs, %d equal, %d differ or one-sided",
                  nrow(m), sum(m$equal), sum(!m$equal)))
  quit(status = 0)
}

stopifnot(length(args) == 3L, args[1] %in% c("zz644_before", "zz644_after"))
schema <- args[1]
out <- args[2]
wsgs <- strsplit(toupper(args[3]), ",")[[1]]
stopifnot(all(grepl("^[A-Z]{4}$", wsgs)))
inlist <- paste0("'", wsgs, "'", collapse = ", ")

conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L,
                       user = "postgres", password = "postgres")
q <- function(sql) DBI::dbGetQuery(conn, sql)

cols <- q(sprintf(
  "SELECT c.table_name, c.column_name
   FROM information_schema.columns c
   JOIN information_schema.tables t USING (table_schema, table_name)
   WHERE c.table_schema = '%s' AND t.table_type = 'BASE TABLE'
     AND c.table_name NOT LIKE 'log%%'", schema))
tables <- sort(unique(cols$table_name), method = "radix")
stopifnot(length(tables) > 0L)

res <- lapply(tables, function(tb) {
  cn <- sort(cols$column_name[cols$table_name == tb], method = "radix")
  if (!"watershed_group_code" %in% cn) return(NULL)
  row <- sprintf("row(%s)::text", paste0("t.", cn, collapse = ", "))
  d <- q(sprintf(
    "SELECT watershed_group_code AS wsg, count(*)::int AS n,
            md5(string_agg(%1$s, '|' ORDER BY %1$s COLLATE \"C\")) AS md5
     FROM %2$s.%3$s t WHERE watershed_group_code IN (%4$s)
     GROUP BY 1 ORDER BY 1", row, schema, tb, inlist))
  if (nrow(d) == 0L) return(NULL)
  data.frame(table = tb, wsg = d$wsg, n = d$n, md5 = d$md5,
             cols = length(cn))
})
d <- do.call(rbind, res)
DBI::dbDisconnect(conn)
utils::write.csv(d, out, row.names = FALSE)
message(sprintf("[digest] %s: %d tables, %d rows -> %s", schema,
                length(unique(d$table)), nrow(d), out))
