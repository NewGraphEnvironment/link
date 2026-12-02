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

run_lines_check <- function(rc, note = NULL, env = parent.frame(),
                            call = 'lines_check "KAKC,PITR"') {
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
    call,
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
  expect_identical(r$args, "data-raw/study_area_lines_check.R KAKC,PITR default ")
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

# --- the groups one level of the line rule adds (link#546) --------------------

test_that("lines_check hands the check the groups the line rule added", {
  r <- run_lines_check(0L, call = 'lines_check "KAKC,PITR,BARR" "BARR"')
  expect_identical(r$status, 0L)
  expect_identical(r$args, "data-raw/study_area_lines_check.R KAKC,PITR,BARR default BARR")
})

# Source the lib with HOST_ARR and RUN_UID set, run `body`, and return output
# and status. `rscript` is the stub Rscript's body (after the shebang).
run_lines_lib <- function(body, rscript = c("exit 0"), env = parent.frame()) {
  testthat::skip_if_not(file.exists(lines_lib()), "data-raw/study_area_lines.sh absent")
  bash <- hosts_bash()
  if (!nzchar(bash)) testthat::fail("no bash >= 5.1 found")
  d <- withr::local_tempdir(.local_envir = env)
  dir.create(file.path(d, "bin"))
  writeLines(c("#!/bin/sh", sprintf('echo "$LNK_SCHEMA|$*" > "%s/args"', d), rscript),
             file.path(d, "bin", "Rscript"))
  Sys.chmod(file.path(d, "bin", "Rscript"), "755")
  f <- file.path(d, "t.sh")
  writeLines(c(
    "set -euo pipefail",
    sprintf('export PATH="%s/bin:$PATH"', d),
    sprintf("REPO_ROOT=%s; SCHEMA=zz_x; CONFIG=default; D=%s", shQuote(d), shQuote(d)),
    "RUN_UID=20261201_000000-0000abcd; HOST_ARR=(worker1 job1)",
    sprintf("source %s", shQuote(lines_lib())),
    body), f)
  out <- suppressWarnings(system2(bash, f, stdout = TRUE, stderr = TRUE))
  a <- file.path(d, "args")
  list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L,
       args = if (file.exists(a)) readLines(a) else character(0), dir = d)
}

test_that("line_added asks study_area_wsgs.R for each host's closure, on the run's schema", {
  r <- run_lines_lib('line_added "AAAA,BBBB" "CCCC"; echo "AFTER"',
                     rscript = c('printf "EEEE\\tAAAA\\t0\\nFFFF\\tCCCC\\t2\\n"', "exit 0"))
  expect_identical(r$status, 0L, info = r$out)
  expect_identical(r$args, "zz_x|data-raw/study_area_wsgs.R --line-added AAAA,BBBB CCCC default")
  expect_match(r$out, "EEEE\tAAAA\t0\nFFFF\tCCCC\t2\nAFTER")
})

test_that("line_added refuses when the lookup fails", {
  r <- run_lines_lib('line_added "AAAA"; echo "AFTER"', rscript = "exit 1")
  expect_identical(r$status, 1L)
  expect_match(r$out, "could not be read (exit 1)", fixed = TRUE)
  expect_no_match(r$out, "AFTER")
})

test_that("line_added_write records each added group under its host, and line_added_from_file reads it back", {
  r <- run_lines_lib(c(
    'rows=$(printf "EEEE\\tAAAA\\t0\\nFFFF\\tCCCC\\t2\\nGGGG\\tAAAA\\t1")',
    'line_added_write "$D/la.tsv" "$rows"; cat "$D/la.tsv"',
    'x=$(line_added_from_file "$D/la.tsv"); echo "GOT=$x"',
    'line_added_write "$D/none.tsv" ""; x=$(line_added_from_file "$D/none.tsv"); echo "NONE=[$x]"',
    'rc=0; x=$(line_added_from_file "$D/absent.tsv") || rc=$?; echo "ABSENT=$rc"'))
  expect_identical(r$status, 0L, info = r$out)
  expect_match(r$out, paste0("run_uid\twsg\tadded_by\thost\n",
                             "20261201_000000-0000abcd\tEEEE\tAAAA\tdispatcher\n",
                             "20261201_000000-0000abcd\tFFFF\tCCCC\tjob1\n",
                             "20261201_000000-0000abcd\tGGGG\tAAAA\tworker1"), fixed = TRUE)
  expect_match(r$out, "GOT=EEEE,FFFF,GGGG", fixed = TRUE)
  expect_match(r$out, "NONE=[]", fixed = TRUE)
  expect_match(r$out, "ABSENT=2", fixed = TRUE)
})

test_that("line_added_from_file refuses another run's file, a bad header or a bad code", {
  r <- run_lines_lib(c(
    'printf "run_uid\\twsg\\tadded_by\\thost\\nOTHER\\tEEEE\\tAAAA\\tdispatcher\\n" > "$D/a.tsv"',
    'rc=0; x=$(line_added_from_file "$D/a.tsv") || rc=$?; echo "OTHER=$rc"',
    'printf "wsg\\thost\\n" > "$D/b.tsv"',
    'rc=0; x=$(line_added_from_file "$D/b.tsv") || rc=$?; echo "HEADER=$rc"',
    'printf "run_uid\\twsg\\tadded_by\\thost\\n$RUN_UID\\tee;x\\tAAAA\\tdispatcher\\n" > "$D/c.tsv"',
    'rc=0; x=$(line_added_from_file "$D/c.tsv") || rc=$?; echo "CODE=$rc"'))
  expect_identical(r$status, 0L, info = r$out)
  expect_match(r$out, "OTHER=1", fixed = TRUE)
  expect_match(r$out, "names another run_uid", fixed = TRUE)
  expect_match(r$out, "HEADER=1", fixed = TRUE)
  expect_match(r$out, "CODE=1", fixed = TRUE)
})

test_that("the driver adds the line-rule groups in closure mode only, before the decisions and the check (link#546)", {
  drv_path <- testthat::test_path("..", "..", "data-raw", "study_area_run.sh")
  testthat::skip_if_not(file.exists(drv_path), "data-raw/study_area_run.sh absent")
  drv <- readLines(drv_path)
  one <- function(pat) {
    i <- grep(pat, drv, fixed = TRUE)
    expect_length(i, 1L)
    i[1]
  }
  added <- one('  LINE_ADDED_ROWS=$(line_added "${LA_ARGS[@]}")')
  # Inside the closure-mode branch.
  expect_match(drv[added - 3L], 'if [ "$BUCKETS_EXACT" = "0" ]; then', fixed = TRUE)
  decisions <- grep('^print_decisions "\\$DECISION_FILE"$', drv)
  check <- one('lines_check "$RUN_ALL" "$LINE_ADDED"')
  expect_length(decisions, 1L)
  expect_lt(added, decisions)
  expect_lt(decisions, check)
  expect_lt(one('LINE_RUN="$RUN_ALL"'), check)
  # The record goes down before any spend, beside run_wsgs.tsv.
  rec <- one('  line_added_write "$LOG_DIR/${TS}_line_added.tsv" "$LINE_ADDED_ROWS"')
  spin <- grep("=== spin cyphers", drv, fixed = TRUE)
  expect_lt(rec, spin[1])
  # --preflight-only asks the same of its closures.
  pf <- one('      LINE_ADDED_ROWS=$(line_added "${PF_CLOSURES[@]}")')
  one('  [ -z "${PF_ALL:-}" ] || lines_check "$PF_ALL" "$LINE_ADDED"')
  expect_lt(pf, added)
  # --recompute-only reads the record whichever form, and refuses another run's.
  ro <- one('  LINE_ADDED=$(line_added_from_file "$LA_FILE") || la_rc=$?')
  expect_gt(ro, one('  run_expected_recompute_only "$WSGS_ARG" || exit 1'))
  one('  LINE_RUN=$(.hosts_union "$RO_RUN_ALL" "$LINE_ADDED")')
  # recompute_one hands both to the recompute, with defaults.
  one('      LNK_LINE_ADDED="${LINE_ADDED:-}" LNK_RUN_WSGS="${LINE_RUN:-}" \\')
})
