# nolint start: indentation_linter, brace_linter
# The crossing layer (link#711): what decides each assessed crossing, held
# against the barriers two builds persisted.

cases <- function() {
  utils::read.csv(text = "id,drop,result,status,correction,main
1,0.49,BARRIER,ASSESSED,,TRUE
2,0.5,PASSABLE,ASSESSED,,TRUE
3,0,POTENTIAL,ASSESSED,,TRUE
4,,BARRIER,ASSESSED,,TRUE
5,,PASSABLE,ASSESSED,,TRUE
6,0.9,BARRIER,ASSESSED,PASSABLE,TRUE
7,0.1,PASSABLE,ASSESSED,BARRIER,TRUE
8,1.2,PASSABLE,REMEDIATED,,TRUE
9,,PASSABLE,REMEDIATED,,TRUE
10,0.8,BARRIER,DESIGN,,FALSE
11,0.8,BARRIER,DESIGN,,TRUE
12,,UNKNOWN,ASSESSED,,TRUE", na.strings = "", stringsAsFactors = FALSE)
}

decided <- function(x = cases(), cutoff = 0.5) {
  .lnk_crossing_layer_decide(data.frame(
    outlet_drop = x$drop, province_result = x$result,
    province_status = x$status, correction = x$correction, main_flow = x$main,
    stringsAsFactors = FALSE), cutoff)
}

test_that("the drop decides a measured crossing, a correction stands over it", {
  d <- decided()
  expect_identical(d$decided_by, c(
    "outlet_drop", "outlet_drop", "outlet_drop", "status_unmeasured",
    "status_unmeasured", "status_corrected", "status_corrected", "remediated",
    "status_unmeasured", "outlet_drop", "outlet_drop", "status_unmeasured"))
  expect_identical(which(d$province), c(1L, 3L, 4L, 7L, 11L))
  # 1 and 3 stop; 2 starts at the cutoff itself; 10 is on a side channel
  expect_identical(which(d$rule), c(2L, 4L, 7L, 11L))
  expect_identical(which(decided(cutoff = 0.4)$rule), c(1L, 2L, 4L, 7L, 11L))
})

test_that("the contract's columns are the ones the builder fills", {
  ct <- .lnk_crossing_layer_contract()
  expect_identical(vapply(ct$cols, function(k) k$name, character(1)), c(
    "stream_crossing_id", "watershed_group_code", "blue_line_key",
    "downstream_route_measure", "outlet_drop", "province_result",
    "province_status", "correction", "decided_by", "barrier_province",
    "barrier_rule", "change", "main_flow"))
  out <- .lnk_crossing_layer_output()
  expect_identical(out$types, c("crossings.geojson" = "application/geo+json"))
})

test_that("only the two rule sets the layer describes are taken", {
  r <- .lnk_crossing_layer_rules(lnk_config("default"),
                                 lnk_config("default_xing"))
  expect_identical(r$cutoff, 0.5)
  expect_gt(nrow(r$corrections), 1000L)
  r2 <- .lnk_crossing_layer_rules(lnk_config("default_tuned"),
                                  lnk_config("default_tuned_xing"))
  expect_identical(r, r2)
  expect_error(.lnk_crossing_layer_rules(lnk_config("default"),
                                         lnk_config("default")),
               "default decides a PSCIS crossing by field_assessment, status_unassessed")
  expect_error(.lnk_crossing_layer_rules(lnk_config("bcfishpass"),
                                         lnk_config("default_xing")),
               "bcfishpass decides a PSCIS crossing by")
})

test_that("a field assessment of ours is refused: the layer has no column for it", {
  loaded <- lnk_load_overrides
  local_mocked_bindings(lnk_load_overrides = function(cfg) {
    x <- loaded(cfg)
    f <- x$crossing_assessments_link
    one <- as.data.frame(stats::setNames(rep(list(""), ncol(f)), names(f)))
    one[c("stream_crossing_id", "assessment_date", "barrier_result_code",
          "assessor", "source", "source_ref", "reviewer_name", "review_date")] <-
      list("1", "2026-08-01", "PASSABLE", "a test", "a test", "a test",
           "a test", "2026-08-02")
    x$crossing_assessments_link <- one
    x
  })
  expect_error(.lnk_crossing_layer_rules(lnk_config("default"),
                                         lnk_config("default_xing")),
               "holds 1 field assessment\\(s\\) of ours")
})

test_that("a file holds null for no value, 0 for a drop of 0, and reads back", {
  ct <- .lnk_crossing_layer_contract()
  x <- data.frame(
    stream_crossing_id = c(5L, 7L), watershed_group_code = "BULK",
    blue_line_key = c(360873822L, 360886221L),
    downstream_route_measure = c(1234.56789012345, 0), outlet_drop = c(0, NA),
    province_result = c("PASSABLE", NA), province_status = "ASSESSED",
    correction = c(NA, "a \"quoted\" one"), decided_by = "outlet_drop",
    barrier_province = 0:1, barrier_rule = 0L, change = c("same", "stops"),
    main_flow = 1L, lon = c(-126.1234567, -127), lat = c(54.5, 54.6),
    stringsAsFactors = FALSE)
  f <- withr::local_tempfile(fileext = ".geojson")
  .lnk_crossing_layer_write(x, f, ct)
  g <- jsonlite::fromJSON(f, simplifyVector = FALSE)
  expect_identical(g$type, "FeatureCollection")
  p <- lapply(g$features, function(k) k$properties)
  expect_identical(p[[1]]$outlet_drop, 0L)
  expect_true("outlet_drop" %in% names(p[[2]]))
  expect_null(p[[2]]$outlet_drop)
  expect_identical(p[[2]]$correction, "a \"quoted\" one")
  expect_equal(unlist(g$features[[1]]$geometry$coordinates), c(-126.1234567, 54.5))
  # one row, and a blank in a column that is never blank
  .lnk_crossing_layer_write(x[1, ], f, ct)
  expect_length(jsonlite::fromJSON(f, simplifyVector = FALSE)$features, 1L)
  x$decided_by[2] <- NA
  expect_error(.lnk_crossing_layer_write(x, f, ct), "blank values in decided_by")
})

# ---- two builds, from a real atlas -------------------------------------------

# Two scratch persist schemas over real BULK lines: crossings 1 to 12 above,
# with the barriers each bundle would hold. Corrections come from the bundle, so
# the two corrected cases take real ids from its file.
local_two_builds <- function(conn, env = parent.frame()) {
  a <- local_test_schema(conn, "xla", env)
  b <- local_test_schema(conn, "xlb", env)
  x <- cases()
  fix <- .lnk_crossing_layer_rules(lnk_config("default"),
                                   lnk_config("default_xing"))$corrections
  fix <- fix[fix$watershed_group_code == "BULK", ]
  x$id[6] <- fix$stream_crossing_id[fix$correction == "PASSABLE"][1]
  x$id[7] <- fix$stream_crossing_id[fix$correction == "BARRIER"][1]
  x$id[-(6:7)] <- 990000000L + x$id[-(6:7)]
  line <- function(op, n) {
    DBI::dbGetQuery(conn, sprintf(
      "SELECT blue_line_key, min(watershed_key) AS watershed_key,
              max(upstream_route_measure) / 2 AS m
         FROM whse_basemapping.fwa_stream_networks_sp
        WHERE watershed_group_code = 'BULK' AND blue_line_key %s watershed_key
          AND edge_type <> 6010
        GROUP BY blue_line_key ORDER BY blue_line_key LIMIT %d", op, n))
  }
  l <- rbind(line("=", 11L), line("<>", 1L))[c(1:9, 12L, 10:11), ]
  d <- decided(x)
  put <- function(name, v) DBI::dbWriteTable(conn, name, v)
  put(DBI::Id(schema = a, table = "pa"), data.frame(
    stream_crossing_id = x$id, outlet_drop = x$drop,
    current_barrier_result_code = x$result, current_pscis_status = x$status))
  put(DBI::Id(schema = a, table = "pscis"), data.frame(
    stream_crossing_id = x$id, watershed_group_code = "BULK",
    blue_line_key = l$blue_line_key, downstream_route_measure = l$m))
  put(DBI::Id(schema = a, table = "streams"), data.frame(
    watershed_group_code = "BULK", blue_line_key = l$blue_line_key,
    watershed_key = l$watershed_key))
  for (t in c("pscis", "streams")) {
    DBI::dbExecute(conn, sprintf("CREATE TABLE %s.%s AS TABLE %s.%s", b, t, a, t))
  }
  pa <- paste0(a, ".pa")
  md5 <- .lnk_table_content_md5(conn, pa)
  # what differs between the two: the barriers held, and the bundle logged
  held <- function(on) data.frame(
    id_barrier = c(as.character(x$id[on]), "f1"), watershed_group_code = "BULK",
    barrier_source = c(rep("PSCIS", sum(on)), "FALLS"))
  logged <- function(run, bundle) {
    cfg <- lnk_config(bundle)
    data.frame(
      watershed_group_code = "BULK", run_id = run, run_uid = paste0("u", run),
      config_name = cfg$name, config_hash = .lnk_config_hash(cfg),
      link_sha = strrep("a", 40), link_dirty = FALSE,
      date_start = Sys.time() - 60, date_end = Sys.time())
  }
  read <- function(run) data.frame(run_id = run, table_name = pa,
                                   artifact_content_md5 = md5)
  put(DBI::Id(schema = a, table = "barriers"), held(d$province))
  put(DBI::Id(schema = b, table = "barriers"), held(d$rule))
  put(DBI::Id(schema = a, table = "log"), logged("r1", "default"))
  put(DBI::Id(schema = b, table = "log"), logged("r2", "default_xing"))
  put(DBI::Id(schema = a, table = "log_input"), read("r1"))
  put(DBI::Id(schema = b, table = "log_input"), read("r2"))
  list(a = a, b = b, pa = pa, id = x$id, decided = d)
}

test_that("the layer says what each build holds, and which crossings change (live)", {
  conn <- local_fwapg()
  b <- local_two_builds(conn)
  dir <- withr::local_tempdir()
  build <- function() {
    .lnk_crossing_layer_build(conn, dir, b$a, b$b, groups = "BULK",
                              pscis_table = b$pa)
  }
  r <- build()
  expect_identical(r$summary[c("rows", "barrier_province", "barrier_rule",
                               "stops", "starts", "stops_BULK")],
                   list(rows = 12L, barrier_province = 5L, barrier_rule = 4L,
                        stops = 2L, starts = 1L, stops_BULK = 2L))
  g <- jsonlite::fromJSON(file.path(dir, "crossings.geojson"),
                          simplifyVector = FALSE)$features
  p <- lapply(g, function(k) k$properties)
  id <- vapply(p, function(k) k$stream_crossing_id, integer(1))
  expect_identical(id, sort(b$id))
  at <- function(i) p[[match(b$id[i], id)]]
  expect_identical(at(1)$change, "stops")
  expect_identical(at(2)$change, "starts")
  expect_identical(at(3)$change, "stops")
  expect_identical(at(6)$correction, "PASSABLE")
  expect_identical(at(10)[c("main_flow", "barrier_province", "barrier_rule")],
                   list(main_flow = 0L, barrier_province = 0L, barrier_rule = 0L))
  xy <- vapply(g, function(k) unlist(k$geometry$coordinates), numeric(2))
  expect_true(all(xy[1, ] > -129 & xy[1, ] < -124 & xy[2, ] > 53 & xy[2, ] < 57))
  rc <- crate::crt_receipt_read(dir)
  expect_identical(rc$recipe$config$settings$outlet_drop_min, 0.5)
  # the same inputs give the same file
  one <- .lnk_sha256(file.path(dir, "crossings.geojson"))
  expect_identical(build()$recipe_id, r$recipe_id)
  expect_identical(.lnk_sha256(file.path(dir, "crossings.geojson")), one)

  # each input wrong in one way is refused, and named
  refused <- function(sql, undo, why) {
    DBI::dbExecute(conn, sql)
    expect_error(build(), why)
    DBI::dbExecute(conn, undo)
  }
  one_barrier <- function(s, i) c(
    sprintf("DELETE FROM %s.barriers WHERE id_barrier = '%d'", s, b$id[i]),
    sprintf("INSERT INTO %s.barriers VALUES ('%d', 'BULK', 'PSCIS')", s, b$id[i]))
  k <- one_barrier(b$a, 1L)
  refused(k[1], k[2], paste0("1 crossings ", b$a, " does not hold as"))
  k <- one_barrier(b$b, 8L)
  refused(k[2], k[1], paste0("1 crossings ", b$b, " does not hold as"))
  refused(sprintf("INSERT INTO %s.barriers VALUES ('77', 'BULK', 'PSCIS')", b$a),
          sprintf("DELETE FROM %s.barriers WHERE id_barrier = '77'", b$a),
          "1 PSCIS barriers with no placement \\(77 BULK\\)")
  set <- function(s, t, col, v, was, where = "true") {
    c(sprintf("UPDATE %s.%s SET %s = %s WHERE %s", s, t, col, v, where),
      sprintf("UPDATE %s.%s SET %s = %s WHERE %s", s, t, col, was, where))
  }
  k <- set(b$b, "pscis", "downstream_route_measure",
           "downstream_route_measure + 1", "downstream_route_measure - 1",
           sprintf("stream_crossing_id = %d", b$id[4]))
  refused(k[1], k[2], "1 crossings the two builds place differently")
  k <- set(b$b, "log_input", "artifact_content_md5", "'x'",
           sprintf("'%s'", .lnk_table_content_md5(conn, b$pa)))
  refused(k[1], k[2], "is not the load both builds read")
  k <- set(b$a, "log", "date_end", "NULL", "now()")
  refused(k[1], k[2], "BULK did not finish")
  k <- set(b$a, "log", "link_dirty", "true", "false")
  refused(k[1], k[2], "uncommitted changes")
  k <- set(b$b, "log", "config_name", "'default'", "'default_xing'")
  refused(k[1], k[2], "was not built under default_xing as it is now")
  # a drop moved over the cutoff, with the hash the builds logged moved too:
  # what each build holds no longer follows from it
  k <- set(b$a, "pa", "outlet_drop", "0.5", "0.49",
           sprintf("stream_crossing_id = %d", b$id[1]))
  DBI::dbExecute(conn, k[1])
  expect_error(build(), "is not the load both builds read")
  for (s in c(b$a, b$b)) {
    DBI::dbExecute(conn, sprintf(
      "UPDATE %s.log_input SET artifact_content_md5 = '%s'", s,
      .lnk_table_content_md5(conn, b$pa)))
  }
  expect_error(build(), paste0("1 crossings ", b$b, " does not hold as their drop"))
  # nothing above removed or replaced the layer that was there
  expect_identical(.lnk_sha256(file.path(dir, "crossings.geojson")), one)
})

test_that("another output's receipt is not replaced (live)", {
  conn <- local_fwapg()
  dir <- withr::local_tempdir()
  crate::crt_receipt_write(
    dir, output = list(name = "review_segment"),
    recipe = list(code = list(link = list(commit = strrep("a", 40), version = "1",
                                          dirty = FALSE)),
                  inputs = list(x = list(none = "a test"))),
    lockfile = NULL, publish = TRUE)
  expect_error(.lnk_crossing_layer_build(conn, dir, "a", "b"),
               "holds the receipt of another output")
})

test_that("a built layer goes up whole, with its receipt last", {
  d <- stub_aws()
  dir <- withr::local_tempdir()
  f <- file.path(dir, "crossings.geojson")
  writeLines("{}", f)
  crate::crt_receipt_write(
    dir, output = list(name = "crossing_layer"),
    recipe = list(code = list(link = list(commit = strrep("a", 40), version = "1",
                                          dirty = FALSE)),
                  inputs = list(x = list(none = "a test"))),
    result = list(parts = "crossings.geojson"), lockfile = NULL, publish = TRUE)
  local_mocked_bindings(.lnk_review_unsigned_status = function(bucket, key) 403L)
  v <- .lnk_review_publish(dir, "s3://stub-bkt/habitat-trial/x/crossings/v1",
                           say = function(...) NULL,
                           output = .lnk_crossing_layer_output())
  expect_named(v, c("crossings.geojson", "receipt.json"))
  l <- stub_log(d)
  l <- l[l$op == "put-object", ]
  expect_identical(basename(l$key), c("crossings.geojson", "receipt.json"))
  expect_identical(l$type, c("application/geo+json", "application/json"))
})
# nolint end: indentation_linter, brace_linter
