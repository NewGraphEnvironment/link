# data-raw/wsg_run_try.R: how one try at a watershed group ends, and which
# tries the stall hook stalls (link#745). wsg_run_one.R sources it; the loop
# over a host's groups (wsg_run_bucket.sh) reads the exit status.
#
# No database, and nothing here may reach lnk_pipeline_run(): the exit statuses
# are read from scripts that raise the error a cancelled statement raises.
#
# data-raw/ is .Rbuildignore'd, so under R CMD check the file is absent and
# these skip; devtools::test() from the source tree runs them.

# LNK_TEST_TRY_LIB points the tests at a mutant copy (proving they fail).
try_lib <- function() {
  p <- Sys.getenv("LNK_TEST_TRY_LIB",
                  testthat::test_path("..", "..", "data-raw", "wsg_run_try.R"))
  normalizePath(p, mustWork = FALSE)
}
run_one_path <- function() {
  normalizePath(testthat::test_path("..", "..", "data-raw", "wsg_run_one.R"), mustWork = FALSE)
}

try_env <- function() {
  testthat::skip_if_not(file.exists(run_one_path()), "data-raw/wsg_run_one.R absent")
  e <- new.env()
  sys.source(try_lib(), envir = e)
  e
}

cancelled <- "Failed to fetch row : ERROR:  canceling statement due to statement timeout"

# Run `expr` (R code as text) under wsg_try() in a process of its own, from a
# function whose on.exit says it ran.
run_try <- function(expr, args = "") {
  f <- withr::local_tempfile(fileext = ".R")
  writeLines(c(
    sprintf("source(%s)", deparse(try_lib())),
    "work <- function() { on.exit(cat('CLEANED\\n')); on.exit(cat('TWICE\\n'), add = TRUE)",
    paste0("  ", expr), "}",
    "name <- function(e) cat('NAMED\\n')",
    sprintf("x <- wsg_try(work(), name%s)", args),
    "cat('AFTER', x, '\\n')"
  ), f)
  out <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", shQuote(f)),
                                  stdout = TRUE, stderr = TRUE))
  list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
}

test_that("the hook stalls every try, or the first alone", {
  e <- try_env()
  expect_false(e$wsg_stall_hook("", "NBNK", 1L))
  expect_true(e$wsg_stall_hook("NBNK", "NBNK", 1L))
  expect_true(e$wsg_stall_hook("NBNK", "NBNK", 2L))
  expect_true(e$wsg_stall_hook("NBNK:1", "NBNK", 1L))
  expect_false(e$wsg_stall_hook("NBNK:1", "NBNK", 2L))
  expect_false(e$wsg_stall_hook("NBNK", "EUCH", 1L))
  expect_false(e$wsg_stall_hook("NBNK:1", "EUCH", 1L))
})

test_that("a malformed hook is refused, whichever group is being built", {
  e <- try_env()
  for (bad in c("NBNK:2", "NBNK:", "NBNK:11", "nbnk", "NBN", "NBNKX", ":1", "NBNK :1", "NBNK\n",
                "NBNK:1\n", "NBNK\nEUCH", "*")) {
    expect_error(e$wsg_stall_hook(bad, "EUCH", 1L), "LNK_TEST_STALL_WSG", info = bad)
  }
})

test_that("the try number is 1 or 2, and 1 when it is not given", {
  e <- try_env()
  expect_identical(e$wsg_try_number(c("NBNK", "default")), 1L)
  expect_identical(e$wsg_try_number(c("NBNK", "default", "1")), 1L)
  expect_identical(e$wsg_try_number(c("NBNK", "default", "2")), 2L)
  for (bad in c("0", "3", "", "two", "1.0", "01", "2\n")) {
    expect_error(e$wsg_try_number(c("NBNK", "default", bad)), "try number", info = bad)
  }
})

test_that("a statement cancelled at the bound exits 75, with the cleanup done", {
  try_env()
  r <- run_try(sprintf("stop(%s, call. = FALSE)", deparse(cancelled)))
  expect_identical(r$status, 75L, info = r$out)
  expect_match(r$out, "NAMED", fixed = TRUE)
  expect_match(r$out, "CLEANED\nTWICE", fixed = TRUE)
  expect_match(r$out, "canceling statement due to statement timeout", fixed = TRUE)
  expect_no_match(r$out, "AFTER", fixed = TRUE)
  # The same through the downstream check's form of the call.
  r <- run_try(sprintf("stop(%s, call. = FALSE)", deparse(cancelled)), ", message_only = TRUE")
  expect_identical(r$status, 75L, info = r$out)
  # Naming the statement can fail, and does not change what the failure was.
  f <- withr::local_tempfile(fileext = ".R")
  writeLines(c(sprintf("source(%s)", deparse(try_lib())),
               sprintf("wsg_try(stop(%s), function(e) stop('naming broke'))", deparse(cancelled))), f)
  out <- suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c("--vanilla", shQuote(f)),
                                  stdout = TRUE, stderr = TRUE))
  expect_identical(attr(out, "status"), 75L, info = paste(out, collapse = "\n"))
})

test_that("any other error exits 1 with R's usual message", {
  try_env()
  r <- run_try("stop('relation \"x\" does not exist')")
  expect_identical(r$status, 1L)
  expect_match(r$out, "Error in work() : relation \"x\" does not exist", fixed = TRUE)
  expect_match(r$out, "Execution halted", fixed = TRUE)
  for (m in c("canceling statement due to user request", "canceling statement due to lock timeout",
              "terminating connection due to administrator command",
              "LNK_STATEMENT_TIMEOUT_MIN=30 but this connection's statement_timeout is 0")) {
    r <- run_try(sprintf("stop(%s)", deparse(m)))
    expect_identical(r$status, 1L, info = m)
    expect_match(r$out, m, fixed = TRUE)
  }
})

test_that("message_only prints a long refusal whole, and exits 1", {
  # stop() cuts a printed message at 1,000 characters or so; the downstream
  # check's names every group it is missing.
  try_env()
  r <- run_try("stop(strrep('word ', 1000), 'THE_END', call. = FALSE)", ", message_only = TRUE")
  expect_identical(r$status, 1L)
  expect_match(r$out, "THE_END", fixed = TRUE)
  expect_no_match(r$out, "Execution halted", fixed = TRUE)
})

test_that("a try that works returns its value, and an error it handles itself is not a failure", {
  try_env()
  r <- run_try("42")
  expect_identical(r$status, 0L, info = r$out)
  expect_match(r$out, "AFTER 42", fixed = TRUE)
  r <- run_try(sprintf("try(stop(%s), silent = TRUE); 7", deparse(cancelled)))
  expect_identical(r$status, 0L, info = r$out)
  expect_match(r$out, "AFTER 7", fixed = TRUE)
})

test_that("what counts as a timeout is what the TIMEOUT line counts", {
  e <- try_env()
  for (m in c(cancelled, paste0("SQL execution failed:\n", cancelled, "\nStatement: SELECT 1"),
              "canceling statement due to lock timeout", "canceling statement due to user request",
              "statement_timeout is 0", "no outlet")) {
    err <- simpleError(m)
    expect_identical(e$wsg_timed_out(err), !is.null(link:::.lnk_timeout_statement(err, list())),
                     info = m)
  }
})

# --- wsg_run_one.R uses them --------------------------------------------------

test_that("wsg_run_one.R runs the downstream check and the pipeline under wsg_try()", {
  e <- try_env()
  exprs <- parse(run_one_path(), keep.source = FALSE)
  # Every call to one of the two functions, with the chain of calls above it.
  found <- list()
  walk <- function(x, above) {
    if (!is.call(x)) return(invisible())
    fn <- if (is.name(x[[1]])) as.character(x[[1]]) else ""
    if (fn %in% c("lnk_wsg_downstream_check", "lnk_pipeline_run")) found[[fn]] <<- c(found[[fn]], list(above))
    for (i in seq_along(x)) if (!identical(x[[i]], quote(expr = ))) walk(x[[i]], c(above, fn))
  }
  for (x in as.list(exprs)) walk(x, character())
  expect_setequal(names(found), c("lnk_wsg_downstream_check", "lnk_pipeline_run"))
  for (fn in names(found)) {
    expect_length(found[[fn]], 1L)
    expect_true("wsg_try" %in% found[[fn]][[1]], info = fn)
    expect_false(any(c("tryCatch", "try") %in% found[[fn]][[1]]), info = fn)
  }
  # The drop of the working schema comes after the group is done: a timeout
  # there is a warning, never a failed try.
  src <- paste(deparse(exprs[[length(exprs)]]), collapse = "\n")
  expect_match(src, "DROP SCHEMA IF EXISTS", fixed = TRUE)
  expect_match(src, "warning(", fixed = TRUE)
  expect_no_match(src, "wsg_try", fixed = TRUE)
  expect_identical(e$WSG_EXIT_TIMEOUT, 75L)
})

test_that("wsg_run_one.R refuses a bad try number or hook before it connects", {
  try_env()
  # Group ZZZZ does not exist, so no version of the script can build it.
  run <- function(args, hook = NA) {
    out <- withr::with_envvar(
      c(LNK_RUN_LABEL = "test", LNK_SCHEMA = "zz_no_such", LNK_TEST_STALL_WSG = hook),
      suppressWarnings(system2(file.path(R.home("bin"), "Rscript"), c(shQuote(run_one_path()), args),
                               stdout = TRUE, stderr = TRUE)))
    list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
  }
  r <- run(c("ZZZZ", "default", "3"))
  expect_identical(r$status, 2L, info = r$out)
  expect_match(r$out, "try number", fixed = TRUE)
  r <- run(c("ZZZZ", "default"), hook = "NBNK:2")
  expect_identical(r$status, 2L, info = r$out)
  expect_match(r$out, "LNK_TEST_STALL_WSG", fixed = TRUE)
})
