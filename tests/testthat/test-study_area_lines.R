# data-raw/study_area_lines.sh: before a study-area run spends anything, it
# refuses a run that leaves out groups its recompute's downstream check reads,
# unless LNK_GUARD_DOWNSTREAM_NOTE gives a reason (link#531). Each test sources
# the lib in bash with a stub `Rscript` on PATH that prints and exits as told,
# so the shell's reading of the check's exit codes is what is tested; the R
# side is tested in test-lnk_wsg_downstream_check.R.
#
# data-raw/ is .Rbuildignore'd, so under R CMD check the lib is absent and
# these skip; devtools::test() from the source tree runs them.

# LNK_TEST_LINES_LIB points the tests at a mutant copy (proving they fail).
lines_lib <- function() {
  p <- Sys.getenv(
    "LNK_TEST_LINES_LIB",
    testthat::test_path("..", "..", "data-raw", "study_area_lines.sh")
  )
  normalizePath(p, mustWork = FALSE)
}

run_lines_check <- function(rc, note = NULL, env = parent.frame()) {
  testthat::skip_if_not(file.exists(lines_lib()), "data-raw/study_area_lines.sh absent")
  bash <- hosts_bash()
  if (!nzchar(bash)) testthat::fail("no bash >= 5.1 found")
  d <- withr::local_tempdir(.local_envir = env)
  dir.create(file.path(d, "bin"))
  writeLines(c(
    "#!/bin/sh",
    sprintf('echo "$@" > "%s/args"', d),
    'echo "  line rule: stub says BARR is missing"',
    sprintf("exit %d", rc)
  ), file.path(d, "bin", "Rscript"))
  Sys.chmod(file.path(d, "bin", "Rscript"), "755")
  script <- c(
    "set -euo pipefail",
    sprintf('export PATH="%s/bin:$PATH"', d),
    sprintf("REPO_ROOT=%s; SCHEMA=fresh_x; CONFIG=default", shQuote(d)),
    if (is.null(note)) "unset LNK_GUARD_DOWNSTREAM_NOTE" else
      sprintf("export LNK_GUARD_DOWNSTREAM_NOTE=%s", shQuote(note)),
    sprintf("source %s", shQuote(lines_lib())),
    'lines_check "KAKC,PITR"',
    'echo "AFTER"'
  )
  f <- file.path(d, "t.sh")
  writeLines(script, f)
  out <- suppressWarnings(system2(bash, f, stdout = TRUE, stderr = TRUE))
  list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L,
       args = readLines(file.path(d, "args")))
}

test_that("a run the check passes goes on, and the check is asked of the whole list", {
  r <- run_lines_check(0L)
  expect_identical(r$status, 0L)
  expect_match(r$out, "AFTER")
  expect_identical(r$args, "data-raw/study_area_lines_check.R KAKC,PITR default")
})

test_that("missing groups refuse before spend, naming them and the override", {
  r <- run_lines_check(3L)
  expect_identical(r$status, 1L)
  expect_match(r$out, "BARR is missing")
  expect_match(r$out, "LNK_GUARD_DOWNSTREAM_NOTE")
  expect_no_match(r$out, "AFTER")
})

test_that("a written reason lets a partial run through, with the groups still named", {
  r <- run_lines_check(3L, note = "scratch build of two groups")
  expect_identical(r$status, 0L)
  expect_match(r$out, "BARR is missing")
  expect_match(r$out, "WARN: going on under LNK_GUARD_DOWNSTREAM_NOTE: scratch build")
  expect_match(r$out, "AFTER")
})

test_that("a blank reason is no reason", {
  r <- run_lines_check(3L, note = "   ")
  expect_identical(r$status, 1L)
})

test_that("a check that fails for another reason refuses even with a reason given", {
  r <- run_lines_check(1L, note = "scratch build")
  expect_identical(r$status, 1L)
  expect_match(r$out, "line-rule check failed \\(exit 1\\)")
  expect_no_match(r$out, "AFTER")
})
