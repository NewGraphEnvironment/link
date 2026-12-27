# One whole export of two groups at the server's planner settings (link#681).
# Rscript whole.R <link checkout> <schema> <root> <WSG,WSG>
# Run with PGOPTIONS='-c log_statement=ddl' to count the staged tables in the
# server's log.
a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) == 4L)
suppressMessages(pkgload::load_all(a[1], quiet = TRUE, helpers = FALSE))
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
lnk_scenario_export(conn, c(default_tuned = a[2]), a[3],
                    wsgs = strsplit(a[4], ",")[[1]])
