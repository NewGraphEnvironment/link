# A group the `streams` statistics do not hold (link#681): a scratch copy of the
# tables the export reads, analyzed holding one group, then given a second. The
# planner expects about 1 segment of the second, which is how ZYMO stalled.
#
# Rscript stats_copy.R <link checkout> <before checkout> <source schema> <held> <late> <out dir>
#
# On the copy: the late group's estimate, the plan of the old inline SQL and
# that SQL under a 60 s limit (the control), then every species of the late
# group through this checkout, and two of them again with nested loops left on.
# The scratch schema is dropped at the end.
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 6L)
src <- a[3]
held <- a[4]
late <- a[5]
out <- a[6]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
suppressMessages(pkgload::load_all(a[2], quiet = TRUE, helpers = FALSE))
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
ex <- function(...) invisible(DBI::dbExecute(conn, sprintf(...)))
ex("SET client_min_messages TO warning")
s <- sprintf("zz_lnk_681_copy_%d", Sys.getpid())
main <- function() {
  on.exit(ex("DROP SCHEMA IF EXISTS %s CASCADE", s))
  ex("CREATE SCHEMA %s", s)
  run_of <- function(schema) {
    .lnk_df_plain(DBI::dbGetQuery(conn, sprintf(
      "SELECT * FROM %s.log WHERE watershed_group_code = $1
        ORDER BY date_start DESC, run_id DESC LIMIT 1", schema),
      params = list(late)))
  }
  species <- .lnk_pg_array(run_of(src)$species)
  tabs <- c("streams", "streams_access", "streams_mapping_code",
            paste0("streams_habitat_", tolower(species)))
  whole <- c("log", "log_parameters_habitat_thresholds", "log_parameters_fresh")
  for (t in c(tabs, whole)) {
    ex("CREATE TABLE %s.%s (LIKE %s.%s INCLUDING ALL)", s, t, src, t)
    ex("ALTER TABLE %s.%s SET (autovacuum_enabled = false)", s, t)
  }
  for (t in whole) ex("INSERT INTO %s.%s SELECT * FROM %s.%s", s, t, src, t)
  for (w in c(held, late)) {
    for (t in tabs) {
      ex("INSERT INTO %s.%s SELECT * FROM %s.%s WHERE watershed_group_code = '%s'",
         s, t, src, t, w)
    }
    if (w == held) for (t in c(tabs, whole)) ex("ANALYZE %s.%s", s, t)
  }
  mcv <- DBI::dbGetQuery(conn, sprintf(
    "SELECT most_common_vals::text AS v FROM pg_stats
      WHERE schemaname = '%s' AND tablename = 'streams'
        AND attname = 'watershed_group_code'", s))$v
  est <- DBI::dbGetQuery(conn, sprintf(
    "EXPLAIN SELECT * FROM %s.streams WHERE watershed_group_code = '%s'",
    s, late))[[1]][1]
  n <- DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::int AS n FROM %s.streams WHERE watershed_group_code = '%s'",
    s, late))$n
  cat("groups in the statistics:", mcv, "\nestimate for", late, ":", est,
      "\nsegments held:", n, "\n")

  # the control: the old code's own SQL, captured, explained, then run
  sql <- NULL
  real <- DBI::dbGetQuery
  testthat::with_mocked_bindings(
    try(.lnk_export_rows(conn, s, late, species[1], run_of(s)), silent = TRUE),
    dbGetQuery = function(conn, statement, ...) {
      if (grepl("has_barriers_dnstr", statement, fixed = TRUE)) {
        sql <<- statement
        stop("captured")
      }
      real(conn, statement, ...)
    }, .package = "DBI")
  stopifnot(!is.null(sql), grepl("LATERAL", sql))
  writeLines(DBI::dbGetQuery(conn, paste("EXPLAIN", sql))[[1]],
             file.path(out, "plan_before.txt"))
  ex("SET statement_timeout = '60s'")
  r <- tryCatch({
    t <- system.time(DBI::dbGetQuery(conn, sql))[["elapsed"]]
    sprintf("finished in %.1f s", t)
  }, error = function(e) conditionMessage(e))
  cat("the old SQL,", late, species[1], ":", trimws(gsub("\\s+", " ", r)), "\n")

  suppressMessages(pkgload::load_all(a[1], quiet = TRUE, helpers = FALSE))
  for (sp in species) {
    t <- system.time(
      x <- .lnk_export_rows(conn, s, late, sp, run_of(s)))[["elapsed"]]
    saveRDS(x, file.path(out, sprintf("%s_%s.rds", late, sp)))
    cat(sprintf("copy,%s,%s,%d,%.2f,%s\n", late, sp, nrow(x), t,
                DBI::dbGetQuery(conn, "SHOW random_page_cost")[[1]]),
        file = file.path(out, sprintf("timing_%s.csv", late)), append = TRUE)
  }

  # the temp table with nested loops left on: what the setting is for
  run <- DBI::dbExecute
  for (sp in species[1:2]) {
    t <- testthat::with_mocked_bindings(
      system.time(.lnk_export_rows(conn, s, late, sp, run_of(s)))[["elapsed"]],
      dbExecute = function(conn, statement, ...) {
        run(conn, sub("enable_nestloop = off", "enable_nestloop = on", statement), ...)
      }, .package = "DBI")
    cat(sprintf("nested loops left on, %s %s: %.1f s\n", late, sp, t))
  }
}
main()
