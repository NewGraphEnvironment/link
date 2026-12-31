# The habitat review set (link#332). helper-review.R writes its inputs.

skip_if(utils::packageVersion("crate") < "0.26.0", "crate has no receipt writer")
skip_if_not_installed("duckdb")

read_set <- function(dir) {
  read_parquet_duck(file.path(dir, "segments.parquet"), paste(
    "SELECT * EXCLUDE (geometry, bbox), bbox.xmin AS xmin",
    "FROM read_parquet(%s, hive_partitioning = false)"))
}

# The message a build with these inputs stops on, or "" when it does not.
stops_on <- function(habitat, grades) {
  tryCatch({
    review_build(habitat, grades, withr::local_tempdir())
    ""
  }, error = conditionMessage)
}

# A build is refused for `why`, and not for it once the check is gone: `fn`
# gives the checks and `cause` names the one switched off.
expect_cause <- function(habitat, grades, why, fn, cause) {
  testthat::expect_match(stops_on(habitat, grades), why)
  orig <- utils::getFromNamespace(fn, "link")
  off <- function(...) {
    x <- orig(...)
    stopifnot(cause %in% names(x))
    x[[cause]]$sql <- "count(*) FILTER (WHERE false)"
    x
  }
  testthat::local_mocked_bindings(!!fn := off, .package = "link")
  testthat::expect_no_match(stops_on(habitat, grades), why)
}

test_that("the contract is whole, and its CRS text is EPSG:3005", {
  ct <- .lnk_review_contract()
  cols <- .lnk_review_cols(ct)
  expect_false(anyDuplicated(names(cols)) > 0L)
  expect_true(all(cols %in% names(.lnk_review_types)))
  expect_true(all(unlist(ct$order_by) %in% names(cols)))
  expect_setequal(names(.lnk_review_exprs(ct)), names(cols))
  # the grades' own names, unchanged
  expect_true(all(c("stream_branch", "grade", "grade_class", "no_grade",
                    "rule_id") %in% names(cols)))
  skip_if_not_installed("sf")
  txt <- paste(readLines(.lnk_review_crs_path()), collapse = "\n")
  expect_true(sf::st_crs(txt) == sf::st_crs(3005))
  expect_false(sf::st_crs(txt) == sf::st_crs(3153))
})

test_that("the contract says what fish records show on the large rivers drawn (#717)", {
  # Parsing drops comments, so the wrapped lines are joined and read as text.
  y <- readLines(.lnk_review_contract_path(), encoding = "UTF-8")
  txt <- gsub("\\s+", " ", paste(sub("^#\\s*", "", grep("^#", y, value = TRUE)),
                                collapse = " "))
  expect_match(txt, paste(
    "Young westslope cutthroat are caught along the margins of the Elk River",
    "where it carries 45 to 55 m3/s, at four places, one of them the pond",
    "above Elko Dam; the records hardly test other rivers that size."), fixed = TRUE)
  expect_match(txt, paste(
    "Bull trout in their first year have been caught on the Elk River, but",
    "reports put most of their young in smaller streams."), fixed = TRUE)
  expect_no_match(txt, "was not part of that count", fixed = TRUE)
})

test_that("one row per segment and key, with each config's flag and the grade", {
  d <- withr::local_tempdir()
  r <- review_build(local_review_habitat(), local_review_grades(), d)
  x <- read_set(d)
  # BT: 3 segments x 2 stages; CO: 1 x 2; WCT has keys and no groups
  expect_identical(nrow(x), 8L)
  expect_setequal(unique(x$species_code), c("BT", "CO"))
  # by segment, then species and stage
  expect_identical(x$blue_line_key, c(10L, 10L, 10L, 10L, 20L, 20L, 20L, 20L))
  expect_identical(paste(x$species_code, x$stage)[5:8],
                   c("BT rear", "BT spawn", "CO rear", "CO spawn"))
  at <- function(blk, drm, sp, st) {
    x[x$blue_line_key == blk & x$downstream_route_measure == drm &
        x$species_code == sp & x$stage == st, ]
  }
  a <- at(20L, 0, "BT", "rear")
  # rearing under the tuned config and not under the default
  expect_true(a$habitat_tuned)
  expect_false(a$habitat_default)
  expect_identical(a$grade, 0.9)
  expect_identical(a$status, "tuned")
  # spawning has no grade file
  b <- at(10L, 0, "BT", "spawn")
  expect_true(b$habitat_tuned)
  expect_true(is.na(b$grade) && is.na(b$no_grade) && is.na(b$stream_branch))
  expect_identical(b$grades, "none")
  # a withheld key's rows say so
  c1 <- at(20L, 0, "CO", "rear")
  expect_identical(c1$no_grade, "withheld")
  expect_false(c1$habitat_tuned)
  # every column taken from a part, written out from review_rows(): rear reads
  # rearing and spawn spawning, on rows where the two differ
  want <- list(
    downstream_route_measure = c(0, 0, 100.25, 100.25, 0, 0, 0, 0),
    upstream_route_measure = c(100.25, 100.25, 250, 250, 80, 80, 80, 80),
    watershed_group_code = rep(c("ADMS", "BULK"), each = 4L),
    linear_feature_id = rep(c(1L, 2L), each = 4L),
    stream_order = rep(c(3L, 6L), each = 4L),
    edge_type = rep(c(1000L, 1250L), each = 4L),
    length_metre = c(100.25, 100.25, 149.75, 149.75, 80, 80, 80, 80),
    accessible = c(TRUE, TRUE, FALSE, FALSE, TRUE, TRUE, TRUE, TRUE),
    access = c(2L, 2L, 0L, 0L, 1L, 1L, 1L, 1L),
    habitat_tuned = c(TRUE, TRUE, FALSE, FALSE, TRUE, FALSE, FALSE, TRUE),
    habitat_default = c(TRUE, TRUE, FALSE, FALSE, FALSE, FALSE, FALSE, TRUE))
  for (n in names(want)) expect_identical(x[[n]], want[[n]], label = n)
  # every column taken from the key, on that key's rows
  k <- review_keys()
  k <- k[match(paste(x$species_code, x$stage), paste(k$species_code, k$stage)), ]
  for (n in c("rule_id", "status", "drawn", "rule_published", "rule_drawn",
              "difference", "grades")) {
    expect_identical(x[[n]], k[[n]], label = n)
  }
  # every column taken from a grade row; the keys with no grade file are blank
  g <- list(
    stream_branch = rep(c(TRUE, NA), 4L),
    grade = c(0.5, NA, NA, NA, 0.9, NA, NA, NA),
    grade_class = c("0.4-0.6", NA, NA, NA, "0.8-1", NA, NA, NA),
    no_grade = c(NA, NA, "not_accessible", NA, NA, NA, "withheld", NA))
  for (n in names(g)) expect_identical(x[[n]], g[[n]], label = n)
  # each segment's own line
  expect_equal(x$xmin, 1e6 + x$blue_line_key + 0.1)
  expect_equal(r$summary$km_tuned_BT_rear, 0.18025)
  expect_equal(r$summary$km_default_BT_rear, 0.10025)
  expect_equal(r$summary$rows, 8)
  expect_equal(r$summary$segments, 3)
})

test_that("the file is GeoParquet in EPSG:3005, with a covering box", {
  d <- withr::local_tempdir()
  review_build(local_review_habitat(), local_review_grades(), d)
  g <- read_parquet_duck(file.path(d, "segments.parquet"), paste(
    "SELECT decode(value) AS v FROM parquet_kv_metadata(%s)",
    "WHERE decode(key) = 'geo'"))$v
  g <- jsonlite::fromJSON(g, simplifyVector = FALSE)
  expect_identical(g$version, "1.1.0")
  col <- g$columns[[g$primary_column]]
  expect_identical(col$encoding, "WKB")
  expect_identical(col$geometry_types, list("LineString"))
  expect_identical(col$crs$id$code, 3005L)
  expect_identical(col$covering$bbox$xmin, list("bbox", "xmin"))
  # 17 digits: the box is the lines' own, not rounded into them
  expect_identical(col$bbox[[1]], 1e6 + 10 + 0.1)
  skip_if_not_installed("sf")
  skip_if_not("Parquet" %in% sf::st_drivers()$name, "GDAL has no Parquet driver")
  s <- sf::st_read(file.path(d, "segments.parquet"), quiet = TRUE)
  expect_identical(nrow(s), 8L)
  expect_true(sf::st_crs(s) == sf::st_crs(3005))
})

test_that("the same inputs give the same files and recipe", {
  h <- local_review_habitat()
  g <- local_review_grades()
  a <- withr::local_tempdir()
  b <- withr::local_tempdir()
  ra <- review_build(h, g, a)
  rb <- review_build(h, g, b)
  md5 <- function(d) unname(tools::md5sum(file.path(d, c("segments.parquet",
                                                         "keys.parquet"))))
  expect_identical(md5(a), md5(b))
  expect_identical(ra$recipe_id, rb$recipe_id)
  # the key table is the grades' own file
  expect_identical(md5(a)[2],
                   unname(tools::md5sum(file.path(dirname(g), "keys.parquet"))))
  # another commit is another recipe
  rc <- review_build(h, g, b, state = list(sha = strrep("c", 40), dirty = FALSE))
  expect_false(identical(rc$recipe_id, ra$recipe_id))
})

test_that("the receipt names the inputs, the builds and no machine", {
  d <- withr::local_tempdir()
  g <- local_review_grades()
  review_build(local_review_habitat(), g, d)
  r <- crate::crt_receipt_read(d)
  expect_identical(r$recipe$inputs$review_grade$recipe_id,
                   crate::crt_receipt_read(dirname(g))$recipe$recipe_id)
  s <- r$recipe$config$settings
  expect_identical(s$tuned$run_uid, list("U-tuned"))
  expect_identical(s$tuned$tokens, list("cut acc grad flow"))
  expect_identical(s$groups, list("ADMS", "BULK"))
  expect_identical(unlist(s$keys), c("BT_rear_v1", "BT_spawn_v1", "CO_rear_v1",
                                     "CO_spawn_v1"))
  # both of BT's parts and CO's, by md5
  expect_length(strsplit(r$recipe$inputs$habitat_tuned$version_id, ";")[[1]], 3L)
  expect_setequal(names(r$result$parts), c("segments.parquet", "keys.parquet"))
  expect_false(grepl(Sys.info()[["nodename"]],
                     paste(readLines(file.path(d, "receipt.json")),
                           collapse = ""), fixed = TRUE))
})

test_that("a tree link cannot read is refused, and a failed build leaves no receipt", {
  h <- local_review_habitat()
  g <- local_review_grades()
  d <- withr::local_tempdir()
  expect_error(review_build(h, g, d, state = list(sha = strrep("b", 40),
                                                  dirty = NA)),
               "could not read link's commit")
  expect_error(review_build(h, g, d, state = list(sha = NA_character_,
                                                  dirty = FALSE)),
               "could not read link's commit")
  review_build(h, g, d)
  expect_true(file.exists(file.path(d, "receipt.json")))
  testthat::local_mocked_bindings(
    .lnk_review_read_back = function(...) stop("read back"), .package = "link")
  expect_error(review_build(h, g, d), "read back")
  expect_false(file.exists(file.path(d, "receipt.json")))
})

# ---- the grades' files -------------------------------------------------------

test_that("grades files that are not what their manifest says are refused", {
  h <- local_review_habitat()
  part <- function(m, f) {
    m$files[[1]]$parts[[1]] <- f(m$files[[1]]$parts[[1]])
    m
  }
  expect_match(stops_on(h, local_review_grades(edit = function(m) {
    part(m, function(p) {
      p$sha256 <- strrep("0", 64)
      p
    })
  })), "does not match the size and sha256")
  expect_match(stops_on(h, local_review_grades(edit = function(m) {
    part(m, function(p) {
      p$bytes <- p$bytes + 1
      p
    })
  })), "does not match the size and sha256")
  expect_match(stops_on(h, local_review_grades(edit = function(m) {
    part(m, function(p) {
      p$rows <- 99
      p
    })
  })), "holds 3 rows, the manifest says 99")
  expect_match(stops_on(h, local_review_grades(edit = function(m) {
    part(m, function(p) {
      p$path <- "../elsewhere.parquet"
      p
    })
  })), "unusable path")
  expect_match(stops_on(h, local_review_grades(edit = function(m) {
    m$files[[1]]$schema$grade <- "string"
    m
  })), "schema lacks grade")
  expect_match(stops_on(h, local_review_grades(edit = function(m) {
    m$files[[1]]$schema$extra <- "string"
    m
  })), "columns are not the ones")
  expect_match(stops_on(h, local_review_grades(edit = function(m) {
    m$files <- m$files[1]
    m
  })), "one key table")
  expect_match(stops_on(h, local_review_grades(edit = function(m) {
    m$id <- "habitat/other"
    m
  })), "not a version 1 manifest")
})

test_that("a receipt of other files is not read for its recipe", {
  h <- local_review_habitat()
  expect_match(stops_on(h, local_review_grades(receipt = function(r) {
    r$result$parts$keys.parquet$sha256 <- strrep("0", 64)
    r
  })), "receipt names other files")
  expect_match(stops_on(h, local_review_grades(receipt = function(r) {
    r$result$parts$keys.parquet <- NULL
    r
  })), "receipt names other files")
  expect_match(stops_on(h, local_review_grades(receipt = function(r) {
    r$recipe$recipe_id <- NULL
    r
  })), "holds no recipe_id")
})

test_that("a remote file is fetched once, and again when it changes", {
  src <- withr::local_tempfile()
  writeLines("one", src)
  cache <- withr::local_tempdir()
  n <- 0L
  testthat::local_mocked_bindings(
    .lnk_fetch_file = function(from, dest, ...) {
      n <<- n + 1L
      dir.create(dirname(dest), recursive = TRUE, showWarnings = FALSE)
      file.copy(src, dest, overwrite = TRUE)
    }, .package = "link")
  e <- list(path = "a/b.parquet", href = "s3://b/a/b.parquet",
            bytes = as.numeric(file.size(src)), sha256 = .lnk_sha256(src))
  f <- .lnk_review_fetch(e, cache)
  expect_identical(readLines(f), "one")
  expect_identical(.lnk_review_fetch(e, cache), f)
  expect_identical(n, 1L)
  writeLines("two", src)
  # the bucket moved under the manifest: refused, and the cached copy is kept
  e$sha256 <- strrep("0", 64)
  expect_error(.lnk_review_fetch(e, cache), "does not match")
  expect_identical(readLines(f), "one")
  e$sha256 <- .lnk_sha256(src)
  expect_identical(readLines(.lnk_review_fetch(e, cache)), "two")
})

# ---- the grades against the export -------------------------------------------

test_that("grades of another build than the export's are refused", {
  h <- local_review_habitat()
  prov <- function(field, value) {
    local_review_grades(edit = function(m) {
      m$provenance[[field]] <- value
      m
    }, env = parent.frame())
  }
  expect_match(stops_on(h, prov("link_config", "other")), "made from link_config other")
  expect_match(stops_on(h, prov("link_run_uid", "U-old")), "made from link_run_uid U-old")
  expect_match(stops_on(h, prov("link_config_hash", "sha256:old")),
               "made from link_config_hash sha256:old")
  k <- review_keys()
  k$link_run_uid[1] <- "U-old"
  expect_match(stops_on(h, local_review_grades(keys = k)),
               "link_run_uid \\(in the key table\\)")
  k <- review_keys()
  k$link_config[1] <- "other"
  expect_match(stops_on(h, local_review_grades(keys = k)),
               "link_config \\(in the key table\\)")
  # the export holds a group the grades do not
  expect_match(stops_on(local_review_habitat(edit = function(m) {
    m$configs <- lapply(m$configs, function(e) {
      if (e$config == "tuned") e$wsgs <- c(e$wsgs, "SETN")
      e
    })
    m
  }), local_review_grades()), "made from groups")
})

test_that("a config with no one identified build of each group is refused", {
  g <- local_review_grades()
  runs <- function(f) {
    local_review_habitat(edit = function(m) {
      m$configs <- lapply(m$configs, function(e) {
        if (e$config == "default") e$runs <- f(e$runs)
        e
      })
      m
    }, env = parent.frame())
  }
  expect_match(stops_on(runs(function(r) r[1]), g), "does not name one build")
  expect_match(stops_on(runs(function(r) c(r, r[1])), g), "does not name one build")
  expect_match(stops_on(runs(function(r) {
    r[[1]]$run_uid <- NULL
    r
  }), g), "no run_uid or config_hash")
  expect_match(stops_on(local_review_habitat(review_rows("tuned")), g),
               "does not hold config 'default'")
})

test_that("a key table that disagrees with itself or the export is refused", {
  h <- local_review_habitat()
  with_keys <- function(f, ...) {
    local_review_grades(keys = f(review_keys()), ..., env = parent.frame())
  }
  set <- function(col, i, v) {
    function(k) {
      k[[col]][i] <- v
      k
    }
  }
  expect_match(stops_on(h, with_keys(function(k) rbind(k, k[2, ]))),
               "key table repeats BT spawn")
  expect_match(stops_on(h, with_keys(set("rule_id", 2L, "BT_rear_v1"))),
               "key table repeats BT_rear_v1")
  expect_match(stops_on(h, with_keys(set("stage", 6L, "migrate"))),
               "WCT migrate has no status")
  expect_match(stops_on(h, with_keys(set("status", 2L, NA))),
               "BT spawn has no status")
  expect_match(stops_on(h, with_keys(set("grades", 2L, "some"))),
               "BT spawn has no status")
  expect_match(stops_on(h, with_keys(set("groups", 2L, "ADMS"))),
               "key BT spawn names groups ADMS, the export models it in ADMS, BULK")
  expect_match(stops_on(h, with_keys(set("groups", 6L, "ADMS"))),
               "key WCT spawn names groups ADMS, the export models it in none")
  # a blank list reads as none, as a missing one does
  expect_match(stops_on(h, with_keys(set("groups", 2L, ""))),
               "key BT spawn names groups none")
  expect_match(stops_on(h, with_keys(set("grades", 2L, "graded"))),
               "key BT spawn has grades and no grade file")
  expect_match(stops_on(h, with_keys(set("grades", 3L, "none"))),
               "a grade file for CO rear")
  # a second file for one key
  expect_match(stops_on(h, local_review_grades(edit = function(m) {
    m$files[[1]]$parts[[2]]$keys <- m$files[[1]]$parts[[1]]$keys
    m
  })), "BT rear has more than one grade file")
})

test_that("a grade file that is wrong in itself is refused", {
  h <- local_review_habitat()
  gr <- function(f) {
    local_review_grades(grades = f(review_grades()), env = parent.frame())
  }
  causes <- ".lnk_review_grade_causes"
  expect_cause(h, gr(function(g) rbind(g, g[1, ])),
               "1 repeated segment key", causes, "repeated")
  # a rule of another key inside the file; then a species, under the path's
  expect_cause(h, gr(function(g) {
    g$rule_id[1] <- "BT_spawn_v1"
    g
  }), "labelled for another species, stage or rule", causes, "label")
  expect_cause(h, gr(function(g) {
    g$no_grade[1] <- "no_size"
    g
  }), "1 row\\(s\\) with both or neither", causes, "reason")
  expect_cause(h, gr(function(g) {
    g$no_grade[2] <- NA
    g
  }), "1 row\\(s\\) with both or neither", causes, "reason")
  expect_cause(h, gr(function(g) {
    g$grade[4] <- 0.2
    g$no_grade[4] <- NA
    g
  }), "1 grade\\(s\\) under a key whose grades are withheld", causes,
  "withheld")
})

test_that("a file whose rows are another species' than its path's is refused", {
  h <- local_review_habitat()
  # CO's file, listed as BT rear's
  expect_match(stops_on(h, local_review_grades(edit = function(m) {
    p <- m$files[[1]]$parts
    k <- p[[1]]$keys
    p[[1]]$keys <- p[[2]]$keys
    p[[2]]$keys <- k
    m$files[[1]]$parts <- p
    m
  })), "labelled for another species")
})

# ---- the two configs ---------------------------------------------------------

test_that("two configs that are not one network are refused, each cause named", {
  g <- local_review_grades()
  rows <- function(f) {
    x <- review_rows()
    local_review_habitat(f(x), env = parent.frame())
  }
  # BT's segment on blue line 20 under the default config
  i <- which(review_rows()$config == "default" &
               review_rows()$species == "BT" &
               review_rows()$blue_line_key == 20L)
  set <- function(col, v) {
    function(x) {
      x[[col]][i] <- v
      x
    }
  }
  causes <- ".lnk_review_config_causes"
  extra <- function(cf) {
    function(x) {
      y <- x[x$config == cf & x$species == "BT", ][1, ]
      y$downstream_route_measure <- 250
      rbind(x, y)
    }
  }
  expect_cause(rows(extra("tuned")), g,
               "BT: 1 segment\\(s\\) under the tuned config only", causes,
               "tuned_only")
  expect_cause(rows(extra("default")), g,
               "BT: 1 segment\\(s\\) under the default config only", causes,
               "default_only")
  expect_cause(rows(set("upstream_route_measure", 81)), g,
               "upstream_route_measure differs", causes, "upstream")
  expect_cause(rows(set("linear_feature_id", 3L)), g,
               "linear_feature_id differs", causes, "feature")
  expect_cause(rows(set("access", 2L)), g, "access differs", causes, "access")
  expect_cause(rows(set("accessible", FALSE)), g, "accessible differs", causes,
               "accessible")
  expect_cause(rows(set("length_metre", 80.002)), g,
               "length_metre differs between the configs", causes, "length")
  # under a millimetre is the sum's own noise
  expect_identical(stops_on(rows(set("length_metre", 80.0000001)), g), "")
  # another group: the part's list follows the rows, so both groups stay
  expect_cause(rows(set("watershed_group_code", "ADMS")), g,
               "watershed_group_code differs", causes, "wsg")
})

test_that("segments that repeat, lack a value or sit in two places are refused", {
  g <- local_review_grades()
  tuned <- function(f) {
    x <- review_rows()
    local_review_habitat(f(x), env = parent.frame())
  }
  seg <- ".lnk_review_segment_causes"
  expect_cause(tuned(function(x) rbind(x, x[1, ])), g,
               "BT tuned: 1 repeated segment key", seg, "repeated")
  for (col in c("access", "accessible", "spawning", "rearing",
                "length_metre")) {
    expect_cause(tuned(function(x) {
      x[[col]][x$blue_line_key == 10L] <- NA
      x
    }), g, "BT tuned: 2 row\\(s\\) with no access code", seg, "blank")
  }
  pos <- ".lnk_review_position_causes"
  # CO's copy of BT's segment, moved the same way under both configs
  expect_cause(tuned(function(x) {
    x$upstream_route_measure[x$species == "CO"] <- 81
    x
  }), g, "1 segment key\\(s\\) with more than one position", pos, "positions")
  expect_cause(tuned(function(x) {
    x$length_metre[x$species == "CO"] <- 80.5
    x
  }), g, "1 segment key\\(s\\) with more than one position", pos, "positions")
})

test_that("parts that are not what the habitat manifest says are refused", {
  g <- local_review_grades()
  h <- local_review_habitat(edit = function(m) {
    m$parts[[1]]$rows <- 99
    m
  })
  expect_match(stops_on(h, g), "the manifest says 99")
  h <- local_review_habitat(edit = function(m) {
    m$parts[[1]]$md5 <- strrep("0", 32)
    m
  })
  expect_match(stops_on(h, g), "does not match the manifest's size and md5")
  expect_match(stops_on(local_review_habitat(drop = "access"), g),
               "no access column")
  # a manifest that names a column the parts lack
  h <- local_review_habitat(edit = function(m) {
    m$datasets[[1]]$schema$cols <- Filter(function(x) x$name != "mad_m3s",
                                          m$datasets[[1]]$schema$cols)
    m
  })
  expect_match(stops_on(h, g), "does not hold the columns its manifest names")
  # the manifest lists a group for a part that holds none of its rows
  h <- local_review_habitat(edit = function(m) {
    m$parts <- lapply(m$parts, function(p) {
      if (grepl("species=CO", p$key)) p$wsgs <- "ADMS,BULK"
      p
    })
    m
  })
  k <- review_keys()
  k$groups[3:4] <- "ADMS;BULK"
  expect_match(stops_on(h, local_review_grades(keys = k)),
               "CO: its parts hold BULK, its key names ADMS, BULK")
})

test_that("grade rows that are not the segments' are refused, each cause named", {
  h <- local_review_habitat()
  gr <- function(col, i, v) {
    g <- review_grades()
    g[[col]][i] <- v
    local_review_grades(grades = g, env = parent.frame())
  }
  causes <- ".lnk_review_join_causes"
  expect_cause(h, gr("downstream_route_measure", 2L, 100.26),
               "1 grade row\\(s\\) with no segment", causes, "no_segment")
  expect_cause(h, local_review_grades(grades = review_grades()[-2, ]),
               "1 segment\\(s\\) with no grade row", causes, "no_grade_row")
  expect_cause(h, gr("upstream_route_measure", 1L, 101), "position is not",
               causes, "position")
  expect_cause(h, gr("linear_feature_id", 1L, 9L), "position is not", causes,
               "position")
  expect_cause(h, gr("watershed_group_code", 1L, NA), "position is not",
               causes, "position")
  expect_cause(h, gr("accessible", 1L, FALSE), "accessible is not", causes,
               "accessible")
  expect_cause(h, gr("length_metre", 1L, 100.26), "over 1 mm", causes, "length")
  expect_cause(h, gr("length_metre", 1L, NA), "over 1 mm", causes, "length")
  # the two repositories' sums differ far below a millimetre
  expect_identical(stops_on(h, gr("length_metre", 1L, 100.25 + 5e-12)), "")
})

# ---- the written file --------------------------------------------------------

test_that("a file that is not what was asked for is refused on reading back", {
  d <- withr::local_tempdir()
  review_build(local_review_habitat(), local_review_grades(), d)
  f <- file.path(d, "segments.parquet")
  ct <- .lnk_review_contract()
  back <- function(path = f, contract = ct, rows = 8, graded = 4) {
    duck <- DBI::dbConnect(duckdb::duckdb())
    withr::defer(DBI::dbDisconnect(duck, shutdown = TRUE))
    .lnk_review_read_back(duck, path, contract, rows, graded)
  }
  expect_equal(back()$rows, 8)
  expect_error(back(rows = 9), "holds 8 rows, not 9")
  expect_error(back(graded = 5), "4 rows carry a grade row, not 5")
  other <- ct
  other$cols <- rev(other$cols)
  expect_error(back(contract = other), "columns are not the contract's")
  other <- ct
  other$crs <- "EPSG:4326"
  expect_error(back(contract = other), "does not name a line in EPSG:4326")
  # the same rows written with no geo metadata, and one line missing
  duck <- DBI::dbConnect(duckdb::duckdb())
  withr::defer(DBI::dbDisconnect(duck, shutdown = TRUE))
  DBI::dbExecute(duck, "SET enable_geoparquet_conversion = false")
  g <- file.path(d, "plain.parquet")
  DBI::dbExecute(duck, sprintf(
    "COPY (SELECT * REPLACE (CASE WHEN blue_line_key = 10 THEN NULL ELSE geometry END
                             AS geometry) FROM read_parquet('%s'))
       TO '%s' (FORMAT parquet)", f, g))
  expect_error(back(g), "4 rows have no line; its geo metadata")
})

# ---- the lines, from a real atlas --------------------------------------------

test_that("each line is cut from its own feature, and a wrong one is refused (live)", {
  conn <- local_fwapg()
  # half of each of some features: a cut inside the feature, not the whole line
  seg <- DBI::dbGetQuery(conn, "
    SELECT row_number() OVER (ORDER BY linear_feature_id)::int AS i,
           blue_line_key, downstream_route_measure, linear_feature_id::int,
           (downstream_route_measure + upstream_route_measure) / 2
             AS upstream_route_measure,
           (upstream_route_measure - downstream_route_measure) / 2
             AS length_metre
      FROM whse_basemapping.fwa_stream_networks_sp
     WHERE watershed_group_code = 'MORR'
     ORDER BY linear_feature_id LIMIT 300")
  x <- .lnk_review_lines(conn, seg)
  expect_identical(x$i, seg$i)
  expect_true(is.list(x$wkb) && all(vapply(x$wkb, is.raw, logical(1))))
  # little-endian WKB of a 2D line
  expect_true(all(vapply(x$wkb, function(w) {
    identical(w[1:5], as.raw(c(1, 2, 0, 0, 0)))
  }, logical(1))))
  expect_true(all(x$xmin <= x$xmax & x$ymin <= x$ymax))
  skip_if_not_installed("sf")
  geo <- sf::st_as_sfc(structure(x$wkb, class = "WKB"), crs = 3005)
  expect_lt(max(abs(as.numeric(sf::st_length(geo)) - seg$length_metre)), 1e-3)
  bb <- sf::st_bbox(geo[[7]])
  expect_equal(unname(c(bb)), unlist(x[7, c("xmin", "ymin", "xmax", "ymax")],
                                     use.names = FALSE))

  bad <- function(f) .lnk_review_lines(conn, f(seg))
  expect_error(bad(function(s) {
    s$blue_line_key[3] <- 1L
    s
  }), "1 segment\\(s\\) whose atlas feature is on another stream")
  expect_error(bad(function(s) {
    s$length_metre[3:4] <- s$length_metre[3:4] + 0.002
    s
  }), "2 line\\(s\\) over 1 mm off")
  expect_error(bad(function(s) {
    s$linear_feature_id[3] <- -1L
    s
  }), "1 no_feature")
  # an atlas that holds a feature twice
  DBI::dbExecute(conn, sprintf("
    CREATE TEMP TABLE zz_review_atlas AS
    SELECT * FROM whse_basemapping.fwa_stream_networks_sp
     WHERE linear_feature_id IN (%s)", paste(seg$linear_feature_id,
                                             collapse = ",")))
  DBI::dbExecute(conn, "
    INSERT INTO zz_review_atlas SELECT * FROM zz_review_atlas LIMIT 1")
  expect_error(.lnk_review_lines(conn, seg, "zz_review_atlas"),
               "301 lines for 300 segments")
  # another CRS: the lengths would be in other units, so it is named too
  DBI::dbExecute(conn, "
    CREATE TEMP TABLE zz_review_srid AS
    SELECT linear_feature_id, blue_line_key, ST_SetSRID(geom, 3153) AS geom
      FROM whse_basemapping.fwa_stream_networks_sp
     WHERE watershed_group_code = 'MORR'")
  expect_error(.lnk_review_lines(conn, seg, "zz_review_srid"),
               "not in EPSG:3005")
  # nothing is left behind
  expect_identical(DBI::dbGetQuery(conn, "
    SELECT count(*)::int AS n FROM pg_class
     WHERE relname = 'zz_lnk_review_seg'
       AND relnamespace = pg_my_temp_schema()")$n, 0L)
})

# ---- publishing --------------------------------------------------------------

review_target <- "s3://b/habitat/review_segment"

publish_set <- function(dir, ..., status = 403L) {
  testthat::local_mocked_bindings(
    .lnk_review_unsigned_status = function(bucket, key) status,
    .package = "link")
  said <- character(0)
  v <- .lnk_review_publish(dir, review_target,
                           say = function(...) said <<- c(said, paste0(...)))
  list(version = v, said = said)
}

test_that("the receipt goes up last, and all three are read back", {
  s <- stub_aws()
  d <- withr::local_tempdir()
  review_build(local_review_habitat(), local_review_grades(), d)
  r <- publish_set(d)
  l <- stub_log(s)
  put <- l[l$op == "put-object", ]
  expect_identical(nrow(put), 3L)
  last <- which(put$key == "habitat/review_segment/receipt.json")
  # after both others had finished, not only after they began
  expect_gt(put$start[last], max(put$end[-last]))
  expect_identical(sum(l$op == "s3 cp"), 3L)
  expect_setequal(names(r$version),
                  c("segments.parquet", "keys.parquet", "receipt.json"))
  expect_true(all(nzchar(r$version)))
  for (f in names(r$version)) {
    expect_identical(
      unname(tools::md5sum(file.path(s, "store/habitat/review_segment", f))),
      unname(tools::md5sum(file.path(d, f))))
  }
})

test_that("a failed upload leaves the receipt unsent", {
  s <- stub_aws()
  d <- withr::local_tempdir()
  review_build(local_review_habitat(), local_review_grades(), d)
  withr::local_envvar(STUB_FAIL_KEY = "keys.parquet")
  expect_error(publish_set(d), "1 of 2 aws call\\(s\\) failed")
  l <- stub_log(s)
  expect_false("habitat/review_segment/receipt.json" %in% l$key)
})

test_that("a set that should not go up is refused before any put", {
  s <- stub_aws()
  h <- local_review_habitat()
  g <- local_review_grades()
  d <- withr::local_tempdir()
  no_put <- function() {
    l <- stub_log(s)
    expect_false("put-object" %in% l$op)
  }
  review_build(h, g, d, state = list(sha = strrep("b", 40), dirty = TRUE))
  expect_error(publish_set(d), "uncommitted changes")
  no_put()
  review_build(h, g, d)
  withr::with_envvar(c(STUB_VERSIONING = "Suspended"),
                     expect_error(publish_set(d), "does not keep versions"))
  no_put()
  cat("x", file = file.path(d, "keys.parquet"), append = TRUE)
  expect_error(publish_set(d), "no longer matches its receipt: keys.parquet")
  unlink(file.path(d, "keys.parquet"))
  expect_error(publish_set(d), "no longer matches its receipt: keys.parquet")
  no_put()
  # another output's directory
  expect_error(publish_set(dirname(g)), "does not hold a review set's receipt")
  expect_error(.lnk_review_publish(d, "s3://b/habitat/"), "no / at its end")
  no_put()
})

test_that("a set that is readable by anyone, or not as sent, is an error", {
  s <- stub_aws()
  d <- withr::local_tempdir()
  review_build(local_review_habitat(), local_review_grades(), d)
  expect_error(publish_set(d, status = 200L), "not refused with a 403")
  # any answer but a refusal says nothing about who can read it
  expect_error(publish_set(d, status = 404L), "not refused with a 403")
  orig <- .lnk_fetch_file
  testthat::local_mocked_bindings(
    .lnk_fetch_file = function(src, dest, ...) {
      orig(src, dest, ...)
      if (grepl("segments", src)) cat("x", file = dest, append = TRUE)
    }, .package = "link")
  expect_error(publish_set(d), "segments.parquet read back .* is not the file sent")
})

test_that("the driver refuses an option its mode does not take", {
  p <- normalizePath(testthat::test_path("..", "..", "data-raw",
                                         "habitat_review_publish.R"),
                     mustWork = FALSE)
  skip_if_not(file.exists(p), "data-raw/habitat_review_publish.R absent")
  run <- function(args, publish = "") {
    withr::with_envvar(c(LNK_PUBLISH = publish), withr::with_dir(
      dirname(dirname(p)), suppressWarnings(system2(
        file.path(R.home("bin"), "Rscript"), c(shQuote(p), args),
        stdout = TRUE, stderr = TRUE))))
  }
  out <- run("--grade=x")
  expect_identical(attr(out, "status"), 1L)
  expect_match(paste(out, collapse = " "), "BUILD does not take --grade=x")
  out <- run(c("--dir=x", "--grades=y"), publish = "1")
  expect_identical(attr(out, "status"), 1L)
  expect_match(paste(out, collapse = " "), "PUBLISH does not take --grades=y")
})
