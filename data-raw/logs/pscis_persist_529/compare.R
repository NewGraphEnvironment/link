# compare.R — link#529's proof: the branch build against main's.
#
#   Rscript data-raw/logs/pscis_persist_529/compare.R
#
# Reads zz529_main and zz529_branch (run.sh). For every base table but the log
# tables that both schemas hold, per group: the row count on each side and the
# md5 of the rows, each row as its columns in name order with the run-stamp
# columns left out, sorted in C order. Every pair must be identical. Then the
# branch's new pscis table: it exists only on the branch, its rows' match_source
# is snap or xref, every xref row's stream_crossing_id is in the bundle's xref
# CSV and no snap row's is. Writes digests.csv and pscis_summary.csv beside
# this file and stops on any failure.
dir <- "data-raw/logs/pscis_persist_529"
m <- "zz529_main"
b <- "zz529_branch"
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg", host = "localhost",
                       port = 5432L, user = "postgres", password = "postgres")
q <- function(sql) DBI::dbGetQuery(conn, sql)
tabs <- function(s) q(sprintf(
  "SELECT table_name FROM information_schema.tables
    WHERE table_schema = '%s' AND table_type = 'BASE TABLE'
      AND table_name NOT LIKE 'log%%'", s))$table_name
tm <- sort(tabs(m), method = "radix")
tb <- sort(tabs(b), method = "radix")
only_b <- setdiff(tb, tm)
only_m <- setdiff(tm, tb)
stamp_cols <- c("run_id", "run_uid", "date_start", "date_end", "link_sha")
digest <- function(s, t) {
  cols <- q(sprintf("SELECT column_name FROM information_schema.columns
                      WHERE table_schema = '%s' AND table_name = '%s'", s, t))$column_name
  cols <- sort(setdiff(cols, stamp_cols), method = "radix")
  q(sprintf(
    "SELECT watershed_group_code AS wsg, count(*)::int AS n,
            md5(string_agg(r, E'\\n' ORDER BY r COLLATE \"C\")) AS md5
       FROM (SELECT watershed_group_code, row(%s)::text AS r FROM %s.%s) x
      GROUP BY 1", paste(cols, collapse = ", "), s, t))
}
res <- do.call(rbind, lapply(intersect(tm, tb), function(t) {
  dm <- digest(m, t)
  db <- digest(b, t)
  x <- merge(dm, db, by = "wsg", all = TRUE, suffixes = c("_main", "_branch"))
  if (nrow(x) == 0L) return(NULL)
  cbind(table = t, x)
}))
res$identical <- !is.na(res$md5_main) & !is.na(res$md5_branch) &
  res$md5_main == res$md5_branch & res$n_main == res$n_branch
res <- res[order(res$table, res$wsg, method = "radix"), ]
utils::write.csv(res, file.path(dir, "digests.csv"), row.names = FALSE)

xref <- utils::read.csv(
  "inst/extdata/configs/default/overrides/pscis_modelledcrossings_streams_xref.csv")
p <- q(sprintf("SELECT watershed_group_code AS wsg, stream_crossing_id, match_source,
                       name_score, width_order_score FROM %s.pscis", b))
p$in_csv <- p$stream_crossing_id %in% xref$stream_crossing_id
summ <- do.call(rbind, lapply(split(p, p$wsg), function(d) data.frame(
  wsg = d$wsg[1], n = nrow(d),
  snap = sum(d$match_source == "snap", na.rm = TRUE),
  xref = sum(d$match_source == "xref", na.rm = TRUE),
  other = sum(is.na(d$match_source) | !d$match_source %in% c("snap", "xref")),
  xref_not_in_csv = sum(d$match_source == "xref" & !d$in_csv, na.rm = TRUE),
  snap_in_csv = sum(d$match_source == "snap" & d$in_csv, na.rm = TRUE),
  xref_with_score = sum(d$match_source == "xref" &
                          (!is.na(d$name_score) | !is.na(d$width_order_score)), na.rm = TRUE))))
utils::write.csv(summ, file.path(dir, "pscis_summary.csv"), row.names = FALSE)
DBI::dbDisconnect(conn)

print(res[!res$identical, ])
print(summ)
message(sprintf("[compare] %d table-group pairs, %d identical; tables only on the branch: %s; only on main: %s",
                nrow(res), sum(res$identical), paste(only_b, collapse = ", "),
                if (length(only_m)) paste(only_m, collapse = ", ") else "none"))
stopifnot(
  all(res$identical),
  identical(only_b, "pscis"), length(only_m) == 0L,
  length(unique(res$wsg)) == 3L,
  all(summ$other == 0L), all(summ$xref_not_in_csv == 0L), all(summ$snap_in_csv == 0L),
  all(summ$xref_with_score == 0L), nrow(summ) == 3L)
message("[compare] PASS")
