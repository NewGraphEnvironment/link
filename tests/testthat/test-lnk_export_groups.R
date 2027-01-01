# Per-group parts of the habitat export (#465): the barrier and override rows
# another group's downstream walk reads, one part per group per config.

test_that("the export writes a part of each per-group table per exported group", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()

  p <- lnk_scenario_export(conn, c(testcfg = schema), root)
  m <- jsonlite::fromJSON(p, simplifyVector = FALSE)
  gp <- m$group_parts
  keys <- vapply(gp, function(x) x$key, character(1))
  expect_setequal(keys, c(
    sprintf("barriers/config=testcfg/part-%s.parquet", c("ADMS", "BULK", "LFRA")),
    sprintf("barrier_overrides/config=testcfg/part-%s.parquet",
            c("ADMS", "BULK", "LFRA")),
    sprintf("barrier_override_evidence/config=testcfg/part-%s.parquet",
            c("ADMS", "BULK", "LFRA"))))
  rows <- stats::setNames(vapply(gp, function(x) as.integer(x$rows), integer(1)),
                          keys)
  expect_identical(unname(rows[c(
    "barriers/config=testcfg/part-ADMS.parquet",
    "barriers/config=testcfg/part-BULK.parquet",
    "barriers/config=testcfg/part-LFRA.parquet",
    "barrier_overrides/config=testcfg/part-ADMS.parquet",
    "barrier_overrides/config=testcfg/part-BULK.parquet",
    "barrier_override_evidence/config=testcfg/part-ADMS.parquet",
    "barrier_override_evidence/config=testcfg/part-BULK.parquet")]),
    c(2L, 0L, 1L, 1L, 0L, 2L, 0L))
  # each part names the build it came from, and its md5 is the file's
  runs <- c(ADMS = "r1", BULK = "r2", LFRA = "r3")
  for (x in gp) {
    expect_identical(x$run_id, runs[[x$wsg]], info = x$key)
    f <- file.path(root, x$key)
    expect_identical(unname(tools::md5sum(f)), x$md5, info = x$key)
    expect_identical(as.numeric(file.size(f)), as.numeric(x$bytes))
  }
  # the manifest describes each dataset's columns
  ds <- vapply(m$datasets, function(x) x$dataset, character(1))
  expect_true(all(c("habitat/fwa/v1/barriers",
                    "habitat/fwa/v1/barrier_overrides",
                    "habitat/fwa/v1/barrier_override_evidence") %in% ds))
  # lnk_catalog() still reads the segment parts alone
  expect_true(all(startsWith(lnk_catalog(p)$key, "segment/")))
})

test_that("a barriers part holds the persisted rows in a form that casts back", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  lnk_scenario_export(conn, c(testcfg = schema), root)

  b <- read_parquet_duck(file.path(root,
                                   "barriers/config=testcfg/part-ADMS.parquet"))
  expect_identical(names(b), names(link:::cols_barriers))
  expect_identical(b$id_barrier, c("CABD-x", "GRADIENT-1"))
  expect_identical(b$blocks_species, c("{BT,CH}", "{CH,CO}"))
  expect_identical(b$localcode_ltree, c("100.1.5", "100.1"))
  expect_identical(b$downstream_route_measure, c(120.125, 50))
  # a bigint survives as its text form (before duckdb 1.5.6 an integer64
  # registered in duckdb read its bits as a double)
  expect_identical(b$linear_feature_id, c("101", NA))
  # geometry and arrays come back equal to the persisted rows
  back <- DBI::dbGetQuery(conn, sprintf(
    "SELECT b.id_barrier,
            ST_Equals(ST_SetSRID(ST_GeomFromWKB(decode(x.g, 'hex')), 3005),
                      b.geom) AS geom_equal,
            x.s::text[] = b.blocks_species AS species_equal
       FROM %s.barriers b
       JOIN (VALUES ($1, $2, $3), ($4, $5, $6)) x(id, g, s)
         ON x.id = b.id_barrier", schema),
    params = list(b$id_barrier[1], b$geom[1], b$blocks_species[1],
                  b$id_barrier[2], b$geom[2], b$blocks_species[2]))
  expect_true(all(back$geom_equal))
  expect_true(all(back$species_equal))

  o <- read_parquet_duck(file.path(
    root, "barrier_overrides/config=testcfg/part-ADMS.parquet"))
  expect_identical(names(o), names(link:::cols_barrier_overrides))
  expect_identical(nrow(o), 1L)
  # a group with none still has a part, with the columns
  none <- read_parquet_duck(file.path(
    root, "barrier_overrides/config=testcfg/part-BULK.parquet"))
  expect_identical(nrow(none), 0L)
  expect_identical(names(none), names(link:::cols_barrier_overrides))
})

test_that("a persist schema without its barrier tables is refused", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  DBI::dbExecute(conn, sprintf("DROP TABLE %s.barrier_overrides", schema))
  expect_error(lnk_scenario_export(conn, c(testcfg = schema),
                                   withr::local_tempdir()),
               "barrier_overrides does not exist")
})

test_that("an evidence part holds the records each override rests on, dates as dates", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  expect_no_message(lnk_scenario_export(conn, c(testcfg = schema), root),
                    message = "no records behind")
  f <- file.path(root, "barrier_override_evidence/config=testcfg/part-ADMS.parquet")
  e <- read_parquet_duck(f)
  expect_identical(names(e), names(link:::cols_barrier_override_evidence))
  # in key order, whatever order the table holds them in
  expect_identical(e$evidence_key, c("lnk_000009", "rec-b"))
  expect_identical(e$observation_date, as.Date(c(NA, "1995-08-02")))
  expect_identical(e$observation_date_min, as.Date(c(NA, "1990-01-01")))
  expect_identical(e$species_code_recorded, c("CH", "CO"))
  expect_identical(e$evidence_wsg, c("ADMS", "LFRA"))
})

test_that("a build that recorded no evidence has no part of it, and is named", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  parts_of <- function(p) {
    m <- jsonlite::fromJSON(p, simplifyVector = FALSE)
    k <- vapply(m$group_parts, function(x) x$key, character(1))
    sort(k[startsWith(k, "barrier_override_evidence/")], method = "radix")
  }
  # records lost since the build stop the export
  DBI::dbExecute(conn, sprintf("DELETE FROM %s.barrier_override_evidence", schema))
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), withr::local_tempdir()),
               "overrides of ADMS and the records they rest on disagree")
  # a build that never recorded any has no part, a group that lifted none included
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.log SET link_version = '0.83.0' WHERE watershed_group_code IN ('ADMS', 'BULK')",
    schema))
  expect_message(p <- lnk_scenario_export(conn, c(testcfg = schema),
                                          withr::local_tempdir()),
                 "no records behind the barrier overrides of ADMS, BULK, whose builds \\(link 0.83.0\\)")
  expect_identical(parts_of(p), "barrier_override_evidence/config=testcfg/part-LFRA.parquet")
  # a schema from before the table: no group has one
  DBI::dbExecute(conn, sprintf("DROP TABLE %s.barrier_override_evidence", schema))
  DBI::dbExecute(conn, sprintf("UPDATE %s.log SET link_version = '0.83.0'", schema))
  expect_message(p <- lnk_scenario_export(conn, c(testcfg = schema),
                                          withr::local_tempdir()),
                 "overrides of ADMS, BULK, LFRA, whose")
  expect_length(parts_of(p), 0L)
})

test_that("an evidence table from before lift_rule is read as its migration fills it", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  DBI::dbExecute(conn, sprintf(
    "ALTER TABLE %s.barrier_override_evidence DROP COLUMN lift_rule", schema))
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.barrier_override_evidence SET evidence = 'habitat' WHERE evidence_key = 'rec-b'",
    schema))
  root <- withr::local_tempdir()
  lnk_scenario_export(conn, c(testcfg = schema), root)
  e <- read_parquet_duck(file.path(
    root, "barrier_override_evidence/config=testcfg/part-ADMS.parquet"))
  expect_identical(names(e), names(link:::cols_barrier_override_evidence))
  expect_identical(e$lift_rule[match(c("lnk_000009", "rec-b"), e$evidence_key)], c("own", "habitat"))
})

test_that("a column list that could not be read stops the export of a part", {
  # an empty list would otherwise read as a table from before lift_rule
  none <- data.frame(table_name = character(0), column_name = character(0))
  testthat::local_mocked_bindings(
    .lnk_table_exists = function(...) TRUE,
    .lnk_schema_columns = function(...) none, .package = "link")
  testthat::local_mocked_bindings(
    dbGetQuery = function(...) stop("a part was read"), .package = "DBI")
  for (t in names(link:::.lnk_export_group_tables())) {
    expect_error(link:::.lnk_export_group_rows(NULL, "fresh_x", t, "ADMS"),
                 "the columns of fresh_x.* could not be read")
  }
})

test_that("evidence that disagrees with the overrides is refused", {
  ov <- data.frame(blue_line_key = c(10L, 10L), downstream_route_measure = c(50, 60.1),
                   species_code = c("CH", "CO"))
  rec <- function(o, e, v = "0.84.0") link:::.lnk_export_evidence_recorded(o, e, "ADMS", v)
  expect_true(rec(ov, ov[c(1, 2, 2), ]))
  expect_true(rec(ov[0, ], ov[0, ]))
  # a build from before 0.84.0 recorded none, whether it lifted any or not
  for (v in c("0.83.0", NA)) {
    expect_false(rec(ov, ov[0, ], v))
    expect_false(rec(ov, NULL, v))
    expect_false(rec(ov[0, ], ov[0, ], v))
    expect_error(rec(ov, ov[1, ], v), "disagree")
  }
  # from 0.84.0 on, rows that are gone are lost, not never recorded
  for (v in c("0.84.0", "0.129.3")) {
    expect_error(rec(ov, ov[0, ], v), "2 override\\(s\\) with no record")
    expect_error(rec(ov, NULL, v), "no barrier_override_evidence table")
    expect_error(rec(ov[0, ], NULL, v), "no barrier_override_evidence table")
  }
  expect_error(rec(ov, ov[1, ]), "ADMS.*1 override\\(s\\) with no record, 0 recorded")
  expect_error(rec(ov[1, ], ov), "0 override\\(s\\) with no record, 1 recorded")
  expect_error(rec(ov[0, ], ov), "2 recorded with no override")
  near <- ov
  near$downstream_route_measure[2] <- 60.1 + 1e-12
  expect_error(rec(ov, near), "disagree")
})

test_that("every column of every per-group table has a Parquet form", {
  for (t in names(link:::.lnk_export_group_tables())) {
    spec <- link:::.lnk_export_group_spec(t)
    tab <- link:::.lnk_export_group_tables()[[t]]
    expect_identical(vapply(spec, function(x) x$name, ""), names(tab$cols), info = t)
    expect_true(all(tab$order %in% names(tab$cols)), info = t)
  }
  expect_identical(link:::.lnk_export_group_col("d", "date"),
                   list(select = "d", parquet = "date", load = "d::date"))
  expect_identical(names(link:::.lnk_export_walk_tables()), c("barriers", "barrier_overrides"))
})

test_that("re-exporting one config keeps the other's per-group parts", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  s2 <- paste0(schema, "_g")
  withr::defer(DBI::dbExecute(conn, sprintf(
    "DROP SCHEMA IF EXISTS %s CASCADE", s2)))
  link:::.lnk_log_create_tables(conn, s2)
  export_copy_barriers(conn, schema, s2)
  for (t in c("streams", "streams_habitat_bt", "streams_habitat_co")) {
    DBI::dbExecute(conn, sprintf(
      "CREATE TABLE %s.%s AS SELECT * FROM %s.%s", s2, t, schema, t))
  }
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log SELECT * FROM %s.log WHERE run_id <> 'r0'", s2, schema))
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.log SET config_name = 'cfg2', run_uid = NULL,
                        schema_persist = '%s', run_id = run_id || '_b'",
    s2, s2))

  lnk_scenario_export(conn, c(cfg2 = s2), root)
  p <- lnk_scenario_export(conn, c(testcfg = schema), root)
  m <- jsonlite::fromJSON(p, simplifyVector = FALSE)
  cfgs <- vapply(m$group_parts, function(x) x$config, character(1))
  expect_identical(sum(cfgs == "cfg2"), 9L)
  expect_identical(sum(cfgs == "testcfg"), 9L)
  # a kept per-group part changed on disk: refuse rather than publish it
  k <- m$group_parts[[which(cfgs == "cfg2")[1]]]$key
  write("x", file.path(root, k), append = TRUE)
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root),
               "missing or changed")
})

test_that("the regressions judgement names a dropped per-group part", {
  gpart <- function(cf, t, w) {
    list(config = cf, dataset = paste0("habitat/fwa/v1/", t), wsg = w)
  }
  cfg <- list(list(config = "a", runs = list()))
  old <- list(parts = list(), configs = cfg,
              group_parts = list(gpart("a", "barriers", "ADMS"),
                                 gpart("a", "barriers", "BULK")))
  new <- list(parts = list(), configs = cfg,
              group_parts = list(gpart("a", "barriers", "ADMS")))
  got <- link:::.lnk_manifest_regressions(old, new, "a")
  expect_length(got, 1L)
  expect_match(got, "drops 1 per-group part\\(s\\) \\(habitat/fwa/v1/barriers:BULK\\)")
  # a manifest from before per-group parts holds none to lose
  pre <- old
  pre$group_parts <- NULL
  expect_length(link:::.lnk_manifest_regressions(pre, new, "a"), 0L)
})

test_that("the export ships the dependency map, replaced on every export", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()

  p <- lnk_scenario_export(conn, c(testcfg = schema), root, wsgs = "ADMS")
  m <- jsonlite::fromJSON(p, simplifyVector = FALSE)
  d <- m$dependencies
  expect_identical(d$key, "dependencies/rule=line.parquet")
  expect_identical(d$rule, "line")
  expect_identical(as.integer(d$rows), 2L)
  f <- file.path(root, d$key)
  expect_identical(unname(tools::md5sum(f)), d$md5)
  got <- read_parquet_duck(f)
  # province-wide, whatever groups the export named
  expect_identical(got, data.frame(wsg = c("ADMS", "LFRA"),
                                   dep = c("LFRA", "ADMS")))
  expect_identical(d$fwa$table, "fixture")
  # not a write-once file: it follows FWA
  expect_false(d$key %in% vapply(m$files, function(x) x$key, character(1)))

  # FWA moved: the next export replaces it
  local_mocked_bindings(.lnk_wsg_deps_line = function(conn, fwa = NULL) {
    data.frame(wsg = "ADMS", dep = "BULK")
  })
  p <- lnk_scenario_export(conn, c(testcfg = schema), root, wsgs = "ADMS")
  m2 <- jsonlite::fromJSON(p, simplifyVector = FALSE)
  expect_identical(as.integer(m2$dependencies$rows), 1L)
  expect_identical(read_parquet_duck(f), data.frame(wsg = "ADMS", dep = "BULK"))
})

test_that("an export whose dependency map fails leaves the root as it was", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  p <- lnk_scenario_export(conn, c(testcfg = schema), root)
  before <- tools::md5sum(p)
  local_mocked_bindings(.lnk_wsg_deps_line = function(conn, fwa = NULL) {
    stop("FWA gave no line-rule dependency pairs; refusing an empty map",
         call. = FALSE)
  })
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root),
               "no line-rule dependency pairs")
  expect_identical(tools::md5sum(p), before)
  expect_true(file.exists(file.path(root, "dependencies/rule=line.parquet")))
})

test_that("an export from a database whose FWA lacks a held group is refused", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  local_mocked_bindings(.lnk_export_fwa_groups = function(conn) c("ADMS", "BULK"))
  expect_error(lnk_scenario_export(conn, c(testcfg = schema),
                                   withr::local_tempdir()),
               "FWA holds no segments of LFRA")
  # a group holding barriers only (no build exported) counts too
  local_mocked_bindings(.lnk_export_fwa_groups = function(conn) {
    c("ADMS", "BULK", "LFRA")
  })
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.barriers (id_barrier, watershed_group_code, barrier_source)
     VALUES ('X-1', 'KOTL', 'FALLS')", schema))
  expect_error(lnk_scenario_export(conn, c(testcfg = schema),
                                   withr::local_tempdir()),
               "FWA holds no segments of KOTL")
})

test_that("the map must cover every BC group, and records the groups it covers", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  # link's own list of groups and fresh's outlets agree
  req <- link:::.lnk_export_fwa_required()
  expect_length(req, 246L)
  expect_setequal(req, fresh::frs_wsg_outlets()$watershed_group_code)

  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  p <- lnk_scenario_export(conn, c(testcfg = schema), withr::local_tempdir())
  m <- jsonlite::fromJSON(p, simplifyVector = FALSE)
  expect_identical(unlist(m$dependencies$groups), c("ADMS", "BULK", "LFRA"))
  # a BC group outside what this export holds, missing from FWA, refuses
  local_mocked_bindings(.lnk_export_fwa_required = function() {
    c("ADMS", "BULK", "LFRA", "KOTL")
  })
  expect_error(lnk_scenario_export(conn, c(testcfg = schema),
                                   withr::local_tempdir()),
               "FWA holds no segments of KOTL")
})
