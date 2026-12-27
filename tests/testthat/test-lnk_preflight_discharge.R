cfg_src <- function(source) {
  list(name = "x", pipeline = list(discharge_source = source))
}

test_that("a loaded, valued table passes; absent or empty fails, with the load", {
  ok <- lnk_preflight_discharge(cfg = cfg_src("wet"), quiet = TRUE,
    state = data.frame(exists = TRUE, valued = TRUE, comment = "loaded x"))
  expect_true(ok$ok)
  expect_identical(ok$table, "discharge.fwa_v1_segment_monthly")
  expect_identical(ok$comment, "loaded x")

  gone <- lnk_preflight_discharge(cfg = cfg_src("wet"), quiet = TRUE,
    state = data.frame(exists = FALSE, valued = FALSE, comment = NA))
  expect_false(gone$ok)
  expect_match(gone$message, "does not exist", fixed = TRUE)
  expect_match(gone$message, "pick_only = TRUE", fixed = TRUE)

  empty <- lnk_preflight_discharge(cfg = cfg_src("wet"), quiet = TRUE,
    state = data.frame(exists = TRUE, valued = FALSE, comment = NA))
  expect_false(empty$ok)
  expect_match(empty$message, "no value the pipeline reads", fixed = TRUE)

  # A config that names no source checks fwapg's table.
  fw <- lnk_preflight_discharge(cfg = list(pipeline = list()), quiet = TRUE,
    state = data.frame(exists = FALSE, valued = FALSE, comment = NA))
  expect_identical(fw$source, "fwapg")
  expect_match(fw$message, "fwa_stream_networks_discharge", fixed = TRUE)
})

test_that("the report names the state", {
  expect_message(lnk_preflight_discharge(cfg = cfg_src("wet"),
    state = data.frame(exists = FALSE, valued = FALSE, comment = NA)),
    "^FAIL discharge \\(wet\\)")
})

test_that("prepare's join fails with the way to load a missing source", {
  conn <- skip_if_no_db()
  testthat::local_mocked_bindings(
    .lnk_discharge_state = function(conn, source) {
      data.frame(exists = FALSE, valued = FALSE, comment = NA_character_)
    }, .package = "link")
  streams <- paste0(test_schema_name("absent"), ".streams")
  expect_error(link:::.lnk_discharge_join(conn, streams, "ADMS",
                                          source = "wet"),
               "wet::wet_db_load")
})

test_that("the state is read from the database", {
  conn <- skip_if_no_db()
  st <- link:::.lnk_discharge_state(conn, "fwapg")
  expect_identical(names(st), c("exists", "valued", "comment"))
  if (!st$exists) skip("no fwapg discharge in this database")
  expect_true(st$valued)
  w <- link:::.lnk_discharge_state(conn, "wet")
  if (w$exists) {
    expect_true(w$valued)
    expect_match(w$comment, "wet_db_load", fixed = TRUE)
  }
})

test_that("a run fingerprints wet's table only when its config reads wet", {
  base <- link:::.lnk_input_primitives()
  expect_identical(link:::.lnk_input_primitives_run(NULL), base)
  expect_identical(link:::.lnk_input_primitives_run(cfg_src("fwapg")), base)
  w <- link:::.lnk_input_primitives_run(cfg_src("wet"))
  expect_identical(nrow(w), nrow(base) + 1L)
  expect_identical(w$table_name[nrow(w)], "discharge.fwa_v1_segment_monthly")
  # Not a vintage-gate primitive: a host without wet passes the gate.
  expect_false("discharge.fwa_v1_segment_monthly" %in%
                 link:::.lnk_vintage_primitives())
})

test_that("log_input records wet's table and its load comment for a wet run", {
  conn <- skip_if_no_db()
  if (!link:::.lnk_discharge_state(conn, "wet")$exists) {
    skip("no wet discharge in this database")
  }
  schema <- paste0("zz_test331li_", Sys.getpid())
  withr::defer(DBI::dbExecute(conn, sprintf(
    "DROP SCHEMA IF EXISTS %s CASCADE", schema)))
  link:::.lnk_log_create_tables(conn, schema)
  expect_true(link:::.lnk_log_inputs(conn, schema, "run-wet", "ADMS",
                                     cfg = cfg_src("wet")))
  expect_true(link:::.lnk_log_inputs(conn, schema, "run-fw", "ADMS",
                                     cfg = cfg_src("fwapg")))
  li <- DBI::dbGetQuery(conn, sprintf(
    "SELECT run_id, table_comment, artifact_url FROM %s.log_input
      WHERE table_name = 'discharge.fwa_v1_segment_monthly'", schema))
  expect_identical(li$run_id, "run-wet")
  # Independent of the code under test: the catalogue read directly.
  want <- DBI::dbGetQuery(conn,
    "SELECT obj_description('discharge.fwa_v1_segment_monthly'::regclass,
                            'pg_class') AS c")$c
  expect_identical(li$table_comment, want)
  expect_match(li$artifact_url, "discharge/fwa/v1/manifest.json", fixed = TRUE)
})

test_that("a wet load is named by its build, not by how much of it was loaded", {
  full <- paste("wet_db_load(): discharge/fwa/v1/segment_monthly, scenario",
                "historical last loaded from https://x/manifest.json",
                "(built 2026-10-15T02:06:57Z, wet acb820f)")
  pick <- paste0(full, "; subset month IN (0) AND pick")
  expect_identical(link:::.lnk_discharge_wet_load_id(pick), full)
  expect_identical(link:::.lnk_discharge_wet_load_id(full), full)
  expect_identical(link:::.lnk_discharge_wet_load_id(NA_character_),
                   NA_character_)
})

# -- flow coverage (#387) -------------------------------------------------------

test_that("coverage is reported and never refuses", {
  cov <- data.frame(watershed_group_code = c("BULK", "ADMS"),
                    reads_flow = c(TRUE, FALSE), n_lines = c(100L, 0L),
                    n_lines_no_flow = c(40L, 0L))
  st <- data.frame(exists = TRUE, valued = TRUE, comment = NA)
  res <- lnk_preflight_discharge(cfg = cfg_src("fwapg"), quiet = TRUE,
                                 aoi = c("BULK", "ADMS"), state = st,
                                 coverage = cov)
  expect_true(res$ok)
  expect_identical(res$coverage, cov)
  msgs <- testthat::capture_messages(lnk_preflight_discharge(
    cfg = cfg_src("fwapg"), aoi = c("BULK", "ADMS"), state = st, coverage = cov))
  expect_true(any(grepl("BULK: 40 of 100 stream lines without flow (fwapg)",
                        msgs, fixed = TRUE)))
  expect_true(any(grepl("ADMS: reads no flow", msgs, fixed = TRUE)))
  # Without aoi there is no coverage, and no database is touched.
  expect_null(lnk_preflight_discharge(cfg = cfg_src("wet"), quiet = TRUE,
                                      state = st)$coverage)
})

test_that("a group that reads no flow counts 0 of 0 without a database", {
  cov <- .lnk_discharge_coverage(NULL, lnk_config("default"), c("BULK", "ADMS"))
  expect_identical(cov$reads_flow, c(FALSE, FALSE))
  expect_identical(cov$n_lines, c(0L, 0L))
  expect_identical(cov$n_lines_no_flow, c(0L, 0L))
})

test_that("BULK on mad reports lines without flow on fwapg and close to none on wet", {
  conn <- skip_if_no_db()
  have <- function(t) {
    !is.na(DBI::dbGetQuery(conn, "SELECT to_regclass($1)::oid AS o",
                           params = list(t))$o)
  }
  skip_if_not(have("whse_basemapping.fwa_stream_networks_discharge") &&
                have("discharge.fwa_v1_segment_monthly"), "no discharge sources")
  wet <- lnk_config("default_tuned")
  fw <- wet
  fw$pipeline$discharge_source <- "fwapg"
  fw$pipeline$discharge_fill <- FALSE
  c_wet <- .lnk_discharge_coverage(conn, wet, "BULK")
  c_fw <- .lnk_discharge_coverage(conn, fw, "BULK")
  expect_true(c_wet$reads_flow)
  expect_identical(c_wet$n_lines, c_fw$n_lines)
  expect_gt(c_wet$n_lines, 1000L)
  # fwapg carries no flow outside the Fraser, Peace and Columbia.
  expect_identical(c_fw$n_lines_no_flow, c_fw$n_lines)
  expect_lt(c_wet$n_lines_no_flow / c_wet$n_lines, 0.05)
  # The report is information: ok stays TRUE with every line missing.
  res <- lnk_preflight_discharge(conn, fw, quiet = TRUE, aoi = "BULK")
  expect_true(res$ok)
  expect_identical(res$coverage$n_lines_no_flow, c_fw$n_lines_no_flow)
})
