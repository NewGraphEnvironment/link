fake_conn <- function() structure(list(), class = "DBIConnection")

gate_args <- function(...) {
  c(list(conn = fake_conn(), aoi = "DUNC",
         table_habitat = "fresh_default.streams_habitat",
         table_access  = "fresh_default.streams_access",
         table_streams = "fresh_default.streams",
         species = c("BT", "RB")),
    list(...))
}

# Captures every statement and answers the count queries with zero rows, so
# the shape of what the gate sends can be read without a database.
capture_gate <- function(...) {
  sent <- character(0)
  local_mocked_bindings(
    .lnk_db_execute = function(conn, sql) { sent <<- c(sent, sql); 0L },
    .lnk_db_query = function(conn, sql) {
      sent <<- c(sent, sql)
      data.frame(flag = character(0), n_segments = integer(0), km = numeric(0),
                 n_lifted = integer(0))
    },
    .lnk_db_transaction = function(conn, code) force(code),
    .package = "link"
  )
  out <- do.call(lnk_habitat_gate, gate_args(...))
  list(sent = sent, out = out)
}

test_that("one UPDATE per species, keyed on the full key, access = 0 only", {
  r <- capture_gate()
  upd <- grep("^\\s*UPDATE", r$sent, value = TRUE)
  expect_length(upd, 2L)
  expect_match(upd[1], "fresh_default\\.streams_habitat_bt h")
  expect_match(upd[2], "fresh_default\\.streams_habitat_rb h")
  for (u in upd) {
    for (flag in c("accessible", "spawning", "rearing", "lake_rearing",
                   "wetland_rearing")) {
      expect_match(u, paste0("\\b", flag, " = "), perl = TRUE)
    }
    expect_match(u, "a\\.id_segment = h\\.id_segment")
    expect_match(u, "a\\.watershed_group_code = h\\.watershed_group_code")
    expect_match(u, "h\\.watershed_group_code = 'DUNC'")
  }
  expect_match(upd[1], "a\\.access_bt = 0")
  expect_match(upd[2], "a\\.access_rb = 0")
})

test_that("without an overlay, spawning and rearing are not exempted", {
  r <- capture_gate()
  upd <- grep("^\\s*UPDATE", r$sent, value = TRUE)
  expect_false(any(grepl("zz_lnk_gate_overlay", upd)))
})

test_that("an overlay exempts spawning and rearing, never accessible", {
  ov <- data.frame(species_code = "BT", blue_line_key = 1L,
                   downstream_route_measure = 0, upstream_route_measure = 10,
                   spawning = 1L, rearing = NA_integer_)
  written <- NULL
  local_mocked_bindings(
    .lnk_gate_write_overlay = function(conn, overlay, aoi) {
      written <<- overlay
      "zz_lnk_gate_overlay_dunc"
    },
    .package = "link"
  )
  r <- capture_gate(overlay = ov)
  upd <- grep("^\\s*UPDATE", r$sent, value = TRUE)[1]
  expect_identical(written, ov)
  expect_match(upd, "spawning = CASE WHEN EXISTS")
  expect_match(upd, "rearing = CASE WHEN EXISTS")
  expect_match(upd, "accessible = FALSE")
  expect_match(upd, "lake_rearing = FALSE")
  expect_match(upd, "wetland_rearing = FALSE")
})

test_that("argument checks", {
  expect_error(do.call(lnk_habitat_gate, gate_args(aoi = "dunc")))
  expect_error(do.call(lnk_habitat_gate, gate_args(species = character(0))))
  expect_error(do.call(lnk_habitat_gate, gate_args(species = "B T")))
  expect_error(do.call(lnk_habitat_gate, gate_args(table_habitat = "x; DROP")))
  expect_error(do.call(lnk_habitat_gate, gate_args(overlay = "a.table")))
})

test_that("the gate blanks blocked rows, keeps the overlay, counts lifts", {
  skip_if_no_db()
  conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                      user = "postgres", password = "postgres")
  withr::defer(DBI::dbDisconnect(conn))
  s <- "zz_lnk_gate_probe"
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s))
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", s))
  withr::defer(try(DBI::dbExecute(conn, sprintf("DROP SCHEMA %s CASCADE", s)),
                   silent = TRUE))

  # 1 blocked, all flags; 2 accessible; 3 absent (-9); 4 blocked, inside the
  # overlay's spawning reach; 5 lifted since the prior compute, flags FALSE;
  # 6 blocked but another group; 7 NULL access.
  streams <- data.frame(
    id_segment = c(1:7), watershed_group_code = c(rep("DUNC", 5), "OTHR", "DUNC"),
    blue_line_key = c(10L, 10L, 10L, 20L, 10L, 10L, 10L),
    downstream_route_measure = c(0, 100, 200, 50, 300, 0, 400),
    upstream_route_measure = c(100, 200, 300, 80, 400, 100, 500),
    length_metre = c(100, 100, 100, 30, 100, 100, 100))
  access <- data.frame(
    id_segment = c(1:7), watershed_group_code = streams$watershed_group_code,
    access_bt = c(0L, 1L, -9L, 0L, 2L, 0L, NA))
  prior <- transform(access, access_bt = c(0L, 1L, -9L, 0L, 0L, 0L, NA))
  hab <- data.frame(
    id_segment = c(1:7), watershed_group_code = streams$watershed_group_code,
    accessible = c(TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, TRUE),
    spawning = c(TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, TRUE),
    rearing = c(TRUE, TRUE, TRUE, TRUE, FALSE, TRUE, TRUE),
    lake_rearing = c(TRUE, FALSE, FALSE, TRUE, FALSE, TRUE, TRUE),
    wetland_rearing = c(TRUE, FALSE, FALSE, FALSE, FALSE, TRUE, TRUE))
  for (tb in list(list("streams", streams), list("streams_access", access),
                  list("access_prior", prior), list("streams_habitat_bt", hab))) {
    DBI::dbWriteTable(conn, DBI::Id(schema = s, table = tb[[1]]), tb[[2]])
  }
  overlay <- data.frame(species_code = c("BT", "RB"), blue_line_key = c(20L, 10L),
                        downstream_route_measure = c(40, 0),
                        upstream_route_measure = c(90, 500),
                        spawning = c(1L, 1L), rearing = c(NA, 1L))

  res <- lnk_habitat_gate(conn, aoi = "DUNC",
    table_habitat = paste0(s, ".streams_habitat"),
    table_access  = paste0(s, ".streams_access"),
    table_streams = paste0(s, ".streams"),
    species = "BT", overlay = overlay,
    table_access_prior = paste0(s, ".access_prior"))

  got <- DBI::dbGetQuery(conn, sprintf(
    "SELECT * FROM %s.streams_habitat_bt ORDER BY id_segment", s))
  # 1: every flag FALSE.
  expect_equal(unlist(got[1, 3:7]), c(accessible = FALSE, spawning = FALSE,
    rearing = FALSE, lake_rearing = FALSE, wetland_rearing = FALSE))
  # 2, 3, 6, 7 untouched.
  for (i in c(2L, 3L, 6L, 7L)) {
    expect_equal(unlist(got[i, 3:7]), unlist(hab[i, 3:7]), info = paste("row", i))
  }
  # 4: blocked, but the overlay's BT spawning reach contains it.
  expect_equal(unlist(got[4, 3:7]), c(accessible = FALSE, spawning = TRUE,
    rearing = FALSE, lake_rearing = FALSE, wetland_rearing = FALSE))

  expect_s3_class(res, "data.frame")
  expect_named(res, c("species", "flag", "n_segments", "km", "n_lifted_settled"))
  cnt <- stats::setNames(res$n_segments, res$flag)
  expect_equal(cnt[["accessible"]], 2L)
  expect_equal(cnt[["spawning"]], 1L)
  expect_equal(cnt[["rearing"]], 2L)
  expect_equal(cnt[["lake_rearing"]], 2L)
  expect_equal(cnt[["wetland_rearing"]], 1L)
  expect_equal(res$km[res$flag == "accessible"], 0.13)
  expect_true(all(res$n_lifted_settled == 1L))

  # A second pass changes nothing.
  res2 <- lnk_habitat_gate(conn, aoi = "DUNC",
    table_habitat = paste0(s, ".streams_habitat"),
    table_access  = paste0(s, ".streams_access"),
    table_streams = paste0(s, ".streams"),
    species = "BT", overlay = overlay)
  expect_true(all(res2$n_segments == 0L))
  expect_true(all(is.na(res2$n_lifted_settled)))
})

# -- the range rule (#573) ----------------------------------------------------

test_that("the gate's range predicate is fresh's, text for text", {
  skip_if_not_installed("fresh")
  fresh_pred <- utils::getFromNamespace(".frs_range_pred", "fresh")
  for (m in c("contain", "contain_round", "overlap")) {
    expect_identical(.lnk_range_pred(m), fresh_pred(m), info = m)
  }
  expect_identical(.lnk_range_modes(), eval(formals(fresh_pred)$mode))
})

ov_one <- data.frame(species_code = "BT", blue_line_key = 1L,
                     downstream_route_measure = 0, upstream_route_measure = 10,
                     spawning = 1L, rearing = NA_integer_)

gate_update <- function(...) {
  local_mocked_bindings(
    .lnk_gate_write_overlay = function(conn, overlay, aoi) "zz_lnk_gate_overlay_dunc",
    .package = "link"
  )
  grep("^\\s*UPDATE", capture_gate(...)$sent, value = TRUE)[1]
}

test_that("the bundle's range rule reaches the gate through the overlay helper", {
  loaded <- list(user_habitat_classification = ov_one)
  # default takes bcfishpass's join (#608).
  expect_identical(attr(.lnk_habitat_gate_overlay(lnk_config("default"),
                                                  loaded), "range_mode"),
                   "contain_round")
  # A bundle with no key is contain: the key is removed before the helper
  # copies it into the attribute.
  cfg <- lnk_config("default")
  cfg$pipeline$habitat_range_mode <- NULL
  expect_identical(attr(.lnk_habitat_gate_overlay(cfg, loaded), "range_mode"),
                   "contain")
  cfg$pipeline$habitat_range_mode <- "contain_round"
  ov <- .lnk_habitat_gate_overlay(cfg, loaded)
  expect_identical(attr(ov, "range_mode"), "contain_round")
  upd <- gate_update(overlay = ov)
  expect_match(upd, "round(s.downstream_route_measure::numeric)", fixed = TRUE)
  # A table without the attribute is contain; an explicit mode wins.
  expect_match(gate_update(overlay = ov_one),
               .lnk_range_pred("contain"), fixed = TRUE)
  expect_match(gate_update(overlay = ov, range_mode = "overlap"),
               .lnk_range_pred("overlap"), fixed = TRUE)
  expect_error(do.call(lnk_habitat_gate,
                       gate_args(overlay = ov_one, range_mode = "round")),
               "should be one of")
})

test_that("a bundle with the overlay off gives the gate no overlay", {
  cfg <- lnk_config("bcfishpass")
  expect_null(.lnk_habitat_gate_overlay(
    cfg, list(user_habitat_classification = ov_one)))
  expect_null(.lnk_habitat_gate_overlay(lnk_config("default"), list()))
  r <- capture_gate(overlay = .lnk_habitat_gate_overlay(cfg, list()))
  expect_false(any(grepl("zz_lnk_gate_overlay", r$sent)))
})

test_that("the gate keeps exactly the flags the overlay sets, mode by mode", {
  skip_if_no_db()
  skip_if_not_installed("fresh")
  conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                      user = "postgres", password = "postgres")
  withr::defer(DBI::dbDisconnect(conn))
  s <- "zz_lnk_gate_range"
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", s))
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", s))
  withr::defer(try(DBI::dbExecute(conn, sprintf("DROP SCHEMA %s CASCADE", s)),
                   silent = TRUE))
  # Line 10, known spawning on [100, 200]: 1 the range itself; 2 starts
  # 0.4 m before it; 3 straddles its end; 4 touches its end; 5 inside.
  # Line 20, known [0, 50]: 6 straddles its end. Line 30: 9 has 6's
  # measures on another line. 7 lies in a row with spawning -1, 8 in one
  # with spawning NA.
  streams <- data.frame(
    id_segment = 1:9, watershed_group_code = "DUNC",
    blue_line_key = c(10L, 10L, 10L, 10L, 10L, 20L, 10L, 10L, 30L),
    downstream_route_measure = c(100, 99.6, 150, 200, 120, 40, 300, 500, 40),
    upstream_route_measure = c(200, 150, 250, 260, 180, 60, 400, 600, 60))
  streams$length_metre <- streams$upstream_route_measure -
    streams$downstream_route_measure
  known <- data.frame(
    species_code = "CH", blue_line_key = c(10L, 20L, 10L, 10L),
    downstream_route_measure = c(100, 0, 300, 500),
    upstream_route_measure = c(200, 50, 400, 600),
    spawning = c(1L, 1L, -1L, NA), rearing = NA_integer_)
  DBI::dbWriteTable(conn, DBI::Id(schema = s, table = "streams"), streams)
  DBI::dbWriteTable(conn, DBI::Id(schema = s, table = "known"), known)
  DBI::dbWriteTable(conn, DBI::Id(schema = s, table = "streams_access"),
                    data.frame(id_segment = 1:9, watershed_group_code = "DUNC",
                               access_ch = 0L))
  want <- list(contain = c(1L, 5L), contain_round = c(1L, 2L, 5L),
               overlap = c(1L, 2L, 3L, 5L, 6L))
  for (m in names(want)) {
    DBI::dbWriteTable(conn, DBI::Id(schema = s, table = "streams_habitat"),
                      data.frame(id_segment = 1:9, watershed_group_code = "DUNC",
                                 species_code = "CH", spawning = FALSE,
                                 rearing = FALSE), overwrite = TRUE)
    fresh::frs_habitat_overlay(conn, from = paste0(s, ".known"),
      to = paste0(s, ".streams_habitat"), bridge = paste0(s, ".streams"),
      species = "CH", habitat_types = "spawning", range_mode = m,
      verbose = FALSE)
    by_overlay <- DBI::dbGetQuery(conn, sprintf(
      "SELECT id_segment FROM %s.streams_habitat WHERE spawning ORDER BY 1",
      s))$id_segment

    DBI::dbWriteTable(conn, DBI::Id(schema = s, table = "streams_habitat_ch"),
                      data.frame(id_segment = 1:9, watershed_group_code = "DUNC",
                                 accessible = TRUE, spawning = TRUE,
                                 rearing = TRUE, lake_rearing = FALSE,
                                 wetland_rearing = FALSE), overwrite = TRUE)
    lnk_habitat_gate(conn, aoi = "DUNC",
      table_habitat = paste0(s, ".streams_habitat"),
      table_access = paste0(s, ".streams_access"),
      table_streams = paste0(s, ".streams"),
      species = "CH", overlay = known, range_mode = m)
    by_gate <- DBI::dbGetQuery(conn, sprintf(
      "SELECT id_segment FROM %s.streams_habitat_ch WHERE spawning ORDER BY 1",
      s))$id_segment

    expect_identical(by_overlay, want[[m]], info = m)
    expect_identical(by_gate, by_overlay, info = m)
  }
})
