# lnk_catalog() (#308)

test_that("a local manifest reads one row per part, hive fields from the key", {
  skip_if_not_installed("duckdb")
  root <- local_export_tree()
  cat <- lnk_catalog(file.path(root, "manifest.json"))
  expect_identical(nrow(cat), 1L)
  expect_identical(cat$config, "cfgx")
  expect_identical(cat$species, "BT")
  expect_identical(cat$code, "100")
  expect_identical(cat$href, file.path(root, cat$key))
  expect_identical(attr(cat, "id"), "habitat/fwa/v1")
  expect_identical(attr(cat, "configs")[[1]]$config, "cfgx")
})

test_that("a catalog lists the roll-up table, and none where the manifest has none (#631)", {
  skip_if_not_installed("duckdb")
  local_rollup_lines()
  root <- local_rollup_tree()
  mp <- file.path(root, "manifest.json")
  expect_identical(attr(lnk_catalog(mp), "rollup"), list())
  e <- lnk_scenario_rollup(DBI::ANSI(), lnk_catalog(mp), root)
  .lnk_manifest_rollup_set(root, e)
  got <- attr(lnk_catalog(mp), "rollup")
  expect_length(got, 1L)
  expect_identical(got[[1]]$key, "rollup/v1/habitat_km.csv")
  expect_identical(got[[1]]$md5, e$md5)
  expect_length(got[[1]]$sources, 2L)
  expect_identical(got[[1]]$barrier_rules[[1]]$scenario, "status")
  # a manifest written before the table existed
  rollup_manifest_edit(root, function(m) {
    m$rollup <- NULL
    m
  })
  expect_identical(attr(lnk_catalog(mp), "rollup"), list())
})

test_that("a manifest with a bad md5, key or version is refused", {
  skip_if_not_installed("duckdb")
  root <- local_export_tree()
  mp <- file.path(root, "manifest.json")
  m <- jsonlite::fromJSON(mp, simplifyVector = FALSE)
  edit <- function(f) {
    x <- f(m)
    jsonlite::write_json(x, mp, auto_unbox = TRUE, null = "null")
  }
  edit(function(x) {
    x$parts[[1]]$md5 <- "nope"
    x
  })
  expect_error(lnk_catalog(mp), "no valid md5")
  edit(function(x) {
    x$parts[[1]]$key <- "segment/part-100.parquet"
    x
  })
  expect_error(lnk_catalog(mp), "not a habitat part key")
  edit(function(x) {
    x$parts[[1]]$key <- "segment/config=cfgx/species=bt/part-100.parquet"
    x
  })
  expect_error(lnk_catalog(mp), "not a habitat part key")
  edit(function(x) {
    x$manifest_version <- 2L
    x
  })
  expect_error(lnk_catalog(mp), "unsupported manifest_version")
  expect_error(lnk_catalog(file.path(root, "absent.json")), "no such file")
})

test_that("an s3:// manifest is read through aws, and parts resolve under it", {
  skip_if_not_installed("duckdb")
  root <- local_export_tree()
  calls <- list()
  local_mocked_bindings(.lnk_aws = function(args) {
    calls[[length(calls) + 1L]] <<- args
    file.copy(file.path(root, "manifest.json"),
              gsub("^'|'$", "", args[4]), overwrite = TRUE)
    character(0)
  })
  cat <- lnk_catalog("s3://fresh-bc/habitat/fwa/v1/manifest.json")
  expect_identical(calls[[1]][1:3],
                   c("s3", "cp", "'s3://fresh-bc/habitat/fwa/v1/manifest.json'"))
  expect_identical(cat$href, paste0("s3://fresh-bc/habitat/fwa/v1/", cat$key))
})

test_that("a failed aws copy stops with its exit status", {
  local_mocked_bindings(.lnk_aws = function(args) {
    structure("An error occurred (403) when calling the HeadObject operation",
              status = 1L)
  })
  expect_error(lnk_catalog("s3://fresh-bc/habitat/fwa/v1/manifest.json"),
               "exit 1.*403")
})

test_that("a bare manifest filename resolves parts beside it", {
  skip_if_not_installed("duckdb")
  root <- local_export_tree()
  withr::local_dir(root)
  cat <- lnk_catalog("manifest.json")
  expect_true(file.exists(cat$href))
})

# A pinned part read over https (#334): the version is named in the URL, and
# a refused versioned read falls back to the current object, which must match
# the manifest's md5. Runs with no database, so CI exercises it.
local_https_part <- function(env = parent.frame()) {
  dir <- withr::local_tempdir(.local_envir = env)
  src <- file.path(dir, "fixture.parquet")
  writeBin(as.raw(0:255), src)
  key <- "segment/config=cfgx/species=BT/part-100.parquet"
  part <- data.frame(
    key = key,
    href = paste0("https://fresh-bc.s3.amazonaws.com/habitat/fwa/v1/", key),
    bytes = file.size(src), md5 = unname(tools::md5sum(src)),
    version_id = "a+b/c=", stringsAsFactors = FALSE
  )
  list(src = src, part = part)
}

mock_https_get <- function(serve, env = parent.frame()) {
  urls <- character(0)
  local_mocked_bindings(
    GET = function(url, path) {
      urls <<- c(urls, url)
      if (grepl("?versionId=", url, fixed = TRUE)) return(fake_response(404L))
      file.copy(serve, path, overwrite = TRUE)
      fake_response(200L)
    },
    write_disk = function(path, overwrite) path,
    status_code = function(r) r$status_code,
    .package = "httr", .env = env
  )
  function() urls
}

test_that("a pinned https part names its version, then falls back to the current object", {
  fx <- local_https_part()
  urls <- mock_https_get(fx$src)
  cache <- withr::local_tempdir()
  expect_message(got <- link:::.lnk_part_fetch(fx$part, cache), "not readable")
  href <- fx$part$href
  expect_identical(urls(), c(paste0(href, "?versionId=a%2Bb%2Fc%3D"), href))
  expect_identical(unname(tools::md5sum(got)), fx$part$md5)
  expect_identical(got, file.path(cache, fx$part$key))
})

test_that("a fallback whose bytes differ from the manifest's is refused", {
  fx <- local_https_part()
  other <- withr::local_tempfile(fileext = ".parquet")
  writeBin(as.raw(255:0), other)
  urls <- mock_https_get(other)
  cache <- withr::local_tempdir()
  expect_error(
    suppressMessages(link:::.lnk_part_fetch(fx$part, cache)),
    "does not match"
  )
  expect_length(urls(), 2L)
  expect_false(file.exists(file.path(cache, fx$part$key)))
})

# A manifest names each file by a key, which becomes a path under the cache.
test_that("a manifest key is a relative path that stays under its folder", {
  ok <- c("segment/config=cfg-x.1/species=BT/part-100.parquet",
          "tiles/diff/v1/cfgy~cfgx.pmtiles", "manifest.json", "a/..b/c..d",
          "rollup/v1/habitat_km.csv")
  for (k in ok) expect_identical(.lnk_key_check(k), k)
  bad <- c("../outside.txt", "a/../../b", "a/..", "..", "/etc/x", "a//b", "a/",
           "", "a\\b", "..\\b", NA_character_)
  for (k in bad) {
    expect_error(.lnk_key_check(k), "not a usable manifest key", info = k)
  }
  expect_error(.lnk_key_check(NULL), "not a usable manifest key")
  expect_error(.lnk_key_check(c("a", "b")), "not a usable manifest key")
})

test_that("a key that climbs out of the cache is refused before anything is written", {
  fx <- local_https_part()
  urls <- mock_https_get(fx$src)
  top <- withr::local_tempdir()
  cache <- file.path(top, "cache")
  dir.create(cache)
  outside <- file.path(top, "outside.txt")
  writeLines("mine", outside)
  for (k in c("../outside.txt", "a/../../outside.txt", outside, "a\\b", "a//b")) {
    part <- fx$part
    part$key <- k
    expect_error(suppressMessages(.lnk_part_fetch(part, cache)),
                 "not a usable manifest key", info = k)
  }
  expect_length(urls(), 0L)
  expect_identical(readLines(outside), "mine")
  expect_identical(list.files(top, recursive = TRUE), "outside.txt")
  # the change tiles' key holds a ~, and is fetched to its place in the cache
  part <- fx$part
  part$key <- "tiles/diff/v1/cfgy~cfgx.pmtiles"
  part$version_id <- NULL
  expect_identical(.lnk_part_fetch(part, cache), file.path(cache, part$key))
  expect_true(file.exists(file.path(cache, part$key)))
})
