# data-raw/logs/provincial_246/verify_extra.sql (link#671): the row_count
# estimate is asserted only for an input table whose content nothing else
# identifies, every non-FWA table has at most one identity over the run's
# finished groups, and a failure names the table and its values.
# Runs the real file through psql against a scratch schema in the local fwapg;
# data-raw/ is .Rbuildignore'd, so this skips under R CMD check.
#
# LNK_TEST_VERIFY_EXTRA points the tests at a mutant copy (proving they fail).

ve_file <- function() {
  p <- Sys.getenv("LNK_TEST_VERIFY_EXTRA")
  if (!nzchar(p)) {
    p <- normalizePath(testthat::test_path("..", "..", "data-raw", "logs",
                                           "provincial_246", "verify_extra.sql"),
                       mustWork = FALSE)
  }
  testthat::skip_if_not(file.exists(p), "verify_extra.sql absent")
  p
}

# A scratch schema holding what the script reads: one run of `hosts` groups,
# one per host, with log_input rows built from `inputs` (table_name, host,
# row_count, version, md5). `extra` adds rows to log (and their log_input
# rows by run_id) that are not finished groups of run ru1.
ve_schema <- function(conn, inputs, hosts = 2L, extra = NULL, env = parent.frame()) {
  s <- paste0("zz671_", paste(sample(letters, 8, replace = TRUE), collapse = ""))
  withr::defer({
    DBI::dbExecute(conn, "SET client_min_messages = warning")
    DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s))
  }, envir = env)
  q <- function(...) DBI::dbExecute(conn, sprintf(...))
  q("CREATE SCHEMA %s", s)
  q("CREATE TABLE %s.log (run_id int, run_uid text, watershed_group_code text,
       host text, config_hash text, config_drift boolean, date_start timestamptz,
       date_end timestamptz)", s)
  q("CREATE TABLE %s.streams (watershed_group_code text)", s)
  q("CREATE TABLE %s.log_input (run_id int, table_name text, row_count bigint,
       artifact_recorded_by text, artifact_version_id text, artifact_content_md5 text)", s)
  for (t in c("log_parameters_fresh", "log_dimensions", "log_parameters_habitat_thresholds")) {
    q("CREATE TABLE %s.%s (config_hash text)", s, t)
    q("INSERT INTO %s.%s VALUES ('h1')", s, t)
  }
  # one group per host: host-a models AAAA, host-b BBBB, host-c CCCC
  hs <- c("host-a", "host-b", "host-c")[seq_len(hosts)]
  gs <- c("AAAA", "BBBB", "CCCC")[seq_len(hosts)]
  for (k in seq_len(hosts)) {
    q("INSERT INTO %s.log VALUES (%d, 'ru1', '%s', '%s', 'h1', false, now(), now())", s, k, gs[k], hs[k])
    q("INSERT INTO %s.streams VALUES ('%s')", s, gs[k])
  }
  run_of <- stats::setNames(seq_len(hosts), hs)
  for (i in seq_len(nrow(inputs))) {
    r <- inputs[i, ]
    DBI::dbExecute(conn, sprintf(
      "INSERT INTO %s.log_input (run_id, table_name, row_count, artifact_version_id,
         artifact_content_md5) VALUES ($1, $2, $3, $4, $5)", s),
      params = list(run_of[[r$host]], r$table_name, r$row_count, r$version, r$md5))
  }
  # an extra row: (run_id, run_uid, group, host, date_end SQL, table, md5);
  # its date_start is an hour back, so the run's own rows stay the newest
  for (e in extra) {
    q("INSERT INTO %s.log VALUES (%d, '%s', '%s', '%s', 'h1', false, now() - interval '1 hour', %s)",
      s, e[[1]], e[[2]], e[[3]], e[[4]], e[[5]])
    DBI::dbExecute(conn, sprintf(
      "INSERT INTO %s.log_input (run_id, table_name, row_count, artifact_content_md5)
       VALUES ($1, $2, 2605, $3)", s), params = list(e[[1]], e[[6]], e[[7]]))
  }
  attr(s, "n") <- hosts
  s
}

ve_run <- function(schema) {
  testthat::skip_if(!nzchar(Sys.which("psql")), "psql not on PATH")
  out <- withr::with_envvar(
    c(PGHOST = Sys.getenv("LNK_TEST_PGHOST", "localhost"),
      PGPORT = Sys.getenv("LNK_TEST_PGPORT", "5432"),
      PGDATABASE = Sys.getenv("LNK_TEST_PGDATABASE", "fwapg"),
      PGUSER = Sys.getenv("LNK_TEST_PGUSER", "postgres"),
      PGPASSWORD = Sys.getenv("LNK_TEST_PGPASSWORD", "postgres")),
    suppressWarnings(system2("psql", c("-X", "-w", "-v", paste0("schema=", schema),
                                       "-v", "run_uid=ru1", "-v", paste0("expected_n=", attr(schema, "n")),
                                       "-f", shQuote(ve_file())),
                             stdout = TRUE, stderr = TRUE)))
  list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
}

ve_inputs <- function(...) {
  rows <- list(...)
  data.frame(table_name = vapply(rows, `[[`, "", 1),
             host = vapply(rows, `[[`, "", 2),
             row_count = vapply(rows, function(r) as.numeric(r[[3]]), 0),
             version = vapply(rows, function(r) r[[4]] %||% NA_character_, ""),
             md5 = vapply(rows, function(r) r[[5]] %||% NA_character_, ""))
}

test_that("an estimate that moved on tables identified by version and md5 passes, and is reported", {
  conn <- local_fwapg()
  s <- ve_schema(conn, ve_inputs(
    list("bcfishobs.observations", "host-a", 375963, "v1", NULL),
    list("bcfishobs.observations", "host-b", 375962, "v1", NULL),
    list("cabd.dams", "host-a", 2605, NULL, "m1"),
    list("cabd.dams", "host-b", 2604, NULL, "m1"),
    # an FWA table, never identified, whose estimate drifts: not asserted
    list("whse_basemapping.fwa_stream_networks_order_parent", "host-a", 1000, NULL, NULL),
    list("whse_basemapping.fwa_stream_networks_order_parent", "host-b", 999, NULL, NULL)))
  r <- ve_run(s)
  expect_equal(r$status, 0L, info = r$out)
  expect_match(r$out, "verify_extra PASS: 2 groups")
  expect_match(r$out, "2604")
  expect_match(r$out, "375962")
})

test_that("an estimate that moved on a table with no content identity fails, naming it and its values", {
  conn <- local_fwapg()
  s <- ve_schema(conn, ve_inputs(
    list("bcfishobs.observations", "host-a", 375963, "v1", NULL),
    list("bcfishobs.observations", "host-b", 375963, "v1", NULL),
    list("discharge.fwa_v1_segment_monthly", "host-a", 1000, NULL, NULL),
    list("discharge.fwa_v1_segment_monthly", "host-b", 999, NULL, NULL)))
  r <- ve_run(s)
  expect_false(r$status == 0L)
  expect_match(r$out, "1 snapshot-loaded tables with no content identity")
  expect_match(r$out, "discharge.fwa_v1_segment_monthly host-a=1000, discharge.fwa_v1_segment_monthly host-b=999",
               fixed = TRUE)
  # the report runs before the assertions, so a failed run still prints it
  expect_match(r$out, "row_count_min")
})

test_that("a table identified on every row fails when its identities differ, naming them", {
  conn <- local_fwapg()
  s <- ve_schema(conn, ve_inputs(
    list("bcfishobs.observations", "host-a", 375963, "v1", NULL),
    list("bcfishobs.observations", "host-b", 375963, "v1", NULL),
    list("cabd.dams", "host-a", 2605, NULL, "m1"),
    list("cabd.dams", "host-b", 2593, NULL, "m2")))
  r <- ve_run(s)
  expect_false(r$status == 0L)
  expect_match(r$out, "1 snapshot-loaded tables read with different content in the run")
  expect_match(r$out, "cabd.dams host-a=m1, cabd.dams host-b=m2", fixed = TRUE)
})

test_that("identities differ beside a host that logged none: still a failure", {
  conn <- local_fwapg()
  s <- ve_schema(conn, ve_inputs(
    list("bcfishobs.observations", "host-a", 375963, "v1", NULL),
    list("bcfishobs.observations", "host-b", 375963, "v1", NULL),
    list("bcfishobs.observations", "host-c", 375963, "v1", NULL),
    list("cabd.dams", "host-a", 2605, NULL, "m1"),
    list("cabd.dams", "host-b", 2605, NULL, "m2"),
    list("cabd.dams", "host-c", 2605, NULL, NULL)), hosts = 3L)
  r <- ve_run(s)
  expect_false(r$status == 0L)
  expect_match(r$out, "1 snapshot-loaded tables read with different content in the run (cabd.dams host-a=m1, cabd.dams host-b=m2)",
               fixed = TRUE)
  # the estimates agree, so only the identity judgement can have failed it
  expect_no_match(r$out, "differing row_count")
  expect_match(r$out, "verify_extra FAILED")
})

test_that("FWA tables are judged on neither their estimate nor their identity", {
  conn <- local_fwapg()
  s <- ve_schema(conn, ve_inputs(
    list("bcfishobs.observations", "host-a", 375963, "v1", NULL),
    list("bcfishobs.observations", "host-b", 375963, "v1", NULL),
    # one probe per group, each with its own version id and estimate
    list("whse_basemapping.fwa_stream_networks_sp", "host-a", 4907441, "fa", NULL),
    list("whse_basemapping.fwa_stream_networks_sp", "host-b", 4907440, "fb", NULL)))
  r <- ve_run(s)
  expect_equal(r$status, 0L, info = r$out)
  expect_match(r$out, "verify_extra PASS: 2 groups")
})

test_that("another run's rows and an attempt that never finished are not judged", {
  conn <- local_fwapg()
  s <- ve_schema(conn, ve_inputs(
    list("bcfishobs.observations", "host-a", 375963, "v1", NULL),
    list("bcfishobs.observations", "host-b", 375963, "v1", NULL),
    list("cabd.dams", "host-a", 2605, NULL, "m1"),
    list("cabd.dams", "host-b", 2605, NULL, "m1")),
    extra = list(
      # an earlier run, finished, which read other dams
      list(11L, "ru0", "AAAA", "host-a", "now() - interval '1 hour'", "cabd.dams", "m0"),
      # this run's failed first attempt at BBBB, never finished, which read other dams
      list(12L, "ru1", "BBBB", "host-b", "NULL", "cabd.dams", "m9")))
  r <- ve_run(s)
  expect_equal(r$status, 0L, info = r$out)
  expect_match(r$out, "verify_extra PASS: 2 groups")
})

test_that("a table identified on some rows only is still held to its estimate", {
  conn <- local_fwapg()
  s <- ve_schema(conn, ve_inputs(
    list("bcfishobs.observations", "host-a", 375963, "v1", NULL),
    list("bcfishobs.observations", "host-b", 375963, "v1", NULL),
    list("cabd.dams", "host-a", 2605, NULL, "m1"),
    list("cabd.dams", "host-b", 2604, NULL, NULL)))
  r <- ve_run(s)
  expect_false(r$status == 0L)
  expect_match(r$out, "cabd.dams host-a=2605, cabd.dams host-b=2604", fixed = TRUE)
})

test_that("agreeing estimates pass with no identity at all", {
  conn <- local_fwapg()
  s <- ve_schema(conn, ve_inputs(
    list("bcfishobs.observations", "host-a", 375963, "v1", NULL),
    list("bcfishobs.observations", "host-b", 375963, "v1", NULL),
    list("whse_fish.pscis_assessment_svw", "host-a", 19905, NULL, NULL),
    list("whse_fish.pscis_assessment_svw", "host-b", 19905, NULL, NULL)))
  r <- ve_run(s)
  expect_equal(r$status, 0L, info = r$out)
  expect_match(r$out, "verify_extra PASS: 2 groups")
})
