cfg_fixture <- function() {
  lnk_config("bcfishpass")
}

loaded_fixture <- function() {
  spp <- c("BT", "CH", "CM", "CO", "PK", "SK", "ST", "WCT")
  presence <- data.frame(watershed_group_code = c("PARS", "LSAL", "SALR", "TABR"),
                         stringsAsFactors = FALSE)
  for (sp in tolower(spp)) presence[[sp]] <- "t"
  list(
    parameters_fresh = data.frame(
      species_code        = spp,
      access_gradient_max = c(0.25, 0.15, 0.15, 0.15, 0.15, 0.15, 0.20, 0.20),
      stringsAsFactors = FALSE
    ),
    wsg_species_presence = presence
  )
}

test_that("lnk_barriers_unify emits a UNION of anthropogenic + gradient + falls", {
  captured <- character(0)
  m_query <- mockery::mock(data.frame(x = integer(0)))  # subsurface absent
  local_mocked_bindings(
    .lnk_sql_barrier_selected = function(...) "barrier_status IN ('BARRIER', 'POTENTIAL')")
  m_quote_str <- mockery::mock(DBI::SQL("'working_pars'"), cycle = TRUE)
  local_mocked_bindings(
    .lnk_db_execute = function(conn, sql) {
      captured <<- c(captured, sql); invisible(NULL)
    }
  )
  with_mocked_bindings(
    dbGetQuery = m_query,
    dbQuoteString = m_quote_str,
    .package = "DBI",
    {
      lnk_barriers_unify(
        conn = structure(list(), class = "DBIConnection"),
        aoi = "PARS",
        cfg = cfg_fixture(),
        loaded = loaded_fixture(),
        schema = "working_pars"
      )
    }
  )

  sql <- paste(captured, collapse = "\n")

  # Top-level: DROP + CREATE TABLE working_pars.barriers AS <UNION>.
  expect_match(sql, "DROP TABLE IF EXISTS working_pars\\.barriers")
  expect_match(sql, "CREATE TABLE working_pars\\.barriers AS")
  expect_match(sql, "UNION ALL")

  # Anthropogenic branch — from <schema>.crossings.
  expect_match(sql, "FROM working_pars\\.crossings")
  expect_match(sql, "WHERE barrier_status IN \\('BARRIER', 'POTENTIAL'\\)")
  expect_match(sql, "crossing_source\\s+AS barrier_source")

  # Gradient branch.
  expect_match(sql, "'GRADIENT'::text\\s+AS barrier_source")
  expect_match(sql, "FROM working_pars\\.gradient_barriers_raw")
  expect_match(sql, "'GRADIENT-' \\|\\|")

  # Falls branch.
  expect_match(sql, "'FALLS'::text\\s+AS barrier_source")
  expect_match(sql, "FROM working_pars\\.falls f")
  expect_match(sql, "'FALLS-' \\|\\|")

  # Subsurface absent → no subsurface branch.
  expect_no_match(sql, "'SUBSURFACE_FLOW'")
  expect_no_match(sql, "FROM working_pars\\.barriers_subsurfaceflow")
})

test_that("lnk_barriers_unify includes subsurface_flow when staging table present", {
  captured <- character(0)
  m_query <- mockery::mock(data.frame(x = 1L))  # subsurface present
  local_mocked_bindings(
    .lnk_sql_barrier_selected = function(...) "barrier_status IN ('BARRIER', 'POTENTIAL')")
  m_quote_str <- mockery::mock(DBI::SQL("'working_pars'"), cycle = TRUE)
  local_mocked_bindings(
    .lnk_db_execute = function(conn, sql) {
      captured <<- c(captured, sql); invisible(NULL)
    }
  )
  with_mocked_bindings(
    dbGetQuery = m_query,
    dbQuoteString = m_quote_str,
    .package = "DBI",
    {
      lnk_barriers_unify(
        conn = structure(list(), class = "DBIConnection"),
        aoi = "PARS",
        cfg = cfg_fixture(),
        loaded = loaded_fixture(),
        schema = "working_pars"
      )
    }
  )

  sql <- paste(captured, collapse = "\n")
  expect_match(sql, "'SUBSURFACE_FLOW'::text\\s+AS barrier_source")
  expect_match(sql, "FROM working_pars\\.barriers_subsurfaceflow")
  expect_match(sql, "'SUBSURFACE-' \\|\\|")
})

test_that("lnk_barriers_unify emits a USER_DEFINITE branch from barriers_definite", {
  captured <- character(0)
  m_query <- mockery::mock(data.frame(x = integer(0)))  # subsurface absent
  local_mocked_bindings(
    .lnk_sql_barrier_selected = function(...) "barrier_status IN ('BARRIER', 'POTENTIAL')")
  m_quote_str <- mockery::mock(DBI::SQL("'working_pars'"), cycle = TRUE)
  local_mocked_bindings(
    .lnk_db_execute = function(conn, sql) {
      captured <<- c(captured, sql); invisible(NULL)
    }
  )
  with_mocked_bindings(
    dbGetQuery = m_query,
    dbQuoteString = m_quote_str,
    .package = "DBI",
    {
      lnk_barriers_unify(
        conn = structure(list(), class = "DBIConnection"),
        aoi = "PARS",
        cfg = cfg_fixture(),
        loaded = loaded_fixture(),
        schema = "working_pars"
      )
    }
  )

  sql <- paste(captured, collapse = "\n")

  # User-definite branch: own barrier_source + namespaced id, sourced from
  # <schema>.barriers_definite, ltree resolved via the FWA join (mirrors
  # FALLS + bcfp barriers_user_definite.sql). link#200.
  expect_match(sql, "'USER_DEFINITE'::text\\s+AS barrier_source")
  expect_match(sql, "FROM working_pars\\.barriers_definite d")
  expect_match(sql, "'USER_DEFINITE-' \\|\\|")
  expect_match(sql, "JOIN whse_basemapping\\.fwa_stream_networks_sp s")
  # Blocks all species in the set (the override-exempt user set is universal).
  expect_match(sql,
               "ARRAY\\['BT', 'CH', 'CM', 'CO', 'PK', 'SK', 'ST', 'WCT'\\]::text\\[\\]\\s+AS blocks_species")
  # Only blue_line_key + downstream_route_measure referenced from `d`
  # (empty-fallback shape safety) — no d.wscode_ltree / d.barrier_type.
  expect_no_match(sql, "d\\.wscode_ltree")
  expect_no_match(sql, "d\\.barrier_type")
})

test_that("lnk_barriers_unify derives gradient blocks_species per class from parameters_fresh", {
  captured <- character(0)
  m_query <- mockery::mock(data.frame(x = integer(0)))
  local_mocked_bindings(
    .lnk_sql_barrier_selected = function(...) "barrier_status IN ('BARRIER', 'POTENTIAL')")
  m_quote_str <- mockery::mock(DBI::SQL("'working_pars'"), cycle = TRUE)
  local_mocked_bindings(
    .lnk_db_execute = function(conn, sql) {
      captured <<- c(captured, sql); invisible(NULL)
    }
  )
  with_mocked_bindings(
    dbGetQuery = m_query,
    dbQuoteString = m_quote_str,
    .package = "DBI",
    {
      lnk_barriers_unify(
        conn = structure(list(), class = "DBIConnection"),
        aoi = "PARS",
        cfg = cfg_fixture(),
        loaded = loaded_fixture(),
        schema = "working_pars"
      )
    }
  )

  sql <- paste(captured, collapse = "\n")

  # Per parameters_fresh fixture and .lnk_classes_bcfp (class 1500 ↔
  # threshold 0.15): blockers at this class are species whose
  # access_gradient_max <= 0.15 -> CH/CM/CO/PK/SK. BT (0.25),
  # ST/WCT (0.20) are NOT blockers at this class.
  expect_match(sql,
               "WHEN g\\.gradient_class = 1500 THEN ARRAY\\['CH', 'CM', 'CO', 'PK', 'SK'\\]")

  # At class 2500 (threshold 0.25), all species with access_gradient_max
  # <= 0.25 block — that's everything in our fixture (BT, ST, WCT join
  # the salmon set).
  expect_match(sql,
               "WHEN g\\.gradient_class = 2500 THEN ARRAY\\['BT', 'CH', 'CM', 'CO', 'PK', 'SK', 'ST', 'WCT'\\]")
})

test_that("lnk_barriers_unify validates argument shapes", {
  cfg <- cfg_fixture()
  loaded <- loaded_fixture()
  expect_error(lnk_barriers_unify("not a conn", "PARS", cfg, loaded))
  conn <- structure(list(), class = "DBIConnection")
  expect_error(lnk_barriers_unify(conn, "", cfg, loaded))
  expect_error(lnk_barriers_unify(conn, "PARS", list(), loaded),
               "cfg")
  expect_error(lnk_barriers_unify(conn, "PARS", cfg, list()),
               "loaded\\$parameters_fresh")
})

test_that("every barrier id is numbered in a stated order (link#367)", {
  # row_number() OVER () numbers rows in scan order, so two builds from the
  # same inputs could give a barrier different ids (link#277).
  src <- paste(deparse(lnk_barriers_unify), collapse = "\n")
  expect_false(grepl("row_number() OVER ()", src, fixed = TRUE))
  n_numbered <- lengths(regmatches(src, gregexpr("row_number() OVER (", src, fixed = TRUE)))
  expect_identical(n_numbered, 4L)
  # Falls and user-definite rows join FWA segments, and a point in the ~1 mm
  # overlap between two segments joins both, so their order ends on the
  # joined linear_feature_id.
  # deparse() writes a string's newlines as a literal backslash-n.
  flat <- gsub("(\\\\n|\\s)+", " ", src)
  expect_match(flat, "f.downstream_route_measure, s.linear_feature_id", fixed = TRUE)
  expect_match(flat, "d.downstream_route_measure, s.linear_feature_id", fixed = TRUE)
})

test_that("no branch calls FWA_LocateAlong() in its SELECT list (#326)", {
  captured <- character(0)
  local_mocked_bindings(
    .lnk_db_execute = function(conn, sql) {
      captured <<- c(captured, sql); invisible(NULL)
    },
    .lnk_sql_barrier_selected = function(...) "barrier_rule_id IS NOT NULL"
  )
  with_mocked_bindings(
    dbGetQuery = mockery::mock(data.frame(x = 1L)),  # subsurface present
    dbQuoteString = mockery::mock(DBI::SQL("'working_pars'"), cycle = TRUE),
    .package = "DBI",
    lnk_barriers_unify(conn = structure(list(), class = "DBIConnection"),
                       aoi = "PARS", cfg = cfg_fixture(),
                       loaded = loaded_fixture(), schema = "working_pars")
  )
  sql <- paste(captured, collapse = "\n")
  # A set-returning call in a SELECT list drops the row when it returns none.
  expect_no_match(sql, "ST_Force2D\\(FWA_LocateAlong")
  # Gradient, falls, user-definite and subsurface each locate through it.
  expect_identical(lengths(regmatches(sql, gregexpr("FROM FWA_LocateAlong\\(", sql))), 4L)
})

test_that("a measure in FWA's segment gap still gets a point (#326)", {
  conn <- skip_if_no_db()
  # MORR blue line 360611439: segment 139051732 starts at 1153.6404 m and the
  # one below ends short of it, so 1153.64 sits in the gap. Where this database's
  # FWA_LocateAlong() gives no point there the fallback answers; the next test
  # takes the fallback on any database.
  sql <- sprintf(
    "SELECT ST_AsText(%s) AS gap_pt, ST_AsText(%s) AS mid_pt,
            ST_AsText(ST_Force2D((SELECT geom FROM FWA_LocateAlong(360611439, 1500)))) AS fwa_pt",
    .lnk_sql_locate("360611439", "1153.64"),
    .lnk_sql_locate("360611439", "1500")
  )
  pts <- DBI::dbGetQuery(conn, sql)
  expect_match(pts$gap_pt, "^POINT\\(")
  # Where FWA_LocateAlong() answers, the helper returns its point.
  expect_identical(pts$mid_pt, pts$fwa_pt)

  # Through columns named like FWA's own, as unify passes them: each gap point
  # lands on its own line, two lines in one statement.
  sql <- sprintf(
    "SELECT ST_Distance(%s, (SELECT ST_Force2D(ST_Collect(s.geom))
                               FROM whse_basemapping.fwa_stream_networks_sp s
                              WHERE s.blue_line_key = g.blue_line_key)) AS dist
       FROM (VALUES (360611439, 1153.64::double precision),
                    (360656798, 900.63::double precision))
            g(blue_line_key, downstream_route_measure)",
    .lnk_sql_locate("g.blue_line_key", "g.downstream_route_measure")
  )
  d <- DBI::dbGetQuery(conn, sql)
  expect_identical(nrow(d), 2L)
  expect_true(all(d$dist < 0.01))
})

test_that("the gap fallback takes the nearest segment's end (#715)", {
  conn <- skip_if_no_db()
  s <- local_test_schema(conn, "locate")
  # A FWA_LocateAlong() that answers nowhere, ahead of FWA's on the search path,
  # so the fallback runs whatever this database's own function does. The path is
  # set for one transaction, rolled back before the schema is dropped.
  sql <- sprintf(
    "CREATE FUNCTION %s.fwa_locatealong(blue_line_key integer,
                                        downstream_route_measure double precision)
     RETURNS TABLE(geom geometry) LANGUAGE sql AS 'SELECT NULL::geometry WHERE false'",
    s
  )
  DBI::dbExecute(conn, sql)
  DBI::dbBegin(conn)
  withr::defer(DBI::dbRollback(conn))
  path <- DBI::dbGetQuery(conn, "SELECT current_setting('search_path') AS p")$p
  DBI::dbExecute(conn, sprintf("SET LOCAL search_path TO %s, %s", s, path))
  # The stand-in is the one called: no point mid-segment, where FWA's has one.
  sql <- "SELECT count(*)::int AS n FROM FWA_LocateAlong(360611439, 1500)"
  n <- DBI::dbGetQuery(conn, sql)$n
  expect_identical(n, 0L)

  # Only gap measures: the fallback takes the segment with the nearest end, which
  # in the middle of a segment can be far off.
  sql <- sprintf(
    "SELECT ST_Distance(%s, (SELECT ST_Force2D(ST_EndPoint(ST_GeometryN(s.geom, 1)))
                               FROM whse_basemapping.fwa_stream_networks_sp s
                              WHERE s.linear_feature_id = g.lfid)) AS dist
       FROM (VALUES (360611439, 1153.64::double precision, 139051606),
                    (360656798, 900.63::double precision, 139054311))
            g(blue_line_key, downstream_route_measure, lfid)",
    .lnk_sql_locate("g.blue_line_key", "g.downstream_route_measure")
  )
  d <- DBI::dbGetQuery(conn, sql)
  expect_identical(nrow(d), 2L)
  expect_true(all(d$dist < 0.01))
})

test_that(".lnk_sql_locate() refuses a bare column name (#326)", {
  # A bare name binds to the fallback's own FWA table, whose columns share it.
  expect_error(.lnk_sql_locate("blue_line_key", "downstream_route_measure"),
               "alias-qualified")
  expect_error(.lnk_sql_locate("g.blue_line_key", "downstream_route_measure"),
               "downstream_route_measure")
  expect_type(.lnk_sql_locate("g.blue_line_key", "1153.64"), "character")
})

# -- one holder per gradient position (link#386) ------------------------------

test_that("a group holds only the gradient positions it owns (#386, DB)", {
  conn <- skip_if_no_db()
  s <- paste0("zz_lnk_t386_unify_", Sys.getpid())
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s))
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", s))
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s)))
  # The Salmon River (356364485) runs TABR (0 to 149 m), LSAL, then SALR from
  # 124906.77; every one of them scans it whole. 67492.17 sits on LSAL,
  # 124906.769 in the LSAL / SALR overlap (LSAL by the pick), 200000 on SALR.
  for (t in c("falls", "barriers_definite")) {
    DBI::dbExecute(conn, sprintf(
      "CREATE TABLE %s.%s (blue_line_key integer,
         downstream_route_measure double precision, watershed_group_code text)",
      s, t))
  }
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.crossings (aggregated_crossings_id text,
       watershed_group_code text, crossing_source text,
       crossing_feature_type text, barrier_status text,
       linear_feature_id bigint, blue_line_key integer, watershed_key integer,
       downstream_route_measure double precision, wscode_ltree ltree,
       localcode_ltree ltree, geom geometry(Point, 3005))", s))
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s.gradient_barriers_raw AS
     SELECT * FROM (VALUES (356364485, 67492.17::double precision, 1500, 'gradient'),
                           (356364485, 124906.769::double precision, 1500, 'gradient'),
                           (356364485, 200000.5::double precision, 1500, 'gradient'))
       v(blue_line_key, downstream_route_measure, gradient_class, label)", s))
  .lnk_pipeline_prep_locate(conn, s)
  held <- function(aoi, loaded = loaded_fixture()) {
    lnk_barriers_unify(conn, aoi = aoi, cfg = cfg_fixture(), loaded = loaded,
                       schema = s)
    DBI::dbGetQuery(conn, sprintf(
      "SELECT downstream_route_measure AS m FROM %s.barriers
        WHERE barrier_source = 'GRADIENT' ORDER BY 1", s))$m
  }
  expect_equal(held("LSAL"), c(67492.17, 124906.769))
  expect_equal(held("SALR"), 200000.5)
  expect_equal(held("TABR"), numeric(0))
  # An owner the bundle does not model: its positions fall to the
  # lowest-coded modelled group scanning the line.
  no_lsal <- loaded_fixture()
  no_lsal$wsg_species_presence <-
    no_lsal$wsg_species_presence[no_lsal$wsg_species_presence$watershed_group_code != "LSAL", ]
  expect_equal(held("SALR", no_lsal), c(67492.17, 124906.769, 200000.5))
  expect_equal(held("TABR", no_lsal), numeric(0))
})

test_that(".lnk_sql_gradient_held() refuses a group the bundle does not model (#386)", {
  expect_error(.lnk_sql_gradient_held("w.gradient_barriers_raw", "g", "PARS", "BULK"),
               "not among the groups the bundle models")
  expect_error(.lnk_sql_gradient_held("w.gradient_barriers_raw", "g", "PARS", character(0)),
               "non-empty")
})
