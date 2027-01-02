# Shared test helpers and fixtures for link tests
#
# Test data paths
test_overrides_csv <- function() {
  system.file("extdata", "overrides_example.csv", package = "link")
}

test_crossings_csv <- function() {
  system.file("extdata", "crossings_example.csv", package = "link")
}

# Skip helper for DB-dependent tests
# Tries local Docker fwapg first (writable), then lnk_db_conn() (PG*, else PG_*_SHARE).
# Also checks write permission — read-only connections skip.
skip_if_no_db <- function() {
  # Try local Docker first (fresh/docker setup)
  conn <- tryCatch(
    DBI::dbConnect(RPostgres::Postgres(),
                   dbname = "fwapg", host = "localhost", port = 5432L,
                   user = "postgres", password = "postgres"),
    error = function(e) NULL
  )
  # Fall back to lnk_db_conn() (PG* env vars, else PG_*_SHARE)
  if (is.null(conn)) {
    conn <- tryCatch(lnk_db_conn(), error = function(e) NULL)
  }
  if (is.null(conn)) {
    testthat::skip("No database connection available")
  }
  # Check write permission by asking, not by making a schema: two runs starting
  # together can both fail on the same CREATE SCHEMA IF NOT EXISTS, which would
  # read as a read-only database and skip every live test (link#676).
  can_write <- tryCatch({
    isTRUE(DBI::dbGetQuery(conn, "
      SELECT has_database_privilege(current_database(), 'CREATE')
             AND NOT pg_is_in_recovery()
             AND current_setting('transaction_read_only') = 'off' AS ok")$ok)
  }, error = function(e) FALSE)
  if (!can_write) {
    DBI::dbDisconnect(conn)
    testthat::skip("Database is read-only (no write permission)")
  }
  withr::defer(DBI::dbDisconnect(conn), envir = parent.frame())
  conn
}

# Write-path test doubles: a connection that is never used, and a capture of
# the SQL a function would execute, with DBI's probes stubbed.
fake_conn <- function() structure(list(), class = "DBIConnection")

# Capture SQL AND stub the DBI probes the write path makes.
capture_write <- function(expr, probe_rows = 0L, query_result = NULL) {
  captured <- character()
  testthat::local_mocked_bindings(
    .lnk_db_execute = function(conn, sql) {
      captured <<- c(captured, sql)
      invisible(conn)
    }
  )
  testthat::with_mocked_bindings(
    dbGetQuery = function(conn, statement, ...) {
      if (!is.null(query_result)) return(query_result)
      if (probe_rows > 0L) data.frame(x = seq_len(probe_rows)) else
        data.frame()
    },
    dbQuoteLiteral = function(conn, x, ...) {
      if (is.logical(x)) return(if (isTRUE(x)) "TRUE" else "FALSE")
      paste0("'", gsub("'", "''", as.character(x)), "'")
    },
    .package = "DBI",
    force(expr)
  )
  captured
}

# Shared by the tests that run data-raw/ bash libs (test-study_area_hosts.R,
# test-study_area_finish.R).
# The libs need bash >= 5.1 (assoc arrays, and `wait -n -p` since link#369);
# macOS /bin/bash is 3.2.
hosts_bash <- function() {
  cands <- unique(c(
    "/opt/homebrew/bin/bash", "/usr/local/bin/bash",
    unname(Sys.which("bash"))
  ))
  for (b in cands[nzchar(cands) & file.exists(cands)]) {
    v <- suppressWarnings(system2(b, c("-c", shQuote("echo ${BASH_VERSINFO[0]} ${BASH_VERSINFO[1]}")),
      stdout = TRUE, stderr = FALSE
    ))
    n <- suppressWarnings(as.integer(strsplit(v[1] %||% "", " ")[[1]]))
    if (length(n) == 2L && !anyNA(n) && (n[1] > 5L || (n[1] == 5L && n[2] >= 1L))) {
      return(b)
    }
  }
  ""
}

# The loop over a host's groups (data-raw/wsg_run_bucket.sh, link#745), run with
# no database: a checkout holding the script alone, as a git repo with one
# commit, and an Rscript on PATH that records `<WSG> <config> <try>` in `calls`
# and then does what `do_<WSG>_<try>` says (shell text; nothing there: exit 0).
# Shared by test-wsg_run_bucket.R and test-study_area_remote.R.
# LNK_TEST_BUCKET_LIB points them at a mutant copy (proving they fail).
bucket_lib <- function() {
  p <- Sys.getenv("LNK_TEST_BUCKET_LIB",
                  testthat::test_path("..", "..", "data-raw", "wsg_run_bucket.sh"))
  normalizePath(p, mustWork = FALSE)
}

bucket_world <- function(env = parent.frame()) {
  d <- normalizePath(withr::local_tempdir(.local_envir = env))
  for (sub in c("bin", "repo", "repo/data-raw")) dir.create(file.path(d, sub))
  file.copy(bucket_lib(), file.path(d, "repo", "data-raw", "wsg_run_bucket.sh"))
  stub <- file.path(d, "bin", "Rscript")
  writeLines(c(
    "#!/bin/sh",
    sprintf("W=%s", shQuote(d)),
    'echo "$2 $3 $4" >> "$W/calls"',
    'echo "GROUP $2 try $4 bound=${PGOPTIONS:-} gate=${LNK_HABITAT_GATE:-}"',
    '[ ! -f "$W/do_$2_$4" ] || . "$W/do_$2_$4"',
    "exit 0"
  ), stub)
  Sys.chmod(stub, "755")
  git <- function(...) system2("git", c("-C", shQuote(file.path(d, "repo")), ...), stdout = TRUE, stderr = TRUE)
  git("init", "-q")
  git("-c", "user.email=t@t", "-c", "user.name=t", "commit", "-q", "--allow-empty", "-m", "x")
  d
}

bucket_do <- function(world, wsg, try_n, text) {
  writeLines(text, file.path(world, sprintf("do_%s_%d", wsg, try_n)))
}

bucket_head <- function(world) {
  system2("git", c("-C", shQuote(file.path(world, "repo")), "rev-parse", "HEAD"), stdout = TRUE)
}

bucket_calls <- function(world) {
  p <- file.path(world, "calls")
  if (file.exists(p)) readLines(p) else character()
}
