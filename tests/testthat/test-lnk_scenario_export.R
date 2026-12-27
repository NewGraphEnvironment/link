# Habitat export (#308)

test_that("the column contract parses and names every documented column", {
  cols <- link:::.lnk_export_cols()
  expect_identical(names(cols)[1:3], c("blue_line_key",
                                       "downstream_route_measure",
                                       "upstream_route_measure"))
  expect_true(all(cols %in% c("integer", "double", "string", "logical")))
  expect_true(all(c("mad_m3s", "mad_m3s_source", "accessible", "spawning",
                    "rearing", "lake_rearing", "wetland_rearing",
                    "accessible_ratio_gradient", "spawning_ratio_cw",
                    "spawning_ratio_mad", "spawning_ratio_gradient",
                    "rearing_ratio_cw", "rearing_ratio_mad",
                    "rearing_ratio_gradient") %in% names(cols)))
  expect_false(anyDuplicated(names(cols)) > 0)
})

test_that("conform refuses a wrong type, a reordered column and an NA flag", {
  cols <- c(a = "integer", accessible = "logical")
  ok <- data.frame(a = 1L, accessible = TRUE)
  # the key and flag checks need the real names; test type/order only here
  expect_error(link:::.lnk_export_conform(data.frame(a = 1, accessible = TRUE),
                                          cols), "wrong type")
  expect_error(link:::.lnk_export_conform(ok[2:1], cols), "column contract")
})

test_that("rows join on the full key, read FALSE for an absent species, and ratio on logged thresholds", {
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)

  adms <- link:::.lnk_export_rows(conn, schema, "ADMS", "BT",
                                  export_run(conn, schema, "ADMS"))
  # two segments, not four: BULK shares id_segment 1 and 2
  expect_identical(nrow(adms), 2L)
  expect_identical(adms$spawning, c(TRUE, FALSE))
  expect_identical(adms$mad_m3s, c(0.5, 0.5))
  expect_identical(adms$mad_m3s_source, c("modelled", "modelled"))
  expect_equal(adms$spawning_ratio_cw, c(4 / 2, NA))
  expect_equal(adms$spawning_ratio_mad, c(0.5 / 0.25, 0.5 / 0.25))
  expect_equal(adms$spawning_ratio_gradient, c(0.02 / 0.05, 0.20 / 0.05))
  expect_equal(adms$rearing_ratio_gradient, c(0.02 / 0.10, 0.20 / 0.10))
  expect_equal(adms$accessible_ratio_gradient, c(0.02 / 0.25, 0.20 / 0.25))
  # a blank threshold in the logged text snapshot is NULL, not 0
  expect_true(all(is.na(adms$rearing_ratio_cw)))

  # recomputed barrier flag from streams_access, beside the classified flag
  expect_identical(adms$has_barriers_dnstr, c(FALSE, TRUE))
  # the access code as persisted: 2 (species recorded upstream) survives (#423)
  expect_identical(adms$access, c(2L, 0L))
  # the mapping code's second token; a blocked segment's empty code is NA,
  # never "" (#630)
  expect_identical(adms$mapping_code_barrier, c("ASSESSED", NA))

  bulk <- link:::.lnk_export_rows(conn, schema, "BULK", "CO",
                                  export_run(conn, schema, "BULK"))
  expect_identical(nrow(bulk), 2L)
  for (f in c("accessible", "spawning", "rearing", "lake_rearing",
              "wetland_rearing")) {
    expect_identical(bulk[[f]], c(FALSE, FALSE), info = f)
  }
  expect_identical(bulk$mad_m3s, c(40, NA))
  # no streams_access column for CO: NA, not FALSE
  expect_true(all(is.na(bulk$has_barriers_dnstr)))
  expect_true(is.integer(bulk$access) && all(is.na(bulk$access)))
  # nor a mapping_code_co column: NA text
  expect_identical(bulk$mapping_code_barrier, c(NA_character_, NA_character_))

  # a build that logged no thresholds gives NA ratios, not a fallback
  lfra <- link:::.lnk_export_rows(conn, schema, "LFRA", "BT",
                                  export_run(conn, schema, "LFRA"))
  expect_true(is.na(lfra$spawning_ratio_cw))
  expect_equal(lfra$accessible_ratio_gradient, 0.01 / 0.25)
  expect_identical(lfra$wetland_rearing, TRUE)
  # the column exists and the group has no row in it
  expect_identical(lfra$mapping_code_barrier, NA_character_)

  # a build with no mapping codes at all
  DBI::dbExecute(conn, sprintf("DROP TABLE %s.streams_mapping_code", schema))
  adms <- link:::.lnk_export_rows(conn, schema, "ADMS", "BT",
                                  export_run(conn, schema, "ADMS"))
  expect_identical(adms$mapping_code_barrier, c(NA_character_, NA_character_))
  expect_identical(adms$access, c(2L, 0L))
})

test_that("an older crate, without the barrier column, is refused by version (#630)", {
  local_mocked_bindings(packageVersion = function(pkg, ...) {
    package_version("0.25.0")
  }, .package = "utils")
  expect_error(link:::.lnk_export_spec(), "install crate 0.26.0 or later")
})

test_that("a species with no habitat rows for the group is refused, not read as FALSE", {
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  expect_error(link:::.lnk_export_rows(conn, schema, "ADMS", "CO",
                                       export_run(conn, schema, "ADMS")),
               "has no rows for it")
  expect_error(link:::.lnk_export_rows(conn, schema, "ADMS", "SK",
                                       export_run(conn, schema, "ADMS")),
               "has no rows for it")
})

test_that("a fanned-out discharge join is refused", {
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.discharge VALUES (101, 0.6)", schema))
  expect_error(
    link:::.lnk_export_rows(conn, schema, "ADMS", "BT",
                            export_run(conn, schema, "ADMS")),
    "fanned out")
})

# A filled build over the export fixture (link#681). The fixture's lines are not
# Freshwater Atlas lines, so the filled subquery is a stand-in over its
# discharge table: scoped to the group's lines as the real one is, doubled for
# wet so the two sources differ, and counted by a sequence each time the
# database reads it. The R function can be called once and its SQL pasted into
# every species' query, so its calls are not what is counted. ADMS gains CO,
# so one group has two species.
local_export_filled <- function(conn, schema, env = parent.frame()) {
  DBI::dbExecute(conn, sprintf("CREATE SEQUENCE %s.reads", schema))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.streams_habitat_co VALUES
       (1, 'ADMS', true, false, true, false, false),
       (2, 'ADMS', false, false, false, false, false)", schema))
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.log SET discharge_fill = true, discharge_source = 'wet',
            species = CASE WHEN run_id = 'r1' THEN '{BT,CO}' ELSE species END",
    schema))
  testthat::local_mocked_bindings(
    .lnk_discharge_sql = function(wsg = NULL, fill = FALSE, lines = NULL,
                                  source = "fwapg") {
      if (!isTRUE(fill)) {
        return(sprintf("(SELECT linear_feature_id, mad_m3s,
                                'modelled'::text AS mad_m3s_source
                           FROM %s.discharge)", schema))
      }
      sprintf(
        "(WITH n AS MATERIALIZED (SELECT nextval('%1$s.reads') AS i)
          SELECT d.linear_feature_id, d.mad_m3s * %2$d AS mad_m3s,
                 'fill_upstream'::text AS mad_m3s_source
            FROM %1$s.discharge d CROSS JOIN n
           WHERE d.linear_feature_id IN (
             SELECT linear_feature_id FROM %1$s.streams
              WHERE watershed_group_code = '%3$s'))",
        schema, if (identical(source, "wet")) 2L else 1L, wsg)
    },
    .package = "link", .env = env)
}

# How many times the filled discharge was read.
filled_reads <- function(conn, schema) {
  r <- DBI::dbGetQuery(conn, sprintf(
    "SELECT last_value::integer AS n, is_called FROM %s.reads", schema))
  if (r$is_called) r$n else 0L
}

# The export's own temp tables still on the connection.
staged_left <- function(conn) {
  DBI::dbGetQuery(conn,
    "SELECT relname FROM pg_class
      WHERE relnamespace = pg_my_temp_schema()
        AND relname LIKE 'zz\\_lnk\\_export\\_%' AND relkind = 'r'")$relname
}

part_mad <- function(root, config, species, code) {
  x <- read_parquet_duck(file.path(root, sprintf(
    "segment/config=%s/species=%s/part-%s.parquet", config, species, code)))
  x[order(x$watershed_group_code, x$downstream_route_measure),
    c("watershed_group_code", "mad_m3s", "mad_m3s_source")]
}

test_that("an export reads a group's filled discharge once for all its species (#681)", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  local_export_filled(conn, schema)
  root <- withr::local_tempdir()

  lnk_scenario_export(conn, c(testcfg = schema), root, wsgs = "ADMS")
  expect_identical(filled_reads(conn, schema), 1L)
  for (sp in c("BT", "CO")) {
    m <- part_mad(root, "testcfg", sp, "100")
    expect_equal(m$mad_m3s, c(1, 1), info = sp)
    expect_identical(m$mad_m3s_source, rep("fill_upstream", 2), info = sp)
  }
  expect_length(staged_left(conn), 0L)
})

test_that("groups sharing a species each get their own filled discharge (#681)", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  local_export_filled(conn, schema)
  root <- withr::local_tempdir()

  lnk_scenario_export(conn, c(testcfg = schema), root)
  m <- part_mad(root, "testcfg", "BT", "100")
  expect_identical(m$watershed_group_code, c("ADMS", "ADMS", "LFRA"))
  expect_equal(m$mad_m3s, c(1, 1, 0.04))
  # three groups: BULK's too, once each
  expect_identical(filled_reads(conn, schema), 3L)
})

test_that("two configs that fill from different sources keep them apart (#681)", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  local_export_filled(conn, schema)
  s2 <- paste0(schema, "_b")
  withr::defer(DBI::dbExecute(conn, sprintf(
    "DROP SCHEMA IF EXISTS %s CASCADE", s2)))
  link:::.lnk_log_create_tables(conn, s2)
  export_copy_barriers(conn, schema, s2)
  for (t in c("streams", "streams_habitat_bt", "streams_habitat_co")) {
    DBI::dbExecute(conn, sprintf(
      "CREATE TABLE %s.%s AS SELECT * FROM %s.%s", s2, t, schema, t))
  }
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log SELECT * FROM %s.log WHERE run_id = 'r1'", s2, schema))
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.log SET config_name = 'cfg2', run_uid = NULL,
            discharge_source = 'fwapg', schema_persist = '%s',
            run_id = run_id || '_b'", s2, s2))
  root <- withr::local_tempdir()

  lnk_scenario_export(conn, c(testcfg = schema, cfg2 = s2), root, wsgs = "ADMS")
  expect_equal(part_mad(root, "testcfg", "BT", "100")$mad_m3s, c(1, 1))
  expect_equal(part_mad(root, "cfg2", "BT", "100")$mad_m3s, c(0.5, 0.5))
  expect_identical(filled_reads(conn, schema), 2L)
})

test_that("a filled read keeps the fan-out refusal, stands alone, and leaves nothing (#681)", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  local_export_filled(conn, schema)
  run <- export_run(conn, schema, "ADMS")

  # called on its own, a filled build reads through a table of its own
  got <- link:::.lnk_export_rows(conn, schema, "ADMS", "BT", run)
  expect_equal(got$mad_m3s, c(1, 1))
  expect_length(staged_left(conn), 0L)

  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.discharge VALUES (101, 0.6)", schema))
  expect_error(link:::.lnk_export_rows(conn, schema, "ADMS", "BT", run),
               "fanned out")
  expect_length(staged_left(conn), 0L)

  # an export that fails after its first species drops its tables too
  DBI::dbExecute(conn, sprintf(
    "DELETE FROM %s.discharge WHERE mad_m3s = 0.6", schema))
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.log SET species = '{BT,SK}' WHERE run_id = 'r1'", schema))
  expect_error(lnk_scenario_export(conn, c(testcfg = schema),
                                   withr::local_tempdir(), wsgs = "ADMS"),
               "has no rows for it")
  expect_length(staged_left(conn), 0L)
})

test_that("a filled read keeps nested loops out of its own query only (#681)", {
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  local_export_filled(conn, schema)
  run <- export_run(conn, schema, "ADMS")
  unfilled <- run
  unfilled$discharge_fill <- FALSE
  setting <- function() {
    as.character(DBI::dbGetQuery(conn, "SELECT current_setting('enable_nestloop') AS v")$v)
  }
  # the setting in force when the rows are read
  seen <- NULL
  real <- DBI::dbGetQuery
  local_mocked_bindings(dbGetQuery = function(conn, statement, ...) {
    if (grepl("AS has_barriers_dnstr", statement, fixed = TRUE)) {
      seen <<- real(conn, "SELECT current_setting('enable_nestloop') AS v")$v
    }
    real(conn, statement, ...)
  }, .package = "DBI")
  link:::.lnk_export_rows(conn, schema, "ADMS", "BT", run)
  expect_identical(seen, "off")
  expect_identical(setting(), "on")
  link:::.lnk_export_rows(conn, schema, "ADMS", "BT", unfilled)
  expect_identical(seen, "on")

  # the caller's own value comes back, after an error too
  DBI::dbExecute(conn, "SET enable_nestloop = off")
  link:::.lnk_export_rows(conn, schema, "ADMS", "BT", run)
  expect_identical(setting(), "off")
  DBI::dbExecute(conn, "SET enable_nestloop = on")
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.discharge VALUES (101, 0.6)", schema))
  expect_error(link:::.lnk_export_rows(conn, schema, "ADMS", "BT", run),
               "fanned out")
  expect_identical(setting(), "on")
})

test_that("a build that does not fill joins the discharge table as it is (#681)", {
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  staged <- 0L
  local_mocked_bindings(.lnk_export_discharge_stage = function(...) {
    staged <<- staged + 1L
    stop("staged")
  })
  adms <- link:::.lnk_export_rows(conn, schema, "ADMS", "BT",
                                  export_run(conn, schema, "ADMS"))
  expect_equal(adms$mad_m3s, c(0.5, 0.5))
  expect_identical(staged, 0L)
})

test_that("the export writes one part per drainage, md5s that match, and FALSE for an unmodelled species", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  # two builds carry an acc token, one predates them (#414)
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.log SET token_acc = 'acc-v6', token_cut = 'cut-full-top'
      WHERE run_id IN ('r1', 'r2')", schema))

  p <- lnk_scenario_export(conn, c(testcfg = schema), root)
  m <- jsonlite::fromJSON(p, simplifyVector = FALSE)
  keys <- vapply(m$parts, function(x) x$key, character(1))
  # a part only where a group modelled the species
  expect_setequal(keys, c(
    "segment/config=testcfg/species=BT/part-100.parquet",
    "segment/config=testcfg/species=CO/part-400.parquet"))
  for (x in m$parts) {
    f <- file.path(root, x$key)
    expect_identical(unname(tools::md5sum(f)), x$md5, info = x$key)
    expect_identical(as.numeric(file.size(f)), as.numeric(x$bytes))
    expect_identical(nrow(read_parquet_duck(f)), as.integer(x$rows))
  }
  fraser <- read_parquet_duck(file.path(
    root, "segment/config=testcfg/species=BT/part-100.parquet"))
  expect_identical(fraser$watershed_group_code, c("ADMS", "ADMS", "LFRA"))
  expect_identical(names(fraser), names(link:::.lnk_export_cols()))
  skeena <- read_parquet_duck(file.path(
    root, "segment/config=testcfg/species=CO/part-400.parquet"))
  expect_identical(nrow(skeena), 2L)
  expect_false(any(skeena$accessible | skeena$spawning | skeena$rearing))

  cf <- m$configs[[1]]
  expect_identical(cf$config, "testcfg")
  expect_identical(unlist(cf$wsgs), c("ADMS", "BULK", "LFRA"))
  expect_identical(unlist(cf$species), c("BT", "CO"))
  expect_identical(cf$thresholds_logged[["sha256:A"]], TRUE)
  expect_identical(cf$thresholds_logged[["sha256:B"]], FALSE)
  # the acc rule behind access code 2, summarised per config (#423)
  expect_identical(unlist(cf$tokens$acc), "acc-v6")
  expect_identical(unlist(cf$tokens$cut), "cut-full-top")
  expect_length(cf$tokens$grad, 0L)
  expect_identical(cf$tokens$untokened$acc, 1L)
  expect_identical(cf$tokens$untokened$grad, 3L)
  expect_match(cf$bundles[[1]]$reason, "no config named")
  expect_true(all(vapply(cf$runs, function(r) is.null(r$model), logical(1))))
  # only the recompute after ADMS's build is part of it
  adms <- Filter(function(r) r$watershed_group_code == "ADMS", cf$runs)[[1]]
  expect_identical(unlist(adms$recompute_keys),
                   "provenance/recompute_id=rc1")
  expect_true(file.exists(file.path(
    root, "provenance/recompute_id=rc1/log_recompute.parquet")))
  expect_false(dir.exists(file.path(root, "provenance/recompute_id=rc0")))
  fk <- vapply(m$files, function(x) x$key, character(1))
  for (x in m$files) {
    expect_identical(unname(tools::md5sum(file.path(root, x$key))), x$md5,
                     info = x$key)
  }
  expect_true("provenance/run_uid=U1/run_id=r1/log.parquet" %in% fk)
})

test_that("provenance is keyed by run_uid, or by run_id outside a dispatch, and is written once", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()

  p <- lnk_scenario_export(conn, c(testcfg = schema), root)
  # one directory per build, under its dispatch where it had one
  r1 <- read_parquet_duck(file.path(
    root, "provenance/run_uid=U1/run_id=r1/log.parquet"))
  expect_identical(r1$run_id, "r1")
  r3 <- read_parquet_duck(file.path(root, "provenance/run_id=r3/log.parquet"))
  expect_identical(r3$run_id, "r3")
  inp <- read_parquet_duck(file.path(
    root, "provenance/run_uid=U1/run_id=r1/log_input.parquet"))
  expect_identical(inp$run_id, "r1")
  thr <- read_parquet_duck(file.path(root, paste0(
    "provenance/", link:::.lnk_hash_key("sha256:A"),
    "/log_parameters_habitat_thresholds.parquet")))
  expect_identical(thr$species_code, "BT")
  m <- jsonlite::fromJSON(p, simplifyVector = FALSE)
  pk <- vapply(m$configs[[1]]$runs, function(x) x$provenance_key, character(1))
  expect_setequal(pk, c("provenance/run_uid=U1/run_id=r1",
                        "provenance/run_uid=U1/run_id=r2",
                        "provenance/run_id=r3"))

  # the same build exports again cleanly...
  expect_no_error(lnk_scenario_export(conn, c(testcfg = schema), root))
  # ...but a changed record of it does not overwrite the published one
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.log SET notes = 'edited' WHERE run_id = 'r3'", schema))
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root),
               "different content")
})

test_that("a group with no finished build of the config is refused", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.streams VALUES
       (1, 'BABL', 401, 1000, 40, 2, 3.0, 'MODELLED', 0.03, 0, 60, 60)",
    schema))

  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root,
                                   wsgs = "BABL"), "BABL in .*\\(no log row\\)")
  expect_message(lnk_scenario_export(conn, c(testcfg = schema), root),
                 "BABL: no log row")
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root,
                                   wsgs = "ZZZZ"), "not in streams")

  # a newer build under another config supersedes the one we would export
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log (run_id, watershed_group_code, date_start, date_end,
                         config_name, config_hash)
     VALUES ('r4', 'LFRA', '2026-10-05T00:00:00Z', '2026-10-05T01:00:00Z',
             'othercfg', 'sha256:C')", schema))
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root,
                                   wsgs = "LFRA"), "latest build is config")

  # an unfinished latest build is refused even under the right config
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log (run_id, watershed_group_code, date_start,
                         config_name, config_hash)
     VALUES ('r5', 'ADMS', '2026-10-06T00:00:00Z', 'testcfg', 'sha256:A')",
    schema))
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root,
                                   wsgs = "ADMS"), "did not finish")

  # a build logged against another persist schema is not this schema's
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.log SET schema_persist = 'elsewhere' WHERE run_id = 'r2'",
    schema))
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root,
                                   wsgs = "BULK"), "logged schema 'elsewhere'")
})

test_that("two schemas for one config may not hold the same group, and shared segmentation is checked", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  expect_error(
    lnk_scenario_export(conn, c(testcfg = schema, testcfg = schema), root),
    "more than one schema")

  s2 <- paste0(schema, "_b")
  withr::defer(DBI::dbExecute(conn, sprintf(
    "DROP SCHEMA IF EXISTS %s CASCADE", s2)))
  link:::.lnk_log_create_tables(conn, s2)
  export_copy_barriers(conn, schema, s2)
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.streams AS SELECT * FROM %s.streams", s2, schema))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log SELECT * FROM %s.log WHERE run_id <> 'r0'", s2, schema))
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.log SET config_name = 'cfg2', run_uid = NULL,
                        schema_persist = '%s', run_id = run_id || '_b'",
    s2, s2))
  for (t in c("streams_habitat_bt", "streams_habitat_co")) {
    DBI::dbExecute(conn, sprintf(
      "CREATE TABLE %s.%s AS SELECT * FROM %s.%s", s2, t, schema, t))
  }
  expect_no_error(lnk_scenario_export(
    conn, c(testcfg = schema, cfg2 = s2), root, shared_segmentation = TRUE))
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.streams SET length_metre = 99
      WHERE watershed_group_code = 'ADMS' AND id_segment = 1", s2))
  expect_error(lnk_scenario_export(
    conn, c(testcfg = schema, cfg2 = s2), root, shared_segmentation = TRUE),
    "segmentation differs")
})

test_that("bundle files are published only when today's bundle hashes the same", {
  root <- withr::local_tempdir()
  cfg <- lnk_config("default")
  h <- link:::.lnk_config_hash(cfg)
  b <- link:::.lnk_export_bundle("default", c(h, "sha256:old"), root)
  expect_identical(b$bundles[[1]]$config_hash, h)
  f <- b$bundles[[1]]$files
  expect_gt(length(f), 0)
  for (x in f) {
    expect_identical(digest::digest(file = file.path(root, x$key),
                                    algo = "sha256"), x$sha256, info = x$key)
  }
  expect_true(any(vapply(f, function(x) x$name == "config.yaml", logical(1))))
  expect_null(b$bundles[[2]]$prefix)
  expect_match(b$bundles[[2]]$reason, "changed since the build")
})

test_that("re-exporting one config keeps the other config's parts, and refuses a changed one", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()

  s2 <- paste0(schema, "_b")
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
  cat <- lnk_catalog(p)
  expect_setequal(unique(cat$config), c("cfg2", "testcfg"))
  expect_setequal(vapply(attr(cat, "configs"), function(x) x$config,
                         character(1)), c("cfg2", "testcfg"))

  # a part of the kept config changed on disk: refuse rather than publish it
  f <- file.path(root, cat$key[cat$config == "cfg2"][1])
  write("x", f, append = TRUE)
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root),
               "missing or changed")
})

test_that("a re-export keeps the tiles of a config it does not name, drops a named one's (#335)", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()

  s2 <- paste0(schema, "_t")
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
  lnk_scenario_export(conn, c(testcfg = schema), root)

  # a stand-in tiles file per config, its sources the config's parts
  entry <- function(cf, md5s = NULL) {
    cat <- lnk_catalog(file.path(root, "manifest.json"))
    key <- link:::.lnk_tiles_key(cf)
    dir.create(dirname(file.path(root, key)), recursive = TRUE,
               showWarnings = FALSE)
    writeLines(paste("tiles of", cf), file.path(root, key))
    keys <- cat$key[cat$config == cf]
    md5s <- md5s %||% cat$md5[cat$config == cf]
    list(config = cf, key = key,
         md5 = unname(tools::md5sum(file.path(root, key))),
         sources = lapply(seq_along(md5s), function(i) {
           list(key = keys[min(i, length(keys))], md5 = md5s[i])
         }),
         build = list(contract_fingerprint = link:::.lnk_tiles_fingerprint()))
  }
  link:::.lnk_manifest_tiles_set(root, list(entry("cfg2"), entry("testcfg")))
  tl <- attr(lnk_catalog(file.path(root, "manifest.json")), "tiles")
  expect_setequal(vapply(tl, `[[`, "", "config"), c("cfg2", "testcfg"))

  # tiles from other parts than the manifest lists are refused
  expect_error(link:::.lnk_manifest_tiles_set(
    root, list(entry("cfg2", md5s = strrep("0", 32)))),
    "built from other parts")

  # re-exporting testcfg keeps cfg2's tiles and drops testcfg's, file too
  lnk_scenario_export(conn, c(testcfg = schema), root)
  tl <- attr(lnk_catalog(file.path(root, "manifest.json")), "tiles")
  expect_equal(vapply(tl, `[[`, "", "config"), "cfg2")
  expect_false(file.exists(file.path(root, link:::.lnk_tiles_key("testcfg"))))
  expect_true(file.exists(file.path(root, link:::.lnk_tiles_key("cfg2"))))

  # a kept config's tiles changed on disk, or listed beside other parts
  f <- file.path(root, link:::.lnk_tiles_key("cfg2"))
  write("x", f, append = TRUE)
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root),
               "missing or changed")
  mp <- file.path(root, "manifest.json")
  m <- jsonlite::fromJSON(mp, simplifyVector = FALSE)
  m$tiles[[1]]$md5 <- unname(tools::md5sum(f))
  m$tiles[[1]]$sources[[1]]$md5 <- strrep("f", 32)
  jsonlite::write_json(m, mp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                       null = "null", na = "null")
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root),
               "built from other parts")
  # tiles at this version's key built under another copy of its contract
  c2 <- lnk_catalog(mp)
  m$tiles[[1]]$sources <- lapply(which(c2$config == "cfg2"), function(i) {
    list(key = c2$key[i], md5 = c2$md5[i])
  })
  m$tiles[[1]]$build$contract_fingerprint <- strrep("e", 32)
  jsonlite::write_json(m, mp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                       null = "null", na = "null")
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root),
               "under another tiles contract")
})

test_that("an export of any config drops the roll-up table, entry and file (#631)", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  lnk_scenario_export(conn, c(testcfg = schema), root)
  mp <- file.path(root, "manifest.json")
  expect_identical(jsonlite::fromJSON(mp, simplifyVector = FALSE)$rollup, list())

  key <- link:::.lnk_rollup_key()
  put <- function() {
    cat <- lnk_catalog(mp)
    dir.create(dirname(file.path(root, key)), recursive = TRUE,
               showWarnings = FALSE)
    writeLines("km", file.path(root, key))
    link:::.lnk_manifest_rollup_set(root, list(
      key = key, md5 = unname(tools::md5sum(file.path(root, key))),
      sources = lapply(seq_len(nrow(cat)), function(i) {
        list(key = cat$key[i], md5 = cat$md5[i])
      }),
      build = list(contract_fingerprint = link:::.lnk_rollup_fingerprint())))
  }
  put()
  expect_length(attr(lnk_catalog(mp), "rollup"), 1L)
  # a config the table does not cover yet drops it too: it is now short of one
  s2 <- paste0(schema, "_r")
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
  # a file of another contract version goes too
  other <- file.path(root, "rollup", "v9", "x.csv")
  dir.create(dirname(other))
  writeLines("x", other)
  lnk_scenario_export(conn, c(cfg2 = s2), root)
  expect_length(attr(lnk_catalog(mp), "rollup"), 0L)
  expect_false(file.exists(file.path(root, key)))
  expect_false(file.exists(other))
  # and so does one of a config it covers
  put()
  lnk_scenario_export(conn, c(testcfg = schema), root)
  expect_length(attr(lnk_catalog(mp), "rollup"), 0L)
  expect_false(file.exists(file.path(root, key)))
})

test_that("tiles judgements: lost tiles, and tiles beside other parts (#335)", {
  parts <- list(list(config = "a", key = "pa1", md5 = "m1"),
                list(config = "a", key = "pa2", md5 = "m2"),
                list(config = "b", key = "pb", md5 = "m3"))
  ta <- list(config = "a", key = "tiles/v2/config=a.pmtiles",
             sources = list(list(key = "pa2", md5 = "m2"),
                            list(key = "pa1", md5 = "m1")))
  tb <- list(config = "b", key = "tiles/v2/config=b.pmtiles",
             sources = list(list(key = "pb", md5 = "m3"),
                            list(key = "pb2", md5 = "m4")))
  expect_length(link:::.lnk_manifest_tiles_stale(
    list(parts = parts, tiles = list(ta))), 0L)
  expect_match(link:::.lnk_manifest_tiles_stale(
    list(parts = parts, tiles = list(ta, tb))), "config 'b'")
  # the same md5s under swapped keys (species) are other parts
  swapped <- ta
  swapped$sources <- list(list(key = "pa1", md5 = "m2"),
                          list(key = "pa2", md5 = "m1"))
  expect_match(link:::.lnk_manifest_tiles_stale(
    list(parts = parts, tiles = list(swapped))), "config 'a'")
  # a config with tiles but no parts is stale too
  expect_match(link:::.lnk_manifest_tiles_stale(
    list(parts = parts[3], tiles = list(ta))), "config 'a'")

  old <- list(tiles = list(ta, tb))
  expect_length(link:::.lnk_manifest_tiles_lost(old, old, c("a", "b")), 0L)
  got <- link:::.lnk_manifest_tiles_lost(old, list(tiles = list(tb)),
                                         c("a", "b"))
  expect_equal(as.vector(got), paste("config 'a' drops its tiles",
                          "tiles/v2/config=a.pmtiles (build them: BUILD",
                          "--configs naming 'a', with --tiles)"))
  # an earlier version's key does not come back from a build, and the new
  # key does not stand in for it: the remedy says so
  t0 <- ta
  t0$key <- "tiles/v1/config=a.pmtiles"
  got <- link:::.lnk_manifest_tiles_lost(list(tiles = list(t0, tb)),
                                         list(tiles = list(ta, tb)), "a")
  expect_match(got, "tiles/v1/config=a.pmtiles \\(an earlier contract version's key")
  expect_match(got, "only LNK_PUBLISH_REPLACE=1 drops it")
  expect_false(attr(got, "later"))
  # in a root's carry-forward the same key comes back from the bucket
  expect_match(link:::.lnk_tiles_key_remedy("a", t0$key, "export"),
               "restore the file from the bucket")
  expect_match(link:::.lnk_tiles_key_remedy("a", ta$key, "export"),
               "build them again: BUILD --configs naming 'a', with --tiles")
  # a later version's key, published by a newer link, is not this link's to
  # drop: no REPLACE offered
  t9 <- ta
  t9$key <- "tiles/v9/config=a.pmtiles"
  got <- link:::.lnk_manifest_tiles_lost(list(tiles = list(t9, tb)),
                                         list(tiles = list(ta, tb)), "a")
  expect_match(got, "a later contract version's key, built by a newer link")
  expect_true(attr(got, "later"))
  # in a root's carry-forward, a later key comes back from the bucket or the
  # newer link, never by naming the config (which PUBLISH would then refuse)
  r9 <- link:::.lnk_tiles_key_remedy("a", t9$key, "export")
  expect_match(r9, "restore the file from the bucket")
  expect_no_match(r9, "name 'a' in the export")
  # only the configs asked about
  expect_length(link:::.lnk_manifest_tiles_lost(old, list(tiles = list(tb)),
                                                "b"), 0L)

  # tiles at this version's key must carry this contract's md5
  now <- link:::.lnk_tiles_fingerprint()
  ok <- c(ta, list(build = list(contract_fingerprint = now)))
  expect_length(link:::.lnk_manifest_tiles_contract_stale(list(ok)), 0L)
  old_ct <- c(ta, list(build = list(contract_fingerprint = strrep("0", 32))))
  expect_match(link:::.lnk_manifest_tiles_contract_stale(list(old_ct)),
               "export config 'a' again with BUILD --tiles")
  expect_match(link:::.lnk_manifest_tiles_contract_stale(list(ta)),
               "under another tiles contract")
  other_ver <- old_ct
  other_ver$key <- "tiles/v9/config=a.pmtiles"
  expect_length(link:::.lnk_manifest_tiles_contract_stale(list(other_ver)), 0L)

  # the reference is the released fingerprint, not the running checkout's:
  # a checkout whose code moved does not vouch for tiles built under it
  pinned <- c(ta, list(build = list(
    contract_fingerprint = link:::.lnk_tiles_fingerprint_pinned())))
  moved <- c(ta, list(build = list(contract_fingerprint = "moved")))
  local_mocked_bindings(.lnk_tiles_fingerprint = function(path) "moved")
  expect_length(link:::.lnk_manifest_tiles_contract_stale(list(pinned)), 0L)
  expect_match(link:::.lnk_manifest_tiles_contract_stale(list(moved)),
               "under another tiles contract")

  # a published key keeps one contract
  expect_length(link:::.lnk_manifest_tiles_redefined(
    list(tiles = list(ok)), list(tiles = list(ok))), 0L)
  expect_match(link:::.lnk_manifest_tiles_redefined(
    list(tiles = list(ok)), list(tiles = list(old_ct))),
    "tiles/v2/config=a.pmtiles would be filled under another tiles contract")
  expect_length(link:::.lnk_manifest_tiles_redefined(
    list(tiles = list(ok)), list(tiles = list(tb))), 0L)
  # a manifest from before tiles has none to lose
  expect_length(link:::.lnk_manifest_tiles_lost(list(), list(), "a"), 0L)
})

test_that("a log from before a column existed reads it as NA", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  DBI::dbExecute(conn, sprintf(
    "ALTER TABLE %s.log DROP COLUMN discharge_fill, DROP COLUMN run_uid,
                       DROP COLUMN discharge_source",
    schema))
  p <- lnk_scenario_export(conn, c(testcfg = schema), root)
  m <- jsonlite::fromJSON(p, simplifyVector = FALSE)
  expect_true(all(vapply(m$configs[[1]]$discharge$fill, is.null, logical(1))))
  # and a build from before #331 read fwapg
  expect_true(all(unlist(m$configs[[1]]$discharge$source) == "fwapg"))
  expect_true(file.exists(file.path(root, "provenance/run_id=r1/log.parquet")))
})

test_that("the manifest records the discharge source each build read (#331)", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.log SET discharge_source = 'wet'
      WHERE watershed_group_code = 'ADMS'", schema))
  p <- lnk_scenario_export(conn, c(testcfg = schema), root)
  d <- jsonlite::fromJSON(p, simplifyVector = FALSE)$configs[[1]]$discharge
  expect_identical(d$source$ADMS, "wet")
  expect_identical(d$source$BULK, "fwapg")
})

test_that("one-element vectors stay JSON arrays in the manifest", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  p <- lnk_scenario_export(conn, c(testcfg = schema), root, wsgs = "ADMS")
  cf <- jsonlite::fromJSON(p, simplifyVector = FALSE)$configs[[1]]
  for (f in c("wsgs", "species", "schema_persist", "run_uids",
              "config_hashes")) {
    expect_true(is.list(cf[[f]]), info = f)
  }
  expect_true(is.list(cf$runs[[1]]$species))
  expect_true(is.list(cf$runs[[1]]$recompute_keys))
})

test_that("named groups may come from different schemas of one config", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  s2 <- paste0(schema, "_c")
  withr::defer(DBI::dbExecute(conn, sprintf(
    "DROP SCHEMA IF EXISTS %s CASCADE", s2)))
  link:::.lnk_log_create_tables(conn, s2)
  export_copy_barriers(conn, schema, s2)
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.streams AS SELECT * FROM %s.streams
      WHERE watershed_group_code = 'BULK'", s2, schema))
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.streams_habitat_co AS SELECT * FROM %s.streams_habitat_co",
    s2, schema))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log SELECT * FROM %s.log WHERE run_id = 'r2'", s2, schema))
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.log SET run_id = 'r2c', schema_persist = '%s'", s2, s2))
  DBI::dbExecute(conn, sprintf(
    "DELETE FROM %s.streams WHERE watershed_group_code = 'BULK'", schema))

  p <- lnk_scenario_export(conn, c(testcfg = schema, testcfg = s2), root,
                           wsgs = c("ADMS", "BULK"))
  cf <- jsonlite::fromJSON(p, simplifyVector = FALSE)$configs[[1]]
  expect_setequal(unlist(cf$wsgs), c("ADMS", "BULK"))
  expect_setequal(unlist(cf$schema_persist), c(schema, s2))
  # a dispatch across two schemas: each build's evidence from its own schema
  expect_true(file.exists(file.path(
    root, "provenance/run_uid=U1/run_id=r2c/log.parquet")))
  # a narrower export of the same builds writes no new provenance
  expect_no_error(lnk_scenario_export(
    conn, c(testcfg = schema, testcfg = s2), root, wsgs = "ADMS",
    replace = TRUE))
  expect_no_error(lnk_scenario_export(
    conn, c(testcfg = schema, testcfg = s2), root, wsgs = c("ADMS", "BULK")))
  expect_error(lnk_scenario_export(conn, c(testcfg = schema, testcfg = s2),
                                   root, wsgs = "ZZZZ"), "not in streams")
})

test_that("a failed export leaves the previous parts and manifest in place", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  p <- lnk_scenario_export(conn, c(testcfg = schema), root)
  before <- readLines(p)
  DBI::dbExecute(conn, sprintf(
    "DELETE FROM %s.streams_habitat_bt WHERE watershed_group_code = 'LFRA'",
    schema))
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root),
               "has no rows for it")
  expect_identical(readLines(p), before)
  cat <- lnk_catalog(p)
  expect_true(all(unname(tools::md5sum(cat$href)) == cat$md5))
  expect_false(dir.exists(file.path(root, ".staging")))
})

test_that("write-once compares records, not bytes", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  lnk_scenario_export(conn, c(testcfg = schema), root)
  f <- file.path(root, "provenance/run_id=r3/log.parquet")
  expect_true(file.exists(f))

  # the same record in other bytes (another writer, another version)
  con <- DBI::dbConnect(duckdb::duckdb())
  DBI::dbExecute(con, sprintf(
    "COPY (SELECT * FROM read_parquet(%s)) TO %s (FORMAT parquet,
                                                   COMPRESSION snappy)",
    DBI::dbQuoteString(con, f), DBI::dbQuoteString(con, paste0(f, ".x"))))
  DBI::dbDisconnect(con, shutdown = TRUE)
  file.rename(paste0(f, ".x"), f)
  md5 <- unname(tools::md5sum(f))

  # and a log column added since the record was written
  DBI::dbExecute(conn, sprintf("ALTER TABLE %s.log ADD COLUMN later text",
                               schema))
  expect_no_error(lnk_scenario_export(conn, c(testcfg = schema), root))
  expect_identical(unname(tools::md5sum(f)), md5)

  # a filled-in new column is a changed record
  DBI::dbExecute(conn, sprintf("UPDATE %s.log SET later = 'x'", schema))
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root),
               "different content")
})

test_that("the source_artifact snapshot is stored by content, outside the run", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  skip_if_not(link:::.lnk_table_exists(conn, link:::.lnk_artifact_table()))
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  p <- lnk_scenario_export(conn, c(testcfg = schema), root)
  cf <- jsonlite::fromJSON(p, simplifyVector = FALSE)$configs[[1]]
  k <- cf$discharge$source_artifact_snapshot
  expect_match(k, "^provenance/source_artifact/[0-9a-f]{32}\\.parquet$")
  expect_identical(unname(tools::md5sum(file.path(root, k))),
                   sub("^.*/([0-9a-f]{32})\\.parquet$", "\\1", k))
  expect_false(file.exists(file.path(root,
                                     "provenance/run_uid=U1/source_artifact.parquet")))
})

test_that("a named group is taken from the schema holding its build of the config", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  # a second schema holds ADMS too, but as another config's build
  s2 <- paste0(schema, "_d")
  withr::defer(DBI::dbExecute(conn, sprintf(
    "DROP SCHEMA IF EXISTS %s CASCADE", s2)))
  link:::.lnk_log_create_tables(conn, s2)
  export_copy_barriers(conn, schema, s2)
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.streams AS SELECT * FROM %s.streams
      WHERE watershed_group_code = 'ADMS'", s2, schema))
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log (run_id, watershed_group_code, date_start, date_end,
                         config_name, config_hash)
     VALUES ('x1', 'ADMS', '2026-10-01T00:00:00Z', '2026-10-01T01:00:00Z',
             'othercfg', 'sha256:B')", s2))
  p <- lnk_scenario_export(conn, c(testcfg = schema, testcfg = s2), root,
                           wsgs = "ADMS")
  cf <- jsonlite::fromJSON(p, simplifyVector = FALSE)$configs[[1]]
  expect_identical(unlist(cf$schema_persist), schema)
  # held, but by no schema as a finished build of the config: refused
  DBI::dbExecute(conn, sprintf(
    "DELETE FROM %s.log WHERE watershed_group_code = 'ADMS'", schema))
  expect_error(lnk_scenario_export(conn, c(testcfg = schema, testcfg = s2),
                                   root, wsgs = "ADMS"),
               "cannot export ADMS in .*(no log row|latest build is config)")
})

test_that("skipped groups are a JSON object, empty or not, and the export is dated", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  p <- lnk_scenario_export(conn, c(testcfg = schema), root)
  expect_match(paste(readLines(p), collapse = "\n"), '"skipped": \\{\\}')
  cf <- jsonlite::fromJSON(p, simplifyVector = FALSE)$configs[[1]]
  expect_match(cf$exported, "^\\d{4}-\\d{2}-\\d{2}T.*Z$")
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.streams VALUES
       (1, 'BABL', 401, 1000, 40, 2, 3.0, 'MODELLED', 0.03, 0, 60, 60)",
    schema))
  p <- suppressMessages(lnk_scenario_export(conn, c(testcfg = schema), root))
  cf <- jsonlite::fromJSON(p, simplifyVector = FALSE)$configs[[1]]
  expect_identical(cf$skipped$BABL, paste0(schema, ": no log row"))
})

test_that("an export that would drop a group or species the root holds is refused", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  p <- lnk_scenario_export(conn, c(testcfg = schema), root)
  before <- readLines(p)
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root,
                                   wsgs = "ADMS"), "drops 2 group:species")
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), root,
                                   species = "BT"), "BULK:CO")
  expect_identical(readLines(p), before)
  p <- lnk_scenario_export(conn, c(testcfg = schema), root, wsgs = "ADMS",
                           replace = TRUE)
  expect_identical(lnk_catalog(p)$wsgs, "ADMS")
})

test_that("skipped lists only groups no schema exported, keyed by group", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  # s2 holds ADMS as another config's build, and an unlogged BABL;
  # schema also holds an unlogged BABL
  s2 <- paste0(schema, "_e")
  withr::defer(DBI::dbExecute(conn, sprintf(
    "DROP SCHEMA IF EXISTS %s CASCADE", s2)))
  link:::.lnk_log_create_tables(conn, s2)
  export_copy_barriers(conn, schema, s2)
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.streams AS SELECT * FROM %s.streams
      WHERE watershed_group_code = 'ADMS'", s2, schema))
  for (sch in c(schema, s2)) {
    DBI::dbExecute(conn, sprintf(
      "INSERT INTO %s.streams (id_segment, watershed_group_code,
                               blue_line_key, downstream_route_measure,
                               upstream_route_measure, length_metre)
       VALUES (1, 'BABL', 40, 0, 60, 60)", sch))
  }
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log (run_id, watershed_group_code, date_start, date_end,
                         config_name, config_hash)
     VALUES ('x1', 'ADMS', '2026-10-01T00:00:00Z', '2026-10-01T01:00:00Z',
             'othercfg', 'sha256:B')", s2))
  # with wsgs = NULL, a schema holding no build of the config is skipped,
  # not fatal
  p <- suppressMessages(
    lnk_scenario_export(conn, c(testcfg = schema, testcfg = s2), root))
  sk <- jsonlite::fromJSON(p, simplifyVector = FALSE)$configs[[1]]$skipped
  expect_identical(names(sk), "BABL")
  expect_match(sk$BABL, paste0(schema, ": no log row; ", s2, ": no log row"),
               fixed = TRUE)
  # a config with no build in any of its schemas still stops
  expect_error(suppressMessages(
    lnk_scenario_export(conn, c(nocfg = s2), withr::local_tempdir())),
    "no group has a finished build")
})

test_that("an older build of a group does not replace a newer one", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  lnk_scenario_export(conn, c(testcfg = schema), root)
  # a sibling schema holds an earlier finished build of every group
  s2 <- paste0(schema, "_old")
  withr::defer(DBI::dbExecute(conn, sprintf(
    "DROP SCHEMA IF EXISTS %s CASCADE", s2)))
  link:::.lnk_log_create_tables(conn, s2)
  export_copy_barriers(conn, schema, s2)
  for (t in c("streams", "streams_habitat_bt", "streams_habitat_co",
              "discharge")) {
    DBI::dbExecute(conn, sprintf(
      "CREATE TABLE %s.%s AS SELECT * FROM %s.%s", s2, t, schema, t))
  }
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log SELECT * FROM %s.log WHERE run_id <> 'r0'", s2, schema))
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.log SET run_id = run_id || 'old', schema_persist = '%s',
                        date_start = date_start - interval '30 days'",
    s2, s2))
  expect_error(lnk_scenario_export(conn, c(testcfg = s2), root),
               "older one in ADMS, BULK, LFRA")
  expect_no_error(lnk_scenario_export(conn, c(testcfg = s2), root,
                                      replace = TRUE))
})

test_that("each config records the link that exported it, and skipped is scoped to named groups", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.streams (id_segment, watershed_group_code, blue_line_key,
                             downstream_route_measure, upstream_route_measure,
                             length_metre)
     VALUES (1, 'BABL', 40, 0, 60, 60)", schema))
  p <- lnk_scenario_export(conn, c(testcfg = schema), root, wsgs = "ADMS")
  cf <- jsonlite::fromJSON(p, simplifyVector = FALSE)$configs[[1]]
  expect_identical(cf$exported_by$link_version,
                   as.character(utils::packageVersion("link")))
  expect_match(cf$exported_by$contract_md5, "^[0-9a-f]{32}$")
  # BABL was not asked for, so it is not reported as skipped
  expect_length(cf$skipped, 0L)
})

test_that("the regressions judgement names lost configs, pairs and older builds", {
  part <- function(cf, sp, w) list(config = cf, species = sp, wsgs = w)
  run <- function(w, id, d) {
    list(watershed_group_code = w, run_id = id, date_start = d)
  }
  old <- list(
    parts = list(part("a", "BT", "ADMS,BULK"), part("b", "CO", "ADMS")),
    configs = list(list(config = "a", runs = list(
                     run("ADMS", "r1", "2026-10-01T00:00:00.000Z"),
                     run("BULK", "r2", "2026-10-01T00:00:00.000Z"))),
                   list(config = "b", runs = list(
                     run("ADMS", "r9", "2026-10-01T00:00:00.000Z")))))
  same <- link:::.lnk_manifest_regressions(old, old, c("a", "b"))
  expect_length(same, 0L)
  new <- list(
    parts = list(part("a", "BT", "ADMS")),
    configs = list(list(config = "a", runs = list(
      run("ADMS", "r0", "2026-09-01T00:00:00.000Z")))))
  got <- link:::.lnk_manifest_regressions(old, new, c("a", "b"))
  expect_length(got, 3L)
  expect_match(got[1], "drops 1 group:species pair\\(s\\) \\(BULK:BT\\)")
  expect_match(got[2], "older one in ADMS")
  expect_match(got[3], "config 'b' is dropped")
  # a newer build of the same group is no regression
  newer <- new
  newer$parts <- old$parts[1]
  newer$configs[[1]]$runs <- list(
    run("ADMS", "r5", "2026-10-05T00:00:00.000Z"),
    run("BULK", "r2", "2026-10-01T00:00:00.000Z"))
  expect_length(link:::.lnk_manifest_regressions(old, newer, "a"), 0L)
})

test_that("a stale export of the same builds is caught: a missed recompute, an older export with other parts", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  stale <- withr::local_tempdir()
  live <- withr::local_tempdir()
  ps <- lnk_scenario_export(conn, c(testcfg = schema), stale)
  # the same builds, later: another recompute rewrote streams_access
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log_recompute (recompute_id, watershed_group_code,
                                   date_start, date_end)
     VALUES ('rc2', 'ADMS', '2026-10-03T00:00:00Z', '2026-10-03T00:10:00Z')",
    schema))
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.streams_access SET has_barriers_bt_dnstr = true", schema))
  pl <- lnk_scenario_export(conn, c(testcfg = schema), live)
  rd <- function(p) jsonlite::fromJSON(p, simplifyVector = FALSE)
  got <- link:::.lnk_manifest_regressions(rd(pl), rd(ps), "testcfg")
  expect_true(any(grepl("misses a recompute the other holds in ADMS", got)))
  expect_true(any(grepl("before the .* export it would replace", got)))
  # the newer state over the older is no regression
  expect_length(link:::.lnk_manifest_regressions(rd(ps), rd(pl), "testcfg"),
                0L)
  # an older export with the same parts is not a regression either
  same <- rd(pl)
  same$configs[[1]]$exported <- "2000-01-01T00:00:00.000Z"
  expect_length(link:::.lnk_manifest_regressions(rd(pl), same, "testcfg"), 0L)
  # and the export into the live root refuses the stale state
  DBI::dbExecute(conn, sprintf("DELETE FROM %s.log_recompute
                                 WHERE recompute_id = 'rc2'", schema))
  expect_error(lnk_scenario_export(conn, c(testcfg = schema), live),
               "misses a recompute")
})

test_that("a wet build's manifest says whether its load matches the export's", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  schema <- local_export_fixture(conn)
  local_export_discharge(schema)
  root <- withr::local_tempdir()
  testthat::local_mocked_bindings(
    .lnk_discharge_tbl = function(source = "fwapg") paste0(schema, ".discharge"),
    .package = "link")
  DBI::dbExecute(conn, sprintf(
    "COMMENT ON TABLE %s.discharge IS 'load A'", schema))
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.log SET discharge_source = 'wet'
      WHERE watershed_group_code = 'ADMS'", schema))
  # ADMS's newest build is r1; it logged load A.
  DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.log_input (run_id, watershed_group_code, table_name,
                               table_comment)
     VALUES ('r1', 'ADMS', '%1$s.discharge', 'load A')", schema))
  wl <- function() {
    p <- lnk_scenario_export(conn, c(testcfg = schema), root, replace = TRUE)
    jsonlite::fromJSON(p, simplifyVector = FALSE)$configs[[1]]$discharge$wet_load
  }
  a <- wl()
  expect_identical(unlist(a$logged), "load A")
  expect_identical(a$current, "load A")
  expect_true(a$matches)
  DBI::dbExecute(conn, sprintf(
    "COMMENT ON TABLE %s.discharge IS 'load B'", schema))
  b <- wl()
  expect_identical(b$current, "load B")
  expect_false(b$matches)
  # The same build loaded as the annual pick only is the same load.
  DBI::dbExecute(conn, sprintf(
    "COMMENT ON TABLE %s.discharge IS 'load A; subset month IN (0) AND pick'",
    schema))
  expect_true(wl()$matches)
})
