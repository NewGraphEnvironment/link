test_that("the tiles contract names only export columns, bands down to order 1", {
  ct <- .lnk_tiles_contract()
  expect_equal(as.integer(ct$version), 1L)
  expect_true(all(unlist(ct$segment_cols) %in% names(.lnk_export_cols())))
  expect_true(all(unlist(ct$species_cols) %in% names(.lnk_export_cols())))
  expect_true(all(c("blue_line_key", "downstream_route_measure") %in%
                    unlist(ct$segment_cols)))
  expect_equal(.lnk_tiles_key("default", ct),
               "tiles/v1/config=default.pmtiles")
  expect_error(.lnk_tiles_key("de fault", ct), "disallowed")

  bad <- withr::local_tempfile(fileext = ".yaml")
  y <- ct
  y$species_cols <- c(unlist(y$species_cols), "not_a_column")
  yaml::write_yaml(y, bad)
  expect_error(.lnk_tiles_contract(bad), "not_a_column")
  y <- ct
  y$bands <- y$bands[-length(y$bands)]
  yaml::write_yaml(y, bad)
  expect_error(.lnk_tiles_contract(bad), "order 1")
  y <- ct
  y$bands[[1]]$minzoom <- 99L
  yaml::write_yaml(y, bad)
  expect_error(.lnk_tiles_contract(bad), "minzoom")
})

test_that("contract v1's fingerprint is pinned: what a v1 key holds does not move", {
  # The md5 of the contract YAML, the generated feature SQL and tippecanoe's
  # arguments. If this fails, the tiles a v1 key holds would change meaning:
  # do not update the literal; move to a new contract version (tiles/v2/,
  # inst/extdata/tiles_habitat_v2.yaml) and pin that one.
  expect_equal(as.integer(.lnk_tiles_contract()$version), 1L)
  expect_identical(.lnk_tiles_fingerprints[["1"]],
                   "2df30b283b50cb8195b64802009a05fa")
  expect_identical(.lnk_tiles_fingerprint(), .lnk_tiles_fingerprint_pinned())

  # each input moves it
  ct <- .lnk_tiles_contract()
  f <- withr::local_tempfile(fileext = ".yaml")
  y <- ct
  y$bands[[1]]$minzoom <- 6L
  yaml::write_yaml(y, f)
  expect_false(identical(.lnk_tiles_fingerprint(f), .lnk_tiles_fingerprint()))
  local_mocked_bindings(.lnk_tippecanoe_args = function(config, input, output,
                                                        contract) "-x")
  expect_false(identical(.lnk_tiles_fingerprint(),
                         "2df30b283b50cb8195b64802009a05fa"))
})

test_that("species columns are <species>_<column>, lower case", {
  ct <- .lnk_tiles_contract()
  cols <- .lnk_tiles_species_cols(c("BT", "CH"), ct)
  expect_equal(cols[1:2], c("bt_access", "bt_spawning"))
  expect_length(cols, 2L * length(ct$species_cols))
  expect_true(all(grepl("^(bt|ch)_", cols)))
})

test_that("the pivot groups one config by segment key, species by filter", {
  conn <- DBI::ANSI()
  sql <- .lnk_tiles_pivot_sql(conn, "zz.seg", "default", c("BT", "CH"))
  expect_match(sql, "GROUP BY t.blue_line_key, t.downstream_route_measure",
               fixed = TRUE)
  expect_match(sql, "t.config = 'default'", fixed = TRUE)
  expect_match(sql, "t.species IN ('BT', 'CH')", fixed = TRUE)
  expect_match(sql, "max(t.access) FILTER (WHERE t.species = 'BT') AS bt_access",
               fixed = TRUE)
  expect_match(sql, "max((t.rearing)::int) FILTER (WHERE t.species = 'CH') AS ch_rearing",
               fixed = TRUE)
  expect_match(sql, "count(DISTINCT (t.upstream_route_measure,", fixed = TRUE)
  expect_match(sql, "min(t.linear_feature_id) AS linear_feature_id", fixed = TRUE)
  expect_error(.lnk_tiles_pivot_sql(conn, "zz.seg", "default", "bt"),
               "upper-case")
  expect_error(.lnk_tiles_pivot_sql(conn, "zz.seg; x", "default", "BT"),
               "disallowed")
})

test_that("features carry the layer, a minzoom by band, and WGS84 lines", {
  conn <- DBI::ANSI()
  ct <- .lnk_tiles_contract()
  sql <- .lnk_tiles_features_sql(conn, "zz.seg", "default", "BT", ct)
  expect_match(sql, "'layer', 'habitat'", fixed = TRUE)
  b1 <- ct$bands[[1]]
  expect_match(sql, sprintf("WHEN q.stream_order >= %d THEN %d",
                            as.integer(b1$order_min), as.integer(b1$minzoom)),
               fixed = TRUE)
  expect_match(sql, "ST_Transform(q.geom, 4326)", fixed = TRUE)
  expect_match(sql, "json_strip_nulls(row_to_json(p))", fixed = TRUE)
  expect_match(sql, "q.bt_wetland_rearing", fixed = TRUE)
  expect_match(sql, "f.linear_feature_id = s.linear_feature_id", fixed = TRUE)
})

test_that("the source loader loads one config and returns its parts' md5s", {
  cat <- data.frame(config = c("a", "b", "a"), species = c("CH", "CH", "BT"),
                    key = c("k2", "k3", "k1"), rows = c(2, 3, 1),
                    md5 = c("m2", "m3", "m1"), stringsAsFactors = FALSE)
  seen <- NULL
  local_mocked_bindings(lnk_db_load = function(conn, catalog, configs, table,
                                               cache_dir) {
    seen <<- list(keys = catalog$key, configs = configs, table = table)
    invisible(NULL)
  })
  out <- .lnk_tiles_source_load(NULL, cat, "a", "zz.t", tempdir())
  expect_equal(seen$keys, c("k2", "k1"))
  expect_equal(seen$configs, "a")
  expect_equal(seen$table, "zz.t")
  expect_equal(out$key, c("k1", "k2"))
  expect_equal(out$md5, c("m1", "m2"))
  expect_error(.lnk_tiles_source_load(NULL, cat, "c", "zz.t", tempdir()),
               "no parts for config c")
})

test_that("tippecanoe's arguments are relative and carry the contract's zooms", {
  ct <- .lnk_tiles_contract()
  a <- .lnk_tippecanoe_args("default", "features.geojsonseq",
                            "config=default.pmtiles", ct)
  expect_equal(a[1:2], c("-o", "config=default.pmtiles"))
  expect_equal(a[length(a)], "features.geojsonseq")
  expect_false(any(grepl("/", a)))
  expect_equal(a[which(a == "-Z") + 1], as.character(ct$minzoom))
  expect_equal(a[which(a == "-z") + 1], as.character(ct$maxzoom))
  expect_equal(a[which(a == "-l") + 1], ct$layer)
})

test_that("tippecanoe tiles a feature fixture that reads back with its attributes", {
  skip_if(!nzchar(Sys.which("tippecanoe")) || !nzchar(Sys.which("tippecanoe-decode")),
          "tippecanoe not installed")
  ct <- .lnk_tiles_contract()
  work <- withr::local_tempdir()
  feat <- function(blk, drm, order, coords, props) {
    jsonlite::toJSON(list(
      type = "Feature",
      tippecanoe = list(layer = ct$layer, minzoom = 12L),
      properties = c(list(blue_line_key = blk, downstream_route_measure = drm,
                          stream_order = order), props),
      geometry = list(type = "LineString", coordinates = coords)),
      auto_unbox = TRUE, digits = NA)
  }
  writeLines(c(
    feat(1L, 0, 3L, rbind(c(-127.05, 54.19), c(-127.04, 54.20)),
         list(bt_access = 2L, bt_rearing = 1L)),
    feat(1L, 1500.5, 3L, rbind(c(-127.04, 54.20), c(-127.03, 54.21)),
         list(bt_access = 0L, bt_rearing = 0L)),
    feat(2L, 0, 1L, rbind(c(-127.10, 54.15), c(-127.09, 54.16)),
         list(bt_access = 1L, bt_rearing = 1L, ch_access = 1L))),
    file.path(work, "features.geojsonseq"))
  args <- .lnk_tippecanoe_args("fx", "features.geojsonseq", "config=fx.pmtiles", ct)
  rc <- withr::with_dir(work, system2("tippecanoe", shQuote(args),
                                      stdout = FALSE, stderr = FALSE))
  expect_equal(rc, 0L)
  dec <- system2("tippecanoe-decode",
                 c("-Z", ct$maxzoom, "-z", ct$maxzoom,
                   shQuote(file.path(work, "config=fx.pmtiles"))), stdout = TRUE)
  fc <- jsonlite::fromJSON(paste(dec, collapse = "\n"), simplifyVector = FALSE)
  props <- unlist(lapply(fc$features, function(tile) {
    lapply(tile$features[[1]]$features, `[[`, "properties")
  }), recursive = FALSE)
  key <- vapply(props, function(p) {
    paste(p$blue_line_key, p$downstream_route_measure)
  }, "")
  expect_setequal(unique(key), c("1 0", "1 1500.5", "2 0"))
  p2 <- props[[match("1 1500.5", key)]]
  expect_equal(p2$bt_access, 0L)
  expect_null(p2$ch_access)
  p3 <- props[[match("2 0", key)]]
  expect_equal(p3$ch_access, 1L)
  expect_equal(fc$properties$description, "link habitat, config fx")
})

test_that("the builder refuses a contract that is not the released one", {
  skip_if(!nzchar(Sys.which("tippecanoe")), "tippecanoe not installed")
  local_mocked_bindings(.lnk_tiles_fingerprint = function(path) "changed")
  fake <- structure(list(), class = "DBIConnection")
  expect_error(lnk_tiles_build(fake, data.frame(), "cfg", tempdir()),
               "not the one released as v1")
  y <- .lnk_tiles_contract()
  y$version <- 7L
  expect_error(.lnk_tiles_fingerprint_pinned(y), "no released fingerprint")
})

test_that("the builder refuses without tippecanoe", {
  expect_error(.lnk_tippecanoe_version("no_such_tippecanoe_binary"),
               "needs tippecanoe")
})

# A two-species export of real BULK features: BT on every segment, CH on the
# first half (so CH is absent, never 0, on the rest).
local_tiles_tree <- function(conn, env = parent.frame(), n = 40L) {
  root <- withr::local_tempdir(.local_envir = env)
  fwa <- DBI::dbGetQuery(conn, sprintf("
    SELECT blue_line_key, downstream_route_measure, upstream_route_measure,
           linear_feature_id::integer AS linear_feature_id,
           watershed_group_code, stream_order, edge_type, length_metre
      FROM whse_basemapping.fwa_stream_networks_sp
     WHERE watershed_group_code = 'BULK' AND edge_type = 1000
     ORDER BY linear_feature_id LIMIT %d", n))
  cols <- link:::.lnk_export_cols()
  mk <- function(rows, sp) {
    out <- as.data.frame(lapply(cols, function(t) {
      switch(t, integer = rep(1L, nrow(rows)), double = rep(1, nrow(rows)),
             string = rep("x", nrow(rows)),
             logical = rep(FALSE, nrow(rows)))
    }), stringsAsFactors = FALSE)
    names(out) <- names(cols)
    for (n in names(fwa)) out[[n]] <- rows[[n]]
    out$stream_order <- as.integer(out$stream_order)
    out$edge_type <- as.integer(out$edge_type)
    out$access <- if (sp == "BT") 2L else 1L
    out$spawning <- sp == "CH"
    out$rearing <- seq_len(nrow(rows)) %% 2L == 0L
    out
  }
  parts <- do.call(rbind, lapply(c("BT", "CH"), function(sp) {
    rows <- if (sp == "BT") fwa else fwa[seq_len(n / 2), ]
    key <- sprintf("segment/config=cfgt/species=%s/part-400.parquet", sp)
    link:::.lnk_parquet_write(mk(rows, sp), file.path(root, key))
    e <- link:::.lnk_file_entry(root, key)
    data.frame(key = key, dataset = "habitat/fwa/v1/segment", config = "cfgt",
               species = sp, code = "400", drainage = "Skeena", wsgs = "BULK",
               rows = nrow(rows), bytes = e$bytes, md5 = e$md5,
               stringsAsFactors = FALSE)
  }))
  link:::.lnk_manifest_write(root, parts, NULL,
                             list(list(config = "cfgt", runs = list())))
  list(root = root, fwa = fwa)
}

test_that("a config's tiles hold every segment with its rows' values (live)", {
  skip_if_not_installed("duckdb")
  skip_if(!nzchar(Sys.which("tippecanoe")), "tippecanoe not installed")
  conn <- local_fwapg()
  tr <- local_tiles_tree(conn)
  cat <- lnk_catalog(file.path(tr$root, "manifest.json"))
  out_root <- withr::local_tempdir()
  tbl <- sprintf("zz_lnk_tiles_test.seg_%d", Sys.getpid())
  withr::defer(DBI::dbExecute(conn,
                              "DROP SCHEMA IF EXISTS zz_lnk_tiles_test CASCADE"))
  e <- lnk_tiles_build(conn, cat, "cfgt", out_root, table = tbl,
                       cache_dir = withr::local_tempdir())
  expect_equal(e$key, "tiles/v1/config=cfgt.pmtiles")
  path <- file.path(out_root, e$key)
  expect_true(file.exists(path))
  expect_equal(e$md5, unname(tools::md5sum(path)))
  expect_equal(e$features, nrow(tr$fwa))
  expect_equal(as.character(e$species), c("BT", "CH"))
  expect_setequal(vapply(e$sources, `[[`, "", "md5"), cat$md5)
  expect_match(e$build$features_md5, "^[0-9a-f]{32}$")
  expect_equal(e$build$contract_fingerprint, .lnk_tiles_fingerprint())
  expect_false(.lnk_table_exists(conn, tbl))
  ct <- .lnk_tiles_contract()
  dec <- system2("tippecanoe-decode",
                 c("-Z", ct$maxzoom, "-z", ct$maxzoom, shQuote(path)),
                 stdout = TRUE)
  fc <- jsonlite::fromJSON(paste(dec, collapse = "\n"), simplifyVector = FALSE)
  # no machine path in the published file's metadata
  expect_equal(fc$properties$description, "link habitat, config cfgt")
  expect_match(fc$properties$generator_options, "config=cfgt.pmtiles",
               fixed = TRUE)
  expect_false(grepl("/", fc$properties$generator_options, fixed = TRUE))
  props <- unlist(lapply(fc$features, function(tile) {
    lapply(tile$features[[1]]$features, `[[`, "properties")
  }), recursive = FALSE)
  key <- vapply(props, function(p) {
    sprintf("%d_%.6f", p$blue_line_key, p$downstream_route_measure)
  }, "")
  want <- sprintf("%d_%.6f", tr$fwa$blue_line_key,
                  tr$fwa$downstream_route_measure)
  expect_setequal(unique(key), want)
  # three named segments: a CH one, a BT-only one, an even (rearing) one
  for (i in c(1L, 2L, nrow(tr$fwa))) {
    p <- props[[match(want[i], key)]]
    expect_equal(p$bt_access, 2L)
    expect_equal(p$bt_spawning, 0L)
    expect_equal(p$bt_rearing, as.integer(i %% 2L == 0L))
    expect_equal(p$stream_order, tr$fwa$stream_order[i])
    expect_equal(p$watershed_group_code, "BULK")
    if (i <= nrow(tr$fwa) / 2) {
      expect_equal(p$ch_access, 1L)
      expect_equal(p$ch_spawning, 1L)
    } else {
      expect_null(p$ch_access)
      expect_null(p$ch_spawning)
    }
  }
  # the scratch table must not exist beforehand
  DBI::dbExecute(conn, "CREATE SCHEMA IF NOT EXISTS zz_lnk_tiles_test")
  DBI::dbExecute(conn, sprintf("CREATE TABLE %s (x int)", tbl))
  expect_error(lnk_tiles_build(conn, cat, "cfgt", out_root, table = tbl),
               "exists")
})

test_that("the feature writer refuses rows it cannot tile, leaving no file (live)", {
  conn <- local_fwapg()
  f <- withr::local_tempfile(fileext = ".geojsonseq")
  q <- function(rows) {
    paste("SELECT * FROM (VALUES", rows,
          ") v(feature, line_status, n_variants)")
  }
  n <- .lnk_tiles_features_write(conn, q("('{\"a\":1}', 'ok', 1), ('{\"a\":2}', 'ok', 1)"), f)
  expect_equal(n, 2)
  expect_equal(readLines(f), c("{\"a\":1}", "{\"a\":2}"))

  expect_error(.lnk_tiles_features_write(
    conn, q("('x', 'ok', 1), ('y', 'ok', 2), ('z', 'ok', 3)"), f),
    "2 segments carry different segment columns")
  expect_false(file.exists(f))
  expect_error(.lnk_tiles_features_write(
    conn, q("('x', 'ok', 1), (NULL, 'no_feature', 1), (NULL, 'parts', 1)"), f),
    "1 no_feature, 1 parts")
  expect_false(file.exists(f))
  expect_error(.lnk_tiles_features_write(
    conn, paste(q("('x', 'ok', 1)"), "WHERE false"), f), "no segments")
  expect_false(file.exists(f))
  # several chunks count across chunk boundaries
  expect_error(.lnk_tiles_features_write(
    conn, q("('x', 'ok', 1), (NULL, 'parts', 1), ('y', 'ok', 1), (NULL, 'parts', 1)"),
    f, chunk = 1), "2 parts")
})

test_that("a build whose checkout moves while it runs is refused (live)", {
  skip_if_not_installed("duckdb")
  skip_if(!nzchar(Sys.which("tippecanoe")), "tippecanoe not installed")
  conn <- local_fwapg()
  tr <- local_tiles_tree(conn, n = 4L)
  cat <- lnk_catalog(file.path(tr$root, "manifest.json"))
  n <- 0L
  local_mocked_bindings(.lnk_pkg_git_sha = function(pkg) {
    n <<- n + 1L
    if (n == 1L) "aaaa" else "bbbb"
  })
  expect_error(lnk_tiles_build(conn, cat, "cfgt", withr::local_tempdir(),
                               cache_dir = withr::local_tempdir()),
               "changed during the build")
  # a caller's state read before its export must be this checkout's
  n <- 1L
  expect_error(lnk_tiles_build(conn, cat, "cfgt", withr::local_tempdir(),
                               cache_dir = withr::local_tempdir(),
                               link_state = list(sha = "zzzz", dirty = FALSE)),
               "moved between the caller's read")
})

test_that("the entry records the caller's link state, read before its export (live)", {
  skip_if_not_installed("duckdb")
  skip_if(!nzchar(Sys.which("tippecanoe")), "tippecanoe not installed")
  conn <- local_fwapg()
  tr <- local_tiles_tree(conn, n = 4L)
  cat <- lnk_catalog(file.path(tr$root, "manifest.json"))
  local_mocked_bindings(.lnk_pkg_git_sha = function(pkg) "aaaa",
                        .lnk_pkg_git_dirty = function(pkg) TRUE)
  e <- lnk_tiles_build(conn, cat, "cfgt", withr::local_tempdir(),
                       cache_dir = withr::local_tempdir(),
                       link_state = list(sha = "aaaa", dirty = FALSE))
  expect_false(e$build$link_dirty)
  expect_equal(e$build$link_sha, "aaaa")
})
