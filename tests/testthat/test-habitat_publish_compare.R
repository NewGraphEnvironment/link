# What PUBLISH compares a root with, on the stub aws: the live manifest is
# required to be the one judged, and what a replace loses is said and kept.

man_key <- "habitat/fwa/v1/manifest.json"

# The manifest of a tree, changed.
edit_manifest <- function(root, f) {
  mp <- file.path(root, "manifest.json")
  m <- f(jsonlite::fromJSON(mp, simplifyVector = FALSE))
  jsonlite::write_json(m, mp, auto_unbox = TRUE, pretty = TRUE, digits = NA,
                       null = "null", na = "null")
}

test_that("PUBLISH needs --target, and says nothing went anywhere without one", {
  publish_script()
  d <- stub_aws()
  r <- run_publish(publish_tree(), args = character(0))
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "--target=s3://<bucket>/<prefix> is required", fixed = TRUE)
  expect_false(file.exists(file.path(d, "log.jsonl")))
})

test_that("--first is taken where no manifest is published, and where one is", {
  publish_script()
  d <- stub_aws()
  root <- publish_tree()
  a <- c("--target=s3://stub-bkt/habitat/fwa/v1", "--first")
  r <- run_publish(root, args = a)
  expect_equal(r$status, 0L, info = r$out)
  expect_match(r$out, "no manifest.json is published at")
  expect_match(r$out, "the first publish there (--first)", fixed = TRUE)
  # with one there it changes nothing: the comparison runs, and refuses a loss
  edit_manifest(root, function(m) {
    m$parts <- m$parts[-1]
    m
  })
  unlink(file.path(d, "log.jsonl"))
  r <- run_publish(root, args = a)
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "this root would replace what is published")
  expect_false(any(stub_log(d)$op %in% c("put-object", "delete-object")))
})

test_that("a replace prints what is lost and the published manifest records it", {
  publish_script()
  d <- stub_aws()
  root <- publish_tree_tiles()
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  pub <- function() {
    jsonlite::fromJSON(file.path(d, "store", man_key), simplifyVector = FALSE)
  }
  expect_null(pub()$publish_replaced)
  before <- pub()
  edit_manifest(root, function(m) {
    m$parts <- m$parts[-1]
    m$tiles <- list()
    m
  })
  withr::local_envvar(LNK_PUBLISH_REPLACE = "1")
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  # what the refusal without REPLACE would have named, by kind
  m <- jsonlite::fromJSON(file.path(root, "manifest.json"), simplifyVector = FALSE)
  names_live <- vapply(before$configs, function(x) x$config, character(1))
  lost <- as.character(.lnk_manifest_regressions(before, m, names_live))
  tiles <- as.character(.lnk_manifest_tiles_lost(before, m, names_live))
  expect_gt(length(lost), 0L)
  expect_gt(length(tiles), 0L)
  rec <- pub()$publish_replaced
  expect_identical(unlist(rec$configs), lost)
  expect_identical(unlist(rec$tiles), tiles)
  expect_null(rec$rollup)
  # an array in the JSON even where one thing was lost
  expect_type(rec$tiles, "list")
  for (x in c(lost, tiles)) expect_match(r$out, paste("replaces:", x), fixed = TRUE)
  # the same root again is that publish repeated, and keeps its record
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(pub()$publish_replaced, rec)
  # the next root, which replaces nothing, records nothing, REPLACE or not, even
  # where its manifest came from the published one
  edit_manifest(root, function(m) {
    m$built <- "2026-01-02T00:00:00Z"
    m
  })
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  expect_null(pub()$publish_replaced)
  expect_no_match(r$out, "replaces:", fixed = TRUE)
})

test_that("the new manifest goes up only over the one that was judged", {
  publish_script()
  d <- stub_aws()
  root <- publish_tree()
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  was <- unname(tools::md5sum(file.path(d, "store", man_key)))
  unlink(file.path(d, "log.jsonl"))
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  lg <- stub_log(d)
  expect_identical(lg$if_match[lg$op == "put-object" & lg$key == man_key], was)
})

test_that("a manifest that changes before the first put stops PUBLISH with nothing written", {
  publish_script()
  # changed, gone, and new where there was none; the first listing comes after
  # the comparison and before the puts
  for (how in c("changed", "gone", "new")) {
    d <- stub_aws()
    root <- publish_tree()
    if (how != "new") {
      r <- run_publish(root)
      expect_equal(r$status, 0L, info = r$out)
      unlink(file.path(d, "log.jsonl"))
    }
    other <- withr::local_tempfile(lines = "{\"other\": 1}")
    withr::local_envvar(STUB_SWAP_ON = "list-objects-v2", STUB_SWAP_KEY = man_key,
                        STUB_SWAP_FILE = if (how == "gone") "" else other)
    r <- run_publish(root)
    expect_false(r$status == 0L, info = how)
    expect_match(r$out, "changed since this root was compared with it", info = how)
    expect_match(r$out, "Nothing was written", info = how)
    expect_false(any(stub_log(d)$op %in% c("put-object", "delete-object")), info = how)
    withr::local_envvar(STUB_SWAP_ON = NA)
  }
})

test_that("a manifest that changes while the parts go up stops PUBLISH before the deletes", {
  publish_script()
  for (how in c("changed", "gone", "new")) {
    d <- stub_aws()
    root <- publish_tree()
    if (how != "new") {
      r <- run_publish(root)
      expect_equal(r$status, 0L, info = r$out)
    }
    # a key the new manifest does not name, which a finished publish deletes
    stale <- file.path(d, "store", "habitat/fwa/v1/segment/config=old/species=BT/part-1.parquet")
    dir.create(dirname(stale), recursive = TRUE)
    writeLines("old", stale)
    unlink(file.path(d, "log.jsonl"))
    other <- withr::local_tempfile(lines = "{\"other\": 1}")
    withr::local_envvar(STUB_SWAP_ON = "put-object", STUB_SWAP_KEY = man_key,
                        STUB_SWAP_FILE = if (how == "gone") "" else other)
    r <- run_publish(root)
    expect_false(r$status == 0L, info = how)
    expect_match(r$out, "Nothing was deleted", info = how)
    if (how == "gone") {
      # no other tree is there to publish again
      expect_match(r$out, "manifest.json was removed while the parts went up")
      expect_no_match(r$out, "the other tree")
    } else {
      expect_match(r$out, "manifest.json changed while the parts went up", info = how)
      expect_match(r$out, "PUBLISH the other tree again, or restore", info = how)
    }
    lg <- stub_log(d)
    expect_true(any(grepl("/segment/", lg$key[lg$op == "put-object"])), info = how)
    expect_false(any(lg$op == "delete-object"), info = how)
    expect_true(file.exists(stale), info = how)
    now <- file.path(d, "store", man_key)
    if (how == "gone") expect_false(file.exists(now)) else
      expect_identical(readLines(now), "{\"other\": 1}", info = how)
    withr::local_envvar(STUB_SWAP_ON = NA)
  }
})

test_that("a manifest put whose reply was lost is read back as this PUBLISH's own", {
  publish_script()
  d <- stub_aws()
  root <- publish_tree()
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  withr::local_envvar(STUB_LOST_REPLY = "v1/manifest.json")
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  expect_match(r$out, "read back")
})

test_that("a manifest put with no answer and no read-back is said as unknown, and run again keeps its record", {
  publish_script()
  d <- stub_aws()
  root <- publish_tree()
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  edit_manifest(root, function(m) {
    m$parts <- m$parts[-1]
    m
  })
  withr::local_envvar(LNK_PUBLISH_REPLACE = "1")
  unlink(file.path(d, "log.jsonl"))
  r <- withr::with_envvar(c(STUB_LOST_REPLY = "v1/manifest.json", STUB_LOST_READ = "1"),
                          run_publish(root))
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "whether manifest.json was put is not known")
  expect_no_match(r$out, "manifest.json was not put")
  expect_false(any(stub_log(d)$op == "delete-object"))
  pub <- function() {
    jsonlite::fromJSON(file.path(d, "store", man_key), simplifyVector = FALSE)
  }
  rec <- pub()$publish_replaced
  expect_gt(length(rec$configs), 0L)
  # a repeat that stops at the manifest's put, and one to another target, both
  # rewrite the root's own copy; the record is read from what is published
  r <- withr::with_envvar(c(STUB_FAIL_KEY = "v1/manifest.json"), run_publish(root))
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "manifest.json was not put .*run this PUBLISH again")
  r <- run_publish(root, args = "--target=s3://stub-bkt/elsewhere")
  expect_equal(r$status, 0L, info = r$out)
  other <- jsonlite::fromJSON(file.path(d, "store", "elsewhere/manifest.json"),
                              simplifyVector = FALSE)
  expect_null(other$publish_replaced)
  r <- run_publish(root)
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(pub()$publish_replaced, rec)
})

test_that("two manifests are the same build whatever one publish wrote into them", {
  a <- list(built = "t", parts = list(list(key = "p", md5 = "m")), tiles = list())
  b <- a
  b$parts[[1]]$version_id <- "v1"
  b$publish_replaced <- list(configs = list("x"))
  b$publish_allowed <- list(reason = "r")
  expect_true(.lnk_manifest_same_build(a, b))
  b$parts[[1]]$md5 <- "n"
  expect_false(.lnk_manifest_same_build(a, b))
  b <- a
  b$built <- "u"
  expect_false(.lnk_manifest_same_build(a, b))
})

test_that("a manifest put that fails for another reason stops before the deletes", {
  publish_script()
  d <- stub_aws()
  withr::local_envvar(STUB_FAIL_KEY = "v1/manifest.json")
  r <- run_publish(publish_tree())
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "manifest.json was not put .*InternalError")
  expect_no_match(r$out, "changed while the parts went up")
  expect_false(any(stub_log(d)$op == "delete-object"))
})

test_that("an aws with no --if-match is refused before anything is written", {
  publish_script()
  d <- stub_aws()
  withr::local_envvar(STUB_OLD_AWS = "1")
  r <- run_publish(publish_tree())
  expect_false(r$status == 0L, info = r$out)
  expect_match(r$out, "does not know put-object --if-match")
  expect_false(any(stub_log(d)$op == "put-object"))
})

test_that("BUILD prints the database it reads, and never the password", {
  root <- publish_tree()
  script <- publish_script()
  out <- withr::with_envvar(
    c(LNK_PUBLISH = NA, LNK_EXPORT_DB = "zz_db", LNK_EXPORT_HOST = "127.0.0.1",
      LNK_EXPORT_PORT = "1", LNK_EXPORT_USER = "zz_user",
      LNK_EXPORT_PASSWORD = "zz_secret"),
    withr::with_dir(dirname(dirname(script)), suppressWarnings(system2(
      file.path(R.home("bin"), "Rscript"),
      c(script, paste0("--root=", root), "--rollup"),
      stdout = TRUE, stderr = TRUE))))
  out <- paste(out, collapse = "\n")
  expect_match(out, "reads database zz_db at 127.0.0.1:1 as zz_user", fixed = TRUE)
  expect_no_match(out, "zz_secret", fixed = TRUE)
})
