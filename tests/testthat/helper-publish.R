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
               type = x$type %||% NA_character_,
               if_match = x$if_match %||% NA_character_,
               if_none_match = x$if_none_match %||% NA_character_,
               stringsAsFactors = FALSE)
  }))
}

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

run_publish <- function(root, jobs = "2",
                        args = "--target=s3://stub-bkt/habitat/fwa/v1") {
  script <- publish_script()
  out <- withr::with_envvar(
    c(LNK_PUBLISH = "1", LNK_PUBLISH_ALLOW = "a test tree", LNK_PUBLISH_JOBS = jobs),
    withr::with_dir(dirname(dirname(script)), suppressWarnings(system2(
      file.path(R.home("bin"), "Rscript"),
      c(script, paste0("--root=", root), args),
      stdout = TRUE, stderr = TRUE))))
  list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
}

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
