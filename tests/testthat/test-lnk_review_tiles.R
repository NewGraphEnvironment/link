# The habitat review tiles (link#694). helper-review.R writes the review sets
# they are made from, with no database.

skip_if(utils::packageVersion("crate") < "0.26.0", "crate has no receipt writer")
skip_if_not_installed("duckdb")
skip_if_not_installed("sf")

no_tippecanoe <- !nzchar(Sys.which("tippecanoe")) ||
  !nzchar(Sys.which("tippecanoe-decode"))

# A review set in a directory of its own. Grades as review_grades() has them,
# but one with more than 4 decimals and one that rounds to 0.
local_tiles_set <- function(grade = c(0.12345678, NA, 0.00003, NA),
                            env = parent.frame()) {
  g <- review_grades()
  g$grade <- grade
  d <- withr::local_tempdir(.local_envir = env)
  review_build(local_review_habitat(env = env),
               local_review_grades(grades = g, env = env), d)
  d
}

# Rewrite one of a set's files as `select` (over `f`) and make its receipt
# name the new bytes, so only the check on what the file holds can object.
tiles_set_edit <- function(d, select, file = "segments.parquet") {
  duck <- DBI::dbConnect(duckdb::duckdb())
  withr::defer(DBI::dbDisconnect(duck, shutdown = TRUE))
  DBI::dbExecute(duck, "SET enable_geoparquet_conversion = false")
  f <- file.path(d, file)
  DBI::dbExecute(duck, sprintf(
    "CREATE TABLE f AS SELECT * FROM read_parquet('%s')", f))
  DBI::dbExecute(duck, sprintf("COPY (%s) TO '%s' (FORMAT parquet)", select, f))
  review_json_edit(file.path(d, "receipt.json"), function(r) {
    r$result$parts[[file]]$sha256 <- .lnk_sha256(f)
    r$result$parts[[file]]$bytes <- file.size(f)
    r
  })
  d
}

# The features written for a set, parsed; `text` keeps the lines.
tiles_features <- function(set, text = FALSE) {
  duck <- DBI::dbConnect(duckdb::duckdb())
  withr::defer(DBI::dbDisconnect(duck, shutdown = TRUE))
  ct <- .lnk_review_tiles_contract()
  s <- .lnk_review_tiles_set(duck, set, withr::local_tempdir())
  f <- withr::local_tempfile()
  n <- .lnk_review_tiles_features(duck, s$keys, f, ct, "EPSG:3005", chunk = 2L)
  x <- readLines(f)
  expect_length(x, n)
  if (text) return(x)
  lapply(x, jsonlite::fromJSON, simplifyVector = FALSE)
}

# Build with link's commit given, as review_build() does.
tiles_build <- function(set, dir, state = NULL, ...) {
  if (is.null(state)) state <- list(sha = strrep("d", 40), dirty = FALSE)
  testthat::local_mocked_bindings(.lnk_pkg_git_state = function(pkg) state,
                                  .package = "link")
  utils::capture.output(r <- suppressMessages(
    lnk_review_tiles_build(set, dir, ...)))
  r
}

# Tiles made without tippecanoe, for what does not read them.
tiles_build_bare <- function(set, dir, ...) {
  testthat::local_mocked_bindings(
    .lnk_tippecanoe_version = function(...) "v0.0.0",
    .lnk_review_tiles_tile = function(work, input, output, ct) {
      file.copy(file.path(work, input), file.path(work, output))
    },
    .lnk_review_tiles_read_back = function(...) NULL, .package = "link")
  if (!nzchar(Sys.which("tippecanoe-decode"))) {
    bin <- withr::local_tempdir()
    writeLines("#!/bin/sh", file.path(bin, "tippecanoe-decode"))
    Sys.chmod(file.path(bin, "tippecanoe-decode"), "755")
    withr::local_path(bin)
  }
  tiles_build(set, dir, ...)
}

# ---- the contract ------------------------------------------------------------

test_that("the contract is whole and its columns are the review set's", {
  ct <- .lnk_review_tiles_contract()
  expect_identical(unlist(ct$files), c(tiles = "review.pmtiles",
                                       keys = "keys.json"))
  cols <- unlist(ct[c("segment_cols", "species_cols", "key_cols")])
  expect_false(anyDuplicated(cols) > 0L)
  expect_true(all(cols %in% names(.lnk_review_cols())))
  expect_false("accessible" %in% cols)
  expect_length(ct$limits, 7L)
  # every key column link reads is written, beside the one it makes
  expect_setequal(unlist(ct$keys_json$key),
                  c(names(.lnk_review_tiles_keys), "column_prefix"))
  # the zooms are the other tiles'
  v2 <- .lnk_tiles_contract()
  expect_identical(ct[c("bands", "minzoom", "maxzoom")],
                   v2[c("bands", "minzoom", "maxzoom")])
  bad <- withr::local_tempfile()
  y <- readLines(.lnk_review_tiles_contract_path())
  writeLines(sub("  - no_grade$", "  - no_such_column", y), bad)
  expect_error(.lnk_review_tiles_contract(bad), "does not hold: no_such_column")
  writeLines(y[!grepl("^grade_digits", y)], bad)
  expect_error(.lnk_review_tiles_contract(bad), "lacks grade_digits")
})

# ---- the features ------------------------------------------------------------

test_that("one feature per segment, with every column's value", {
  x <- tiles_features(local_tiles_set())
  expect_length(x, 3L)
  # in stream and measure order
  p <- lapply(x, `[[`, "properties")
  seg <- function(blk, drm, urm, wsg, order, edge) {
    list(blue_line_key = blk, downstream_route_measure = drm,
         upstream_route_measure = urm, watershed_group_code = wsg,
         stream_order = order, edge_type = edge)
  }
  # expect_equal: JSON does not tell 0 from 0.0; the names, and so what is
  # absent, are exact
  expect_equal(p[[1]], c(seg(10L, 0, 100.25, "ADMS", 3L, 1000L), list(
    bt_access = 2L, bt_rear_habitat_tuned = 1L, bt_rear_habitat_default = 1L,
    bt_rear_grade = 0.1235, bt_rear_grade_class = "0.4-0.6",
    bt_rear_stream_branch = 1L,
    bt_spawn_habitat_tuned = 1L, bt_spawn_habitat_default = 1L)))
  # no grade: the reason, and no grade or class
  expect_equal(p[[2]], c(seg(10L, 100.25, 250, "ADMS", 3L, 1000L), list(
    bt_access = 0L, bt_rear_habitat_tuned = 0L, bt_rear_habitat_default = 0L,
    bt_rear_no_grade = "not_accessible", bt_rear_stream_branch = 1L,
    bt_spawn_habitat_tuned = 0L, bt_spawn_habitat_default = 0L)))
  # a grade that rounds to 0 is 0, and a withheld one absent
  expect_equal(p[[3]], c(seg(20L, 0, 80, "BULK", 6L, 1250L), list(
    bt_access = 1L, co_access = 1L,
    bt_rear_habitat_tuned = 1L, bt_rear_habitat_default = 0L,
    bt_rear_grade = 0, bt_rear_grade_class = "0.8-1",
    bt_rear_stream_branch = 1L,
    bt_spawn_habitat_tuned = 0L, bt_spawn_habitat_default = 0L,
    co_rear_habitat_tuned = 0L, co_rear_habitat_default = 0L,
    co_rear_no_grade = "withheld", co_rear_stream_branch = 1L,
    co_spawn_habitat_tuned = 1L, co_spawn_habitat_default = 1L)))
  # layer and first zoom, by stream order: 3 and 6
  expect_identical(lapply(x, `[[`, "tippecanoe"), lapply(
    c(10L, 10L, 7L), function(z) list(layer = "habitat_review", minzoom = z)))
})

test_that("a FALSE stream_branch is 0, and a blank segment value is absent", {
  d <- tiles_set_edit(local_tiles_set(), "
    SELECT * REPLACE (stream_branch AND blue_line_key <> 20 AS stream_branch,
                      CASE WHEN blue_line_key = 20 THEN edge_type END
                        AS edge_type) FROM f")
  p <- lapply(tiles_features(d), `[[`, "properties")
  expect_identical(p[[3]]$bt_rear_stream_branch, 0L)
  expect_identical(p[[1]]$bt_rear_stream_branch, 1L)
  expect_false("edge_type" %in% names(p[[1]]))
  expect_identical(p[[3]]$edge_type, 1250L)
})

test_that("lines are the set's in WGS84, and measures keep every digit", {
  m <- 100.25 + 1 / 3
  d <- tiles_set_edit(local_tiles_set(), sprintf("
    SELECT * REPLACE (CASE WHEN downstream_route_measure = 0 AND blue_line_key = 10
                           THEN %.17g ELSE upstream_route_measure END
                        AS upstream_route_measure) FROM f", m))
  x <- tiles_features(d)
  expect_identical(x[[1]]$properties$upstream_route_measure, m)
  got <- do.call(rbind, lapply(x, function(f) {
    expect_identical(f$geometry$type, "LineString")
    matrix(unlist(f$geometry$coordinates), ncol = 2L, byrow = TRUE)
  }))
  x0 <- rep(1e6 + c(10, 10, 20) + 0.1, each = 2L) + c(0, 1)
  y0 <- rep(6e5 + c(0, 100.25, 0), each = 2L) + c(0, 1)
  want <- sf::sf_project("EPSG:3005", "OGC:CRS84", cbind(x0, y0))
  expect_lt(max(abs(got - want)), 5.01e-8)
  # longitude first
  expect_true(all(got[, 1] < -100 & got[, 2] > 48))
})

test_that("a set that does not make one feature per segment is refused", {
  stops <- function(select) {
    tryCatch({
      tiles_features(tiles_set_edit(local_tiles_set(), select))
      ""
    }, error = conditionMessage)
  }
  with <- function(col, value, where) {
    sprintf("SELECT * REPLACE (CASE WHEN %s THEN %s ELSE %s END AS %s) FROM f",
            where, value, col, col)
  }
  one <- "blue_line_key = 20 AND species_code = 'BT' AND stage = 'rear'"
  expect_identical(stops("SELECT * FROM f"), "")
  expect_match(stops(paste("SELECT * FROM f UNION ALL SELECT * FROM f WHERE",
                           one)),
               "1 segment\\(s\\) with two rows for one species and stage")
  expect_match(stops(with("edge_type", "1000", one)),
               "1 segment\\(s\\) whose rows disagree on a segment column")
  # blank in one row and not in the others
  expect_match(stops(with("edge_type", "NULL", one)),
               "1 segment\\(s\\) whose rows disagree on a segment column")
  expect_match(stops(with("geometry", paste0(
    "(SELECT any_value(geometry) FROM f WHERE blue_line_key = 10",
    " AND downstream_route_measure = 0)"), one)),
    "1 segment\\(s\\) whose rows hold different lines")
  expect_match(stops(with("access", "2", one)),
               "1 segment\\(s\\) with more than one access for a species")
  # two species may differ
  expect_identical(stops(with("access", "2",
                              "blue_line_key = 20 AND species_code = 'CO'")), "")
  expect_match(stops(with("no_grade", "'a \"b\"'", one)),
               "1 row\\(s\\) whose text JSON would have to escape")
  expect_match(stops(with("grade_class", "'a\\b'", one)),
               "1 row\\(s\\) whose text JSON would have to escape")
  expect_match(stops(with("grade_class", "'a' || chr(10)", one)),
               "1 row\\(s\\) whose text JSON would have to escape")
  expect_match(stops(with("grade", "'nan'::DOUBLE", one)),
               "1 row\\(s\\) with a number JSON cannot hold")
  expect_match(stops(with("geometry", "NULL", "blue_line_key = 20")),
               "4 row\\(s\\) with no segment key or no line")
  # a point in place of the line
  expect_match(stops(with("geometry",
    "unhex('0101000000000000000000F03F000000000000F03F')", "blue_line_key = 20")),
    "a geometry that is not one line")
  expect_match(stops("SELECT * FROM f WHERE species_code = 'BT'"),
               "rows are for BT rear, BT spawn, its key table names groups for")
  expect_match(stops("SELECT * EXCLUDE (grade_class) FROM f"),
               "segments.parquet lacks grade_class")
  expect_match(stops("SELECT * REPLACE (grade::VARCHAR AS grade) FROM f"),
               "segments.parquet lacks grade, or holds another type")
})

# ---- reading the set ---------------------------------------------------------

test_that("a directory that is not a review set as its receipt has it is refused", {
  read <- function(d) {
    duck <- DBI::dbConnect(duckdb::duckdb())
    withr::defer(DBI::dbDisconnect(duck, shutdown = TRUE))
    .lnk_review_tiles_set(duck, d, withr::local_tempdir())
  }
  d <- local_tiles_set()
  # a trailing slash is the same place
  expect_identical(read(d)$recipe_id, read(paste0(d, "/"))$recipe_id)
  expect_error(read(tiles_set_edit(local_tiles_set(),
                                   "SELECT * EXCLUDE (reference) FROM f",
                                   "keys.parquet")),
               "keys.parquet lacks reference")
  cat("x", file = file.path(d, "keys.parquet"), append = TRUE)
  expect_error(read(d), "keys.parquet does not match the size and sha256 in the review set's receipt")
  # the grades' own directory has a receipt of another output
  expect_error(read(dirname(local_review_grades())),
               "does not hold a review set's receipt")
  e <- local_tiles_set()
  review_json_edit(file.path(e, "receipt.json"), function(r) {
    r$recipe$recipe_id <- NULL
    r
  })
  expect_error(read(e), "lacks a recipe_id")
})

test_that("a published set is read from its address and kept in its own folder", {
  s <- stub_aws()
  d <- local_tiles_set()
  at <- file.path(s, "store/habitat/review_segment")
  dir.create(at, recursive = TRUE)
  file.copy(list.files(d, full.names = TRUE), at)
  cache <- withr::local_tempdir()
  duck <- DBI::dbConnect(duckdb::duckdb())
  withr::defer(DBI::dbDisconnect(duck, shutdown = TRUE))
  r <- .lnk_review_tiles_set(duck, "s3://b/habitat/review_segment", cache)
  expect_identical(nrow(r$keys), 6L)
  expect_setequal(list.files(file.path(cache, "review_segment")),
                  c("segments.parquet", "keys.parquet"))
})

# ---- the words ---------------------------------------------------------------

test_that("keys.json holds every key, with null where a value is missing", {
  d <- withr::local_tempdir()
  set <- local_tiles_set()
  tiles_build_bare(set, d)
  txt <- paste(readLines(file.path(d, "keys.json")), collapse = "\n")
  w <- jsonlite::fromJSON(txt, simplifyVector = FALSE)
  ct <- .lnk_review_tiles_contract()
  expect_identical(names(w), unlist(ct$keys_json$top))
  expect_identical(w$contract_version, 1L)
  expect_identical(w$layer, "habitat_review")
  expect_identical(w$review_segment_recipe_id,
                   crate::crt_receipt_read(set)$recipe$recipe_id)
  expect_identical(w[c("config_tuned", "config_default")],
                   list(config_tuned = "tuned", config_default = "default"))
  expect_identical(w$groups, list("ADMS", "BULK"))
  expect_length(w$limits, 7L)
  expect_match(w$limits[[3]], "1,276 of 78,273 km in the Bulkley, Elk River, Morice, Pine and Seton")
  expect_match(w$limits[[4]], "neither support nor oppose steelhead")
  # what the fish records show for westslope cutthroat and bull trout (#717)
  expect_match(w$limits[[4]], paste(
    "Young westslope cutthroat are caught along the margins of the Elk River",
    "where it carries 45 to 55 m\u00b3/s, at four places, one of them the pond",
    "above Elko Dam; the records hardly test other rivers that size."), fixed = TRUE)
  expect_match(w$limits[[4]], paste(
    "Bull trout in their first year have been caught on the Elk River, but",
    "reports put most of their young in smaller streams."), fixed = TRUE)
  expect_false(any(grepl("not checked", unlist(w$limits), fixed = TRUE)))
  expect_match(w$limits[[5]], "^Westslope cutthroat rearing .* no grade")
  expect_match(w$limits[[6]], "^Westslope cutthroat spawning has no tuned rule")
  expect_match(w$limits[[7]], "^No Arctic grayling is drawn in the Elk River")
  expect_length(w$keys, 6L)
  for (k in w$keys) expect_identical(names(k), unlist(ct$keys_json$key))
  expect_identical(w$keys[[1]], list(
    rule_id = "BT_rear_v1", species_code = "BT", stage = "rear",
    column_prefix = "bt_rear_", status = "tuned", drawn = "published",
    rule_published = "mad>=0.35", rule_drawn = "mad>=0.041",
    difference = NULL, grades = "graded", reference = 0.1 + 0.2,
    groups = list("ADMS", "BULK")))
  # one group is still a list, and a missing number is null
  expect_identical(w$keys[[3]]$groups, list("BULK"))
  expect_null(w$keys[[3]]$reference)
  expect_identical(w$keys[[3]]$difference, "no upper gradient")
  # modelled in none of the groups: its status, no columns, an empty list
  expect_identical(w$keys[[5]][c("rule_id", "status", "groups")], list(
    rule_id = "WCT_rear_v1", status = "underpowered", groups = list()))
  expect_null(w$keys[[5]]$column_prefix)
  expect_false(grepl('"NA"', txt, fixed = TRUE))
  # a receipt that does not say which configs the two flags are
  review_json_edit(file.path(set, "receipt.json"), function(r) {
    r$recipe$config$settings$default <- NULL
    r
  })
  expect_error(tiles_build_bare(set, d), "names no configs or no groups")
  # every column in the tiles belongs to a key's prefix, or a species' access
  p <- unique(unlist(lapply(tiles_features(set), function(f) {
    names(f$properties)
  })))
  pre <- unlist(lapply(w$keys, `[[`, "column_prefix"))
  rest <- setdiff(p, c(unlist(ct$segment_cols), "bt_access", "co_access"))
  expect_true(all(vapply(rest, function(n) sum(startsWith(n, pre)) == 1L,
                         logical(1))))
})

# ---- the build ---------------------------------------------------------------

test_that("the receipt names the set by its recipe and bytes, and no machine", {
  d <- withr::local_tempdir()
  set <- local_tiles_set()
  b <- tiles_build_bare(set, d)
  r <- crate::crt_receipt_read(d)
  s <- crate::crt_receipt_read(set)
  expect_identical(r$output$name, "review_tiles")
  expect_identical(r$recipe$inputs$review_segment$recipe_id, s$recipe$recipe_id)
  expect_identical(r$recipe$code$link$commit, strrep("d", 40))
  expect_identical(unlist(r$context$inputs$review_segment)[names(s$result$parts)],
                   vapply(s$result$parts, `[[`, "", "sha256"))
  expect_setequal(names(r$result$parts), c("review.pmtiles", "keys.json"))
  expect_identical(b$summary, list(
    features = 3, segments_BT_rear = 3, segments_BT_spawn = 3,
    segments_CO_rear = 1, segments_CO_spawn = 1))
  expect_match(r$context$run$features_md5, "^[0-9a-f]{32}$")
  expect_identical(r$context$toolchain$tippecanoe, "v0.0.0")
  txt <- paste(readLines(file.path(d, "receipt.json")), collapse = "")
  expect_false(grepl(Sys.info()[["nodename"]], txt, fixed = TRUE))
  expect_false(grepl(set, txt, fixed = TRUE))
  # another commit is another recipe
  e <- tiles_build_bare(set, d, state = list(sha = strrep("e", 40), dirty = FALSE))
  expect_false(identical(e$recipe_id, b$recipe_id))
  expect_error(tiles_build_bare(set, d, state = list(sha = strrep("e", 40),
                                                     dirty = NA)),
               "could not read link's commit")
})

test_that("a checkout that moves during the build is refused", {
  n <- 0L
  set <- local_tiles_set()
  d <- withr::local_tempdir()
  local_mocked_bindings(
    .lnk_tippecanoe_version = function(...) "v0.0.0",
    .lnk_review_tiles_tile = function(work, input, output, ct) {
      file.copy(file.path(work, input), file.path(work, output))
    },
    .lnk_review_tiles_read_back = function(...) NULL,
    .lnk_pkg_git_state = function(pkg) {
      n <<- n + 1L
      list(sha = strrep(if (n == 1L) "d" else "e", 40), dirty = FALSE)
    })
  skip_if(no_tippecanoe, "tippecanoe not installed")
  expect_error(lnk_review_tiles_build(set, d), "checkout moved")
  expect_false(file.exists(file.path(d, "receipt.json")))
})

test_that("a tiled set reads back with its values, and the same bytes twice", {
  skip_if(no_tippecanoe, "tippecanoe not installed")
  set <- local_tiles_set()
  a <- withr::local_tempdir()
  b <- withr::local_tempdir()
  tiles_build(set, a)
  tiles_build(set, b)
  f <- c("review.pmtiles", "keys.json")
  expect_identical(unname(tools::md5sum(file.path(a, f))),
                   unname(tools::md5sum(file.path(b, f))))
  dec <- system2("tippecanoe-decode", c("-c", "-Z", 14, "-z", 14,
                                        shQuote(file.path(a, f[1]))),
                 stdout = TRUE)
  dec <- grep('"blue_line_key"', dec, value = TRUE, fixed = TRUE)
  got <- lapply(dec, function(l) {
    jsonlite::fromJSON(sub(",$", "", l), simplifyVector = FALSE)$properties
  })
  id <- function(p) paste(p$blue_line_key, p$downstream_route_measure)
  want <- lapply(tiles_features(set), `[[`, "properties")
  got <- got[!duplicated(vapply(got, id, ""))]
  expect_length(got, 3L)
  got <- got[match(vapply(want, id, ""), vapply(got, id, ""))]
  for (i in seq_along(want)) {
    expect_equal(got[[i]][order(names(got[[i]]))],
                 want[[i]][order(names(want[[i]]))])
  }
  # the file's own words: its description, and tippecanoe's command line, which
  # must hold no path of the machine that ran it
  m <- jsonlite::fromJSON(paste(system2(
    "tippecanoe-decode", c("-Z", 14, "-z", 14, shQuote(file.path(a, f[1]))),
    stdout = TRUE), collapse = "\n"), simplifyVector = FALSE)$properties
  expect_identical(m$description, "link habitat review")
  expect_match(m$generator_options, "review.pmtiles", fixed = TRUE)
  expect_false(grepl("/", m$generator_options, fixed = TRUE))
})

# tippecanoe with its arguments changed on the way (`edit`, a sed script), or
# its exit status after it has run.
local_tippecanoe <- function(edit = "", rc = 0L, bin = "tippecanoe",
                             env = parent.frame()) {
  real <- Sys.which(bin)
  d <- withr::local_tempdir(.local_envir = env)
  writeLines(c("#!/bin/bash",
               sprintf("if [ \"$1\" = --version ]; then exec '%s' --version; fi",
                       real),
               "a=()",
               sprintf("for x in \"$@\"; do a+=(\"$(printf %%s \"$x\" | sed '%s')\"); done",
                       edit),
               sprintf("'%s' \"${a[@]}\"", real),
               sprintf("rc=$?; [ $rc -ne 0 ] && exit $rc; exit %d", rc)),
             file.path(d, bin))
  Sys.chmod(file.path(d, bin), "755")
  withr::local_path(d, .local_envir = env)
}

test_that("tippecanoe that fails or stops early is an error with no receipt", {
  skip_if(no_tippecanoe, "tippecanoe not installed")
  set <- local_tiles_set()
  d <- withr::local_tempdir()
  tiles_build(set, d)
  expect_true(file.exists(file.path(d, "receipt.json")))
  left <- function() file.exists(file.path(d, "receipt.json"))
  local({
    local_tippecanoe()
    tiles_build(set, d)
  })
  expect_true(left())
  local({
    local_tippecanoe(rc = 100L)
    expect_error(tiles_build(set, d), "tippecanoe failed \\(exit 100\\)")
  })
  expect_false(left())
  local({
    local_tippecanoe(edit = "s/^14$/12/")
    expect_error(tiles_build(set, d), "stops at zoom 12, not 14")
  })
  local({
    local_tippecanoe(rc = 3L, bin = "tippecanoe-decode")
    expect_error(tiles_build(set, d), "tippecanoe-decode failed")
  })
  expect_false(left())
})

test_that("tiles that lack a segment, or are not tiles, are refused", {
  ct <- .lnk_review_tiles_contract()
  f <- withr::local_tempfile()
  writeLines("not tiles", f)
  expect_error(.lnk_review_tiles_read_back(f, 3L, ct), "not a PMTiles version 3")
  skip_if(no_tippecanoe, "tippecanoe not installed")
  d <- withr::local_tempdir()
  tiles_build(local_tiles_set(), d)
  p <- file.path(d, "review.pmtiles")
  expect_equal(.lnk_review_tiles_read_back(p, 3L, ct), 3L)
  # read one line at a time, a segment is still counted once
  expect_equal(.lnk_review_tiles_count(p, 14L, chunk = 1L), 3L)
  expect_error(.lnk_review_tiles_read_back(p, 4L, ct),
               "holds 3 segments at zoom 14, not the 4 written")
})

# ---- publishing --------------------------------------------------------------

tiles_target <- "s3://b/habitat/review_tiles"
tiles_source <- "s3://b/habitat/review_segment"

# A stub bucket holding `set` as the published review set.
local_tiles_bucket <- function(set, env = parent.frame()) {
  s <- stub_aws(env = env)
  at <- file.path(s, "store/habitat/review_segment")
  dir.create(at, recursive = TRUE)
  file.copy(list.files(set, full.names = TRUE), at)
  s
}

publish_tiles <- function(dir, status = 403L) {
  testthat::local_mocked_bindings(
    .lnk_review_unsigned_status = function(bucket, key) status,
    .package = "link")
  said <- character(0)
  v <- .lnk_review_tiles_publish(dir, tiles_source, tiles_target, say = function(...) {
    said <<- c(said, paste0(...))
  })
  list(version = v, said = said)
}

test_that("the tiles go up with their types, the receipt last", {
  set <- local_tiles_set()
  s <- local_tiles_bucket(set)
  d <- withr::local_tempdir()
  tiles_build_bare(set, d)
  r <- publish_tiles(d)
  l <- stub_log(s)
  put <- l[l$op == "put-object", ]
  type <- stats::setNames(put$type, basename(put$key))
  expect_identical(type[c("review.pmtiles", "keys.json", "receipt.json")], c(
    review.pmtiles = "application/vnd.pmtiles", keys.json = "application/json",
    receipt.json = "application/json"))
  expect_true(all(dirname(put$key) == "habitat/review_tiles"))
  last <- which(basename(put$key) == "receipt.json")
  expect_gt(put$start[last], max(put$end[-last]))
  for (f in names(r$version)) {
    expect_identical(.lnk_sha256(file.path(s, "store/habitat/review_tiles", f)),
                     .lnk_sha256(file.path(d, f)))
  }
  expect_true(any(grepl("an unsigned request for each is refused", r$said)))
  expect_error(publish_tiles(d, status = 200L), "not refused with a 403")
})

test_that("tiles of another review set than the published one are refused", {
  set <- local_tiles_set()
  s <- local_tiles_bucket(set)
  d <- withr::local_tempdir()
  tiles_build_bare(set, d)
  no_put <- function() expect_false("put-object" %in% stub_log(s)$op)
  # the set was replaced since
  at <- file.path(s, "store/habitat/review_segment")
  file.copy(list.files(local_tiles_set(grade = c(0.5, NA, 0.9, NA)),
                       full.names = TRUE), at, overwrite = TRUE)
  expect_error(publish_tiles(d), "not made from the review set in s3://b/")
  no_put()
  # there is none there
  unlink(at, recursive = TRUE)
  expect_error(publish_tiles(d))
  no_put()
  # the same files published again under another recipe, which keys.json names
  dir.create(at)
  file.copy(list.files(set, full.names = TRUE), at)
  review_json_edit(file.path(at, "receipt.json"), function(r) {
    r$recipe$recipe_id <- strrep("0", 64)
    r
  })
  expect_error(publish_tiles(d), "not made from the review set in s3://b/")
  no_put()
  # the set they were made from, but not a published one
  expect_error(.lnk_review_tiles_publish(d, set, tiles_target),
               "must be an s3:// address")
  # a review set's directory, and tiles of a changed tree
  expect_error(publish_tiles(set), "does not hold the review tiles' receipt")
  tiles_build_bare(set, d, state = list(sha = strrep("d", 40), dirty = TRUE))
  expect_error(publish_tiles(d), "uncommitted changes")
  no_put()
})

test_that("one output's receipt is not replaced by another's", {
  set <- local_tiles_set()
  held <- tools::md5sum(list.files(set, full.names = TRUE))
  # built into the review set's own directory
  expect_error(tiles_build_bare(set, set), "another output \\(review_segment\\)")
  expect_identical(tools::md5sum(list.files(set, full.names = TRUE)), held)
  d <- withr::local_tempdir()
  tiles_build_bare(set, d)
  expect_error(review_build(local_review_habitat(), local_review_grades(), d),
               "another output \\(review_tiles\\)")
  # or published over it, either way round
  s <- local_tiles_bucket(set)
  expect_error(.lnk_review_tiles_publish(d, tiles_source, tiles_source),
               "s3://b/habitat/review_segment holds the receipt of another output")
  expect_false("put-object" %in% stub_log(s)$op)
  publish_tiles(d)
  expect_error(.lnk_review_publish(set, tiles_target),
               "s3://b/habitat/review_tiles holds the receipt of another output")
  # over its own kind it goes up again
  publish_tiles(d)
  expect_identical(sum(stub_log(s)$op == "put-object"), 6L)
})

test_that("the driver refuses an option its mode does not take", {
  p <- normalizePath(testthat::test_path("..", "..", "data-raw",
                                         "habitat_review_tiles_publish.R"),
                     mustWork = FALSE)
  skip_if_not(file.exists(p), "data-raw/habitat_review_tiles_publish.R absent")
  run <- function(args, publish = "") {
    withr::with_envvar(c(LNK_PUBLISH = publish), withr::with_dir(
      dirname(dirname(p)), suppressWarnings(system2(
        file.path(R.home("bin"), "Rscript"), c(shQuote(p), args),
        stdout = TRUE, stderr = TRUE))))
  }
  out <- run(c("--dir=x", "--target=y"))
  expect_identical(attr(out, "status"), 1L)
  expect_match(paste(out, collapse = " "), "BUILD does not take --target=y")
  out <- run(c("--dir=x", "--grades=y"), publish = "1")
  expect_identical(attr(out, "status"), 1L)
  expect_match(paste(out, collapse = " "), "PUBLISH does not take --grades=y")
})
