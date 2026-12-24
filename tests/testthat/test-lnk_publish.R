# What stops a built habitat export from being published (#334).

clean_manifest <- function() {
  list(configs = list(list(
    config = "default",
    exported_by = list(link_dirty = FALSE),
    thresholds_logged = list(`sha256:A` = TRUE),
    runs = list(
      list(run_id = "r1", watershed_group_code = "ADMS", run_uid = "U1",
           link_dirty = FALSE, fresh_dirty = FALSE, config_hash = "sha256:A",
           recompute_keys = list()),
      list(run_id = "r2", watershed_group_code = "BULK", run_uid = "U1",
           link_dirty = FALSE, fresh_dirty = FALSE, config_hash = "sha256:A",
           recompute_keys = list())))))
}

test_that("a tree of named, clean, thresholded builds has no refusal", {
  expect_identical(.lnk_publish_refusals(clean_manifest(), tempdir()),
                   character(0))
  expect_null(.lnk_publish_gate(character(0)))
})

test_that("each kind of build a consumer cannot name or rebuild is refused", {
  m <- clean_manifest()
  m$configs[[1]]$runs[[1]]$run_uid <- NULL
  m$configs[[1]]$runs[[2]]$link_dirty <- TRUE
  m$configs[[1]]$runs[[2]]$fresh_dirty <- TRUE
  m$configs[[1]]$exported_by$link_dirty <- TRUE
  r <- .lnk_publish_refusals(m, tempdir())
  expect_true("default ADMS run r1: no run_uid" %in% r)
  expect_true("default BULK run r2: link_dirty" %in% r)
  expect_true("default BULK run r2: fresh_dirty" %in% r)
  expect_true("default: exported from a dirty link tree" %in% r)

  m <- clean_manifest()
  m$configs[[1]]$thresholds_logged$`sha256:A` <- FALSE
  r <- .lnk_publish_refusals(m, tempdir())
  expect_length(r, 2L)
  expect_match(r[1], "no thresholds logged at sha256:A")
  # a tree state that was not recorded is not a clean one
  m <- clean_manifest()
  m$configs[[1]]$runs[[1]]$link_dirty <- NULL
  m$configs[[1]]$exported_by$link_dirty <- NA
  r <- .lnk_publish_refusals(m, tempdir())
  expect_true("default ADMS run r1: link_dirty" %in% r)
  expect_true("default: exported from a dirty link tree" %in% r)
  # a run whose hash the manifest does not know is refused, not passed
  m <- clean_manifest()
  m$configs[[1]]$runs[[1]]$config_hash <- "sha256:Z"
  expect_match(.lnk_publish_refusals(m, tempdir()), "sha256:Z")
})

test_that("a recompute without a run_uid or from a dirty tree is refused", {
  skip_if_not_installed("duckdb")
  root <- withr::local_tempdir()
  write_rc <- function(id, uid, dirty) {
    k <- paste0("provenance/recompute_id=", id)
    link:::.lnk_parquet_write(
      data.frame(recompute_id = id, run_uid = uid, link_dirty = dirty,
                 stringsAsFactors = FALSE),
      file.path(root, k, "log_recompute.parquet"))
    k
  }
  m <- clean_manifest()
  m$configs[[1]]$runs[[1]]$recompute_keys <- list(
    write_rc("rc1", "U1", FALSE), write_rc("rc2", NA_character_, TRUE))
  r <- .lnk_publish_refusals(m, root)
  expect_identical(r, c("default ADMS recompute rc2: no run_uid",
                        "default ADMS recompute rc2: link_dirty"))
  m$configs[[1]]$runs[[1]]$recompute_keys <- list("provenance/recompute_id=gone")
  expect_error(.lnk_publish_refusals(m, root), "missing")
})

test_that("refusals stop the publish unless a reason is given, which is kept", {
  expect_error(.lnk_publish_gate(c("a: no run_uid", "b: link_dirty")),
               "PUBLISH refused.*2 build")
  expect_error(.lnk_publish_gate("a: no run_uid", "   "), "PUBLISH refused")
  g <- .lnk_publish_gate("a: no run_uid", " test tree for the webmap ")
  expect_identical(g$reason, "test tree for the webmap")
  expect_identical(as.character(g$refusals), "a: no run_uid")
})

# ---- The pool and the listings (link#488) ------------------------------------

# A stub `aws` (Python, so it can time calls to the millisecond on macOS) that
# keeps a local directory as the bucket; see fixtures/publish_488/aws.
stub_aws <- function(env = parent.frame(), sleep = "0") {
  skip_if(!nzchar(Sys.which("python3")), "python3 not on PATH")
  d <- withr::local_tempdir(.local_envir = env)
  bin <- file.path(d, "bin")
  dir.create(bin)
  file.copy(testthat::test_path("fixtures", "publish_488", "aws"), bin)
  Sys.chmod(file.path(bin, "aws"), "755")
  dir.create(file.path(d, "store"))
  withr::local_envvar(PATH = paste(bin, Sys.getenv("PATH"), sep = ":"),
                      STUB_DIR = d, STUB_SLEEP = sleep, .local_envir = env)
  d
}

stub_log <- function(d) {
  f <- file.path(d, "log.jsonl")
  if (!file.exists(f)) return(data.frame())
  do.call(rbind, lapply(readLines(f), function(l) {
    x <- jsonlite::fromJSON(l)
    data.frame(op = x$op, key = x$key %||% NA_character_, start = x$start,
               end = x$end, rc = x$rc, inflight = x$inflight %||% NA_integer_,
               type = x$type %||% NA_character_, stringsAsFactors = FALSE)
  }))
}

test_that("LNK_PUBLISH_JOBS is a whole number from 1 to 64, 8 when unset", {
  expect_identical(.lnk_publish_jobs(""), 8L)
  expect_identical(.lnk_publish_jobs("3"), 3L)
  for (x in c("0", "65", "2.5", "-1", "eight", " 4")) {
    expect_error(.lnk_publish_jobs(x), "LNK_PUBLISH_JOBS", info = x)
  }
})

# R CMD check allows two worker processes (_R_CHECK_LIMIT_CORES_), so the pool
# is tested at 2.
test_that("the pool runs calls at most `jobs` at once and checks every result", {
  d <- stub_aws(sleep = "0.4")
  f <- file.path(d, "x.txt")
  writeLines("x", f)
  md5 <- unname(tools::md5sum(f))
  calls <- lapply(sprintf("k/%02d", 1:8), function(k) {
    .lnk_publish_put_call("b", k, f, "text/plain", md5)
  })
  res <- .lnk_publish_run(calls, jobs = 2L)
  expect_length(res, 8L)
  lg <- stub_log(d)
  expect_identical(sort(lg$key), sprintf("k/%02d", 1:8))
  expect_identical(max(lg$inflight), 2L)
  # results come back in the order of the calls, each with its reply's version
  v <- vapply(res, .lnk_publish_put_version, character(1))
  versions <- jsonlite::fromJSON(file.path(d, "versions.json"))
  expect_identical(v, unname(unlist(versions[sprintf("k/%02d", 1:8)])))
})

test_that("one failed call stops the pool, naming it, after every call has returned", {
  d <- stub_aws(sleep = "0.2")
  withr::local_envvar(STUB_FAIL_KEY = "k/03")
  f <- file.path(d, "x.txt")
  writeLines("x", f)
  calls <- lapply(sprintf("k/%02d", 1:5), function(k) {
    .lnk_publish_put_call("b", k, f, "text/plain", unname(tools::md5sum(f)))
  })
  expect_error(.lnk_publish_run(calls, jobs = 2L), "1 of 5 aws call\\(s\\) failed:\n  put k/03")
  expect_identical(nrow(stub_log(d)), 5L)
})

test_that("a put reply with no VersionId is refused", {
  expect_error(.lnk_publish_put_version(list(label = "put a/b", out = "None\t\"x\"")),
               "a/b has no VersionId")
  expect_error(.lnk_publish_put_version(list(label = "put a/b", out = character(0))),
               "no VersionId")
  expect_identical(.lnk_publish_put_version(list(label = "put a/b", out = c("", "v1\t\"x\""))),
                   "v1")
  # a stray stderr line after the reply is not a version
  expect_identical(.lnk_publish_put_version(list(label = "put a/b",
                                                 out = c("v1\t\"x\"", "a warning"))), "v1")
  expect_error(.lnk_publish_put_version(list(label = "put a/b", out = "a warning")),
               "no VersionId")
})

test_that("a listing reads every row, and an empty one is empty", {
  d <- stub_aws()
  expect_length(.lnk_publish_list("b", "p/", "etag"), 0L)
  dir.create(file.path(d, "store", "p", "q"), recursive = TRUE)
  writeLines("a", file.path(d, "store", "p", "q", "one"))
  writeLines("b", file.path(d, "store", "p", "two"))
  e <- .lnk_publish_list("b", "p/", "etag")
  expect_identical(names(e), c("p/q/one", "p/two"))
  expect_identical(unname(e), unname(tools::md5sum(file.path(d, "store", c("p/q/one", "p/two")))))
})

# A process listening on 127.0.0.1 alone (as Ollama does on 11434), on a port
# the OS picks; its port is returned and it is killed when `env` ends.
local_loopback_listener <- function(env = parent.frame()) {
  skip_if(!nzchar(Sys.which("python3")), "python3 not on PATH")
  d <- withr::local_tempdir(.local_envir = env)
  py <- file.path(d, "listen.py")
  writeLines(c(
    "import socket, sys, time",
    "s = socket.socket()",
    "s.bind(('127.0.0.1', 0))",
    "s.listen(8)",
    "open(sys.argv[1] + '.tmp', 'w').write(str(s.getsockname()[1]))",
    "import os; os.replace(sys.argv[1] + '.tmp', sys.argv[1])",
    "time.sleep(120)"), py)
  pf <- file.path(d, "port")
  pid_f <- file.path(d, "pid")
  system2("sh", c("-c", shQuote(sprintf("python3 %s %s & echo $! > %s",
                                        shQuote(py), shQuote(pf), shQuote(pid_f)))),
          wait = TRUE)
  withr::defer(tools::pskill(as.integer(readLines(pid_f))), envir = env)
  for (i in 1:100) if (!file.exists(pf)) Sys.sleep(0.05)
  expect_true(file.exists(pf))
  as.integer(readLines(pf, warn = FALSE))
}

# A port this session can bind, held until `env` ends, as another pool's
# master would hold it.
local_held_port <- function(env = parent.frame()) {
  for (p in 11000L + sample.int(1000L, 50L) - 1L) {
    s <- tryCatch(serverSocket(p), error = function(e) NULL)
    if (!is.null(s)) {
      withr::defer(close(s), envir = env)
      return(p)
    }
  }
  skip("no port to hold")
}

test_that("the pool's port is one no other listener holds (link#575)", {
  lo <- local_loopback_listener()
  held <- local_held_port()
  # a port that binds and refuses a localhost connection now, checked here
  # rather than assumed (another listener may sit in the range)
  open_now <- function(p) {
    s <- tryCatch(serverSocket(p), error = function(e) NULL)
    if (is.null(s)) return(FALSE)
    close(s)
    con <- tryCatch(suppressWarnings(socketConnection(
      "localhost", p, open = "r+b", timeout = 2)), error = function(e) NULL)
    if (is.null(con)) return(TRUE)
    close(con)
    FALSE
  }
  cand <- setdiff(11000L + sample.int(1000L, 50L) - 1L, c(lo, held))
  free <- Filter(open_now, cand)[1]
  if (is.na(free)) skip("no free port in the range to test with")
  expect_identical(.lnk_free_port(c(lo, held, free)), free)
  expect_error(.lnk_free_port(c(lo, held)), "no free port for the aws pool among 2 tried")
})

test_that("the pool starts where parallel's own port is taken by a loopback listener (link#575)", {
  d <- stub_aws()
  lo <- local_loopback_listener()
  # parallel's default port is the one taken; a pool on it would stall
  # setup_timeout and then fail with "workers failed to connect" on macOS,
  # and fail its bind at once on Linux
  opts <- utils::getFromNamespace("defaultClusterOptions", "parallel")
  old <- mget(c("port", "setup_timeout"), envir = opts)
  withr::defer(list2env(old, envir = opts))
  list2env(list(port = lo, setup_timeout = 10), envir = opts)
  f <- file.path(d, "x.txt")
  writeLines("x", f)
  calls <- lapply(sprintf("k/%02d", 1:4), function(k) {
    .lnk_publish_put_call("b", k, f, "text/plain", unname(tools::md5sum(f)))
  })
  expect_length(.lnk_publish_run(calls, jobs = 2L), 4L)
  expect_identical(nrow(stub_log(d)), 4L)
})

# ---- PUBLISH end to end, on the stub (link#488) ------------------------------

publish_script <- function() {
  p <- normalizePath(testthat::test_path("..", "..", "data-raw", "habitat_publish.R"),
                     mustWork = FALSE)
  skip_if_not(file.exists(p), "data-raw/habitat_publish.R absent")
  p
}

# A tree of n_parts parts and n_gp per-group parts, all copies of one part
# file under other keys, with the manifest's entries to match.
publish_tree <- function(env = parent.frame(), n_parts = 6L, n_gp = 4L) {
  root <- local_export_tree(env = env)
  mp <- file.path(root, "manifest.json")
  m <- jsonlite::fromJSON(mp, simplifyVector = FALSE)
  p0 <- m$parts[[1]]
  copy_to <- function(key) {
    dir.create(dirname(file.path(root, key)), recursive = TRUE, showWarnings = FALSE)
    file.copy(file.path(root, p0$key), file.path(root, key))
  }
  sp <- c("CH", "CO", "SK", "ST", "RB", "WCT", "GR", "KO")
  for (i in seq_len(n_parts - 1L)) {
    p <- p0
    p$species <- sp[i]
    p$key <- sprintf("segment/config=cfgx/species=%s/part-100.parquet", sp[i])
    copy_to(p$key)
    m$parts[[length(m$parts) + 1L]] <- p
  }
  m$group_parts <- lapply(seq_len(n_gp), function(i) {
    k <- sprintf("barriers/config=cfgx/watershed_group_code=G%d/part.parquet", i)
    copy_to(k)
    list(key = k, config = "cfgx", watershed_group_code = sprintf("G%d", i),
         bytes = p0$bytes, md5 = p0$md5)
  })
  jsonlite::write_json(m, mp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                       null = "null", na = "null")
  root
}

run_publish <- function(root, jobs = "2") {
  script <- publish_script()
  out <- withr::with_envvar(
    c(LNK_PUBLISH = "1", LNK_PUBLISH_ALLOW = "a test tree", LNK_PUBLISH_JOBS = jobs),
    withr::with_dir(dirname(dirname(script)), suppressWarnings(system2(
      file.path(R.home("bin"), "Rscript"),
      c(script, paste0("--root=", root), "--target=s3://stub-bkt/habitat/fwa/v1"),
      stdout = TRUE, stderr = TRUE))))
  list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
}

test_that("PUBLISH puts every part on the pool and the manifest only after them all", {
  publish_script()
  d <- stub_aws(sleep = "0.3")
  root <- publish_tree()
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  lg <- stub_log(d)
  puts <- lg[lg$op == "put-object", ]
  man <- puts[puts$key == "habitat/fwa/v1/manifest.json", ]
  rest <- puts[puts$key != "habitat/fwa/v1/manifest.json", ]
  expect_identical(nrow(man), 1L)
  expect_identical(nrow(rest), 10L)
  expect_gt(man$start, max(rest$end))
  expect_identical(max(rest$inflight), 2L)
  # no head-object per key: one for the live manifest, none for parts
  expect_identical(sum(lg$op == "head-object"), 1L)
  # the manifest names each part's version as the stub answered its put
  versions <- jsonlite::fromJSON(file.path(d, "versions.json"))
  pub <- jsonlite::fromJSON(file.path(d, "store", "habitat/fwa/v1/manifest.json"),
                            simplifyVector = FALSE)
  for (p in c(pub$parts, pub$group_parts)) {
    expect_identical(p$version_id, versions[[paste0("habitat/fwa/v1/", p$key)]], info = p$key)
  }
  expect_match(r$out, "put 0 new files, 6 parts, 4 of 4 per-group parts, 0 of 0 tiles \\(2 at once\\)")
  expect_match(r$out, "min in all")
})

test_that("a second PUBLISH skips unchanged per-group parts and names their versions from a listing", {
  publish_script()
  d <- stub_aws()
  root <- publish_tree()
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  v1 <- jsonlite::fromJSON(file.path(d, "versions.json"))
  unlink(file.path(d, "log.jsonl"))
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  lg <- stub_log(d)
  expect_false(any(grepl("^habitat/fwa/v1/barriers/", lg$key[lg$op == "put-object"])))
  expect_identical(sum(lg$op == "list-object-versions"), 1L)
  pub <- jsonlite::fromJSON(file.path(d, "store", "habitat/fwa/v1/manifest.json"),
                            simplifyVector = FALSE)
  for (p in pub$group_parts) {
    expect_identical(p$version_id, v1[[paste0("habitat/fwa/v1/", p$key)]], info = p$key)
  }
})

test_that("a failed part put stops PUBLISH before the manifest", {
  publish_script()
  d <- stub_aws()
  withr::local_envvar(STUB_FAIL_KEY = "species=SK")
  r <- run_publish(publish_tree())
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "put habitat/fwa/v1/segment/config=cfgx/species=SK/part-100.parquet")
  lg <- stub_log(d)
  expect_false("habitat/fwa/v1/manifest.json" %in% lg$key[lg$op == "put-object"])
  expect_false(file.exists(file.path(d, "store", "habitat/fwa/v1/manifest.json")))
})

test_that("a put answered with no VersionId stops PUBLISH before the manifest", {
  publish_script()
  d <- stub_aws()
  withr::local_envvar(STUB_NONE_KEY = "watershed_group_code=G2")
  r <- run_publish(publish_tree())
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "G2/part.parquet has no VersionId")
  expect_false(file.exists(file.path(d, "store", "habitat/fwa/v1/manifest.json")))
})

# ---- Tiles (link#335) --------------------------------------------------------

test_that("tiles from a dirty tree, or from other parts, are refused", {
  m <- clean_manifest()
  m$parts <- list(list(config = "default", key = "p1", md5 = "m1"))
  m$tiles <- list(list(config = "default", key = "tiles/v2/config=default.pmtiles",
                       sources = list(list(key = "p1", md5 = "m1")),
                       build = list(link_dirty = FALSE,
                                    contract_fingerprint = .lnk_tiles_fingerprint())))
  expect_identical(.lnk_publish_refusals(m, tempdir()), character(0))
  m$tiles[[1]]$build$link_dirty <- TRUE
  r <- .lnk_publish_refusals(m, tempdir())
  expect_length(r, 1L)
  expect_match(r, "^default: tiles built from a dirty link tree \\(build them again from a clean checkout: BUILD --configs naming 'default', with --tiles\\)$")
  m$tiles[[1]]$build$link_dirty <- NULL
  expect_match(.lnk_publish_refusals(m, tempdir()),
               "^default: tiles built from a dirty link tree")
  m$tiles[[1]]$build$link_dirty <- FALSE
  m$tiles[[1]]$sources[[1]]$md5 <- "m0"
  expect_match(.lnk_publish_refusals(m, tempdir()),
               "built from other parts than the manifest lists")
  m$tiles[[1]]$sources[[1]]$md5 <- "m1"
  m$tiles[[1]]$build$contract_fingerprint <- strrep("0", 32)
  expect_match(.lnk_publish_refusals(m, tempdir()),
               "under another tiles contract")
})

# publish_tree() plus a stand-in tiles file for cfgx, built from its parts
publish_tree_tiles <- function(env = parent.frame()) {
  root <- publish_tree(env = env)
  mp <- file.path(root, "manifest.json")
  m <- jsonlite::fromJSON(mp, simplifyVector = FALSE)
  key <- "tiles/v2/config=cfgx.pmtiles"
  dir.create(file.path(root, "tiles", "v2"), recursive = TRUE)
  writeLines("pmtiles stand-in", file.path(root, key))
  m$tiles <- list(list(
    config = "cfgx", key = key, bytes = file.size(file.path(root, key)),
    md5 = unname(tools::md5sum(file.path(root, key))),
    sources = lapply(m$parts, function(p) list(key = p$key, md5 = p$md5)),
    build = list(link_dirty = FALSE)))
  jsonlite::write_json(m, mp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                       null = "null", na = "null")
  root
}

test_that("PUBLISH puts tiles before the manifest and keeps them from the stale delete", {
  publish_script()
  d <- stub_aws(sleep = "0.2")
  root <- publish_tree_tiles()
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  lg <- stub_log(d)
  puts <- lg[lg$op == "put-object", ]
  tl <- puts[puts$key == "habitat/fwa/v1/tiles/v2/config=cfgx.pmtiles", ]
  man <- puts[puts$key == "habitat/fwa/v1/manifest.json", ]
  expect_identical(nrow(tl), 1L)
  expect_identical(tl$type, "application/vnd.pmtiles")
  expect_gt(man$start, tl$end)
  expect_match(r$out, "1 of 1 tiles")
  versions <- jsonlite::fromJSON(file.path(d, "versions.json"))
  pub <- jsonlite::fromJSON(file.path(d, "store", "habitat/fwa/v1/manifest.json"),
                            simplifyVector = FALSE)
  expect_identical(pub$tiles[[1]]$version_id,
                   versions[["habitat/fwa/v1/tiles/v2/config=cfgx.pmtiles"]])

  # a tiles key the manifest no longer names is stale; unchanged tiles are
  # not put again, and keep their version from a listing
  gone <- "habitat/fwa/v1/tiles/v2/config=gone.pmtiles"
  writeLines("old", file.path(d, "store", gone))
  v <- jsonlite::fromJSON(file.path(d, "versions.json"))
  v[[gone]] <- "v9"
  jsonlite::write_json(v, file.path(d, "versions.json"), auto_unbox = TRUE)
  unlink(file.path(d, "log.jsonl"))
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  lg <- stub_log(d)
  expect_false(any(grepl("^habitat/fwa/v1/tiles/", lg$key[lg$op == "put-object"])))
  expect_true(gone %in% lg$key[lg$op == "delete-object"])
  expect_false(file.exists(file.path(d, "store", gone)))
  expect_true(file.exists(file.path(d, "store",
                                    "habitat/fwa/v1/tiles/v2/config=cfgx.pmtiles")))
  pub <- jsonlite::fromJSON(file.path(d, "store", "habitat/fwa/v1/manifest.json"),
                            simplifyVector = FALSE)
  expect_identical(pub$tiles[[1]]$version_id,
                   versions[["habitat/fwa/v1/tiles/v2/config=cfgx.pmtiles"]])
})

test_that("PUBLISH refuses a root that would drop a config's live tiles", {
  publish_script()
  d <- stub_aws()
  root <- publish_tree_tiles()
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  mp <- file.path(root, "manifest.json")
  m <- jsonlite::fromJSON(mp, simplifyVector = FALSE)
  m$tiles <- list()
  jsonlite::write_json(m, mp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                       null = "null", na = "null")
  unlink(file.path(d, "log.jsonl"))
  r <- run_publish(root)
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "config 'cfgx' drops its tiles")
  expect_match(r$out, "build them: BUILD --configs naming 'cfgx', with --tiles")
  expect_no_match(r$out, "Seed the root")
  expect_false(any(stub_log(d)$op == "put-object"))
})

test_that("PUBLISH refuses to fill a published tiles key under another contract", {
  publish_script()
  d <- stub_aws()
  root <- publish_tree_tiles()
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  mp <- file.path(root, "manifest.json")
  m <- jsonlite::fromJSON(mp, simplifyVector = FALSE)
  m$tiles[[1]]$build$contract_fingerprint <- strrep("a", 32)
  jsonlite::write_json(m, mp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                       null = "null", na = "null")
  unlink(file.path(d, "log.jsonl"))
  r <- run_publish(root)
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "would be filled under another tiles contract")
  expect_false(any(stub_log(d)$op == "put-object"))
})

test_that("PUBLISH will not drop a later contract version's tiles, even past REPLACE", {
  publish_script()
  d <- stub_aws()
  root <- publish_tree_tiles()
  mp <- file.path(root, "manifest.json")
  m <- jsonlite::fromJSON(mp, simplifyVector = FALSE)
  later <- "tiles/v9/config=cfgx.pmtiles"
  dir.create(file.path(root, "tiles", "v9"))
  file.rename(file.path(root, m$tiles[[1]]$key), file.path(root, later))
  m$tiles[[1]]$key <- later
  jsonlite::write_json(m, mp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                       null = "null", na = "null")
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  m$tiles <- list()
  jsonlite::write_json(m, mp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                       null = "null", na = "null")
  unlink(file.path(d, "log.jsonl"))
  withr::local_envvar(LNK_PUBLISH_REPLACE = "1")
  r <- run_publish(root)
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "drop tiles a newer link published")
  expect_false(any(stub_log(d)$op %in% c("put-object", "delete-object")))
  expect_true(file.exists(file.path(d, "store", "habitat/fwa/v1", later)))
})

# ---- Change tiles (link#593) -------------------------------------------------

test_that("PUBLISH puts change tiles, names their version, and refuses to drop them", {
  publish_script()
  d <- stub_aws()
  root <- publish_tree()
  mp <- file.path(root, "manifest.json")
  m <- jsonlite::fromJSON(mp, simplifyVector = FALSE)
  key <- "tiles/diff/v1/cfgy~cfgx.pmtiles"
  dir.create(file.path(root, dirname(key)), recursive = TRUE)
  writeLines("pmtiles stand-in", file.path(root, key))
  m$tiles_diff <- list(list(
    from = "cfgx", to = "cfgy", key = key,
    bytes = file.size(file.path(root, key)),
    md5 = unname(tools::md5sum(file.path(root, key))),
    sources = lapply(m$parts, function(p) list(key = p$key, md5 = p$md5)),
    build = list(link_dirty = FALSE,
                 contract_fingerprint = .lnk_tiles_diff_fingerprint())))
  jsonlite::write_json(m, mp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                       null = "null", na = "null")
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  lg <- stub_log(d)
  puts <- lg[lg$op == "put-object", ]
  td <- puts[puts$key == paste0("habitat/fwa/v1/", key), ]
  expect_identical(nrow(td), 1L)
  expect_identical(td$type, "application/vnd.pmtiles")
  expect_gt(puts$start[puts$key == "habitat/fwa/v1/manifest.json"], td$end)
  versions <- jsonlite::fromJSON(file.path(d, "versions.json"))
  pub <- jsonlite::fromJSON(file.path(d, "store", "habitat/fwa/v1/manifest.json"),
                            simplifyVector = FALSE)
  expect_identical(pub$tiles_diff[[1]]$version_id,
                   versions[[paste0("habitat/fwa/v1/", key)]])
  # the summary lines name the change tiles beside the tiles
  expect_match(r$out, "tiles, 1 of 1 change tiles")
  expect_match(r$out, "versions recorded for .* tiles, 1 change tiles")
  expect_match(r$out, "published .* tiles, 1 change tiles;")
  expect_false(grepl("argument not used|arguments not used", r$out))

  # unchanged on a second publish: not put again, version from a listing
  unlink(file.path(d, "log.jsonl"))
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  lg <- stub_log(d)
  expect_false(any(grepl("^habitat/fwa/v1/tiles/", lg$key[lg$op == "put-object"])))
  expect_match(r$out, "1 of 1 change tiles unchanged")

  # a root without the live change tiles is refused, then published past REPLACE
  m <- jsonlite::fromJSON(mp, simplifyVector = FALSE)
  m$tiles_diff <- list()
  jsonlite::write_json(m, mp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                       null = "null", na = "null")
  unlink(file.path(root, key))
  r <- run_publish(root)
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "drops its change tiles tiles/diff/v1/cfgy~cfgx.pmtiles")
  withr::local_envvar(LNK_PUBLISH_REPLACE = "1")
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  expect_false(file.exists(file.path(d, "store", "habitat/fwa/v1", key)))
  # with no change tiles the summary lines carry no change tiles clause
  expect_false(grepl("change tiles;", r$out))
  expect_false(grepl("versions recorded for .*change tiles", r$out))
})

# ---- The roll-up table (link#631) --------------------------------------------

test_that("a roll-up table from a dirty tree, other parts or another contract is refused", {
  m <- clean_manifest()
  m$parts <- list(list(config = "default", key = "p1", md5 = "aa"))
  m$rollup <- list(list(key = "rollup/v1/habitat_km.csv",
                        sources = list(list(key = "p1", md5 = "aa")),
                        build = list(link_dirty = FALSE,
                                     contract_fingerprint = .lnk_rollup_fingerprint())))
  expect_identical(.lnk_publish_refusals(m, tempdir()), character(0))
  for (d in list(TRUE, NA, NULL)) {
    x <- m
    x$rollup[[1]]$build["link_dirty"] <- list(d)
    r <- .lnk_publish_refusals(x, tempdir())
    expect_length(r, 1L)
    expect_match(r, "written from a dirty link tree.*BUILD --rollup")
  }
  x <- m
  x$parts[[2]] <- list(config = "other", key = "p2", md5 = "m2")
  expect_match(.lnk_publish_refusals(x, tempdir()), "summed from other parts")
  x <- m
  x$rollup[[1]]$build$contract_fingerprint <- strrep("0", 32)
  expect_match(.lnk_publish_refusals(x, tempdir()), "another roll-up contract")
})

# publish_tree() plus a stand-in roll-up table over its parts
publish_tree_rollup <- function(env = parent.frame(), key = "rollup/v1/habitat_km.csv") {
  root <- publish_tree(env = env)
  dir.create(file.path(root, dirname(key)), recursive = TRUE)
  writeLines("config,km", file.path(root, key))
  rollup_manifest_edit(root, function(m) {
    m$rollup <- list(list(
      key = key, bytes = file.size(file.path(root, key)),
      md5 = unname(tools::md5sum(file.path(root, key))), rows = 0,
      sources = lapply(m$parts, function(p) list(key = p$key, md5 = p$md5)),
      build = list(link_dirty = FALSE,
                   contract_fingerprint = .lnk_rollup_fingerprint())))
    m
  })
}

test_that("PUBLISH puts the roll-up table, names its version, and refuses to drop it", {
  publish_script()
  d <- stub_aws()
  root <- publish_tree_rollup()
  key <- "habitat/fwa/v1/rollup/v1/habitat_km.csv"
  pub <- function() {
    jsonlite::fromJSON(file.path(d, "store", "habitat/fwa/v1/manifest.json"),
                       simplifyVector = FALSE)
  }
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  lg <- stub_log(d)
  puts <- lg[lg$op == "put-object", ]
  ru <- puts[puts$key == key, ]
  expect_identical(nrow(ru), 1L)
  expect_identical(ru$type, "text/csv")
  expect_gt(puts$start[puts$key == "habitat/fwa/v1/manifest.json"], ru$end)
  v1 <- jsonlite::fromJSON(file.path(d, "versions.json"))[[key]]
  expect_identical(pub()$rollup[[1]]$version_id, v1)
  expect_match(r$out, "put .* tiles, the roll-up table \\(")
  expect_match(r$out, "versions recorded for .* tiles, the roll-up table")
  expect_match(r$out, "published .* tiles, the roll-up table;")

  # unchanged on a second publish: not put again, its version from a listing;
  # a key under rollup/ the manifest does not name is stale
  gone <- "habitat/fwa/v1/rollup/v1/old.csv"
  writeLines("old", file.path(d, "store", gone))
  vf <- file.path(d, "versions.json")
  v <- jsonlite::fromJSON(vf, simplifyVector = FALSE)
  v[[gone]] <- "v-old"
  jsonlite::write_json(v, vf, auto_unbox = TRUE)
  unlink(file.path(d, "log.jsonl"))
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  lg <- stub_log(d)
  expect_false(key %in% lg$key[lg$op == "put-object"])
  expect_match(r$out, "the roll-up table is unchanged")
  expect_no_match(r$out, "put [^\n]*roll-up table")
  expect_identical(pub()$rollup[[1]]$version_id, v1)
  expect_identical(lg$key[lg$op == "delete-object"], gone)
  expect_true(file.exists(file.path(d, "store", key)))

  # filled under another contract
  fp <- .lnk_rollup_fingerprint()
  set_fp <- function(x) {
    rollup_manifest_edit(root, function(m) {
      m$rollup[[1]]$build$contract_fingerprint <- x
      m
    })
  }
  set_fp(strrep("a", 32))
  unlink(file.path(d, "log.jsonl"))
  r <- run_publish(root)
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "filled under another roll-up contract")
  expect_false(any(stub_log(d)$op == "put-object"))
  set_fp(fp)

  # a root an export left without it is refused, with the remedy
  rollup_manifest_edit(root, function(m) {
    m$rollup <- list()
    m
  })
  unlink(file.path(root, "rollup"), recursive = TRUE)
  unlink(file.path(d, "log.jsonl"))
  r <- run_publish(root)
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "habitat_km.csv is dropped \\(write it: BUILD --rollup\\)")
  expect_no_match(r$out, "Seed the root|Tiles:")
  expect_false(any(stub_log(d)$op == "put-object"))
  withr::local_envvar(LNK_PUBLISH_REPLACE = "1")
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  expect_false(file.exists(file.path(d, "store", key)))
  expect_no_match(r$out, "roll-up")
})

test_that("PUBLISH will not drop a later contract version's roll-up table, even past REPLACE", {
  publish_script()
  d <- stub_aws()
  key <- "rollup/v9/habitat_km.csv"
  root <- publish_tree_rollup(key = key)
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  rollup_manifest_edit(root, function(m) {
    m$rollup <- list()
    m
  })
  unlink(file.path(d, "log.jsonl"))
  withr::local_envvar(LNK_PUBLISH_REPLACE = "1")
  r <- run_publish(root)
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "a roll-up table a newer link published")
  expect_false(any(stub_log(d)$op %in% c("put-object", "delete-object")))
  expect_true(file.exists(file.path(d, "store", "habitat/fwa/v1", key)))
})

run_build <- function(root, ...) {
  script <- publish_script()
  out <- withr::with_envvar(
    c(LNK_PUBLISH = NA),
    withr::with_dir(dirname(dirname(script)), suppressWarnings(system2(
      file.path(R.home("bin"), "Rscript"),
      c(script, paste0("--root=", root), ...), stdout = TRUE, stderr = TRUE))))
  list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
}

test_that("BUILD --rollup alone stops on a flag it would ignore, or a root not built or not whole", {
  skip_if_not_installed("duckdb")
  root <- local_rollup_tree()
  mp <- file.path(root, "manifest.json")
  before <- tools::md5sum(mp)
  r <- run_build(root, "--rollup", "--tiles", "--tiles-diff=a~b",
                 "--wsgs=ADMS", "--species=BT", "--replace")
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "--tiles, --tiles-diff=a~b, --wsgs=ADMS, --species=BT, --replace would be ignored")
  # a misspelled --configs is not a root-only run
  r <- run_build(root, "--rollup", "--config=default:fresh_default", "extra")
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "--config=default:fresh_default, extra would be ignored")
  r <- run_build(withr::local_tempdir(), "--rollup")
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "no manifest.json")
  # a part that is not the manifest's stops it before anything is written
  p <- list.files(root, "parquet$", recursive = TRUE, full.names = TRUE)[1]
  write("x", p, append = TRUE)
  r <- run_build(root, "--rollup")
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "no longer matches its manifest")
  expect_identical(tools::md5sum(mp), before)
  expect_false(dir.exists(file.path(root, "rollup")))
  # without --rollup, --configs is still required
  r <- run_build(root)
  expect_match(r$out, "--configs=<config>:<schema>.* is required")
})

test_that("BUILD --rollup writes the table of a built root, and again after it is lost (live)", {
  skip_if_not_installed("duckdb")
  conn <- skip_if_no_db()
  # the driver reads the local fwapg, so the lines must be that database's
  skip_if_not(identical(DBI::dbGetInfo(conn)$host, "localhost") &&
                identical(DBI::dbGetInfo(conn)$dbname, "fwapg"), "not the local fwapg")
  skip_if(is.na(DBI::dbGetQuery(conn,
    "SELECT to_regclass('whse_basemapping.fwa_lakes_poly')::text AS t")$t),
    "no FWA")
  fwa <- DBI::dbGetQuery(conn, "
    SELECT blue_line_key, downstream_route_measure,
           linear_feature_id::integer AS linear_feature_id, edge_type,
           length_metre, watershed_group_code::text AS watershed_group_code
      FROM whse_basemapping.fwa_stream_networks_sp
     WHERE watershed_group_code = 'BULK' ORDER BY linear_feature_id LIMIT 200")
  skip_if(nrow(fwa) == 0L, "no BULK streams in this database")
  rows <- data.frame(config = "cfga", species = "BT", fwa, spawning = TRUE,
                     rearing = FALSE, access = 1L,
                     mapping_code_barrier = "NONE", stringsAsFactors = FALSE)
  root <- local_rollup_tree(rows)
  parts <- tools::md5sum(list.files(file.path(root, "segment"),
                                    recursive = TRUE, full.names = TRUE))
  r <- run_build(root, "--rollup")
  expect_equal(r$status, 0L, info = r$out)
  expect_match(r$out, "roll-up table rollup/v1/habitat_km.csv")
  expect_match(r$out, "holds 1 parts, 0 tiles, the roll-up table, and")
  f <- file.path(root, "rollup/v1/habitat_km.csv")
  x <- utils::read.csv(f)
  expect_equal(sum(x$km), sum(fwa$length_metre) / 1000, tolerance = 1e-8)
  md5 <- tools::md5sum(f)
  # nothing was exported: the parts are the same files
  expect_identical(tools::md5sum(names(parts)), parts)
  # lost, then half-written: neither blocks its own replacement
  unlink(f)
  expect_equal(run_build(root, "--rollup")$status, 0L)
  expect_identical(tools::md5sum(f), md5)
  writeLines("half", f)
  expect_equal(run_build(root, "--rollup")$status, 0L)
  expect_identical(tools::md5sum(f), md5)
  expect_length(attr(lnk_catalog(file.path(root, "manifest.json")), "rollup"), 1L)
})
