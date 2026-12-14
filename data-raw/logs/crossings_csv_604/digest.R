#!/usr/bin/env Rscript
# digest.R — digest the tables of #604's before/after builds, on the local
# fwapg. Adapted from data-raw/logs/fresh_pin_564/digest.R.
#
# Usage (reads only the database):
#   Rscript digest.R persist <schema> <out csv>
#     every base table of a scratch persist schema but the log tables, one row
#     per table and watershed group, or one row for a whole table that has no
#     watershed_group_code. An empty table is a row with n = 0; no table is
#     skipped.
#   Rscript digest.R working <schema> <out csv>
#     a working schema's crossings, crossings_lookup, crossing_fixes,
#     pscis_fixes and every barriers* table, one row per table; one of the
#     four named tables that is absent is a row with n = -1.
# Each row is digested as the text of its columns in name order, rows sorted.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 3L, args[1] %in% c("persist", "working"),
          grepl("^(zz609_[a-z_]+|working_[a-z]{4})$", args[2]))
mode <- args[1]
schema <- args[2]
out <- args[3]

conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L,
                       user = "postgres", password = "postgres")
q <- function(sql) DBI::dbGetQuery(conn, sql)

cols <- q(sprintf(
  "SELECT c.table_name, c.column_name
   FROM information_schema.columns c
   JOIN information_schema.tables t USING (table_schema, table_name)
   WHERE c.table_schema = '%s' AND t.table_type = 'BASE TABLE'", schema))
named <- c("crossings", "crossings_lookup", "crossing_fixes", "pscis_fixes")
tables <- unique(cols$table_name)
tables <- if (mode == "persist") {
  tables[!grepl("^log", tables)]
} else {
  union(named, tables[grepl("^barriers", tables)])
}
tables <- sort(tables, method = "radix")
stopifnot(any(tables %in% cols$table_name))

res <- lapply(tables, function(tb) {
  cn <- sort(cols$column_name[cols$table_name == tb], method = "radix")
  if (!length(cn)) {
    return(data.frame(table = tb, wsg = "", n = -1L, md5 = "", cols = 0L))
  }
  row <- sprintf("row(%s)::text", paste0("t.\"", cn, "\"", collapse = ", "))
  by_wsg <- mode == "persist" && "watershed_group_code" %in% cn
  d <- q(sprintf(
    "SELECT %4$s AS wsg, count(*)::int AS n,
            coalesce(md5(string_agg(%1$s, '|' ORDER BY %1$s COLLATE \"C\")), '') AS md5
     FROM %2$s.%3$s t %5$s",
    row, schema, tb,
    if (by_wsg) "watershed_group_code::text" else "''",
    if (by_wsg) "GROUP BY 1 ORDER BY 1" else ""))
  if (nrow(d) == 0L) d <- data.frame(wsg = "", n = 0L, md5 = "")
  data.frame(table = tb, wsg = d$wsg, n = d$n, md5 = d$md5, cols = length(cn))
})
d <- do.call(rbind, res)
stopifnot(setequal(unique(d$table), tables))
DBI::dbDisconnect(conn)
utils::write.csv(d, out, row.names = FALSE)
message(sprintf("[digest] %s %s: %d tables, %d rows -> %s", mode, schema,
                length(unique(d$table)), nrow(d), basename(out)))
