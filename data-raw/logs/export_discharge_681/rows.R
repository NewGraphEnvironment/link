# The export's rows for each species of some groups, one RDS per group and
# species, with the seconds each took (link#681).
#
# Rscript rows.R <link checkout> <out dir> <schema> <WSG,WSG>
#
# The connection takes the server's own planner settings unless PGOPTIONS says
# otherwise; the setting in force is written beside the seconds. Only the
# "before" side is run with one (random_page_cost=4): the inline join can stall
# without it, and a planner setting changes the plan, not the rows.
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 4L)
suppressMessages(pkgload::load_all(a[1], quiet = TRUE, helpers = FALSE))
out <- a[2]
schema <- a[3]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
rpc <- DBI::dbGetQuery(conn, "SHOW random_page_cost")[[1]]
invisible(DBI::dbExecute(conn, "SET statement_timeout = '5min'"))
for (w in strsplit(a[4], ",")[[1]]) {
  run <- DBI::dbGetQuery(conn, sprintf(
    "SELECT * FROM %s.log WHERE watershed_group_code = $1
      ORDER BY date_start DESC, run_id DESC LIMIT 1", schema), params = list(w))
  run <- .lnk_df_plain(run)
  for (sp in .lnk_pg_array(run$species)) {
    s <- system.time(x <- .lnk_export_rows(conn, schema, w, sp, run))[["elapsed"]]
    saveRDS(x, file.path(out, sprintf("%s_%s.rds", w, sp)))
    cat(sprintf("%s,%s,%s,%d,%.2f,%s\n", schema, w, sp, nrow(x), s, rpc),
        file = file.path(out, sprintf("timing_%s.csv", w)), append = TRUE)
  }
}
