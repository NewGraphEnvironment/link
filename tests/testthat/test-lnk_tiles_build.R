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
