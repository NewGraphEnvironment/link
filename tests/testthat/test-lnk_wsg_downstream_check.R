# Tests for the downstream-state guard (link#227).

fake_conn <- function() structure(list(), class = "DBIConnection")

stub_outlets <- function() {
  data.frame(watershed_group_code = "PARS", blue_line_key = 359572348L,
             downstream_route_measure = 0, wscode_ltree = "200.948755",
             localcode_ltree = "200.948755", stringsAsFactors = FALSE)
}

# --- argument validation ----------------------------------------------------

test_that("lnk_wsg_downstream_check validates its arguments", {
  cfg <- lnk_config("bcfishpass")
  expect_error(lnk_wsg_downstream_check("nope", "PARS", cfg, list()), "DBI")
  expect_error(lnk_wsg_downstream_check(fake_conn(), "", cfg, list()), "aoi")
  expect_error(lnk_wsg_downstream_check(fake_conn(), c("A", "B"), cfg, list()), "aoi")
  expect_error(lnk_wsg_downstream_check(fake_conn(), "PARS", list(name = "x"), list()),
               "lnk_config")
  expect_error(lnk_wsg_downstream_check(fake_conn(), "PARS", cfg, "nope"), "loaded")
  expect_error(lnk_wsg_downstream_check(fake_conn(), "PARS", cfg, list(),
                                        on_fail = "nonsense"))
})

test_that("a bare TRUE override is rejected — the justification IS the mechanism", {
  cfg <- lnk_config("bcfishpass")
  expect_error(
    lnk_wsg_downstream_check(fake_conn(), "PARS", cfg, list(), override = TRUE),
    "justification")
  expect_error(
    lnk_wsg_downstream_check(fake_conn(), "PARS", cfg, list(), override = "  "),
    "non-empty")
})

test_that("on_fail = 'ignore' short-circuits before touching the database", {
  cfg <- lnk_config("bcfishpass")
  # No DBI mocks at all: if it queried, this would error.
  r <- lnk_wsg_downstream_check(fake_conn(), "PARS", cfg, list(),
                                on_fail = "ignore")
  expect_identical(r$status, "pass")
})

# --- probe SQL --------------------------------------------------------------

test_that(".lnk_dams_blocking_downstream applies all three blocking filters", {
  seen <- character()
  with_mocked_bindings(
    dbGetQuery = function(conn, statement, ...) {
      seen <<- c(seen, statement)
      data.frame(dam_id = character(0), dam_name_en = character(0),
                 watershed_group_code = character(0),
                 passability_status_code = integer(0))
    },
    dbQuoteLiteral = function(conn, x, ...) paste0("'", x, "'"),
    .package = "DBI",
    .lnk_dams_blocking_downstream(fake_conn(), "PARS", list(), stub_outlets())
  )
  sql <- paste(seen, collapse = "\n")
  # 1. psc IN (1,2) — NULL (cabd_additions) is deliberately not blocking.
  expect_match(sql, "passability_status_code IN (1, 2)", fixed = TRUE)
  # 2. real linear_feature_id join.
  expect_match(sql, "s.linear_feature_id = m.linear_feature_id", fixed = TRUE)
  # 3. mainstem only.
  expect_match(sql, "m.blue_line_key = s.watershed_key", fixed = TRUE)
  # Path, not membership: the measure-aware downstream test.
  expect_match(sql, "fwa_downstream", fixed = TRUE)
  # And it must exclude the focal WSG's own dams.
  expect_match(sql, "m.watershed_group_code <> 'PARS'", fixed = TRUE)
})

test_that(".lnk_dams_blocking_downstream errors on an unknown watershed group", {
  expect_error(
    .lnk_dams_blocking_downstream(fake_conn(), "NOPE", list(), stub_outlets()),
    "no outlet")
})

test_that(".lnk_barriers_cabd_persisted returns empty when barriers is absent", {
  cfg <- lnk_config("bcfishpass")
  with_mocked_bindings(
    dbGetQuery = function(conn, statement, ...) data.frame(),
    dbQuoteLiteral = function(conn, x, ...) paste0("'", x, "'"),
    .package = "DBI",
    expect_identical(
      .lnk_barriers_cabd_persisted(fake_conn(), cfg, c("a", "b")),
      character(0))
  )
})

test_that(".lnk_barriers_cabd_persisted short-circuits on an empty id set", {
  cfg <- lnk_config("bcfishpass")
  expect_identical(.lnk_barriers_cabd_persisted(fake_conn(), cfg, character(0)),
                   character(0))
})

test_that("missing fwa_downstream fails loud rather than auto-passing", {
  # A silent pass here would be the exact bug the guard exists to prevent.
  with_mocked_bindings(
    dbGetQuery = function(conn, statement, ...) data.frame(n = 0L),
    .package = "DBI",
    expect_error(.lnk_require_fwa_downstream(fake_conn()), "fwa_downstream")
  )
})

# --- live behaviour ---------------------------------------------------------

test_that("guard passes for a WSG with no blocking dams downstream", {
  conn <- skip_if_no_db()
  cfg <- lnk_config("bcfishpass")
  loaded <- lnk_load_overrides(cfg)
  # BULK is the anti-cry-wolf regression: its downstream CLOSURE holds 18
  # blocking dams across LSKE/KISP/KLUM, but none sit on its flow path. A
  # membership-based guard fires here; a path-based one must not.
  r <- lnk_wsg_downstream_check(conn, "BULK", cfg, loaded)
  expect_identical(r$status, "pass")
  expect_lt(r$elapsed_s, 5)
})

test_that("guard fails loud and names the dams when they are unpersisted", {
  conn <- skip_if_no_db()
  cfg <- lnk_config("bcfishpass")
  loaded <- lnk_load_overrides(cfg)
  cfg$pipeline$schema <- "fresh_guard_test_absent"   # nothing persisted here

  # Site C, by its CABD id: CABD renamed it The John Horgan Dam in 2026-12.
  expect_error(lnk_wsg_downstream_check(conn, "PARS", cfg, loaded),
               "957546a9-e6c7-46bf-947a-b17d8a818d71")
  expect_error(lnk_wsg_downstream_check(conn, "PARS", cfg, loaded),
               "W.A.C. Bennett")
  # Names the WSGs to model first, not just "closure not persisted".
  expect_error(lnk_wsg_downstream_check(conn, "PARS", cfg, loaded), "UPCE")
})

test_that("warn mode returns a note instead of erroring", {
  conn <- skip_if_no_db()
  cfg <- lnk_config("bcfishpass")
  loaded <- lnk_load_overrides(cfg)
  cfg$pipeline$schema <- "fresh_guard_test_absent"

  suppressMessages(
    r <- lnk_wsg_downstream_check(conn, "PARS", cfg, loaded, on_fail = "warn"))
  expect_identical(r$status, "warn")
  expect_match(r$note, "guard(warn)", fixed = TRUE)
  expect_match(r$note, "link#227", fixed = TRUE)
  expect_setequal(r$wsgs_missing, c("PCEA", "UPCE"))
})

test_that("override proceeds and carries the justification into the note", {
  conn <- skip_if_no_db()
  cfg <- lnk_config("bcfishpass")
  loaded <- lnk_load_overrides(cfg)
  cfg$pipeline$schema <- "fresh_guard_test_absent"

  suppressMessages(
    r <- lnk_wsg_downstream_check(conn, "PARS", cfg, loaded,
                                  override = "fishway operational, ref doc-123"))
  expect_identical(r$status, "override")
  expect_match(r$note, "guard(override)", fixed = TRUE)
  expect_match(r$note, "doc-123", fixed = TRUE)
})

test_that("guard passes when the downstream dams ARE persisted", {
  conn <- skip_if_no_db()
  cfg <- lnk_config("bcfishpass")
  loaded <- lnk_load_overrides(cfg)
  tn <- .lnk_table_names(cfg)
  have <- tryCatch(DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*) n FROM %s.barriers WHERE barrier_source = 'CABD'
      AND watershed_group_code IN ('PCEA','UPCE')", tn$schema))$n,
    error = function(e) 0)
  skip_if(as.integer(have) == 0L, "PCEA/UPCE dams not persisted here")
  # Same WSG, same dams — the only thing that changed is that they're modelled.
  r <- lnk_wsg_downstream_check(conn, "PARS", cfg, loaded)
  expect_identical(r$status, "pass")
})

test_that("guard probe agrees with prep_dams on what blocks (anti-drift)", {
  # The whole point of sharing the SQL: if these ever disagree, the guard is
  # flagging dams the pipeline does not model, or missing ones it does.
  conn <- skip_if_no_db()
  cfg <- lnk_config("bcfishpass")
  loaded <- lnk_load_overrides(cfg)
  schema <- "working_guard_drift"
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema))
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", schema))
  withr::defer(
    try(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema)),
        silent = TRUE))

  .lnk_pipeline_prep_dams(conn, conn_tunnel = conn, aoi = "KOTL",
                          schema = schema, loaded = loaded)
  from_pipeline <- DBI::dbGetQuery(conn, sprintf(
    "SELECT d.dam_id FROM %s.dams d
       JOIN whse_basemapping.fwa_stream_networks_sp s
         ON s.linear_feature_id = d.linear_feature_id
      WHERE d.passability_status_code IN (1,2)
        AND d.blue_line_key = s.watershed_key
      ORDER BY d.dam_id", schema))$dam_id

  # SLOC drains through KOTL, so its downstream probe covers KOTL's dams.
  probe <- .lnk_dams_blocking_downstream(conn, "SLOC", loaded,
                                         fresh::frs_wsg_outlets())
  from_guard <- sort(probe$dam_id[probe$watershed_group_code == "KOTL"])

  # Every dam the guard flags in KOTL must be one prep_dams would model.
  expect_true(all(from_guard %in% from_pipeline))
})


test_that("the guard sees the cabd_additions dams only when they are barriers", {
  # Shared SQL, so the guard and prep_dams agree on the placeholders too
  # (link#367). KOTL drains down the Columbia past LARL's border placeholder.
  conn <- skip_if_no_db()
  cfg <- lnk_config("default")
  loaded <- lnk_load_overrides(cfg)
  schema <- "working_guard_usa"
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema))
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", schema))
  withr::defer(
    try(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", schema)),
        silent = TRUE))

  outlets <- fresh::frs_wsg_outlets()
  on <- .lnk_dams_blocking_downstream(conn, "KOTL", loaded, outlets,
                                      additions = TRUE)
  off <- .lnk_dams_blocking_downstream(conn, "KOTL", loaded, outlets)
  usa_on <- on$dam_id[grepl("^12000", on$dam_id)]
  expect_identical(usa_on, "1200000002")  # CSV row 2, the Columbia at the border
  expect_false(any(grepl("^12000", off$dam_id)))
  # Everything else is the same probe.
  expect_identical(sort(setdiff(on$dam_id, usa_on)), sort(off$dam_id))

  # And the id the guard reports is the one prep_dams persists.
  .lnk_pipeline_prep_dams(conn, conn_tunnel = conn, aoi = "LARL",
                          schema = schema, loaded = loaded, cfg = cfg)
  from_pipeline <- DBI::dbGetQuery(conn, sprintf(
    "SELECT dam_id FROM %s.dams WHERE passability_status_code IN (1, 2)",
    schema))$dam_id
  expect_true(usa_on %in% from_pipeline)
})

test_that("lnk_wsg_downstream_check passes the bundle's knob to the probe", {
  # The probe's default (additions = FALSE) is bcfishpass's behaviour, so a
  # caller that dropped the argument would pass every group upstream of a
  # placeholder under `default` (link#367 review).
  seen <- logical()
  local_mocked_bindings(
    .lnk_require_fwa_downstream = function(conn) invisible(TRUE),
    .lnk_wsg_fwa_unloaded = function(conn, wsgs) character(0),
    .lnk_dams_near_groups = function(conn, wsgs) NULL,
    .lnk_wsg_line_deps = function(conn, aoi) character(0),
    .lnk_dams_blocking_downstream = function(conn, aoi, loaded, outlets,
                                             additions = FALSE,
                                             near_groups = NULL) {
      seen <<- c(seen, additions)
      data.frame(dam_id = character(0), dam_name_en = character(0),
                 watershed_group_code = character(0),
                 passability_status_code = integer(0))
    },
    lnk_wsg_resolve = function(...) "KOTL"
  )
  local_mocked_bindings(frs_wsg_drainage = function(conn, wsg, outlets) "KOTL",
                        .package = "fresh")
  for (nm in c("default", "bcfishpass")) {
    r <- lnk_wsg_downstream_check(fake_conn(), "KOTL", lnk_config(nm), list(),
                                  outlets = stub_outlets())
    expect_identical(r$status, "pass")
  }
  expect_identical(seen, c(TRUE, FALSE))
})


# --- downstream groups not loaded (link#464) ---------------------------------

# The test database holds every group, so an unloaded downstream group is a
# code no FWA row carries. The closure is mocked both ways the check has ever
# asked for it, so the test fails on the code before link#464 (it passed).
unloaded_mocks <- function(env = parent.frame()) {
  no_dams <- function(...) {
    data.frame(dam_id = character(0), dam_name_en = character(0),
               watershed_group_code = character(0),
               passability_status_code = integer(0))
  }
  testthat::local_mocked_bindings(
    .lnk_dams_blocking_downstream = no_dams,
    lnk_wsg_resolve = function(cfg, loaded, wsgs, ...) wsgs,
    .env = env)
  testthat::local_mocked_bindings(
    frs_wsg_drainage = function(conn, wsg, outlets) c("ZZZZ", "PARS"),
    .package = "fresh", .env = env)
}

test_that("a downstream group with no FWA streams refuses, named", {
  conn <- skip_if_no_db()
  cfg <- lnk_config("bcfishpass")
  loaded <- lnk_load_overrides(cfg)
  unloaded_mocks()
  expect_error(lnk_wsg_downstream_check(conn, "PARS", cfg, loaded),
               "link#464")
  expect_error(lnk_wsg_downstream_check(conn, "PARS", cfg, loaded), "ZZZZ")
})

test_that("an unloaded downstream group warns and overrides as dams do", {
  conn <- skip_if_no_db()
  cfg <- lnk_config("bcfishpass")
  loaded <- lnk_load_overrides(cfg)
  unloaded_mocks()
  suppressMessages(
    r <- lnk_wsg_downstream_check(conn, "PARS", cfg, loaded, on_fail = "warn"))
  expect_identical(r$status, "warn")
  expect_identical(r$wsgs_unloaded, "ZZZZ")
  expect_identical(r$wsgs_missing, character(0))
  expect_match(r$note, "link#464 guard(warn)", fixed = TRUE)
  expect_match(r$note, "no FWA streams loaded at open — ZZZZ", fixed = TRUE)

  suppressMessages(
    r <- lnk_wsg_downstream_check(conn, "PARS", cfg, loaded,
                                  override = "loading ZZZZ later, ref doc-9"))
  expect_identical(r$status, "override")
  expect_match(r$note, "doc-9", fixed = TRUE)
})

test_that("a closure that errors refuses rather than passing", {
  conn <- skip_if_no_db()
  cfg <- lnk_config("bcfishpass")
  loaded <- lnk_load_overrides(cfg)
  local_mocked_bindings(
    frs_wsg_drainage = function(conn, wsg, outlets) stop("outlet table broken"),
    .package = "fresh")
  expect_error(lnk_wsg_downstream_check(conn, "PARS", cfg, loaded),
               "outlet table broken")
})

test_that("the check times its steps and names them", {
  conn <- skip_if_no_db()
  cfg <- lnk_config("bcfishpass")
  loaded <- lnk_load_overrides(cfg)
  r <- lnk_wsg_downstream_check(conn, "PARS", cfg, loaded, on_fail = "warn")
  expect_true(all(c("outlets", "closure", "loaded", "near", "probe") %in%
                    names(r$steps_s)))
  expect_true(all(r$steps_s >= 0))
})

test_that(".lnk_wsg_fwa_unloaded names only the groups with no streams", {
  conn <- skip_if_no_db()
  expect_identical(.lnk_wsg_fwa_unloaded(conn, c("PARS", "ZZZZ")), "ZZZZ")
  expect_identical(.lnk_wsg_fwa_unloaded(conn, character(0)), character(0))
})

test_that(".lnk_dams_near_groups gives up the narrowing on a missing polygon", {
  conn <- skip_if_no_db()
  expect_identical(.lnk_dams_near_groups(conn, c("PCEA", "UPCE")),
                   c("PCEA", "UPCE"))
  expect_null(.lnk_dams_near_groups(conn, c("PCEA", "ZZZZ")))
  expect_identical(.lnk_dams_near_groups(conn, character(0)), character(0))
})

test_that("the narrowed probe finds the dams the full probe finds", {
  # The narrowing is only sound if no dam the probe reports lies more than
  # 65 m from its group's polygon; PARS has three, in PCEA and UPCE.
  conn <- skip_if_no_db()
  cfg <- lnk_config("bcfishpass")
  loaded <- lnk_load_overrides(cfg)
  o <- fresh::frs_wsg_outlets()
  full <- .lnk_dams_blocking_downstream(conn, "PARS", loaded, o)
  narrow <- .lnk_dams_blocking_downstream(conn, "PARS", loaded, o,
                                          near_groups = c("PCEA", "UPCE",
                                                          "LPCE", "PARA"))
  expect_gt(nrow(full), 0)
  expect_identical(narrow, full)
  expect_identical(nrow(.lnk_dams_blocking_downstream(
    conn, "PARS", loaded, o, near_groups = character(0))), 0L)
})

test_that(".lnk_dams_near_groups snaps every dam where the polygon table is absent", {
  conn <- skip_if_no_db()
  local_mocked_bindings(.lnk_table_exists = function(conn, tbl) FALSE)
  expect_null(.lnk_dams_near_groups(conn, c("PCEA", "UPCE")))
})

test_that("the dam snap gives a tie at a shared vertex to the segment starting there (link#478)", {
  sql <- link:::.lnk_dams_matched_sql()
  expect_match(sql, paste0(
    "ORDER BY str.geom <-> c.geom,\\s+ST_LineLocatePoint\\(str.geom, c.geom\\) = 1,",
    "\\s+str.downstream_route_measure DESC,\\s+str.linear_feature_id"))

  conn <- skip_if_no_db()
  # A dam 10 m off the vertex where a tributary (start 0) meets the top end
  # of another line, both segments equidistant: the tributary wins, where
  # "higher measure" would take the other line's top.
  got <- DBI::dbGetQuery(conn, sprintf("
    WITH str_in AS (
      SELECT * FROM (VALUES
        (1::bigint, 11::integer, 0::double precision,
         'LINESTRING(0 0, 0 100)'::text),
        (2::bigint, 22::integer, 900::double precision,
         'LINESTRING(-100 0, 0 0)'::text)) v(lfid, blk, ds, wkt)),
    c AS (SELECT 'd1'::text AS dam_id, ST_SetSRID(ST_MakePoint(7.0710678, -7.0710678), 3005) AS geom)
    SELECT str.lfid
    FROM c CROSS JOIN LATERAL (
      SELECT s.lfid, ST_SetSRID(ST_GeomFromText(s.wkt), 3005) AS geom, s.ds
      FROM str_in s
      ORDER BY ST_SetSRID(ST_GeomFromText(s.wkt), 3005) <-> c.geom,
               ST_LineLocatePoint(ST_SetSRID(ST_GeomFromText(s.wkt), 3005), c.geom) = 1,
               s.ds DESC, s.lfid
      LIMIT 1) str"))
  expect_identical(as.numeric(got$lfid), 1)
})


# --- groups on the line holding no barrier rows (link#386) -----------------

test_that("a group on the downstream lines holding no barrier rows refuses, named (DB)", {
  conn <- skip_if_no_db()
  cfg <- lnk_config("bcfishpass")
  loaded <- lnk_load_overrides(cfg)
  s <- paste0("zz_lnk_t386_guard_", Sys.getpid())
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s))
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", s))
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s)))
  cfg$pipeline$schema <- s
  # BULK's lines are touched by KISP, KLUM, LKEL, LSKE, MORR, MSKE, USKE and
  # ZYMO (no dam on BULK's path, so only this condition can refuse).
  deps <- intersect(.lnk_wsg_line_deps(conn, "BULK"),
                    lnk_wsg_resolve(cfg, loaded, wsgs = NULL))
  skip_if(length(deps) < 2L, "FWA here no longer gives BULK two line dependencies")
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.barriers (watershed_group_code varchar(4))", s))
  DBI::dbExecute(conn, sprintf("INSERT INTO %s.barriers VALUES ('%s')", s, deps[1]))
  expect_error(lnk_wsg_downstream_check(conn, "BULK", cfg, loaded), "link#386")
  r <- suppressMessages(lnk_wsg_downstream_check(conn, "BULK", cfg, loaded,
                                                 on_fail = "warn"))
  expect_identical(r$status, "warn")
  expect_identical(r$wsgs_unheld, sort(deps[-1]))
  expect_match(r$note, "^link#386 guard\\(warn\\)")
  DBI::dbExecute(conn, sprintf("INSERT INTO %s.barriers SELECT unnest(%s::text[])", s,
    DBI::dbQuoteLiteral(conn, paste0("{", paste(deps[-1], collapse = ","), "}"))))
  expect_identical(lnk_wsg_downstream_check(conn, "BULK", cfg, loaded)$status, "pass")
})

test_that("a modelled group with no FWA streams here is named: its lines cannot be read (round 3)", {
  local_mocked_bindings(
    .lnk_require_fwa_downstream = function(conn) invisible(TRUE),
    .lnk_wsg_fwa_unloaded = function(conn, wsgs) intersect(wsgs, "INGR"),
    .lnk_dams_near_groups = function(conn, wsgs) NULL,
    .lnk_wsg_line_deps = function(conn, aoi) character(0),
    .lnk_wsg_unheld = function(conn, cfg, wsgs) character(0),
    .lnk_dams_blocking_downstream = function(...) {
      data.frame(dam_id = character(0), dam_name_en = character(0),
                 watershed_group_code = character(0),
                 passability_status_code = integer(0))
    },
    lnk_wsg_resolve = function(cfg, loaded, wsgs = NULL, ...) {
      if (is.null(wsgs)) c("FINA", "INGR", "UPCE") else wsgs
    })
  local_mocked_bindings(frs_wsg_drainage = function(conn, wsg, outlets) c("FINA", "UPCE"),
                        .package = "fresh")
  r <- suppressMessages(lnk_wsg_downstream_check(fake_conn(), "FINA",
    lnk_config("default"), list(), on_fail = "warn", outlets = stub_outlets()))
  expect_identical(r$status, "warn")
  expect_identical(r$wsgs_unheld, "INGR")
  expect_error(lnk_wsg_downstream_check(fake_conn(), "FINA", lnk_config("default"),
                                        list(), outlets = stub_outlets()),
               "no FWA streams in this database")
})

test_that("the recompute's post-condition takes the written-reason override (round 3)", {
  f <- testthat::test_path("..", "..", "data-raw", "wsg_recompute_one.R")
  skip_if_not(file.exists(f), "data-raw not in this tree")
  txt <- paste(readLines(f), collapse = "\n")
  expect_match(txt, 'Sys.getenv("LNK_GUARD_DOWNSTREAM_NOTE", "")', fixed = TRUE)
  expect_match(txt, "override = if \\(nzchar\\(trimws\\(note\\)\\)\\) note")
})

# --- the run-level check before spend (link#531) -----------------------------

# A stand-in for lnk_wsg_downstream_check() in warn mode: `res` gives, per
# group, the fields the real check returns.
fake_check <- function(res) {
  function(conn, aoi, cfg, loaded, on_fail, outlets, ...) {
    stopifnot(identical(on_fail, "warn"))
    r <- res[[aoi]]
    list(wsgs_unheld = r$unheld %||% character(0),
         wsgs_unloaded = r$unloaded %||% character(0),
         wsgs_missing = r$dams %||% character(0))
  }
}

run_unread_mocks <- function(env, modelled = c("A", "B", "C", "D", "E"),
                             absent = character(0)) {
  local_mocked_bindings(
    lnk_wsg_resolve = function(cfg, loaded, wsgs = NULL, ...) modelled,
    .lnk_wsg_fwa_unloaded = function(conn, wsgs) intersect(wsgs, absent),
    .env = env
  )
  local_mocked_bindings(
    frs_wsg_outlets = function(...) data.frame(watershed_group_code = c(modelled, "Q")),
    .package = "fresh", .env = env
  )
}

test_that(".lnk_wsg_run_unread keeps what the run cannot supply, per refusal", {
  run_unread_mocks(environment())
  chk <- fake_check(list(
    A = list(unheld = c("B", "C"), dams = c("A", "D")),   # B, A in the run
    B = list(unloaded = "Q"),
    C = list()))
  r <- .lnk_wsg_run_unread(fake_conn(), lnk_config("default"), list(),
                           c("a", "B", "C"), check = chk)
  expect_identical(r, data.frame(wsg = c("A", "B"), unheld = c("", ""),
                                 unloaded = c("", "Q"), dams = c("D", "")))
})

test_that(".lnk_wsg_run_unread passes when the check finds nothing outside the run", {
  run_unread_mocks(environment())
  chk <- fake_check(list(A = list(unheld = "B"), B = list()))
  r <- .lnk_wsg_run_unread(fake_conn(), lnk_config("default"), list(), c("A", "B"),
                           check = chk)
  expect_identical(nrow(r), 0L)
})

test_that(".lnk_wsg_run_unread names an unheld group outside the run", {
  run_unread_mocks(environment())
  chk <- fake_check(list(A = list(unheld = c("C", "E"))))
  r <- .lnk_wsg_run_unread(fake_conn(), lnk_config("default"), list(), "A", check = chk)
  expect_identical(r$unheld, "C,E")
})

test_that(".lnk_wsg_run_unread keeps a run group with no FWA streams here", {
  # The check names a modelled group with no streams in wsgs_unheld; running
  # it lands its barrier rows, not its streams, so the refusal stays.
  run_unread_mocks(environment(), absent = "B")
  chk <- fake_check(list(A = list(unheld = c("B", "C")), B = list()))
  r <- .lnk_wsg_run_unread(fake_conn(), lnk_config("default"), list(), c("A", "B"),
                           check = chk)
  expect_identical(r$unheld, "B,C")
})

test_that(".lnk_wsg_run_unread on a run holding every modelled group checks only FWA", {
  run_unread_mocks(environment(), absent = "Q")
  chk <- function(...) stop("not asked")
  r <- .lnk_wsg_run_unread(fake_conn(), lnk_config("default"), list(),
                           c("A", "B", "C", "D", "E"), check = chk)
  expect_identical(unique(r$unloaded), "Q")
  expect_identical(nrow(r), 5L)
  run_unread_mocks(environment())
  r <- .lnk_wsg_run_unread(fake_conn(), lnk_config("default"), list(),
                           c("A", "B", "C", "D", "E"), check = chk)
  expect_identical(nrow(r), 0L)
})

test_that(".lnk_wsg_run_unread does not check the groups the line rule added (link#546)", {
  run_unread_mocks(environment())
  asked <- character(0)
  chk <- function(conn, aoi, ...) {
    asked <<- c(asked, aoi)
    # A reads the added group D (in the run); D itself reads E, outside it.
    if (aoi == "A") list(wsgs_unheld = "D") else if (aoi == "D") list(wsgs_unheld = "E") else list()
  }
  r <- .lnk_wsg_run_unread(fake_conn(), lnk_config("default"), list(),
                           c("A", "B", "D"), added = "d", check = chk)
  expect_identical(nrow(r), 0L)
  expect_identical(asked, c("A", "B"))
  # A refusal on a closure group still refuses the run.
  chk2 <- function(conn, aoi, ...) list(wsgs_unheld = if (aoi == "B") "C" else character(0))
  r <- .lnk_wsg_run_unread(fake_conn(), lnk_config("default"), list(),
                           c("A", "B", "D"), added = "D", check = chk2)
  expect_identical(r$wsg, "B")
  expect_identical(r$unheld, "C")
  # Every group added: nothing is checked.
  r <- .lnk_wsg_run_unread(fake_conn(), lnk_config("default"), list(), "D",
                           added = "D", check = function(...) stop("not asked"))
  expect_identical(nrow(r), 0L)
})

# --- the groups one level of the line rule adds (link#546) -------------------

line_added_mocks <- function(env, modelled, held = character(0)) {
  local_mocked_bindings(
    lnk_wsg_resolve = function(cfg, loaded, wsgs = NULL, ...) modelled,
    .lnk_wsg_unheld = function(conn, cfg, wsgs) sort(setdiff(wsgs, held)),
    .env = env
  )
}

fake_deps <- function(map) function(conn, aoi) map[[aoi]] %||% character(0)

test_that(".lnk_wsg_line_added returns one level of the line rule over the closure", {
  line_added_mocks(environment(), modelled = LETTERS[1:10])
  deps <- fake_deps(list(A = c("B", "E"), B = c("A", "F"), E = "G", F = "H"))
  r <- .lnk_wsg_line_added(fake_conn(), lnk_config("default"), list(),
                           list(c("a", "B")), deps = deps)
  # E and F are added; G and H (their own line rules) are not: one level.
  expect_identical(r$wsg, c("E", "F"))
  expect_identical(r$added_by, c("A", "B"))
  expect_identical(r$host_index, c(0L, 0L))
})

test_that(".lnk_wsg_line_added drops unmodelled and held groups", {
  line_added_mocks(environment(), modelled = c("A", "E", "F", "G"), held = "F")
  deps <- fake_deps(list(A = c("E", "F", "Z")))
  r <- .lnk_wsg_line_added(fake_conn(), lnk_config("default"), list(),
                           list("A"), deps = deps)
  expect_identical(r$wsg, "E")
})

test_that(".lnk_wsg_line_added keeps held groups under keep_held", {
  line_added_mocks(environment(), modelled = c("A", "E", "F", "G"), held = "F")
  deps <- fake_deps(list(A = c("E", "F", "Z")))
  r <- .lnk_wsg_line_added(fake_conn(), lnk_config("default"), list(),
                           list("A"), keep_held = TRUE, deps = deps)
  expect_identical(r$wsg, c("E", "F"))
})

test_that(".lnk_wsg_line_added adds nothing to a closure the line rule closes", {
  # The KITL / TSAY shape: each reads only the other.
  line_added_mocks(environment(), modelled = c("KITL", "TSAY", "X"))
  deps <- fake_deps(list(KITL = "TSAY", TSAY = "KITL"))
  r <- .lnk_wsg_line_added(fake_conn(), lnk_config("default"), list(),
                           list(c("KITL", "TSAY")), deps = deps)
  expect_identical(nrow(r), 0L)
  expect_identical(names(r), c("wsg", "added_by", "host_index"))
})

test_that(".lnk_wsg_line_added gives each group to the host with the fewest groups", {
  line_added_mocks(environment(), modelled = LETTERS)
  # Host 0 has 3 groups, host 1 has 1. P and Q are named by both, R by host 0
  # only. P goes to host 1 (1 < 3), Q to host 1 (2 < 3), R to host 0 (the only
  # host naming it), S to host 1 (3 < 4), T to host 0 on a tie at 4 (the
  # earlier host).
  deps <- fake_deps(list(A = c("P", "Q", "R"), K = c("P", "Q", "S", "T"),
                         B = c("S", "T")))
  r <- .lnk_wsg_line_added(fake_conn(), lnk_config("default"), list(),
                           list(c("A", "B", "C"), "K"), deps = deps)
  expect_identical(r$wsg, c("P", "Q", "R", "S", "T"))
  expect_identical(r$host_index, c(1L, 1L, 0L, 1L, 0L))
  expect_identical(r$added_by, c("A", "A", "A", "B", "B"))
})

test_that(".lnk_wsg_line_added reads only the line rules of `from`", {
  line_added_mocks(environment(), modelled = LETTERS)
  deps <- fake_deps(list(A = "P", B = "Q"))
  r <- .lnk_wsg_line_added(fake_conn(), lnk_config("default"), list(),
                           list(c("A", "B")), from = "B", deps = deps)
  expect_identical(r$wsg, "Q")
})

# --- the post-condition for an added group (link#546) ------------------------

added_check <- function(unheld = character(0), missing = character(0),
                        unloaded = character(0)) {
  function(conn, aoi, cfg, loaded, on_fail, ...) {
    stopifnot(identical(on_fail, "warn"))
    st <- if (length(c(unheld, missing, unloaded))) "warn" else "pass"
    list(aoi = aoi, status = st,
         dams = data.frame(watershed_group_code = missing),
         wsgs_unheld = unheld, wsgs_missing = missing, wsgs_unloaded = unloaded,
         note = NA_character_)
  }
}

test_that(".lnk_wsg_check_added overrides when only groups outside the run are named", {
  g <- .lnk_wsg_check_added(fake_conn(), "E", lnk_config("default"), list(),
                            run = c("A", "B", "E"),
                            check = added_check(unheld = c("G", "H")))
  expect_identical(g$status, "override")
  expect_match(g$note, "guard(override)", fixed = TRUE)
  expect_match(g$note, "link#546")
  expect_match(g$note, "outside the run (G,H)", fixed = TRUE)
  expect_match(g$note, "recomputed unchecked")
})

test_that(".lnk_wsg_check_added passes a group whose check passes", {
  g <- .lnk_wsg_check_added(fake_conn(), "E", lnk_config("default"), list(),
                            run = c("A", "E"), check = added_check())
  expect_identical(g$status, "pass")
})

test_that(".lnk_wsg_check_added refuses each kind of refusal naming a run group", {
  cfg <- lnk_config("default")
  for (chk in list(added_check(unheld = c("B", "G")),
                   added_check(missing = "B"),
                   added_check(unloaded = c("G", "B")))) {
    expect_error(.lnk_wsg_check_added(fake_conn(), "E", cfg, list(),
                                      run = c("A", "B", "E"), check = chk),
                 "link#546.*groups of the run itself: B")
  }
})

test_that("the recompute takes the narrow check for an added group (link#546)", {
  f <- testthat::test_path("..", "..", "data-raw", "wsg_recompute_one.R")
  skip_if_not(file.exists(f), "data-raw not in this tree")
  txt <- paste(readLines(f), collapse = "\n")
  expect_match(txt, 'Sys.getenv("LNK_LINE_ADDED"', fixed = TRUE)
  expect_match(txt, 'Sys.getenv("LNK_RUN_WSGS"', fixed = TRUE)
  expect_match(txt, ".lnk_wsg_check_added", fixed = TRUE)
  # Only an added group, and only without an operator's reason, takes it.
  expect_match(txt, "if (!nzchar(trimws(note)) && wsg %in% .added) {", fixed = TRUE)
  expect_match(txt, "notes = .rc_note", fixed = TRUE)
})

test_that("the variants base checks in warn mode, adds one level over the focal groups, and binds after (link#546)", {
  f <- testthat::test_path("..", "..", "data-raw", "habitat_variants_build.R")
  skip_if_not(file.exists(f), "data-raw not in this tree")
  x <- readLines(f)
  b <- grep("^run_base <- function\\(\\) \\{", x)
  body <- x[b:(b + which(x[-seq_len(b)] == "}")[1])]
  added <- grep(".lnk_wsg_line_added(conn, cfg_base, loaded, list(closure),", body, fixed = TRUE)
  expect_length(added, 1L)
  # keep_held: a resumed base re-models a held group not built at HEAD.
  expect_match(body[added + 1L], "from = focal, keep_held = TRUE)$wsg", fixed = TRUE)
  expect_length(grep('writeLines(added, file.path(dir_out, "line_added.txt"))', body, fixed = TRUE), 1L)
  loop <- grep("  for (w in c(closure, added)) {", body, fixed = TRUE)
  expect_length(loop, 1L)
  modes <- grep('on_fail = "(warn|error)"', body, value = TRUE)
  # Before modelling: warn. After the focal re-settle: error, and it binds.
  expect_length(modes, 2L)
  expect_match(modes[1], 'on_fail = "warn"', fixed = TRUE)
  expect_match(modes[2], 'on_fail = "error"', fixed = TRUE)
  expect_lt(added, loop)
})
