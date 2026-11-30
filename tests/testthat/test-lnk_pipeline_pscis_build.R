test_that(".lnk_pipeline_pscis_build emits the five-step SQL chain", {
  conn <- structure(list(), class = "DBIConnection")
  m_exec <- mockery::mock(1L, cycle = TRUE)
  # Probe for xref staging returns "present" so Step 5 runs too.
  m_query <- mockery::mock(data.frame(present = TRUE,
                                      column_name = "stream_crossing_id"),
                           cycle = TRUE)
  m_quote_id <- mockery::mock(DBI::SQL("\"x\""), cycle = TRUE)
  m_quote_str <- mockery::mock(DBI::SQL("'x'"), cycle = TRUE)
  m_pick <- mockery::mock(invisible(NULL))

  with_mocked_bindings(
    dbExecute = m_exec,
    dbGetQuery = m_query,
    dbQuoteIdentifier = m_quote_id,
    dbQuoteString = m_quote_str,
    .package = "DBI",
    {
      with_mocked_bindings(
        frs_candidates_pick = m_pick,
        frs_point_snap = mockery::mock(invisible(NULL), cycle = TRUE),
        .package = "fresh",
        {
          link:::.lnk_pipeline_pscis_build(
            conn = conn, aoi = "ADMS", schema = "working_adms"
          )
        }
      )
    }
  )

  sql <- paste(vapply(mockery::mock_args(m_exec),
                      function(a) a[[2]], character(1)),
               collapse = "\n")

  # Step 1: multi-stream snap → pscis_stream_candidates (built by
  # lnk_points_snap which calls dbExecute under the hood).
  expect_match(sql, "CREATE TABLE working_adms\\.pscis_stream_candidates")

  # Step 2: enrich + score → pscis_streams_150m. Verify the verbatim
  # bcfp name_score + width_order_score CASE markers + the modelled
  # LEFT JOIN inline.
  expect_match(sql, "CREATE TABLE working_adms\\.pscis_streams_150m AS")
  expect_match(sql, "name_score")
  expect_match(sql, "width_order_score")
  expect_match(sql,
               "replace\\(UPPER\\(a\\.stream_name\\), ' CR\\.', ' CREEK'\\)")
  expect_match(sql, "modelled_xing_dist_instream")

  # Step 3: b-side dedup UPDATE + close-enough reset.
  expect_match(sql, "WITH dups AS")
  expect_match(sql, "multiple_match_ind = TRUE")
  expect_match(sql,
               "SET multiple_match_ind = NULL\\s+WHERE multiple_match_ind IS TRUE")

  # Step 3b: one modelled crossing per PSCIS per stream, nearest instream
  # (bcfp's `nearest` UPDATE, link#367), with an id tie-break.
  expect_match(sql, "WITH nearest AS")
  expect_match(sql, "SELECT DISTINCT ON \\(stream_crossing_id, blue_line_key\\)")
  expect_match(sql, "modelled_xing_dist_instream ASC, modelled_crossing_id ASC")

  # Step 4: frs_candidates_pick called once.
  mockery::expect_called(m_pick, 1)
  pick_args <- mockery::mock_args(m_pick)[[1]]
  expect_equal(pick_args$table_in,  "working_adms.pscis_streams_150m")
  expect_equal(pick_args$table_to,  "working_adms.pscis_picked")
  expect_equal(pick_args$col_key,   "stream_crossing_id")
  expect_match(pick_args$exp_filter,
               "name_score != -100 AND width_order_score != -100")
  expect_identical(pick_args$order_by, link:::.lnk_pscis_pick_order)

  # Step 4b: AOI filter → <schema>.pscis.
  expect_match(sql, "CREATE TABLE working_adms\\.pscis AS")
  expect_match(sql, "FROM working_adms\\.pscis_picked")
  # Every snap row records where it came from (link#529).
  expect_match(sql,
               "SELECT \\*, 'snap'::text AS match_source\\s+FROM working_adms\\.pscis_picked")

  # Step 4c: DBSCAN 5m cluster dedup.
  expect_match(sql, "ST_ClusterDBSCAN\\(geom_snapped, 5, 1\\)")
  expect_match(sql, "DISTINCT ON \\(cid\\)")
  # Ends on the PSCIS id, so two crossings tied on distance, date and
  # modelled crossing do not fall to encounter order (link#277).
  expect_match(sql, "p\\.modelled_crossing_id ASC NULLS LAST,\\s+p\\.stream_crossing_id ASC")

  # Step 4d: UNIQUE(blk,drm) dedup.
  expect_match(sql,
               "DISTINCT ON \\(blue_line_key, downstream_route_measure\\)")

  # Step 5: xref UPDATE + INSERT (two-branch UNION ALL).
  expect_match(sql,
               "DELETE FROM working_adms\\.pscis\\s+WHERE stream_crossing_id IN")
  expect_match(sql, "INSERT INTO working_adms\\.pscis")
  expect_match(sql, "UNION ALL")
  expect_match(sql, "x\\.modelled_crossing_id IS NOT NULL")
  expect_match(sql, "x\\.linear_feature_id IS NOT NULL")
  # One row per PSCIS id, Branch A first: an xref row setting both ids
  # emitted twice and broke barriers_pkey (KITR 203838, link#246).
  expect_match(sql, "SELECT DISTINCT ON \\(u\\.stream_crossing_id\\)")
  expect_match(sql, "1 AS branch_rank")
  expect_match(sql, "2 AS branch_rank")
  expect_match(sql, "ORDER BY u\\.stream_crossing_id, u\\.branch_rank")
  # Every xref row records where it came from (link#529): the INSERT names
  # its columns, so match_source is listed and written as 'xref'.
  expect_match(sql, "geom_snapped, match_source\\s+\\)")
  expect_match(sql, "u\\.geom_snapped, 'xref'::text AS match_source")
})

test_that(".lnk_pipeline_pscis_build skips Step 5 when xref staging table absent", {
  conn <- structure(list(), class = "DBIConnection")
  m_exec <- mockery::mock(1L, cycle = TRUE)
  # Probe returns zero rows → no xref staging table.
  m_query <- mockery::mock(data.frame(present = FALSE,
                                      column_name = "stream_crossing_id"),
                           cycle = TRUE)
  m_quote_id <- mockery::mock(DBI::SQL("\"x\""), cycle = TRUE)
  m_quote_str <- mockery::mock(DBI::SQL("'x'"), cycle = TRUE)

  with_mocked_bindings(
    dbExecute = m_exec,
    dbGetQuery = m_query,
    dbQuoteIdentifier = m_quote_id,
    dbQuoteString = m_quote_str,
    .package = "DBI",
    {
      with_mocked_bindings(
        frs_candidates_pick = mockery::mock(invisible(NULL)),
        frs_point_snap = mockery::mock(invisible(NULL), cycle = TRUE),
        .package = "fresh",
        {
          link:::.lnk_pipeline_pscis_build(
            conn = conn, aoi = "ADMS", schema = "working_adms"
          )
        }
      )
    }
  )
  sql <- paste(vapply(mockery::mock_args(m_exec),
                      function(a) a[[2]], character(1)),
               collapse = "\n")

  # Step 5 SQL markers must NOT appear.
  expect_no_match(sql,
                  "DELETE FROM working_adms\\.pscis\\s+WHERE stream_crossing_id IN")
  expect_no_match(sql, "INSERT INTO working_adms\\.pscis")
})

test_that(".lnk_pipeline_pscis_build stages xref from `loaded` when provided", {
  conn <- structure(list(), class = "DBIConnection")
  xref_df <- data.frame(
    stream_crossing_id   = c(1L, 2L),
    modelled_crossing_id = c(10L, NA_integer_),
    linear_feature_id    = c(NA_real_, 200),
    watershed_group_code = c("ADMS", "ADMS"),
    stringsAsFactors = FALSE
  )
  m_exec <- mockery::mock(1L, cycle = TRUE)
  m_query <- mockery::mock(data.frame(present = TRUE,
                                      column_name = "stream_crossing_id"),
                           cycle = TRUE)
  m_quote_id <- mockery::mock(DBI::SQL("\"x\""), cycle = TRUE)
  m_quote_str <- mockery::mock(DBI::SQL("'x'"), cycle = TRUE)
  m_write <- mockery::mock(invisible(NULL))

  with_mocked_bindings(
    dbExecute = m_exec,
    dbGetQuery = m_query,
    dbQuoteIdentifier = m_quote_id,
    dbQuoteString = m_quote_str,
    dbWriteTable = m_write,
    .package = "DBI",
    {
      with_mocked_bindings(
        frs_candidates_pick = mockery::mock(invisible(NULL)),
        frs_point_snap = mockery::mock(invisible(NULL), cycle = TRUE),
        .package = "fresh",
        {
          link:::.lnk_pipeline_pscis_build(
            conn = conn, aoi = "ADMS", schema = "working_adms",
            loaded = list(pscis_modelledcrossings_streams_xref = xref_df)
          )
        }
      )
    }
  )
  mockery::expect_called(m_write, 1)
  write_args <- mockery::mock_args(m_write)[[1]]
  expect_equal(write_args[[3]], xref_df)
})

test_that(".lnk_pipeline_pscis_build validates argument shapes", {
  conn <- structure(list(), class = "DBIConnection")
  expect_error(link:::.lnk_pipeline_pscis_build("nope", "ADMS", "s"))
  expect_error(link:::.lnk_pipeline_pscis_build(conn, "", "s"))
  expect_error(link:::.lnk_pipeline_pscis_build(conn, "ADMS", ""))
  expect_error(link:::.lnk_pipeline_pscis_build(conn, "ADMS", "s",
                                                snap_tolerance = -1))
  expect_error(link:::.lnk_pipeline_pscis_build(conn, "ADMS", "s",
                                                snap_num_features = 0))
})

test_that("the PSCIS pick ends on a key that breaks every output-changing tie", {
  ob <- link:::.lnk_pscis_pick_order
  # bcfp's two terms first, then the tie-breaks, in order (link#277).
  expect_identical(ob[[1]], "name_score DESC")
  expect_identical(utils::tail(ob, 5), c(
    # a tie at a shared vertex goes to the segment starting there (link#478)
    "snap_at_segment_end ASC",
    "segment_downstream_route_measure DESC",
    "linear_feature_id ASC",
    "modelled_xing_dist ASC",
    "modelled_crossing_id ASC NULLS LAST"
  ))
})

test_that("the PSCIS pick gives one answer whatever the row order (link#277)", {
  conn <- skip_if_no_db()
  withr::defer(DBI::dbExecute(conn, "DROP SCHEMA IF EXISTS zz_test_pick277 CASCADE"))
  DBI::dbExecute(conn, "DROP SCHEMA IF EXISTS zz_test_pick277 CASCADE")
  DBI::dbExecute(conn, "CREATE SCHEMA zz_test_pick277")

  # One PSCIS candidate on one linear feature, joined to two modelled
  # crossings: the shape of #362's ADMS 356333200 tie. Score and weighted
  # distance are equal; only the modelled crossing differs.
  cand <- data.frame(
    stream_crossing_id = 1L,
    linear_feature_id = 700276704,
    snap_at_segment_end = FALSE,
    segment_downstream_route_measure = 0,
    distance_to_stream = 12,
    name_score = 0L,
    width_order_score = 0L,
    multiple_match_ind = NA,
    modelled_crossing_id = c(101854L, 100122L),
    modelled_xing_dist = c(40, 25),
    modelled_xing_dist_instream = c(40, 25)
  )
  picks <- vapply(list(cand, cand[2:1, ]), function(d) {
    DBI::dbWriteTable(conn, DBI::Id(schema = "zz_test_pick277", table = "cand"),
                      d, overwrite = TRUE)
    fresh::frs_candidates_pick(
      conn,
      table_in = "zz_test_pick277.cand",
      table_to = "zz_test_pick277.picked",
      col_key = "stream_crossing_id",
      exp_filter = "name_score != -100 AND width_order_score != -100 AND multiple_match_ind IS NULL",
      order_by = link:::.lnk_pscis_pick_order
    )
    got <- DBI::dbGetQuery(conn, "SELECT modelled_crossing_id FROM zz_test_pick277.picked")
    got$modelled_crossing_id
  }, integer(1))
  # The closest modelled crossing wins in both row orders.
  expect_identical(picks, c(100122L, 100122L))
})

test_that("a tie at a shared vertex goes to the segment starting there (link#478)", {
  conn <- skip_if_no_db()
  withr::defer(DBI::dbExecute(conn, "DROP SCHEMA IF EXISTS zz_test_pick478 CASCADE"))
  DBI::dbExecute(conn, "DROP SCHEMA IF EXISTS zz_test_pick478 CASCADE")
  DBI::dbExecute(conn, "CREATE SCHEMA zz_test_pick478")
  pick <- function(d) {
    DBI::dbWriteTable(conn, DBI::Id(schema = "zz_test_pick478", table = "cand"),
                      d, overwrite = TRUE)
    fresh::frs_candidates_pick(
      conn, table_in = "zz_test_pick478.cand", table_to = "zz_test_pick478.picked",
      col_key = "stream_crossing_id",
      exp_filter = "name_score != -100 AND width_order_score != -100 AND multiple_match_ind IS NULL",
      order_by = link:::.lnk_pscis_pick_order)
    DBI::dbGetQuery(conn, "SELECT linear_feature_id FROM zz_test_pick478.picked")$linear_feature_id
  }
  base <- data.frame(stream_crossing_id = 1L, name_score = 0L,
                     width_order_score = 0L, multiple_match_ind = NA,
                     distance_to_stream = 30, modelled_xing_dist = 0,
                     modelled_xing_dist_instream = NA_real_,
                     modelled_crossing_id = NA_integer_)
  # One stream: the lower id ends at the vertex, the higher id starts
  # there. bcfp's order took the lower id; the segment starting at the
  # vertex wins, in both row orders.
  one <- cbind(base[c(1, 1), ], linear_feature_id = c(10, 20),
               snap_at_segment_end = c(TRUE, FALSE),
               segment_downstream_route_measure = c(500, 812.4))
  expect_identical(pick(one), 20)
  expect_identical(pick(one[2:1, ]), 20)
  # Two streams: a tributary's mouth (start 0) against the top end of the
  # line it meets (higher start). "Higher measure" would take the line's
  # top; the tributary starting at the vertex wins.
  two <- cbind(base[c(1, 1), ], linear_feature_id = c(30, 40),
               snap_at_segment_end = c(FALSE, TRUE),
               segment_downstream_route_measure = c(0, 1021))
  expect_identical(pick(two), 30)
  expect_identical(pick(two[2:1, ]), 30)
})

test_that("each placed PSCIS records whether the snap or the xref placed it (link#529)", {
  conn <- skip_if_no_db()
  s <- "zz_test_pscis529"
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s)))
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s))
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", s))
  # A small PSCIS source: ADMS's assessments, so the snap is quick.
  DBI::dbExecute(conn, sprintf("
    CREATE TABLE %s.pscis_src AS
    SELECT p.* FROM whse_fish.pscis_assessment_svw p
    JOIN whse_basemapping.fwa_watershed_groups_poly g
      ON ST_Intersects(p.geom, g.geom)
    WHERE g.watershed_group_code = 'ADMS'", s))
  build <- function(loaded = NULL) {
    link:::.lnk_pipeline_pscis_build(conn, aoi = "ADMS", schema = s,
                                     loaded = loaded,
                                     pscis_table = paste0(s, ".pscis_src"))
    DBI::dbGetQuery(conn, sprintf(
      "SELECT stream_crossing_id, modelled_crossing_id, linear_feature_id,
              match_source, name_score, width_order_score
       FROM %s.pscis ORDER BY stream_crossing_id", s))
  }

  snapped <- build()
  skip_if(sum(!is.na(snapped$modelled_crossing_id)) < 2L,
          "ADMS has fewer than two PSCIS matched to a modelled crossing here")
  expect_gt(nrow(snapped), 0L)
  expect_true(all(snapped$match_source == "snap"))

  # Two xref rows on placed assessments: one by modelled crossing alone, one
  # setting both ids (Branch A and Branch B both emit it; one row survives).
  m <- snapped[!is.na(snapped$modelled_crossing_id), ][1:2, ]
  xref <- data.frame(
    stream_crossing_id   = m$stream_crossing_id,
    modelled_crossing_id = m$modelled_crossing_id,
    linear_feature_id    = c(NA_real_, as.numeric(m$linear_feature_id[2])),
    watershed_group_code = "ADMS"
  )
  DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s.pscis_modelledcrossings_streams_xref", s))
  got <- build(list(pscis_modelledcrossings_streams_xref = xref))

  expect_false(anyDuplicated(got$stream_crossing_id) > 0L)
  is_x <- got$stream_crossing_id %in% xref$stream_crossing_id
  expect_equal(sum(is_x), 2L)
  expect_true(all(got$match_source[is_x] == "xref"))
  expect_true(all(got$match_source[!is_x] == "snap"))
  # The xref INSERT carries no scores.
  expect_true(all(is.na(got$name_score[is_x])))
  expect_true(all(is.na(got$width_order_score[is_x])))
})
