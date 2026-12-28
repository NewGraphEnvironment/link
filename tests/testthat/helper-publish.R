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
