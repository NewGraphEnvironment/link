test_that("lnk_bucket_get builds the URL from prefix + name and returns raw bytes", {
  fake_resp <- structure(
    list(status_code = 200L, content = charToRaw("hello,world\n1,2\n"),
         url = "https://example.com/bucket/csvs/example.csv",
         headers = list(`content-type` = "text/csv")),
    class = "response"
  )
  m <- mockery::mock(fake_resp)
  with_mocked_bindings(GET = m, .package = "httr", {
    bytes <- lnk_bucket_get("csvs/example.csv",
                            prefix = "https://example.com/bucket")
    expect_type(bytes, "raw")
    expect_equal(rawToChar(bytes), "hello,world\n1,2\n")
  })

  call_args <- mockery::mock_args(m)[[1]]
  expect_equal(call_args[[1]], "https://example.com/bucket/csvs/example.csv")
})

test_that("lnk_bucket_get strips trailing slash on prefix and leading slash on name", {
  fake_resp <- structure(
    list(status_code = 200L, content = charToRaw("ok"),
         url = "https://example.com/bucket/log.json",
         headers = list(`content-type` = "application/json")),
    class = "response"
  )
  m <- mockery::mock(fake_resp)
  with_mocked_bindings(GET = m, .package = "httr", {
    lnk_bucket_get("/log.json", prefix = "https://example.com/bucket/")
  })
  expect_equal(mockery::mock_args(m)[[1]][[1]],
               "https://example.com/bucket/log.json")
})

test_that("lnk_bucket_get fails loud on non-2xx response", {
  fake_resp <- structure(
    list(status_code = 404L, content = charToRaw("not found"),
         url = "https://example.com/bucket/missing.csv",
         headers = list(`content-type` = "text/plain")),
    class = "response"
  )
  m <- mockery::mock(fake_resp)
  with_mocked_bindings(GET = m, .package = "httr", {
    expect_error(
      lnk_bucket_get("missing.csv", prefix = "https://example.com/bucket"),
      "HTTP 404"
    )
  })
})

test_that("lnk_bucket_get with `to` writes to disk and returns the path", {
  out <- withr::local_tempfile(fileext = ".csv")
  fake_resp <- structure(list(status_code = 200L), class = "response")
  m <- mockery::mock({
    writeLines("a,b\n1,2", out)
    fake_resp
  })
  with_mocked_bindings(GET = m, .package = "httr", {
    res <- lnk_bucket_get("csvs/x.csv",
                          prefix = "https://example.com/bucket",
                          to = out)
    expect_equal(res, out)
    expect_true(file.exists(out))
  })
})

test_that("lnk_bucket_log fetches log.json, parses, validates required keys", {
  payload <- jsonlite::toJSON(list(
    model_version = "v0.7.14-125-g6e9cf1c",
    date_completed = "2026-05-06T04:15:41Z",
    head_sha = "6e9cf1c928ac01aae7e3aa5789ac9c29957e847b"
  ), auto_unbox = TRUE)
  fake_resp <- structure(
    list(status_code = 200L,
         content = charToRaw(as.character(payload)),
         url = "https://example.com/bucket/log.json",
         headers = list(`content-type` = "application/json")),
    class = "response"
  )
  m <- mockery::mock(fake_resp)
  with_mocked_bindings(GET = m, .package = "httr", {
    log <- lnk_bucket_log(prefix = "https://example.com/bucket")
  })
  expect_equal(log$model_version, "v0.7.14-125-g6e9cf1c")
  expect_equal(log$head_sha, "6e9cf1c928ac01aae7e3aa5789ac9c29957e847b")
  expect_equal(mockery::mock_args(m)[[1]][[1]],
               "https://example.com/bucket/log.json")
})

test_that("lnk_bucket_log fails loud when log.json is missing required keys", {
  payload <- jsonlite::toJSON(list(model_version = "vX.Y.Z"),
                              auto_unbox = TRUE)
  fake_resp <- structure(
    list(status_code = 200L,
         content = charToRaw(as.character(payload)),
         url = "https://example.com/bucket/log.json",
         headers = list(`content-type` = "application/json")),
    class = "response"
  )
  m <- mockery::mock(fake_resp)
  with_mocked_bindings(GET = m, .package = "httr", {
    expect_error(
      lnk_bucket_log(prefix = "https://example.com/bucket"),
      "missing required keys"
    )
  })
})

test_that("lnk_bucket_log takes only a commit id as head_sha", {
  log_with <- function(sha_json) {
    payload <- sprintf(
      '{"model_version": "vX.Y.Z", "date_completed": "2026-05-06", "head_sha": %s}',
      sha_json)
    m <- mockery::mock(structure(
      list(status_code = 200L, content = charToRaw(payload),
           url = "https://example.com/bucket/log.json",
           headers = list(`content-type` = "application/json")),
      class = "response"))
    with_mocked_bindings(GET = m, .package = "httr", {
      lnk_bucket_log(prefix = "https://example.com/bucket")
    })
  }
  full <- "6e9cf1c928ac01aae7e3aa5789ac9c29957e847b"
  expect_identical(log_with(sprintf('"%s"', full))$head_sha, full)
  expect_identical(log_with('"6e9cf1c"')$head_sha, "6e9cf1c")
  bad <- c(newline = '"6e9cf1c\\n"', second_line = '"6e9cf1c\\n  x: y"',
           not_hex = '"6e9cf1g"', upper = '"6E9CF1C"', number = "1234567",
           null = "null", two = '["6e9cf1c", "6e9cf1c"]', empty = '""',
           short = '"6e9cf1"', long = sprintf('"%s0"', full))
  for (k in names(bad)) {
    expect_error(log_with(bad[[k]]), "is not a commit id", info = k)
  }
})

# The published files' address stands in five places (link#720): the two bucket
# defaults, the flow manifest a run logs, and the two scripts of the weekly sync.
test_that("the bucket reads and the flow manifest default to the published address", {
  payload <- '{"model_version": "vX.Y.Z", "date_completed": "2026-05-06", "head_sha": "6e9cf1c"}'
  fake_resp <- structure(
    list(status_code = 200L, content = charToRaw(payload),
         url = "https://example.com/log.json",
         headers = list(`content-type` = "application/json")),
    class = "response"
  )
  m <- mockery::mock(fake_resp, cycle = TRUE)
  with_mocked_bindings(GET = m, .package = "httr", {
    lnk_bucket_get("csvs/example.csv")
    lnk_bucket_log()
  })
  called <- vapply(mockery::mock_args(m), function(a) a[[1]], "")
  expect_identical(called, c("https://fresh-bc.data.a11s.one/bcfishpass/csvs/example.csv",
                             "https://fresh-bc.data.a11s.one/bcfishpass/log.json"))
  expect_identical(.lnk_discharge_wet_manifest(),
                   "https://fresh-bc.data.a11s.one/discharge/fwa/v1/manifest.json")
})

test_that("the weekly sync's two scripts read the prefix the package reads", {
  r_script <- testthat::test_path("..", "..", "data-raw", "sync_bcfishpass_csvs.R")
  py_script <- testthat::test_path("..", "..", "data-raw", "sync_bcfishpass_csvs_verify.py")
  testthat::skip_if_not(file.exists(r_script) && file.exists(py_script),
                        "data-raw/sync_bcfishpass_csvs* absent")

  assigned <- Filter(function(e) {
    is.call(e) && identical(e[[1L]], as.name("<-")) && identical(e[[2L]], as.name("S3_PREFIX"))
  }, as.list(parse(r_script, keep.source = FALSE)))
  expect_length(assigned, 1L)
  expect_identical(assigned[[1L]][[3L]], formals(lnk_bucket_get)$prefix)

  line <- grep("^PREFIX\\s*=", readLines(py_script), value = TRUE)
  expect_length(line, 1L)
  expect_identical(sub('^PREFIX\\s*=\\s*"([^"]*)"\\s*$', "\\1", line),
                   formals(lnk_bucket_get)$prefix)
})
