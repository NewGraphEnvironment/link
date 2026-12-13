# -- input validation --------------------------------------------------------

test_that("lnk_pipeline_load rejects invalid aoi", {
  cfg <- lnk_config("bcfishpass")
  loaded <- list()

  expect_error(
    lnk_pipeline_load("mock-conn", aoi = NULL, cfg = cfg, loaded = loaded,
                       schema = "working"),
    "aoi must be a single non-empty string"
  )
  expect_error(
    lnk_pipeline_load("mock-conn", aoi = "", cfg = cfg, loaded = loaded,
                       schema = "working"),
    "aoi must be a single non-empty string"
  )
  expect_error(
    lnk_pipeline_load("mock-conn", aoi = c("BULK", "ADMS"),
                       cfg = cfg, loaded = loaded, schema = "working"),
    "aoi must be a single non-empty string"
  )
})

test_that("lnk_pipeline_load rejects non-lnk_config cfg", {
  expect_error(
    lnk_pipeline_load("mock-conn", aoi = "BULK",
                       cfg = list(name = "bcfishpass"), loaded = list(),
                       schema = "working"),
    "cfg must be an lnk_config object"
  )
})

test_that("lnk_pipeline_load rejects non-list loaded", {
  cfg <- lnk_config("bcfishpass")
  expect_error(
    lnk_pipeline_load("mock-conn", aoi = "BULK", cfg = cfg,
                       loaded = "not-a-list", schema = "working"),
    "loaded must be a named list"
  )
})

test_that("lnk_pipeline_load rejects invalid schema", {
  cfg <- lnk_config("bcfishpass")
  expect_error(
    lnk_pipeline_load("mock-conn", aoi = "BULK", cfg = cfg,
                       loaded = list(), schema = "bad;name"),
    "schema"
  )
})

# -- the load stages overrides and builds no crossings table (#604) ----------

# `<schema>.crossings` is dropped and rebuilt from the database primitives by
# the crossings step before anything reads it, so the load writes none.

test_that("lnk_pipeline_load writes no crossings table and updates none (#604)", {
  cfg <- lnk_config("bcfishpass")
  loaded_stub <- list(
    user_modelled_crossing_fixes = data.frame(
      watershed_group_code = "BULK", modelled_crossing_id = 123L,
      structure = "NONE", stringsAsFactors = FALSE
    ),
    user_pscis_barrier_status = data.frame(
      watershed_group_code = "BULK", stream_crossing_id = 456L,
      user_barrier_status = "BARRIER", stringsAsFactors = FALSE
    ),
    user_crossings_misc = data.frame(
      watershed_group_code = "BULK", user_crossing_misc_id = 1L,
      stringsAsFactors = FALSE
    )
  )

  written <- character(0)
  run_sql <- character(0)
  local_mocked_bindings(
    .lnk_db_execute = function(conn, sql) {
      run_sql <<- c(run_sql, sql)
      invisible(NULL)
    },
    lnk_override = function(...) {
      run_sql <<- c(run_sql, "lnk_override")
      invisible(NULL)
    }
  )
  local_mocked_bindings(
    dbWriteTable = function(conn, name, value, ...) {
      written <<- c(written, name@name[["table"]])
      invisible(TRUE)
    },
    .package = "DBI"
  )

  lnk_pipeline_load("mock-conn", aoi = "BULK", cfg = cfg,
                    loaded = loaded_stub, schema = "working_bulk")

  expect_identical(written, c("crossing_fixes", "pscis_fixes"))
  expect_identical(run_sql, character(0))
})

test_that("lnk_pipeline_load reads no crossings file from fresh (#604)", {
  expect_false(exists(".lnk_pipeline_load_crossings",
                      envir = asNamespace("link"), inherits = FALSE))
  expect_false(any(grepl("system.file", deparse(body(lnk_pipeline_load)),
                         fixed = TRUE)))
})

test_that(".lnk_pipeline_stage_fixes stages the group's fixes and runs no SQL", {
  loaded_stub <- list(
    user_modelled_crossing_fixes = data.frame(
      watershed_group_code = c("BULK", "ADMS"),
      modelled_crossing_id = c(123L, 124L),
      structure = c("NONE", "OBS"),
      stringsAsFactors = FALSE
    )
  )

  staged <- list()
  run_sql <- character(0)
  local_mocked_bindings(
    .lnk_db_execute = function(conn, sql) {
      run_sql <<- c(run_sql, sql)
      invisible(NULL)
    }
  )
  local_mocked_bindings(
    dbWriteTable = function(conn, name, value, ...) {
      staged[[name@name[["table"]]]] <<- value
      invisible(TRUE)
    },
    .package = "DBI"
  )

  .lnk_pipeline_stage_fixes("mock-conn", aoi = "BULK", loaded = loaded_stub,
                            schema = "working_bulk")

  expect_identical(names(staged), "crossing_fixes")
  expect_identical(staged$crossing_fixes$aggregated_crossings_id, "123")
  expect_identical(staged$crossing_fixes$structure, "NONE")
  expect_identical(run_sql, character(0))
})

test_that(".lnk_pipeline_stage_fixes is a no-op when nothing matches or loads", {
  local_mocked_bindings(
    dbWriteTable = function(...) {
      stop("dbWriteTable should not be called when no rows match")
    },
    .package = "DBI"
  )
  other <- list(
    user_modelled_crossing_fixes = data.frame(
      watershed_group_code = "ADMS", modelled_crossing_id = 123L,
      structure = "NONE", stringsAsFactors = FALSE
    )
  )

  expect_null(.lnk_pipeline_stage_fixes("mock-conn", aoi = "BULK",
                                        loaded = other, schema = "working_bulk"))
  expect_null(.lnk_pipeline_stage_fixes("mock-conn", aoi = "BULK",
                                        loaded = list(), schema = "working_bulk"))
})

test_that(".lnk_pipeline_stage_pscis stages barrier_status and applies nothing", {
  loaded_stub <- list(
    user_pscis_barrier_status = data.frame(
      watershed_group_code = c("BULK", "ADMS"),
      stream_crossing_id = c(456L, 457L),
      user_barrier_status = c("BARRIER", "PASSABLE"),
      stringsAsFactors = FALSE
    )
  )

  staged <- list()
  local_mocked_bindings(
    lnk_override = function(...) stop("the load applies no override")
  )
  local_mocked_bindings(
    dbWriteTable = function(conn, name, value, ...) {
      staged[[name@name[["table"]]]] <<- value
      invisible(TRUE)
    },
    .package = "DBI"
  )

  .lnk_pipeline_stage_pscis("mock-conn", aoi = "BULK", loaded = loaded_stub,
                            schema = "working_bulk")

  expect_identical(names(staged), "pscis_fixes")
  expect_identical(staged$pscis_fixes$aggregated_crossings_id, "456")
  expect_identical(staged$pscis_fixes$barrier_status, "BARRIER")
})

test_that(".lnk_pipeline_stage_pscis is a no-op when nothing matches or loads", {
  local_mocked_bindings(
    dbWriteTable = function(...) {
      stop("dbWriteTable should not be called when no rows match")
    },
    .package = "DBI"
  )
  other <- list(
    user_pscis_barrier_status = data.frame(
      watershed_group_code = "ADMS", stream_crossing_id = 456L,
      user_barrier_status = "BARRIER", stringsAsFactors = FALSE
    )
  )

  expect_null(.lnk_pipeline_stage_pscis("mock-conn", aoi = "BULK",
                                        loaded = other, schema = "working_bulk"))
  expect_null(.lnk_pipeline_stage_pscis("mock-conn", aoi = "BULK",
                                        loaded = list(), schema = "working_bulk"))
})

test_that("a load of BULK stages the overrides and no crossings table (#604, DB)", {
  conn <- skip_if_no_db()
  s <- paste0("zz_lnk_t604_", Sys.getpid())
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s))
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", s))
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s)))

  cfg <- lnk_config("default")
  lnk_pipeline_load(conn, "BULK", cfg, lnk_load_overrides(cfg), s)

  sql <- sprintf("SELECT table_name FROM information_schema.tables
                   WHERE table_schema = %s", DBI::dbQuoteString(conn, s))
  tables <- DBI::dbGetQuery(conn, sql)$table_name
  expect_setequal(tables,
                  c("crossing_fixes", "pscis_fixes", "crossing_assessments_link"))
})

test_that("a run with no crossings step stops at the break (#604, DB)", {
  conn <- skip_if_no_db()
  skip_if_not(.lnk_table_exists(conn, "bcfishobs.observations"),
              "bcfishobs.observations not loaded")
  s <- paste0("zz_lnk_t604_break_", Sys.getpid())
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s))
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s)))

  cfg <- lnk_config("default")
  loaded <- lnk_load_overrides(cfg)
  lnk_pipeline_setup(conn, s)
  lnk_pipeline_load(conn, "ADMS", cfg, loaded, s)
  lnk_pipeline_prepare(conn, "ADMS", cfg, loaded, s)

  # the break reads the crossings the crossings step builds
  expect_error(lnk_pipeline_break(conn, "ADMS", cfg, loaded, s),
               "crossings")
})

test_that("the bundle's field assessments are staged typed, rows or none (#557, DB)", {
  conn <- skip_if_no_db()
  s <- paste0("zz_lnk_t557_", Sys.getpid())
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s))
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", s))
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s)))
  cols <- function() DBI::dbGetQuery(conn, sprintf(
    "SELECT column_name, data_type FROM information_schema.columns
      WHERE table_schema = %s AND table_name = 'crossing_assessments_link'
      ORDER BY ordinal_position", DBI::dbQuoteString(conn, s)))
  # no file declared: nothing staged
  expect_false(.lnk_crossing_assessments_link_stage(conn, s, list()))
  expect_identical(nrow(cols()), 0L)
  # default's header-only file: an empty table with typed columns
  ld <- lnk_load_overrides(lnk_config("default"))
  expect_true(.lnk_crossing_assessments_link_stage(conn, s, ld))
  ct <- cols()
  expect_identical(ct$column_name, .lnk_crossing_assessments_link_cols)
  ty <- stats::setNames(ct$data_type, ct$column_name)
  expect_identical(unname(ty[c("stream_crossing_id", "assessment_date",
                               "outlet_drop", "barrier_result_code")]),
                   c("integer", "date", "double precision", "text"))
  expect_identical(DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::int AS n FROM %s.crossing_assessments_link", s))$n, 0L)
})
