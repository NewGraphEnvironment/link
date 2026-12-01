test_that("segment lines join their FWA feature by linear_feature_id, not measure", {
  sql <- .lnk_segment_lines_sql("zz.seg")
  expect_match(sql, "f.linear_feature_id = s.linear_feature_id", fixed = TRUE)
  expect_match(sql, "ST_LocateBetween(f.geom, s.downstream_route_measure,",
               fixed = TRUE)
  expect_match(sql, "ST_Force2D(ST_GeometryN(c.cut, 1))", fixed = TRUE)
  # no join on measure equality anywhere
  expect_no_match(sql, "downstream_route_measure\\s*=")
  expect_no_match(sql, "blue_line_key\\s*=")
  # the line is NULL unless the cut is one line part
  expect_match(sql, "CASE WHEN c.status = 'ok' THEN", fixed = TRUE)
  expect_match(sql, "ST_NumGeometries(x.cut) IS DISTINCT FROM 1 THEN 'parts'",
               fixed = TRUE)
  expect_match(sql, "'ST_LineString'", fixed = TRUE)
  expect_match(sql, "IS NULL THEN 'no_feature'", fixed = TRUE)
})

test_that("segment lines refuse an unsafe relation name, accept a subquery", {
  expect_error(.lnk_segment_lines_sql("zz.seg; DROP TABLE x"), "disallowed")
  expect_error(.lnk_segment_lines_sql("zz.seg", fwa = "a b"), "disallowed")
  sql <- .lnk_segment_lines_sql("(SELECT 1 AS linear_feature_id)")
  expect_match(sql, "FROM (SELECT 1 AS linear_feature_id) s", fixed = TRUE)
})

test_that("a row with no line refuses, naming each cause and its count", {
  expect_true(.lnk_segment_lines_refuse(c("ok", "ok")))
  expect_error(.lnk_segment_lines_refuse(c("ok", "no_feature", "parts", "parts")),
               "1 no_feature, 2 parts")
  expect_error(.lnk_segment_lines_refuse(c(ok = 5, not_line = 1)),
               "1 not_line")
  expect_true(.lnk_segment_lines_refuse(c(ok = 5, parts = 0)))
  expect_error(.lnk_segment_lines_refuse(c("ok", NA)), "1 <NA>")
})

test_that("each segment's cut is one 2D line of its own length (live)", {
  conn <- local_fwapg()
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE zz_seglines AS
    WITH f AS (
      SELECT linear_feature_id, downstream_route_measure AS d,
             upstream_route_measure AS u
        FROM whse_basemapping.fwa_stream_networks_sp
       WHERE watershed_group_code IN ('BULK', 'MORR')
       ORDER BY linear_feature_id LIMIT 2000)
    SELECT linear_feature_id, d AS downstream_route_measure,
           (d + u) / 2 AS upstream_route_measure, (u - d) / 2 AS length_metre
      FROM f
    UNION ALL
    -- past the feature's upstream measure by under 1e-9 m: still one line
    SELECT linear_feature_id, (d + u) / 2, u + 9e-13, (u - d) / 2 FROM f")
  withr::defer(DBI::dbExecute(conn, "DROP TABLE IF EXISTS zz_seglines"))
  r <- DBI::dbGetQuery(conn, paste0(
    "SELECT line_status, n_parts, ST_NDims(geom) AS nd,
            abs(ST_Length(geom) - length_metre) AS diff
       FROM (", .lnk_segment_lines_sql("zz_seglines", "s.length_metre"), ") q"))
  expect_equal(nrow(r), 4000L)
  expect_true(all(r$line_status == "ok"))
  expect_true(all(r$n_parts == 1L))
  expect_true(all(r$nd == 2L))
  expect_lt(max(r$diff), 1e-6)

  DBI::dbExecute(conn, "INSERT INTO zz_seglines VALUES (-1, 0, 10, 10)")
  DBI::dbExecute(conn, "
    INSERT INTO zz_seglines
    SELECT linear_feature_id, downstream_route_measure,
           downstream_route_measure, 0 FROM zz_seglines LIMIT 1")
  s <- DBI::dbGetQuery(conn, paste0(
    "SELECT line_status, geom IS NULL AS no_geom FROM (",
    .lnk_segment_lines_sql("zz_seglines"), ") q WHERE line_status <> 'ok'"))
  expect_setequal(s$line_status, c("no_feature", "not_line"))
  expect_true(all(s$no_geom))
})
