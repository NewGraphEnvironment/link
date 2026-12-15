test_that("the change contract names export columns, flags to compare, bands to order 1", {
  ct <- .lnk_tiles_diff_contract()
  expect_equal(as.integer(ct$version), 1L)
  expect_true(all(unlist(ct$segment_cols) %in% names(.lnk_export_cols())))
  expect_equal(unlist(ct$compare_cols), c("spawning", "rearing"))
  expect_equal(unlist(ct$same_cols), "access")
  expect_equal(.lnk_tiles_diff_key("default", "default_tuned", ct),
               "tiles/diff/v1/default_tuned~default.pmtiles")
  expect_error(.lnk_tiles_diff_key("default", "default", ct), "both are")
  expect_error(.lnk_tiles_diff_key("de fault", "x", ct), "disallowed")

  bad <- withr::local_tempfile(fileext = ".yaml")
  y <- ct
  y$compare_cols <- c(unlist(y$compare_cols), "access")
  yaml::write_yaml(y, bad)
  expect_error(.lnk_tiles_diff_contract(bad), "only flags")
  y <- ct
  y$same_cols <- "not_a_column"
  yaml::write_yaml(y, bad)
  expect_error(.lnk_tiles_diff_contract(bad), "not_a_column")
  y <- ct
  y$bands <- y$bands[-length(y$bands)]
  yaml::write_yaml(y, bad)
  expect_error(.lnk_tiles_diff_contract(bad), "order 1")
})

test_that("change contract v1's fingerprint is pinned: what its key holds does not move", {
  # Do not update the literal: a change to what a key holds is a new contract
  # version (tiles/diff/v2/, its own YAML) with its own row.
  expect_identical(.lnk_tiles_diff_fingerprints[["1"]],
                   "a4127d4cdfda6cc263644ae2e9c470ec")
  expect_identical(.lnk_tiles_diff_fingerprint(),
                   .lnk_tiles_diff_fingerprint_pinned())
  ct <- .lnk_tiles_diff_contract()
  f <- withr::local_tempfile(fileext = ".yaml")
  y <- ct
  y$bands[[1]]$minzoom <- 6L
  yaml::write_yaml(y, f)
  expect_false(identical(.lnk_tiles_diff_fingerprint(f),
                         .lnk_tiles_diff_fingerprint()))
  # dropping a refusal cause changes what a key may hold, so it moves it
  local_mocked_bindings(.lnk_tiles_diff_refusals =
                          .lnk_tiles_diff_refusals[-1])
  expect_false(identical(.lnk_tiles_diff_fingerprint(),
                         "a4127d4cdfda6cc263644ae2e9c470ec"))
  # and the v1 tiles fingerprint did not move with the shared helpers
  expect_identical(.lnk_tiles_fingerprint(), .lnk_tiles_fingerprint_pinned())
})

test_that("the join reads each cell as to minus from, and counts what to refuse", {
  sql <- .lnk_tiles_diff_join_sql(DBI::ANSI(), "zz.t", "aa", "bb", c("BT"))
  expect_match(sql, "FULL JOIN", fixed = TRUE)
  expect_match(sql, "THEN b.bt_rearing - a.bt_rearing END AS bt_rearing",
               fixed = TRUE)
  expect_match(sql, "t.config = 'aa'", fixed = TRUE)
  expect_match(sql, "t.config = 'bb'", fixed = TRUE)
  expect_match(sql, "AS n_same_differ", fixed = TRUE)
  expect_false(grepl("bt_access - ", sql, fixed = TRUE))
  f <- .lnk_tiles_diff_features_sql(DBI::ANSI(), "zz.t", "aa", "bb", c("BT"))
  expect_match(f, "q.bt_spawning, q.bt_rearing, q.n_gained, q.n_lost",
               fixed = TRUE)
  expect_match(f, "'habitat_change'", fixed = TRUE)
  expect_equal(.lnk_tiles_diff_species_cols(c("BT", "CH")),
               c("bt_spawning", "bt_rearing", "ch_spawning", "ch_rearing"))
  args <- .lnk_tiles_diff_args("aa", "bb", "in", "out")
  expect_true("link habitat change, bb against aa" %in% args)
  expect_false(any(grepl("/", args, fixed = TRUE)))
})

test_that("the refusal names every cause with its count", {
  ok <- list(segments = 10, from_only = 0, to_only = 0, seg_differ = 0,
             one_sided = 0, same_absent = 0, same_differ = 0, variants = 0,
             changed = 3)
  expect_invisible(.lnk_tiles_diff_refuse(ok, "aa", "bb"))
  bad <- ok
  bad$from_only <- 2
  bad$same_differ <- 1
  expect_error(.lnk_tiles_diff_refuse(bad, "aa", "bb"),
               "2 segments in 'aa' and not in 'bb'.*1 segments with access")
  # each cause alone refuses, naming its reason, and no call warns
  expect_no_warning(.lnk_tiles_diff_refuse(ok, "aa", "bb"))
  for (k in names(.lnk_tiles_diff_refusals)) {
    one <- ok
    one[[k]] <- 1
    expect_error(.lnk_tiles_diff_refuse(one, "aa", "bb"),
                 paste0("1 segments ", sub("%1\\$s", "aa",
                                           sub("%2\\$s", "bb",
                                               .lnk_tiles_diff_refusals[[k]]))),
                 fixed = TRUE, info = k)
  }
  # two same columns pair each species with its own flag
  ct2 <- .lnk_tiles_diff_contract()
  ct2$same_cols <- c("access", "lake_rearing")
  j <- .lnk_tiles_diff_join_sql(DBI::ANSI(), "zz.t", "aa", "bb",
                                c("BT", "CH"), ct2)
  expect_match(j, "a.ch_spawning IS NOT NULL AND b.ch_spawning IS NOT NULL AND a.ch_lake_rearing IS NULL",
               fixed = TRUE)
  expect_false(grepl("a.bt_spawning IS NOT NULL AND b.bt_spawning IS NOT NULL AND a.ch_",
                     j, fixed = TRUE))
  absent <- ok
  absent$same_absent <- 4
  expect_error(.lnk_tiles_diff_refuse(absent, "aa", "bb"),
               "4 segments with no access to compare")
  # a check missing a count the refusals name is refused, not passed
  expect_error(.lnk_tiles_diff_refuse(ok[setdiff(names(ok), "same_absent")],
                                      "aa", "bb"), "lacks same_absent")
  none <- ok
  none$segments <- 0
  expect_error(.lnk_tiles_diff_refuse(none, "aa", "bb"), "no segments")
})

test_that("change tiles entries are stale beside other parts, kept or dropped by config", {
  part <- function(cf, sp, md5) {
    list(key = sprintf("segment/config=%s/species=%s/part-400.parquet", cf, sp),
         config = cf, md5 = md5)
  }
  parts <- list(part("aa", "BT", "1"), part("bb", "BT", "2"),
                part("cc", "BT", "3"))
  e <- list(from = "aa", to = "bb", key = "tiles/diff/v1/bb~aa.pmtiles",
            sources = lapply(parts[1:2], function(p) p[c("key", "md5")]),
            build = list(contract_fingerprint = .lnk_tiles_diff_fingerprint()))
  m <- list(parts = parts, tiles_diff = list(e))
  expect_length(.lnk_manifest_tiles_diff_stale(m), 0L)
  m$parts[[2]]$md5 <- "9"
  expect_match(.lnk_manifest_tiles_diff_stale(m), "other parts")
  expect_length(.lnk_manifest_tiles_diff_contract_stale(list(e)), 0L)
  e2 <- e
  e2$build$contract_fingerprint <- "old"
  expect_match(.lnk_manifest_tiles_diff_contract_stale(list(e2)),
               "another change tiles contract")
  # lost and redefined, by key
  expect_match(.lnk_manifest_tiles_diff_lost(list(tiles_diff = list(e)),
                                             list(tiles_diff = list())),
               "drops its change tiles")
  expect_match(.lnk_manifest_tiles_diff_lost(list(tiles_diff = list(e)),
                                             list(tiles_diff = list(e2))),
               "another change tiles contract")
  expect_length(.lnk_manifest_tiles_diff_lost(list(tiles_diff = list(e)),
                                              list(tiles_diff = list(e))), 0L)
  expect_length(.lnk_manifest_tiles_diff_lost(list(tiles_diff = list()),
                                              list(tiles_diff = list())), 0L)
  # a later contract version's key is marked, so PUBLISH refuses it past REPLACE
  e3 <- e
  e3$key <- "tiles/diff/v2/bb~aa.pmtiles"
  l <- .lnk_manifest_tiles_diff_lost(list(tiles_diff = list(e3, e)),
                                     list(tiles_diff = list()))
  expect_identical(attr(l, "later"), c(TRUE, FALSE))
  expect_match(l[1], "newer link")
  expect_match(l[2], "BUILD --tiles-diff=bb~aa")
  expect_match(.lnk_tiles_diff_key_remedy("tiles/diff/v0/bb~aa.pmtiles"),
               "only LNK_PUBLISH_REPLACE=1")

  # a re-export keeps those naming no config it exports, drops the rest
  root <- withr::local_tempdir()
  f <- file.path(root, e$key)
  dir.create(dirname(f), recursive = TRUE)
  writeLines("pmtiles", f)
  e$md5 <- unname(tools::md5sum(f))
  m <- list(parts = parts, tiles_diff = list(e))
  expect_length(.lnk_manifest_previous_tiles_diff(root, m, "cc"), 1L)
  expect_null(.lnk_manifest_previous_tiles_diff(root, m, "bb"))
  writeLines("other", f)
  expect_error(.lnk_manifest_previous_tiles_diff(root, m, "cc"),
               "missing or changed")
  writeLines("pmtiles", f)
  other <- file.path(root, "tiles/diff/v1/cc~aa.pmtiles")
  writeLines("x", other)
  expect_setequal(basename(.lnk_tiles_diff_unlink(root, "bb")), "bb~aa.pmtiles")
  expect_false(file.exists(f))
  expect_true(file.exists(other))
})

test_that("setting change tiles entries replaces by key and refuses a stale one", {
  root <- withr::local_tempdir()
  key_a <- "segment/config=aa/species=BT/part-400.parquet"
  key_b <- "segment/config=bb/species=BT/part-400.parquet"
  parts <- data.frame(key = c(key_a, key_b), dataset = "habitat/fwa/v1/segment",
                      config = c("aa", "bb"), species = "BT", code = "400",
                      drainage = "Skeena", wsgs = "BULK", rows = 1, bytes = 1,
                      md5 = c(strrep("a", 32), strrep("b", 32)),
                      stringsAsFactors = FALSE)
  link:::.lnk_manifest_write(root, parts, NULL, list())
  key <- "tiles/diff/v1/bb~aa.pmtiles"
  dir.create(file.path(root, dirname(key)), recursive = TRUE)
  writeLines("pmtiles", file.path(root, key))
  e <- list(from = "aa", to = "bb", key = key,
            md5 = unname(tools::md5sum(file.path(root, key))),
            sources = list(list(key = key_a, md5 = strrep("a", 32)),
                           list(key = key_b, md5 = strrep("b", 32))),
            build = list(contract_fingerprint = .lnk_tiles_diff_fingerprint(),
                         link_dirty = FALSE))
  .lnk_manifest_tiles_diff_set(root, list(e))
  m <- jsonlite::fromJSON(file.path(root, "manifest.json"),
                          simplifyVector = FALSE)
  expect_length(m$tiles_diff, 1L)
  expect_equal(m$tiles_diff[[1]]$key, key)
  expect_length(attr(lnk_catalog(file.path(root, "manifest.json")),
                     "tiles_diff"), 1L)
  .lnk_manifest_tiles_diff_set(root, list(e))
  m <- jsonlite::fromJSON(file.path(root, "manifest.json"),
                          simplifyVector = FALSE)
  expect_length(m$tiles_diff, 1L)
  expect_error(.lnk_manifest_tiles_diff_set(root, list(e, e)), "one key twice")
  e$sources[[2]]$md5 <- strrep("9", 32)
  expect_error(.lnk_manifest_tiles_diff_set(root, list(e)), "other parts")
  # a dirty build or stale sources are publish refusals
  m$tiles_diff[[1]]$build$link_dirty <- TRUE
  expect_true(any(grepl("change tiles built from a dirty link tree",
                        .lnk_publish_refusals(m, root))))
})

# Two configs over the same real BULK features. `to` gains BT rearing on the
# first quarter and loses it on the last quarter; CH is modelled on the
# first half under both.
local_diff_tree <- function(conn, env = parent.frame(), n = 40L,
                            drop_to = 0L, access_to = NULL,
                            access_na = FALSE) {
  root <- withr::local_tempdir(.local_envir = env)
  fwa <- DBI::dbGetQuery(conn, sprintf("
    SELECT blue_line_key, downstream_route_measure, upstream_route_measure,
           linear_feature_id::integer AS linear_feature_id,
           watershed_group_code, stream_order, edge_type, length_metre
      FROM whse_basemapping.fwa_stream_networks_sp
     WHERE watershed_group_code = 'BULK' AND edge_type = 1000
     ORDER BY linear_feature_id LIMIT %d", n))
  cols <- link:::.lnk_export_cols()
  q <- n / 4
  mk <- function(rows, sp, cf) {
    out <- as.data.frame(lapply(cols, function(t) {
      switch(t, integer = rep(1L, nrow(rows)), double = rep(1, nrow(rows)),
             string = rep("x", nrow(rows)),
             logical = rep(FALSE, nrow(rows)))
    }), stringsAsFactors = FALSE)
    names(out) <- names(cols)
    for (nm in names(fwa)) out[[nm]] <- rows[[nm]]
    out$stream_order <- as.integer(out$stream_order)
    out$edge_type <- as.integer(out$edge_type)
    out$access <- 2L
    if (cf == "bb" && !is.null(access_to)) out$access <- access_to
    if (access_na) out$access <- NA_integer_
    i <- seq_len(nrow(rows))
    out$spawning <- sp == "CH"
    out$rearing <- if (cf == "aa") i > 3 * q else i <= q
    out
  }
  parts <- do.call(rbind, lapply(c("aa", "bb"), function(cf) {
    do.call(rbind, lapply(c("BT", "CH"), function(sp) {
      rows <- if (sp == "BT") fwa else fwa[seq_len(n / 2), ]
      if (cf == "bb" && drop_to > 0L) rows <- rows[-seq_len(drop_to), ]
      key <- sprintf("segment/config=%s/species=%s/part-400.parquet", cf, sp)
      link:::.lnk_parquet_write(mk(rows, sp, cf), file.path(root, key))
      e <- link:::.lnk_file_entry(root, key)
      data.frame(key = key, dataset = "habitat/fwa/v1/segment", config = cf,
                 species = sp, code = "400", drainage = "Skeena", wsgs = "BULK",
                 rows = nrow(rows), bytes = e$bytes, md5 = e$md5,
                 stringsAsFactors = FALSE)
    }))
  }))
  link:::.lnk_manifest_write(root, parts, NULL,
                             list(list(config = "aa", runs = list()),
                                  list(config = "bb", runs = list())))
  list(root = root, fwa = fwa, q = q)
}

test_that("change tiles hold every segment with each cell's change (live)", {
  skip_if_not_installed("duckdb")
  skip_if(!nzchar(Sys.which("tippecanoe")), "tippecanoe not installed")
  skip_if(!nzchar(Sys.which("tippecanoe-decode")), "tippecanoe-decode not installed")
  conn <- local_fwapg()
  tr <- local_diff_tree(conn)
  cat <- lnk_catalog(file.path(tr$root, "manifest.json"))
  out_root <- withr::local_tempdir()
  tbl <- sprintf("zz_lnk_tiles_test.diff_%d", Sys.getpid())
  withr::defer(DBI::dbExecute(conn,
                              "DROP SCHEMA IF EXISTS zz_lnk_tiles_test CASCADE"))
  e <- lnk_tiles_diff_build(conn, cat, from = "aa", to = "bb", out_root,
                            table = tbl, cache_dir = withr::local_tempdir())
  expect_equal(e$key, "tiles/diff/v1/bb~aa.pmtiles")
  path <- file.path(out_root, e$key)
  expect_equal(e$md5, unname(tools::md5sum(path)))
  expect_equal(e$features, nrow(tr$fwa))
  expect_equal(e$segments_changed, 2 * tr$q)
  expect_equal(as.character(e$species), c("BT", "CH"))
  expect_setequal(vapply(e$sources, `[[`, "", "md5"), cat$md5)
  expect_equal(e$build$contract_fingerprint, .lnk_tiles_diff_fingerprint())
  expect_false(.lnk_table_exists(conn, tbl))
  ct <- .lnk_tiles_diff_contract()
  dec <- system2("tippecanoe-decode",
                 c("-Z", ct$maxzoom, "-z", ct$maxzoom, shQuote(path)),
                 stdout = TRUE)
  fc <- jsonlite::fromJSON(paste(dec, collapse = "\n"), simplifyVector = FALSE)
  expect_equal(fc$properties$description, "link habitat change, bb against aa")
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
  n <- nrow(tr$fwa)
  for (i in c(1L, tr$q + 1L, n)) {
    p <- props[[match(want[i], key)]]
    gain <- as.integer(i <= tr$q)
    lose <- as.integer(i > 3 * tr$q)
    expect_equal(p$bt_rearing, gain - lose)
    expect_equal(p$bt_spawning, 0L)
    # CH, modelled on the first half, changes rearing as BT does there
    ch <- i <= n / 2
    expect_equal(p$n_gained, gain * (1L + ch))
    expect_equal(p$n_lost, lose * (1L + ch))
    expect_null(p$bt_access)
    if (ch) {
      expect_equal(p$ch_spawning, 0L)
      expect_equal(p$ch_rearing, gain - lose)
    } else {
      expect_null(p$ch_spawning)
    }
  }
})

test_that("change tiles refuse two networks or two accesses (live)", {
  skip_if_not_installed("duckdb")
  skip_if(!nzchar(Sys.which("tippecanoe")), "tippecanoe not installed")
  conn <- local_fwapg()
  withr::defer(DBI::dbExecute(conn,
                              "DROP SCHEMA IF EXISTS zz_lnk_tiles_test CASCADE"))
  tbl <- sprintf("zz_lnk_tiles_test.diff_%d", Sys.getpid())
  tr <- local_diff_tree(conn, drop_to = 2L)
  cat <- lnk_catalog(file.path(tr$root, "manifest.json"))
  out_root <- withr::local_tempdir()
  expect_error(lnk_tiles_diff_build(conn, cat, "aa", "bb", out_root,
                                    table = tbl,
                                    cache_dir = withr::local_tempdir()),
               "2 segments in 'aa' and not in 'bb'")
  expect_false(file.exists(file.path(out_root, "tiles/diff/v1/bb~aa.pmtiles")))
  expect_false(.lnk_table_exists(conn, tbl))
  tr <- local_diff_tree(conn, access_to = 1L)
  cat <- lnk_catalog(file.path(tr$root, "manifest.json"))
  expect_error(lnk_tiles_diff_build(conn, cat, "aa", "bb", out_root,
                                    table = tbl,
                                    cache_dir = withr::local_tempdir()),
               "with access that differs")
  # a tree exported before access: NULL on both sides is refused, not passed
  tr <- local_diff_tree(conn, access_na = TRUE)
  cat <- lnk_catalog(file.path(tr$root, "manifest.json"))
  expect_error(lnk_tiles_diff_build(conn, cat, "aa", "bb", out_root,
                                    table = tbl,
                                    cache_dir = withr::local_tempdir()),
               "40 segments with no access to compare")
})
