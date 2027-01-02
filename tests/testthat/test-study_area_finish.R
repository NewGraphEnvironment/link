# data-raw/study_area_finish.sh: which groups have rows from this run, and the
# recompute and compare over those (link#348). The lib is bash, so each test
# runs it in a bash process against a scratch schema on the local docker
# fwapg, with the driver's own pool functions and an Rscript stub on PATH that
# records its calls instead of running anything.
#
# data-raw/ is .Rbuildignore'd, so under R CMD check the scripts are absent and
# these skip; devtools::test() from the source tree runs them.

# LNK_TEST_FINISH_LIB points the tests at a mutant copy (proving they fail).
finish_lib <- function() {
  p <- Sys.getenv(
    "LNK_TEST_FINISH_LIB",
    testthat::test_path("..", "..", "data-raw", "study_area_finish.sh")
  )
  normalizePath(p, mustWork = FALSE)
}
finish_hosts_lib <- function() {
  normalizePath(testthat::test_path("..", "..", "data-raw", "study_area_hosts.sh"),
                mustWork = FALSE)
}
finish_phases_lib <- function() {
  normalizePath(testthat::test_path("..", "..", "data-raw", "study_area_phases.sh"),
                mustWork = FALSE)
}
# LNK_TEST_FINISH_RECOMPUTE_LIB points the tests at a mutant copy of it.
finish_recompute_lib <- function() {
  p <- Sys.getenv(
    "LNK_TEST_FINISH_RECOMPUTE_LIB",
    testthat::test_path("..", "..", "data-raw", "study_area_recompute.sh")
  )
  normalizePath(p, mustWork = FALSE)
}
finish_driver <- function() {
  normalizePath(testthat::test_path("..", "..", "data-raw", "study_area_run.sh"),
                mustWork = FALSE)
}

skip_if_no_finish_lib <- function() {
  testthat::skip_if_not(file.exists(finish_lib()), "data-raw/study_area_finish.sh absent")
  if (!nzchar(hosts_bash())) {
    testthat::fail("no bash >= 5.1 found; the study_area_finish.sh tests cannot run")
  }
}

finish_uid <- "20261018_000000-0000abcd"

# A scratch persist schema: the log tables, and a streams table holding only
# what coverage reads. AAAA and BBBB finished this run; CCCC opened a log row
# this run and failed; DDDD holds an earlier run's rows; EEEE finished this
# run and its rows are gone (lost at consolidate); HHHH finished this run and
# a later run rebuilt it; IIII finished this run, then a hand re-run under the
# same uid failed after its pre-persist.
finish_fixture <- function(conn, env = parent.frame(), streams = TRUE) {
  psql <- Sys.which("psql")
  testthat::skip_if(!nzchar(psql), "psql not on PATH")
  info <- DBI::dbGetInfo(conn)
  testthat::skip_if(!identical(as.character(info$port), "5432") ||
                      !info$host %in% c("localhost", "127.0.0.1"),
                    "not the local docker fwapg the lib reads")
  sc <- paste0("lnk_test_finish_", Sys.getpid(), if (streams) "" else "_nostreams")
  DBI::dbExecute(conn, "SET client_min_messages TO warning")
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", sc))
  link:::.lnk_log_create_tables(conn, sc)
  withr::defer(
    DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", sc)),
    envir = env
  )
  u <- finish_uid
  later <- "20261101_000000-0000beef"
  sql_log <- sprintf(paste(
    "INSERT INTO %s.log",
    "(run_id, watershed_group_code, date_start, date_end, run_uid, config_name)",
    "VALUES ('a', 'AAAA', '2026-10-18', '2026-10-18', '%s', 'default'),",
    "('b', 'BBBB', '2026-10-18', '2026-10-18', '%s', 'default'),",
    "('c', 'CCCC', '2026-10-18', NULL, '%s', 'default'),",
    "('d', 'DDDD', '2026-08-01', '2026-08-01', '20260801_000000-00000000', 'default'),",
    "('e', 'EEEE', '2026-10-18', '2026-10-18', '%s', 'default'),",
    "('h1', 'HHHH', '2026-10-18', '2026-10-18', '%s', 'default'),",
    "('h2', 'HHHH', '2026-11-01', '2026-11-01', '%s', 'default'),",
    "('i1', 'IIII', '2026-10-18', '2026-10-18', '%s', 'default'),",
    "('i2', 'IIII', '2026-10-19', NULL, '%s', 'default')"
  ), sc, u, u, u, u, u, later, u, u)
  DBI::dbExecute(conn, sql_log)
  if (streams) {
    DBI::dbExecute(conn, sprintf(
      "CREATE TABLE %s.streams (watershed_group_code varchar(4) NOT NULL)", sc
    ))
    DBI::dbExecute(conn, sprintf(paste(
      "INSERT INTO %s.streams VALUES",
      "('AAAA'), ('AAAA'), ('BBBB'), ('DDDD'), ('FFFF'), ('HHHH'), ('IIII')"
    ), sc))
  }
  sc
}

# A scratch world: an Rscript stub recording every call, and the dirs the
# driver writes logs and per-job files into.
finish_world <- function(env = parent.frame()) {
  d <- withr::local_tempdir(.local_envir = env)
  for (sub in c("bin", "logs")) dir.create(file.path(d, sub))
  p <- file.path(d, "bin", "Rscript")
  writeLines(c("#!/bin/sh", sprintf('echo "$*" >> "%s/rscript_calls"', d), "exit 0"), p)
  Sys.chmod(p, "755")
  d
}

rscript_calls <- function(world) {
  p <- file.path(world, "rscript_calls")
  if (file.exists(p)) readLines(p) else character(0)
}

# Run `body` with both libs sourced, the driver's pool functions extracted
# from it as pool_probe.sh does, and the driver's globals set.
run_finish_sh <- function(world, schema, body) {
  script <- file.path(world, "run.sh")
  drv <- shQuote(finish_driver())
  writeLines(c(
    "set -euo pipefail",
    sprintf("source %s", shQuote(finish_hosts_lib())),
    sprintf("source %s", shQuote(finish_lib())),
    sprintf("source %s", shQuote(finish_phases_lib())),
    sprintf("source %s", shQuote(finish_recompute_lib())),
    sprintf("eval \"$(sed -n '/^csv_lines() {/p' %s)\"", drv),
    sprintf("eval \"$(sed -n '/^csv_count() {/p' %s)\"", drv),
    sprintf("eval \"$(awk '/^recompute_one\\(\\)/,/^}/' %s)\"", drv),
    sprintf("eval \"$(awk '/^recompute_order\\(\\)/,/^}/' %s)\"", drv),
    sprintf("eval \"$(awk '/^run_recompute_pool\\(\\)/,/^}/' %s)\"", drv),
    sprintf("SCHEMA=%s; RUN_UID=%s; CONFIG=default; TS=T0", schema, finish_uid),
    sprintf("LOG_DIR=%s; REPO_ROOT=%s; RECOMPUTE_JOBS=2",
            shQuote(file.path(world, "logs")), shQuote(world)),
    "RECOMPUTE_FAIL=0; RECOMPUTE_FAIL_STAGE=''; RUN_INCOMPLETE=0",
    body
  ), script)
  out <- withr::with_envvar(
    c(PATH = paste(file.path(world, "bin"), Sys.getenv("PATH"), sep = ":")),
    suppressWarnings(system2(hosts_bash(), script, stdout = TRUE, stderr = TRUE))
  )
  list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
}

# The value a `name=<csv>` line printed by a test body carries.
printed <- function(r, name) {
  m <- regmatches(r$out, regexpr(sprintf("%s=[A-Z,]*", name), r$out))
  if (length(m) == 0L) NA_character_ else sub("^[^=]*=", "", m)
}

cov_body <- function(expected, signals = "") {
  c(
    sprintf("run_coverage %s %s", shQuote(expected), shQuote(signals)),
    paste0("echo \"STATE=$COV_STATE\"; echo \"REC=$COV_RECOMPUTE\"; ",
           "echo \"NOROWS=$COV_NOROWS\"; echo \"STALE=$COV_STALE\"; ",
           "echo \"LOST=$COV_LOST\"; echo \"MISSING=$COV_MISSING\"")
  )
}

test_that("coverage splits the run's groups by what this run built", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  r <- run_finish_sh(w, sc, cov_body("AAAA,BBBB,CCCC,DDDD,EEEE,GGGG,HHHH,IIII"))
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(printed(r, "REC"), "AAAA,BBBB")
  expect_identical(printed(r, "NOROWS"), "CCCC,GGGG")
  # A group's NEWEST log row decides: HHHH was rebuilt by a later run, and
  # IIII's newest build under this uid never closed.
  expect_identical(printed(r, "STALE"), "DDDD,HHHH,IIII")
  expect_identical(printed(r, "LOST"), "EEEE")
  expect_identical(printed(r, "MISSING"), "CCCC,DDDD,EEEE,GGGG,HHHH,IIII")
  # FFFF has rows and is not a run group: it is in no class.
  expect_false(grepl("FFFF", r$out))
})

test_that("a done signal admits a group with rows and no closed log row", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  r <- run_finish_sh(w, sc, cov_body("AAAA,DDDD", "DDDD"))
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(printed(r, "REC"), "AAAA,DDDD")
  expect_identical(printed(r, "MISSING"), "")
})

test_that("a persist with no streams table is unknown, never 'nothing has rows'", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn, streams = FALSE)
  w <- finish_world()
  r <- run_finish_sh(w, sc, c(
    "rc=0; run_coverage AAAA,CCCC '' || rc=$?",
    "echo \"RC=$rc STATE=$COV_STATE\"; echo \"NOROWS=$COV_NOROWS\""
  ))
  expect_match(r$out, "RC=1 STATE=unknown", fixed = TRUE)
  expect_identical(printed(r, "NOROWS"), "")
})

test_that("--recompute-only's expected set is every group with a log row for the run", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  r <- run_finish_sh(w, sc, "echo \"EXP=$(run_expected_from_log)\"")
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(printed(r, "EXP"), "AAAA,BBBB,CCCC,EEEE,HHHH,IIII")
})

test_that("one missing group: the rest are recomputed and compared, and the run exits non-zero naming it", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  r <- run_finish_sh(w, sc, "run_finish AAAA,BBBB,CCCC ''")
  expect_equal(r$status, 1L, info = r$out)
  calls <- rscript_calls(w)
  recomputed <- sort(sub(
    "^data-raw/wsg_recompute_one\\.R ([A-Z]{4}) default$", "\\1",
    grep("wsg_recompute_one", calls, value = TRUE)
  ))
  expect_identical(recomputed, c("AAAA", "BBBB"))
  compare <- grep("study_area_compare", calls, value = TRUE)
  expect_length(compare, 1L)
  expect_match(compare, " AAAA,BBBB default$")
  expect_match(r$out, "were NOT recomputed or compared: CCCC", fixed = TRUE)
  expect_match(r$out, "--recompute-only --run-uid=20261018_000000-0000abcd", fixed = TRUE)
  expect_match(r$out, "LNK_GUARD_DOWNSTREAM=warn", fixed = TRUE)
  # The re-model gates nothing; the recompute settles on final access (#349).
  expect_match(r$out, "LNK_GUARD_DOWNSTREAM=warn LNK_HABITAT_GATE=0", fixed = TRUE)
  expect_match(r$out, "study_area_run INCOMPLETE", fixed = TRUE)
  cov <- utils::read.delim(file.path(w, "logs", "T0_coverage.tsv"), colClasses = "character")
  expect_identical(cov$class[order(cov$wsg)], c("recompute", "recompute", "no_rows"))
})

test_that("a missing group in a kept host's bucket defers to kept_hosts.tsv, the rest are re-modelled", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  # Host a is held: whatever its measured state, its groups are settled per
  # kept_hosts.tsv first. Host b was released, so its bucket is re-modelled.
  r <- run_finish_sh(w, sc, c(
    "HOST_ARR=(a b); HOST_BUCKET[a]=CCCC,DDDD; HOST_HOLD[a]=1",
    "HOST_BUCKET[b]=GGGG; HOST_HOLD[b]=0",
    "RUN_LABEL=prov-246",
    "run_finish AAAA,CCCC,DDDD,GGGG ''"
  ))
  expect_equal(r$status, 1L, info = r$out)
  expect_match(r$out, "re-model only what is still missing: CCCC,DDDD", fixed = TRUE)
  expect_match(r$out, "Re-model each of these under this run_uid: GGGG", fixed = TRUE)
  expect_false(grepl("do NOT re-model", r$out, fixed = TRUE))
  expect_match(r$out, "LNK_RUN_LABEL=prov-246", fixed = TRUE)
  expect_match(r$out, "--run-label=prov-246 --wsgs=", fixed = TRUE)
})

test_that("--recompute-only lists the groups an earlier kept_hosts.tsv names apart", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  r <- run_finish_sh(w, sc, c(
    "HOST_ARR=(); KEPT_TSV_GROUPS=CCCC",
    "run_finish AAAA,CCCC,GGGG ''"
  ))
  expect_equal(r$status, 1L, info = r$out)
  expect_match(r$out, "re-model only what is still missing: CCCC", fixed = TRUE)
  expect_match(r$out, "Re-model each of these under this run_uid: GGGG", fixed = TRUE)
})

test_that("a failed compare still reaches the report, which names the missing groups", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  writeLines(c(
    "#!/bin/sh", sprintf('echo "$*" >> "%s/rscript_calls"', w),
    'case "$*" in *study_area_compare*) exit 1 ;; esac', "exit 0"
  ), file.path(w, "bin", "Rscript"))
  r <- run_finish_sh(w, sc, "run_finish AAAA,BBBB,CCCC ''")
  expect_equal(r$status, 1L, info = r$out)
  expect_match(r$out, "compare failed", fixed = TRUE)
  expect_match(r$out, "LNK_RUN_UID=20261018_000000-0000abcd", fixed = TRUE)
  expect_match(r$out, "were NOT recomputed or compared: CCCC", fixed = TRUE)
})

test_that("--recompute-only refuses a config the run was not built with", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  ok <- run_finish_sh(w, sc, "run_config_check")
  expect_equal(ok$status, 0L, info = ok$out)
  bad <- run_finish_sh(w, sc, "CONFIG=bcfishpass; run_config_check")
  expect_equal(bad$status, 1L)
  expect_match(bad$out, "built with config 'default', not --config=bcfishpass", fixed = TRUE)
  DBI::dbExecute(conn, sprintf(
    "UPDATE %s.log SET config_name = 'default_tuned' WHERE run_id = 'b'", sc
  ))
  mixed <- run_finish_sh(w, sc, "run_config_check")
  expect_equal(mixed$status, 1L)
  expect_match(mixed$out, "'default,default_tuned'", fixed = TRUE)
})

test_that("a full run expects every bucket less SKIPs no host finished, with every host's signals", {
  skip_if_no_finish_lib()
  w <- finish_world()
  r <- run_finish_sh(w, "unused", c(
    "DISP_BUCKET=AAAA,BBBB,SSSS; HOST_ARR=(a b)",
    "HOST_BUCKET[a]=CCCC,DDDD; HOST_BUCKET[b]=EEEE,TTTT",
    "ACC_FINISHED[dispatcher]=AAAA; ACC_DONE_LOG[dispatcher]=BBBB",
    "ACC_SKIP[dispatcher]=SSSS; ACC_SKIP[a]=EEEE; ACC_SKIP[b]=TTTT",
    "HOST_BUCKET_DONE[a]=CCCC; HOST_BUCKET_DONE[b]=EEEE",
    "run_expected_from_hosts",
    "echo \"EXP=$RUN_EXPECT\"; echo \"SIG=$RUN_SIGNALS\"; echo \"SKIP=$RUN_SKIP\""
  ))
  expect_equal(r$status, 0L, info = r$out)
  # EEEE was SKIPped by a, which does not run it, and finished by b: kept.
  expect_identical(printed(r, "EXP"), "AAAA,BBBB,CCCC,DDDD,EEEE")
  expect_identical(printed(r, "SIG"), "AAAA,BBBB,CCCC,EEEE")
  expect_identical(printed(r, "SKIP"), "SSSS,TTTT")
  expect_match(r$out, "WARN: SKIPped by a host", fixed = TRUE)
})

test_that("no group with rows from this run: no recompute, no compare, and it says why", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  r <- run_finish_sh(w, sc, "run_finish CCCC,DDDD ''")
  expect_equal(r$status, 1L, info = r$out)
  calls <- rscript_calls(w)
  expect_length(grep("wsg_recompute_one|study_area_compare|barriers_views_build", calls), 0L)
  expect_match(r$out, "No run group has rows from a build this run finished", fixed = TRUE)
  expect_match(r$out, "no rows:                         CCCC", fixed = TRUE)
  expect_match(r$out, "an earlier run's or partial rows: DDDD", fixed = TRUE)
})

test_that("accounting short but coverage complete says so, and names no group to re-run", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  r <- run_finish_sh(w, sc, "RUN_INCOMPLETE=1; run_finish AAAA,BBBB ''")
  expect_equal(r$status, 1L, info = r$out)
  expect_match(r$out, "did not cover its whole bucket", fixed = TRUE)
  expect_match(r$out, "recompute and the\n  compare above cover them all", info = r$out)
  expect_length(grep("wsg_recompute_one", rscript_calls(w)), 2L)
})

test_that("a complete run recomputes every group and exits 0", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  r <- run_finish_sh(w, sc, "run_finish AAAA,BBBB ''")
  expect_equal(r$status, 0L, info = r$out)
  expect_match(r$out, "study_area_run done", fixed = TRUE)
  expect_length(grep("wsg_recompute_one", rscript_calls(w)), 2L)
})

phase_rows <- function(w) {
  utils::read.delim(file.path(w, "logs", "T0_phases.tsv"), colClasses = "character",
                    quote = "", na.strings = character(), comment.char = "")
}

test_that("a complete run writes its tail's phase rows and prints them before the end (link#375)", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  r <- run_finish_sh(w, sc, c('phases_init "$LOG_DIR/T0_phases.tsv"', "run_finish AAAA,BBBB ''"))
  expect_equal(r$status, 0L, info = r$out)
  p <- phase_rows(w)
  expect_equal(p$phase, c("coverage", "views", "recompute", "compare"))
  expect_true(all(p$status == "ok"))
  expect_true(all(p$run_uid == finish_uid))
  expect_equal(p$groups, c("2", "", "2", "2"))
  expect_true(all(nzchar(p$start_utc) & nzchar(p$end_utc)))
  expect_match(r$out, "critical path: [0-9.]+ min")
  expect_lt(regexpr("critical path", r$out), regexpr("study_area_run done", r$out))
})

test_that("no group with rows from this run: coverage failed, the rest skipped, report before the exit (link#375)", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  r <- run_finish_sh(w, sc, c('phases_init "$LOG_DIR/T0_phases.tsv"', "run_finish CCCC,DDDD ''"))
  expect_equal(r$status, 1L, info = r$out)
  p <- phase_rows(w)
  expect_equal(p$phase, c("coverage", "views", "recompute", "compare"))
  expect_equal(p$status, c("failed", "skipped", "skipped", "skipped"))
  expect_equal(p$start_utc[2:4], c("", "", ""))
  expect_match(r$out, "phases (", fixed = TRUE)
  expect_lt(regexpr("phases (", r$out, fixed = TRUE),
            regexpr("study_area_run INCOMPLETE", r$out, fixed = TRUE))
})

test_that("the driver refuses --run-uid / --wsgs without --recompute-only, and dispatch flags with it", {
  skip_if_no_finish_lib()
  run_drv <- function(...) {
    out <- suppressWarnings(system2(hosts_bash(), c(shQuote(finish_driver()), "--config=bcfishpass", ...),
                                    stdout = TRUE, stderr = TRUE))
    list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
  }
  r <- run_drv(paste0("--run-uid=", finish_uid))
  expect_equal(r$status, 1L)
  expect_match(r$out, "--run-uid= is for --recompute-only", fixed = TRUE)
  r <- run_drv("--wsgs=AAAA")
  expect_equal(r$status, 1L)
  expect_match(r$out, "--wsgs= is for --recompute-only", fixed = TRUE)
  r <- run_drv("--recompute-only")
  expect_equal(r$status, 1L)
  expect_match(r$out, "needs --run-uid=", fixed = TRUE)
  r <- run_drv("--recompute-only", "--run-uid=20261018-bad")
  expect_equal(r$status, 1L)
  expect_match(r$out, "--run-uid= must look like", fixed = TRUE)
  r <- run_drv("--recompute-only", paste0("--run-uid=", finish_uid), "--focal=ADMS")
  expect_equal(r$status, 1L)
  expect_match(r$out, "--recompute-only takes no --focal", fixed = TRUE)
  r <- run_drv("--recompute-only", paste0("--run-uid=", finish_uid), "--wsgs=ADMS,bulk")
  expect_equal(r$status, 1L)
  expect_match(r$out, "--wsgs= takes comma-separated", fixed = TRUE)
})

# --- the run's groups, recorded when the buckets resolve (link#358) ---------

test_that("run_wsgs_write records every host's bucket, then each host's SKIPs once accounted", {
  skip_if_no_finish_lib()
  w <- finish_world()
  tsv <- file.path(w, "logs", "T0_run_wsgs.tsv")
  set_buckets <- c(
    "DISP_BUCKET=AAAA,SSSS; HOST_ARR=(job1 job2)",
    "HOST_BUCKET[job1]=CCCC,DDDD; HOST_BUCKET[job2]=DDDD,EEEE"
  )
  r <- run_finish_sh(w, "unused", c(set_buckets, sprintf("run_wsgs_write %s", shQuote(tsv))))
  expect_equal(r$status, 0L, info = r$out)
  x <- utils::read.delim(tsv, colClasses = "character")
  expect_identical(names(x), c("wsg", "host", "skip", "run_uid", "bucket_mode"))
  # DDDD is in two buckets: one row per host, as dispatched.
  expect_identical(paste(x$host, x$wsg), c(
    "dispatcher AAAA", "dispatcher SSSS", "job1 CCCC", "job1 DDDD", "job2 DDDD", "job2 EEEE"
  ))
  expect_true(all(x$skip == "unknown"))
  expect_true(all(x$run_uid == finish_uid))
  # The bucket mode (link#361) defaults to closure and follows BUCKET_MODE.
  expect_true(all(x$bucket_mode == "closure"))
  r <- run_finish_sh(w, "unused", c(set_buckets, "BUCKET_MODE=exact",
                                    sprintf("run_wsgs_write %s", shQuote(tsv))))
  expect_equal(r$status, 0L, info = r$out)
  expect_true(all(utils::read.delim(tsv, colClasses = "character")$bucket_mode == "exact"))

  # After accounting: a host's SKIPs are yes, the rest no; a host whose
  # accounting never ran stays unknown.
  r <- run_finish_sh(w, "unused", c(
    set_buckets,
    "ACC_SKIP[dispatcher]=SSSS; ACC_SKIP[job1]=''",
    sprintf("run_wsgs_write %s", shQuote(tsv))
  ))
  expect_equal(r$status, 0L, info = r$out)
  x <- utils::read.delim(tsv, colClasses = "character")
  expect_identical(x$skip, c("no", "yes", "no", "no", "unknown", "unknown"))
})

test_that("run_expected_from_file reads the run's groups less SKIPs, and refuses another run's file", {
  skip_if_no_finish_lib()
  w <- finish_world()
  tsv <- file.path(w, "logs", "T0_run_wsgs.tsv")
  rows <- function(uid = finish_uid, first = "AAAA") {
    c(
      "wsg\thost\tskip\trun_uid",
      sprintf("%s\tdispatcher\tno\t%s", first, uid),
      sprintf("SSSS\tdispatcher\tyes\t%s", uid),
      sprintf("DDDD\tjob1\tunknown\t%s", uid),
      sprintf("DDDD\tjob2\tyes\t%s", uid),
      sprintf("TTTT\tjob2\tyes\t%s", uid)
    )
  }
  read_it <- function() {
    run_finish_sh(w, "unused", sprintf(
      "rc=0; EXP=$(run_expected_from_file %s) || rc=$?; echo \"EXP=$EXP\"; echo \"RC=$rc\"",
      shQuote(tsv)
    ))
  }
  writeLines(rows(), tsv)
  r <- read_it()
  # SSSS and TTTT were SKIPped wherever they ran; DDDD was not, by job1.
  expect_identical(printed(r, "EXP"), "AAAA,DDDD")
  expect_match(r$out, "RC=0", fixed = TRUE)

  # The five-column file link#361 writes (bucket_mode appended) reads the same.
  writeLines(c(paste0(rows()[1], "\tbucket_mode"), paste0(rows()[-1], "\texact")), tsv)
  r <- read_it()
  expect_identical(printed(r, "EXP"), "AAAA,DDDD")
  expect_match(r$out, "RC=0", fixed = TRUE)

  writeLines(rows(uid = "20261101_000000-0000beef"), tsv)
  r <- read_it()
  expect_match(r$out, "RC=1", fixed = TRUE)
  expect_match(r$out, "another run_uid", fixed = TRUE)

  # A value that is not a group code never reaches the SQL coverage builds.
  writeLines(rows(first = "AA'A"), tsv)
  expect_match(read_it()$out, "RC=1", fixed = TRUE)

  writeLines(c("wsg\thost", "AAAA\tdispatcher"), tsv)
  expect_match(read_it()$out, "RC=1", fixed = TRUE)

  unlink(tsv)
  r <- read_it()
  expect_match(r$out, "RC=2", fixed = TRUE)
  expect_identical(printed(r, "EXP"), "")
})

ro_file <- function(w) file.path(w, "logs", "20261018_000000_run_wsgs.tsv")

test_that("--recompute-only names a group that failed on a cloud host, from the run's run_wsgs.tsv", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  # GGGG ran on job1 and failed there: no log row on the dispatcher, no rows.
  writeLines(c(
    "wsg\thost\tskip\trun_uid",
    sprintf("AAAA\tdispatcher\tno\t%s", finish_uid),
    sprintf("BBBB\tdispatcher\tno\t%s", finish_uid),
    sprintf("GGGG\tjob1\tunknown\t%s", finish_uid)
  ), ro_file(w))
  r <- run_finish_sh(w, sc, c(
    "run_expected_recompute_only ''; echo \"EXP=$RO_EXPECT\"",
    "run_finish \"$RO_EXPECT\" ''"
  ))
  expect_equal(r$status, 1L, info = r$out)
  # The file, and every group with a log row for the run (nothing dropped).
  expect_identical(printed(r, "EXP"), "AAAA,BBBB,CCCC,EEEE,GGGG,HHHH,IIII")
  expect_match(r$out, "the 3 in ", fixed = TRUE)
  expect_match(r$out, "4 more with a", fixed = TRUE)
  expect_match(r$out, "no rows:                         CCCC,GGGG", fixed = TRUE)
  expect_match(r$out, "Re-model each of these under this run_uid: CCCC,EEEE,GGGG,HHHH,IIII",
               fixed = TRUE)
})

test_that("--recompute-only falls back to the log for a run with no run_wsgs.tsv, and --wsgs= wins", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  r <- run_finish_sh(w, sc, "run_expected_recompute_only ''; echo \"EXP=$RO_EXPECT\"")
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(printed(r, "EXP"), "AAAA,BBBB,CCCC,EEEE,HHHH,IIII")
  expect_match(r$out, "pass the run's groups with --wsgs=", fixed = TRUE)

  writeLines(c("wsg\thost\tskip\trun_uid",
               sprintf("GGGG\tjob1\tno\t%s", finish_uid)), ro_file(w))
  r <- run_finish_sh(w, sc, "run_expected_recompute_only AAAA,BBBB; echo \"EXP=$RO_EXPECT\"; echo \"KNOWN=$RO_RUN_KNOWN\"")
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(printed(r, "EXP"), "AAAA,BBBB")
  expect_match(r$out, "KNOWN=1")
  # Left out: the log's other groups and the file's GGGG.
  expect_match(r$out, "leave(s)? out 5 group", info = r$out)
  expect_match(r$out, "CCCC,EEEE,GGGG,HHHH,IIII", fixed = TRUE)

  # Another run's file stops a bare --recompute-only, and only warns beside --wsgs=.
  writeLines(c("wsg\thost\tskip\trun_uid",
               "GGGG\tjob1\tno\t20261101_000000-0000beef"), ro_file(w))
  r <- run_finish_sh(w, sc, "run_expected_recompute_only ''")
  expect_equal(r$status, 1L, info = r$out)
  expect_match(r$out, "FATAL", fixed = TRUE)
  r <- run_finish_sh(w, sc, "run_expected_recompute_only AAAA; echo \"EXP=$RO_EXPECT\"; echo \"KNOWN=$RO_RUN_KNOWN\"")
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(printed(r, "EXP"), "AAAA")
  expect_match(r$out, "KNOWN=0")
})

# --- a consolidate that refuses one source (link#358) -----------------------

cons_tsv <- function(w, rows) {
  p <- file.path(w, "logs", "T0_consolidate.tsv")
  writeLines(c("host\tok\tstage\tgroups", rows), p)
  p
}

cons_setup <- c(
  paste("HOST_ARR=(a b c); CY_IP[a]=ip-a; CY_IP[b]=ip-b; CY_IP[c]=ip-c;",
        "HOST_SSH[a]=cypher@ip-a; HOST_SSH[b]=cypher@ip-b; HOST_SSH[c]=cypher@ip-c"),
  "HOST_BUCKET[a]=CCCC,DDDD; HOST_BUCKET[b]=EEEE; HOST_BUCKET[c]=FFFF",
  # c reported nothing, so it was never a source.
  "HOST_BUCKET_DONE[a]=CCCC,DDDD; HOST_BUCKET_DONE[b]=EEEE; HOST_BUCKET_DONE[c]=''"
)

test_that("consolidate_outcomes names a refused source and keeps its groups out of the signals", {
  skip_if_no_finish_lib()
  w <- finish_world()
  p <- cons_tsv(w, c("cypher@ip-a\tFALSE\tdest_log_newer\tDDDD",
                     "cypher@ip-b\tTRUE\tcomplete\t"))
  r <- run_finish_sh(w, "unused", c(
    cons_setup,
    sprintf("consolidate_outcomes %s", shQuote(p)),
    "echo \"FAILED=$CONS_FAILED\"; echo \"EXCL=$CONS_EXCLUDED\"; echo \"STAGE=${HOST_CONS_FAIL[a]}\"",
    "echo \"BSTAGE=${HOST_CONS_FAIL[b]:-none}\"",
    # DDDD was SKIPped by the dispatcher and finished by a: it stays expected.
    "DISP_BUCKET=AAAA,DDDD; ACC_FINISHED[dispatcher]=AAAA; ACC_SKIP[dispatcher]=DDDD",
    "run_expected_from_hosts; echo \"SIG=$RUN_SIGNALS\"; echo \"EXP=$RUN_EXPECT\""
  ))
  expect_equal(r$status, 0L, info = r$out)
  expect_match(r$out, "FAILED=a\n", fixed = TRUE)
  expect_identical(printed(r, "EXCL"), "CCCC,DDDD")
  expect_match(r$out, "STAGE=dest_log_newer", fixed = TRUE)
  expect_match(r$out, "BSTAGE=none", fixed = TRUE)
  expect_match(r$out, "cy[a]: consolidate failed at stage dest_log_newer", fixed = TRUE)
  expect_match(r$out, "DDDD", fixed = TRUE)
  # The refused host's bucket is no finish signal; it is still expected.
  expect_identical(printed(r, "SIG"), "AAAA,EEEE")
  expect_identical(printed(r, "EXP"), "AAAA,CCCC,DDDD,EEEE,FFFF")
})

test_that("consolidate_outcomes refuses a record that does not account for every source", {
  skip_if_no_finish_lib()
  w <- finish_world()
  p <- cons_tsv(w, "cypher@ip-a\tFALSE\tdest_copy\t")
  r <- run_finish_sh(w, "unused", c(
    cons_setup,
    sprintf("rc=0; consolidate_outcomes %s || rc=$?; echo \"RC=$rc\"", shQuote(p))
  ))
  expect_match(r$out, "RC=1", fixed = TRUE)
  expect_match(r$out, "cy[b]", fixed = TRUE)
  r <- run_finish_sh(w, "unused", c(
    cons_setup,
    "rc=0; consolidate_outcomes /nonexistent/T0_consolidate.tsv || rc=$?; echo \"RC=$rc\""
  ))
  expect_match(r$out, "RC=1", fixed = TRUE)
})

test_that("a refused source's groups are not recomputed; the others are, and the run exits non-zero", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  # BBBB came from host a, whose consolidate was refused; its rows here, and
  # its closed log row, belong to some other copy. AAAA came from elsewhere.
  r <- run_finish_sh(w, sc, c(
    "HOST_ARR=(a); HOST_BUCKET[a]=BBBB; HOST_HOLD[a]=1",
    "run_finish AAAA,BBBB '' BBBB"
  ))
  expect_equal(r$status, 1L, info = r$out)
  calls <- rscript_calls(w)
  recomputed <- sub("^data-raw/wsg_recompute_one\\.R ([A-Z]{4}) default$", "\\1",
                    grep("wsg_recompute_one", calls, value = TRUE))
  expect_identical(recomputed, "AAAA")
  expect_match(grep("study_area_compare", calls, value = TRUE), " AAAA default$")
  expect_match(r$out, "not consolidated (its host's consolidate failed): BBBB", fixed = TRUE)
  expect_match(r$out, "re-model only what is still missing: BBBB", fixed = TRUE)
  cov <- utils::read.delim(file.path(w, "logs", "T0_coverage.tsv"), colClasses = "character")
  expect_identical(cov$class[order(cov$wsg)], c("recompute", "not_consolidated"))
})

# The consolidate program's outcome writer is pinned in test-study_area_legs.R
# ("the consolidate program is what consolidate_outcomes reads"): since
# link#369 it lives in study_area_legs.sh, one call per host.

test_that("the driver records the run's groups before any spend and hands run_finish the excluded set", {
  # Structural: the full-run path needs cloud hosts, so no test executes it.
  # These pin the wiring the lib tests above rely on (link#358, link#369).
  skip_if_no_finish_lib()
  drv <- readLines(finish_driver())
  legs <- readLines(normalizePath(testthat::test_path("..", "..", "data-raw", "study_area_legs.sh")))
  first_write <- grep('^run_wsgs_write "\\$RUN_WSGS_TSV"$', drv)
  spin <- grep("=== spin cyphers", drv, fixed = TRUE)
  accounting <- grep("=== dispatcher completeness (database) ===", drv, fixed = TRUE)
  expect_length(first_write, 1L)
  expect_lt(first_write, spin[1])
  rewrite <- grep('^run_wsgs_write "\\$RUN_WSGS_TSV" \\\\$', drv)
  expect_length(rewrite, 1L)
  expect_gt(rewrite, accounting)
  # Each host's SKIPs are recorded as soon as it is accounted.
  expect_length(grep('  run_wsgs_write "$RUN_WSGS_TSV" \\', legs, fixed = TRUE), 1L)
  expect_length(grep('^run_finish "\\$RUN_EXPECT" "\\$RUN_SIGNALS" "\\$\\{CONS_EXCLUDED:-\\}"$', drv), 1L)
  expect_length(grep('  elif consolidate_outcomes "$tsv" "$ws" && [ -n "${HOST_CONS_FAIL[$ws]:-}" ]; then',
                     legs, fixed = TRUE), 1L)
  expect_length(grep("run_expected_recompute_only \"$WSGS_ARG\" || exit 1", drv, fixed = TRUE), 1L)
  expect_length(grep("  run_finish \"$RO_EXPECT\" \"\" \"$RO_EXCLUDED\"", drv, fixed = TRUE), 1L)
  expect_length(grep("[ -z \"${CONS_FAILED:-}\" ] || RUN_INCOMPLETE=1", drv, fixed = TRUE), 1L)
  # The state record goes in_flight before the copy, and is rewritten once
  # the copy has an outcome.
  writes <- grep('consolidate_state_write "$CONS_STATE"', legs, fixed = TRUE)
  copy <- grep(".legs_consolidate_r \"$src\" \"$tsv\"", legs, fixed = TRUE)
  expect_length(writes, 2L)
  expect_length(copy, 1L)
  expect_lt(writes[1], copy)
  expect_gt(writes[2], copy)
  expect_match(legs[writes[1] - 2L], "HOST_CONS_STATE[$ws]=in_flight", fixed = TRUE)
})

state_file <- function(w) file.path(w, "logs", "20261018_000000_consolidate_state.tsv")

test_that("consolidate_state_write records in_flight before, then ok or the failed stage", {
  skip_if_no_finish_lib()
  w <- finish_world()
  p <- state_file(w)
  r <- run_finish_sh(w, "unused", c(
    cons_setup,
    sprintf("consolidate_state_write %s in_flight; cp %s %s.before", shQuote(p), shQuote(p), shQuote(p)),
    "HOST_CONS_FAIL[a]=dest_copy",
    sprintf("consolidate_state_write %s ok", shQuote(p))
  ))
  expect_equal(r$status, 0L, info = r$out)
  before <- utils::read.delim(paste0(p, ".before"), colClasses = "character")
  expect_identical(names(before), c("wsg", "workspace", "state", "run_uid", "state_utc"))
  # c reported nothing, so it was never a source and has no rows.
  expect_identical(paste(before$workspace, before$wsg, before$state),
                   c("a CCCC in_flight", "a DDDD in_flight", "b EEEE in_flight"))
  after <- utils::read.delim(p, colClasses = "character")
  expect_identical(after$state, c("failed:dest_copy", "failed:dest_copy", "ok"))
  expect_true(all(after$run_uid == finish_uid))
})

test_that("--recompute-only keeps every group not consolidated ok out until --wsgs= names them", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  # BBBB's host failed; ZZZZ's never finished (R died mid-copy); ZZZZ is in
  # no other record, so only the union names it.
  writeLines(c("wsg\tworkspace\tstate\trun_uid",
               sprintf("AAAA\tb\tok\t%s", finish_uid),
               sprintf("BBBB\ta\tfailed:dest_copy\t%s", finish_uid),
               sprintf("ZZZZ\tc\tin_flight\t%s", finish_uid)), state_file(w))
  r <- run_finish_sh(w, sc, c(
    "run_expected_recompute_only ''; echo \"EXCL=$RO_EXCLUDED\"; echo \"EXP=$RO_EXPECT\"",
    "run_finish \"$RO_EXPECT\" '' \"$RO_EXCLUDED\""
  ))
  expect_equal(r$status, 1L, info = r$out)
  expect_identical(printed(r, "EXCL"), "BBBB,ZZZZ")
  expect_match(printed(r, "EXP"), "ZZZZ", fixed = TRUE)
  recomputed <- sub("^data-raw/wsg_recompute_one\\.R ([A-Z]{4}) default$", "\\1",
                    grep("wsg_recompute_one", rscript_calls(w), value = TRUE))
  expect_false(any(c("BBBB", "ZZZZ") %in% recomputed))
  expect_true("AAAA" %in% recomputed)
  expect_match(r$out, "not consolidated:                BBBB,ZZZZ", fixed = TRUE)

  r <- run_finish_sh(w, sc, "run_expected_recompute_only AAAA,BBBB; echo \"EXCL=$RO_EXCLUDED\"")
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(printed(r, "EXCL"), "")

  # Another run's record stops a bare --recompute-only.
  writeLines(c("wsg\tworkspace\tstate\trun_uid", "BBBB\ta\tok\t20261101_000000-0000beef"),
             state_file(w))
  r <- run_finish_sh(w, sc, "run_expected_recompute_only ''")
  expect_equal(r$status, 1L, info = r$out)
  expect_match(r$out, "not this run's consolidate record", fixed = TRUE)

  # No record: the run never reached consolidate; nothing is excluded.
  unlink(state_file(w))
  r <- run_finish_sh(w, sc, "run_expected_recompute_only ''; echo \"EXCL=$RO_EXCLUDED\"")
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(printed(r, "EXCL"), "")
})

test_that("a failed host's finished group outside its bucket is still classed not_consolidated", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  r <- run_finish_sh(w, sc, "run_finish AAAA '' BBBB")
  expect_equal(r$status, 1L, info = r$out)
  expect_match(r$out, "not consolidated (its host's consolidate failed): BBBB", fixed = TRUE)
})

test_that("a kept host's group finished outside its bucket is settled there, not re-modelled", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  # ZZZZ: finished by a outside its bucket, still on the kept host
  # (HOST_UNCONS, which kept_hosts.tsv writes), and excluded with a's bucket.
  r <- run_finish_sh(w, sc, c(
    "HOST_ARR=(a); HOST_BUCKET[a]=BBBB; HOST_HOLD[a]=1; HOST_UNCONS[a]=BBBB,ZZZZ",
    "run_finish AAAA '' BBBB,ZZZZ"
  ))
  expect_equal(r$status, 1L, info = r$out)
  expect_match(r$out, "re-model only what is still missing: BBBB,ZZZZ", fixed = TRUE)
  expect_false(grepl("Re-model each of these under this run_uid", r$out, fixed = TRUE))
})

test_that("run_coverage classes an excluded group even when the expected set lacks it", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  r <- run_finish_sh(w, sc, c(
    "run_coverage AAAA '' BBBB",
    "echo \"REC=$COV_RECOMPUTE\"; echo \"UNCONS=$COV_UNCONS\"; echo \"MISSING=$COV_MISSING\""
  ))
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(printed(r, "REC"), "AAAA")
  expect_identical(printed(r, "UNCONS"), "BBBB")
  expect_identical(printed(r, "MISSING"), "BBBB")
})

# --- a group whose statement hit the bound (link#371) -----------------------

# The run's host logs are named for the run_uid's timestamp, which is TS in a
# full run and an earlier TS under --recompute-only.
run_log <- function(w, host, lines) {
  writeLines(lines, file.path(w, "logs", sprintf("20261018_000000_run_%s.log", host)))
}

test_that("run_timeouts names the missing groups whose statement hit the bound, from every host's log", {
  skip_if_no_finish_lib()
  w <- finish_world()
  run_log(w, "local", c(
    "[wsg_run_one] OKAN statement_timeout=30min",
    "[wsg_run_one] OKAN TIMEOUT after 30min: CREATE TEMP TABLE pg_temp.frs_near_river_walk AS SELECT 1",
    "[WARN] dispatcher WSG OKAN failed (continuing)",
    "[wsg_run_one] AAAA done in 1.0 min (persist=x)",
    # Cut after the digits (the last line read): a bare 30 is 30 ms to
    # Postgres, so it must not become the run's bound.
    "[wsg_run_one] BBBB statement_timeout=30"
  ))
  # Mid-line, as an R warning flushed without a newline leaves it (link#347).
  run_log(w, "job1", "  Could not find a column.[wsg_run_one] KTSU TIMEOUT after 30min: SELECT pg_sleep(3600)")
  # A log cut mid-glyph (a dropped session): bytes macOS sed refuses in a
  # UTF-8 locale, which under the driver's set -e would end the report.
  writeBin(c(charToRaw("[wsg_run_one] KTSU statement_timeout=30min\n"), as.raw(c(0xe2, 0x9c)),
             charToRaw("\n")), file.path(w, "logs", "20261018_000000_run_job2.log"))
  # Another run's log: never read.
  writeLines("[wsg_run_one] XXXX TIMEOUT after 30min: SELECT 1",
             file.path(w, "logs", "20261019_000000_run_local.log"))
  r <- run_finish_sh(w, "unused", c(
    "run_timeouts OKAN,KTSU,AAAA,XXXX; echo \"TO=$TIMED_OUT\"; printf '%s\\n' \"$TIMEOUT_LINES\"",
    "run_timeouts AAAA; echo \"NONE=[$TIMED_OUT][$TIMEOUT_LINES]\"; echo \"BOUND=[$RUN_BOUND]\"",
    "echo REACHED_END"
  ))
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(printed(r, "TO"), "KTSU,OKAN")
  expect_match(r$out, "OKAN (bound 30min): CREATE TEMP TABLE pg_temp.frs_near_river_walk AS SELECT 1",
               fixed = TRUE)
  expect_match(r$out, "KTSU (bound 30min): SELECT pg_sleep(3600)", fixed = TRUE)
  expect_match(r$out, "NONE=[][]", fixed = TRUE)
  expect_match(r$out, "BOUND=[30min]", fixed = TRUE)
  expect_match(r$out, "REACHED_END", fixed = TRUE)
  expect_false(grepl("XXXX (bound", r$out, fixed = TRUE))
})

test_that("run_timeouts leaves out a group its host then finished, on that host alone", {
  # A group its second try finished can still be missing here: its host was not
  # consolidated, or its rows were lost there (link#745). The bound is not why.
  skip_if_no_finish_lib()
  w <- finish_world()
  to <- function(g) sprintf("[wsg_run_one] %s TIMEOUT after 30min: SELECT 1", g)
  done <- function(g) sprintf("[wsg_run_one] %s done in 4.4 min (persist=x)", g)
  run_log(w, "job1", c(to("AAAA"), done("AAAA"), to("BBBB"), to("BBBB"), to("CCCC"),
                       # Finished, then cancelled: the last word is the cancel.
                       done("DDDD"), to("DDDD")))
  # Another host's build of the group says nothing of this one's.
  run_log(w, "job2", done("CCCC"))
  r <- run_finish_sh(w, "unused", c("run_timeouts AAAA,BBBB,CCCC,DDDD; echo \"TO=$TIMED_OUT\"", "echo REACHED_END"))
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(printed(r, "TO"), "BBBB,CCCC,DDDD")
  expect_match(r$out, "REACHED_END", fixed = TRUE)
})

test_that("the report names a missing group that timed out, and its statement", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  run_log(w, "local", "[wsg_run_one] CCCC TIMEOUT after 1min: SELECT pg_sleep(3600) -- LNK_TEST_STALL_WSG")
  r <- run_finish_sh(w, sc, "run_finish AAAA,BBBB,CCCC ''")
  expect_equal(r$status, 1L, info = r$out)
  expect_match(r$out, "statement bound hit:             CCCC", fixed = TRUE)
  # The re-model it prints is bounded too.
  expect_match(r$out, "PGOPTIONS='-c statement_timeout=30min'", fixed = TRUE)
  expect_match(r$out, "CCCC (bound 1min): SELECT pg_sleep(3600) -- LNK_TEST_STALL_WSG", fixed = TRUE)
})

test_that("the driver bounds a statement on both modelling legs and refuses a bad bound", {
  skip_if_no_finish_lib()
  drv <- readLines(finish_driver())
  # Structural: the legs need hosts to run. Between the run-buckets banner and
  # the wait, the bound is set once on the local leg and once in the ssh
  # string; the recompute leg is left to wsg_recompute_one.R's own SET.
  from <- grep("=== run buckets (DS-first) ===", drv, fixed = TRUE)
  to <- grep("host runs finished (per-WSG soft-fail", drv, fixed = TRUE)
  expect_length(from, 1L)
  expect_length(to, 1L)
  legs <- drv[from:to]
  legs <- legs[!grepl("^[[:space:]]*#", legs)]
  bound <- "statement_timeout=${STATEMENT_TIMEOUT_MIN}min"
  # The local leg sets it here; the ssh leg's command is built by
  # remote_leg_cmd (study_area_remote.sh, link#376), which the driver calls.
  expect_length(grep(bound, legs, fixed = TRUE), 1L)
  expect_length(grep("LNK_STATEMENT_TIMEOUT_MIN=", legs, fixed = TRUE), 1L)
  expect_length(grep('"$(remote_leg_cmd "$WS" "$B_SPACE")"', legs, fixed = TRUE), 1L)
  remote <- readLines(testthat::test_path("..", "..", "data-raw", "study_area_remote.sh"))
  leg_fn <- remote[grep("^remote_leg_cmd\\(\\) \\{", remote):length(remote)]
  leg_fn <- leg_fn[seq_len(which(leg_fn == "}")[1])]
  # ... and the minutes it asked for, which wsg_run_one.R checks it got.
  expect_length(grep("export LNK_STATEMENT_TIMEOUT_MIN='$STATEMENT_TIMEOUT_MIN'", leg_fn, fixed = TRUE), 1L)
  expect_length(grep("TEST HOOK:    LNK_TEST_STALL_WSG", drv, fixed = TRUE), 1L)
  expect_length(grep(paste0("export PGOPTIONS='-c ", bound, "'"), leg_fn, fixed = TRUE), 1L)
  rc_from <- grep("^recompute_one\\(\\) \\{", drv)
  rc_to <- rc_from + which(drv[-seq_len(rc_from)] == "}")[1]
  expect_length(rc_from, 1L)
  expect_length(grep("PGOPTIONS", drv[rc_from:rc_to], fixed = TRUE), 0L)
  expect_length(grep("echo \"  statement:", drv, fixed = TRUE), 1L)

  run_drv <- function(...) {
    out <- suppressWarnings(system2(hosts_bash(), c(shQuote(finish_driver()), "--config=bcfishpass", ...),
                                    stdout = TRUE, stderr = TRUE))
    list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
  }
  for (bad in c("0", "00", "abc", "", "-5", "1441", "1.5")) {
    r <- run_drv(paste0("--statement-timeout=", bad))
    expect_equal(r$status, 1L, info = bad)
    expect_match(r$out, "--statement-timeout", fixed = TRUE, info = bad)
  }
  r <- run_drv("--recompute-only", paste0("--run-uid=", finish_uid), "--statement-timeout=30")
  expect_equal(r$status, 1L)
  expect_match(r$out, "--recompute-only takes no", fixed = TRUE)
})

test_that("the TIMEOUT line wsg_run_one.R writes is the one run_timeouts reads", {
  skip_if_no_finish_lib()
  src <- readLines(testthat::test_path("..", "..", "data-raw", "wsg_run_one.R"))
  fmt <- regmatches(src, regexpr('"\\[wsg_run_one\\] %s TIMEOUT after %s: %s\\\\n"', src))
  expect_length(fmt, 1L)
  line <- sprintf(eval(parse(text = fmt)), "OKAN", "30min", "CREATE TEMP TABLE t AS SELECT 1")
  w <- finish_world()
  run_log(w, "local", sub("\n$", "", line))
  r <- run_finish_sh(w, "unused", "run_timeouts OKAN; printf '%s\\n' \"$TIMEOUT_LINES\"")
  expect_equal(r$status, 0L, info = r$out)
  expect_match(r$out, "OKAN (bound 30min): CREATE TEMP TABLE t AS SELECT 1", fixed = TRUE)
})

test_that("the printed re-model carries the bound the run's groups reported", {
  # --recompute-only takes no --statement-timeout, so the bound comes from the
  # run's own logs (code-check round 1).
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  run_log(w, "local", c(
    "[wsg_run_one] AAAA statement_timeout=2h",
    "[wsg_run_one] CCCC statement_timeout=2h",
    "[wsg_run_one] CCCC TIMEOUT after 2h: SELECT 1"
  ))
  r <- run_finish_sh(w, sc, "run_finish AAAA,BBBB,CCCC ''")
  expect_equal(r$status, 1L, info = r$out)
  expect_match(r$out, "PGOPTIONS='-c statement_timeout=2h'", fixed = TRUE)
  expect_match(r$out, "raise it for CCCC", fixed = TRUE)
  # The printed command is one command a shell parses, with the bound on it.
  out <- strsplit(r$out, "\n")[[1]]
  i <- grep("^    PGOPTIONS='", out)
  j <- grep("Rscript data-raw/wsg_run_one.R <WSG>", out, fixed = TRUE)
  expect_length(i, 1L)
  expect_length(j, 1L)
  cmd <- sub("<WSG>", "CCCC", out[i:j], fixed = TRUE)
  f <- file.path(w, "remodel.sh")
  writeLines(cmd, f)
  chk <- suppressWarnings(system2(hosts_bash(), c("-n", shQuote(f)), stdout = TRUE, stderr = TRUE))
  expect_null(attr(chk, "status"), info = paste(c(cmd, chk), collapse = "\n"))
  # One command: every line but the last continues it.
  expect_true(all(grepl("\\\\$", cmd[-length(cmd)])), info = paste(cmd, collapse = "\n"))
})

# --- a stalled statement's samples (link#487) --------------------------------

# Tagged lines as the sampler writes them: `[wsg_stall] <WSG>\t<fields>`.
stall_line <- function(wsg, ...) paste0("[wsg_stall] ", wsg, "\t", paste(c(...), collapse = "\t"))
stall_hdr <- function(wsg) stall_line(wsg, "sampled_utc", "wsg", "role", "pid")

test_that("run_stalls splits every host's log into one file per group, the header once", {
  skip_if_no_finish_lib()
  w <- finish_world()
  run_log(w, "local", c(
    "[wsg_run_one] SANJ statement_timeout=60min",
    stall_hdr("SANJ"),
    stall_line("SANJ", "2026-11-14T00:05:00Z", "SANJ", "leader", "101"),
    # Mid-line, as an R warning flushed without a newline leaves it.
    paste0("  Warning.", stall_line("SANJ", "2026-11-14T00:06:00Z", "SANJ", "blocker", "7")),
    # The second try (link#745), as a re-model under the same uid, starts with
    # its own header, in a session of its own.
    "[wsg_run_bucket] SANJ try 1: cancelled at the statement bound after 60.0 min",
    stall_hdr("SANJ"),
    stall_line("SANJ", "2026-11-14T01:00:00Z", "SANJ", "leader", "202"),
    "[wsg_stall] sanj\tnot a group code",
    "[wsg_stall_error] SALM could not connect"
  ))
  run_log(w, "job1", c(stall_hdr("TAHS"), stall_line("TAHS", "2026-11-13T04:00:00Z", "TAHS", "leader", "303")))
  # Another run's log: never read.
  writeLines(c(stall_hdr("XXXX"), stall_line("XXXX", "x", "XXXX", "leader")),
             file.path(w, "logs", "20261019_000000_run_local.log"))
  r <- run_finish_sh(w, "unused", c("run_stalls; echo \"STALLS=$STALL_WSGS\"", "echo REACHED_END"))
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(printed(r, "STALLS"), "SANJ,TAHS")
  expect_match(r$out, "REACHED_END", fixed = TRUE)
  sanj <- readLines(file.path(w, "logs", "20261018_000000_stall_SANJ.tsv"))
  # Neither try's samples write over the other's: the pid tells them apart.
  expect_identical(sanj, c("sampled_utc\twsg\trole\tpid",
                           "2026-11-14T00:05:00Z\tSANJ\tleader\t101",
                           "2026-11-14T00:06:00Z\tSANJ\tblocker\t7",
                           "2026-11-14T01:00:00Z\tSANJ\tleader\t202"))
  expect_identical(readLines(file.path(w, "logs", "20261018_000000_stall_TAHS.tsv")),
                   c("sampled_utc\twsg\trole\tpid", "2026-11-13T04:00:00Z\tTAHS\tleader\t303"))
  expect_false(file.exists(file.path(w, "logs", "20261018_000000_stall_XXXX.tsv")))
  expect_false(file.exists(file.path(w, "logs", "20261018_000000_stall_SALM.tsv")))
  # Run again: the files are rewritten, not appended to.
  r <- run_finish_sh(w, "unused", "run_stalls")
  expect_identical(length(readLines(file.path(w, "logs", "20261018_000000_stall_SANJ.tsv"))), 4L)
})

test_that("the report names each stall file, and the INCOMPLETE block puts it beside the statement", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  run_log(w, "local", c(
    stall_hdr("AAAA"), stall_line("AAAA", "2026-10-18T00:10:00Z", "AAAA", "leader"),
    "[wsg_run_one] CCCC statement_timeout=30min",
    stall_hdr("CCCC"), stall_line("CCCC", "2026-10-18T00:20:00Z", "CCCC", "leader"),
    "[wsg_run_one] CCCC TIMEOUT after 30min: CREATE TEMP TABLE pg_temp.frs_near_river_walk AS SELECT 1",
    "[wsg_run_one] CCCC stall samples: the [wsg_stall] CCCC lines above (20261018_000000_stall_CCCC.tsv in a driver run)"
  ))
  r <- run_finish_sh(w, sc, "run_finish AAAA,BBBB,CCCC ''")
  expect_equal(r$status, 1L, info = r$out)
  out <- strsplit(r$out, "\n")[[1]]
  expect_length(grep("^  stall samples: .*20261018_000000_stall_AAAA\\.tsv$", out), 1L)
  expect_length(grep("^  stall samples: .*20261018_000000_stall_CCCC\\.tsv$", out), 1L)
  i <- grep("CCCC (bound 30min): CREATE TEMP TABLE", out, fixed = TRUE)
  expect_length(i, 1L)
  expect_match(out[i + 1L], "^        samples: .*20261018_000000_stall_CCCC\\.tsv$")
})

test_that("the driver passes the stall threshold on both legs and refuses a bad one", {
  skip_if_no_finish_lib()
  drv <- readLines(finish_driver())
  from <- grep("=== run buckets (DS-first) ===", drv, fixed = TRUE)
  to <- grep("host runs finished (per-WSG soft-fail", drv, fixed = TRUE)
  legs <- drv[from:to]
  legs <- legs[!grepl("^[[:space:]]*#", legs)]
  expect_length(grep('LNK_STALL_AFTER_MIN="$STALL_AFTER_MIN"', legs, fixed = TRUE), 1L)
  expect_length(grep("echo \"  stall:", drv, fixed = TRUE), 1L)
  run_drv <- function(...) {
    out <- suppressWarnings(system2(hosts_bash(), c(shQuote(finish_driver()), "--config=bcfishpass", ...),
                                    stdout = TRUE, stderr = TRUE))
    list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
  }
  for (bad in c("0", "abc", "", "-5", "1441", "1.5")) {
    r <- run_drv(paste0("--stall-sample-after=", bad))
    expect_equal(r$status, 1L, info = bad)
    expect_match(r$out, "--stall-sample-after", fixed = TRUE, info = bad)
  }
  # At or above the bound it would never record.
  r <- run_drv("--statement-timeout=5", "--stall-sample-after=5")
  expect_equal(r$status, 1L)
  expect_match(r$out, "must be below --statement-timeout", fixed = TRUE)
  r <- run_drv("--stall-sample-after=40")
  expect_equal(r$status, 1L)
  expect_match(r$out, "must be below --statement-timeout (30)", fixed = TRUE)
  # Unset, nothing is judged here (wsg_run_one.R takes half a short bound):
  # these pass the stall check and stop at the next one (--wsgs is for
  # --recompute-only).
  for (b in c("1", "5", "10")) {
    r <- run_drv(paste0("--statement-timeout=", b), "--wsgs=AAAA")
    expect_equal(r$status, 1L, info = b)
    expect_match(r$out, "--wsgs= is for --recompute-only", fixed = TRUE, info = b)
    expect_no_match(r$out, "stall-sample-after", fixed = TRUE)
  }
  r <- run_drv("--recompute-only", paste0("--run-uid=", finish_uid), "--stall-sample-after=5")
  expect_equal(r$status, 1L)
  expect_match(r$out, "--recompute-only takes no", fixed = TRUE)
})

test_that("wsg_run_one.R names the stall file on the line after its TIMEOUT line", {
  skip_if_no_finish_lib()
  src <- readLines(testthat::test_path("..", "..", "data-raw", "wsg_run_one.R"))
  fn <- src[grep("^name_timeout <- function", src):length(src)]
  fn <- fn[seq_len(which(fn == "}")[1])]
  to <- grep("TIMEOUT after %s: %s", fn, fixed = TRUE)
  st <- grep("\"[wsg_run_one] %s stall samples: %s\\n\"", fn, fixed = TRUE)
  expect_length(to, 1L)
  expect_length(st, 1L)
  expect_gt(st, to)
  # Gated on the sampler's own mark that it wrote a row, not on the bound.
  expect_true(any(grepl("file.exists(stall_marker)", fn[to:st], fixed = TRUE)))
  # The name it prints is the one run_stalls writes.
  expect_match(paste(src, collapse = "\n"), "_stall_", fixed = TRUE)
})

test_that("the summary prints the host-speed calibration command after a modelled run (#259)", {
  skip_if_no_finish_lib()
  d <- withr::local_tempdir()
  ph <- file.path(d, "T0_phases.tsv")
  hdr <- "run_uid\tphase\thost\tstart_utc\tend_utc\tminutes\tgroups\tstatus"
  run <- function(lines) {
    writeLines(lines, ph)
    script <- file.path(d, "hint.sh")
    writeLines(c("set -euo pipefail",
                 sprintf("source %s", shQuote(finish_hosts_lib())),
                 sprintf("source %s", shQuote(finish_lib())),
                 sprintf("PHASES_TSV=%s", shQuote(ph)),
                 "SCHEMA=fresh_x", sprintf("RUN_UID=%s", finish_uid),
                 "run_calibrate_hint", "echo END"), script)
    out <- suppressWarnings(system2(hosts_bash(), script, stdout = TRUE, stderr = TRUE))
    list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
  }
  r <- run(c(hdr, sprintf("%s\tmodel\tdispatcher\t2026-11-01T01:00:00Z\t2026-11-01T02:00:00Z\t60.0\t3\tok",
                          finish_uid)))
  expect_equal(r$status, 0L)
  expect_match(r$out, "host_speeds_calibrate.R --plan=", fixed = TRUE)
  expect_match(r$out, paste0("--phases=", ph), fixed = TRUE)
  # And the minutes the pre-run gate bounds on (link#450), for the run's schema and uid.
  expect_match(r$out, paste0("build_minutes_append.R --schema=fresh_x --run-uid=", finish_uid),
               fixed = TRUE)
  # A --recompute-only pass models nothing, so there is nothing to learn from.
  r <- run(c(hdr, sprintf("%s\trecompute\t\t2026-11-01T01:00:00Z\t2026-11-01T02:00:00Z\t60.0\t3\tok",
                          finish_uid)))
  expect_equal(r$status, 0L)
  expect_false(grepl("host_speeds_calibrate", r$out))
  expect_false(grepl("build_minutes_append", r$out))
  expect_match(r$out, "END")
})

test_that("the summary does not offer calibration after a run that added line-rule groups (link#546)", {
  skip_if_no_finish_lib()
  d <- withr::local_tempdir()
  ph <- file.path(d, "T0_phases.tsv")
  writeLines(c("run_uid\tphase\thost\tstart_utc\tend_utc\tminutes\tgroups\tstatus",
               sprintf("%s\tmodel\tdispatcher\t2026-11-01T01:00:00Z\t2026-11-01T02:00:00Z\t60.0\t3\tok",
                       finish_uid)), ph)
  script <- file.path(d, "hint.sh")
  writeLines(c("set -euo pipefail",
               sprintf("source %s", shQuote(finish_hosts_lib())),
               sprintf("source %s", shQuote(finish_lib())),
               sprintf("PHASES_TSV=%s", shQuote(ph)),
               "SCHEMA=fresh_x", sprintf("RUN_UID=%s", finish_uid), "LINE_ADDED=BELA",
               "run_calibrate_hint", "echo END"), script)
  out <- paste(suppressWarnings(system2(hosts_bash(), script, stdout = TRUE, stderr = TRUE)),
               collapse = "\n")
  expect_false(grepl("host_speeds_calibrate.R --plan=", out, fixed = TRUE))
  expect_match(out, "host speeds: not learned from this run (it added BELA", fixed = TRUE)
  # The gate's build minutes are still recorded.
  expect_match(out, "build_minutes_append.R --schema=fresh_x", fixed = TRUE)
  expect_match(out, "END")
})

test_that("the summary prints the export commands after a modelled run (#465)", {
  skip_if_no_finish_lib()
  d <- withr::local_tempdir()
  ph <- file.path(d, "T0_phases.tsv")
  hdr <- "run_uid\tphase\thost\tstart_utc\tend_utc\tminutes\tgroups\tstatus"
  run <- function(lines, state = "RECOMPUTE_RAN=1") {
    writeLines(lines, ph)
    script <- file.path(d, "hint.sh")
    writeLines(c("set -euo pipefail",
                 sprintf("source %s", shQuote(finish_hosts_lib())),
                 sprintf("source %s", shQuote(finish_lib())),
                 sprintf("PHASES_TSV=%s", shQuote(ph)),
                 "CONFIG=default SCHEMA=fresh_default", state,
                 "run_export_hint", "echo END"), script)
    out <- suppressWarnings(system2(hosts_bash(), script, stdout = TRUE, stderr = TRUE))
    list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L)
  }
  r <- run(c(hdr, sprintf("%s\tmodel\tdispatcher\t2026-11-01T01:00:00Z\t2026-11-01T02:00:00Z\t60.0\t3\tok",
                          finish_uid)))
  expect_equal(r$status, 0L)
  expect_match(r$out, "aws s3 sync s3://fresh-bc/habitat/fwa/v1 <root>", fixed = TRUE)
  expect_match(r$out, "habitat_publish.R --root=<root> --configs=default:fresh_default",
               fixed = TRUE)
  # the publish names where it goes: PUBLISH has no default target
  expect_match(r$out, paste("LNK_PUBLISH=1 Rscript data-raw/habitat_publish.R --root=<root>",
                            "--target=s3://fresh-bc/habitat/fwa/v1"), fixed = TRUE)
  # an incomplete run, or one whose recompute did not run, prints no publish
  model_row <- sprintf("%s\tmodel\tdispatcher\t2026-11-01T01:00:00Z\t2026-11-01T02:00:00Z\t60.0\t3\tok",
                       finish_uid)
  for (st in c("RECOMPUTE_RAN=1 RUN_INCOMPLETE=1", "RECOMPUTE_RAN=1 RECOMPUTE_FAIL=1",
               "RECOMPUTE_RAN=1 KEPT_CAUSE_N=2", "RECOMPUTE_RAN=1 COMPARE_FAIL=1",
               "RECOMPUTE_RAN=0")) {
    r <- run(c(hdr, model_row), state = st)
    expect_equal(r$status, 0L, info = st)
    expect_false(grepl("LNK_PUBLISH=1", r$out), info = st)
    expect_match(r$out, "not republished from an incomplete run", info = st)
  }
  r <- run(c(hdr, sprintf("%s\trecompute\t\t2026-11-01T01:00:00Z\t2026-11-01T02:00:00Z\t60.0\t3\tok",
                          finish_uid)))
  expect_equal(r$status, 0L)
  expect_false(grepl("habitat_publish", r$out))
  expect_match(r$out, "END")
})

test_that("run_finish_report prints the calibration hint before the INCOMPLETE branch", {
  skip_if_no_finish_lib()
  body <- readLines(finish_lib())
  start <- grep("^run_finish_report\\(\\) \\{", body)
  hint <- grep("^  run_calibrate_hint$", body)
  incomplete <- grep("study_area_run INCOMPLETE", body)
  expect_length(hint, 1)
  expect_true(hint > start && hint < min(incomplete[incomplete > start]))
  export <- grep("^  run_export_hint$", body)
  expect_length(export, 1)
  expect_true(export > start && export < min(incomplete[incomplete > start]))
})

# --- a group built a second time (link#745) ----------------------------------

# One host's log of this run, written by the loop itself: `how` maps
# `<WSG>_<try>` to what that build does (bucket_do()).
loop_log <- function(w, host, groups, how = list(), env = parent.frame()) {
  b <- bucket_world(env)
  for (k in names(how)) bucket_do(b, substr(k, 1, 4), as.integer(substr(k, 6, 6)), how[[k]])
  out <- withr::with_dir(file.path(b, "repo"), withr::with_envvar(
    c(PATH = paste(file.path(b, "bin"), Sys.getenv("PATH"), sep = ":")),
    suppressWarnings(system2(hosts_bash(), c("data-raw/wsg_run_bucket.sh", host, "default", groups),
                             stdout = TRUE, stderr = TRUE))))
  run_log(w, host, out)
}

# The report alone, with no database: what the earlier steps found is given.
report <- function(w, state = "", model_row = FALSE) {
  ph <- file.path(w, "logs", "T0_phases.tsv")
  if (model_row) {
    writeLines(c("run_uid\tphase\thost\tstart_utc\tend_utc\tminutes\tgroups\tstatus",
                 sprintf("%s\tmodel\tdispatcher\t2026-11-01T01:00:00Z\t2026-11-01T02:00:00Z\t60.0\t3\tok",
                         finish_uid)), ph)
  }
  run_finish_sh(w, "fresh_x", c(
    "RUN_WSGS=AAAA,BBBB; ALL_WSGS=AAAA,BBBB; RECOMPUTE_RAN=1",
    "phases_report() { :; }; run_backup_keep() { :; }",
    if (model_row) sprintf("PHASES_TSV=%s", shQuote(ph)),
    state, "run_finish_report"
  ))
}
bound_hit <- "exit 75"

test_that("a run whose stuck group finished on its second try is complete and names it", {
  skip_if_no_finish_lib()
  w <- finish_world()
  loop_log(w, "local", c("AAAA", "BBBB"), list(AAAA_1 = bound_hit))
  loop_log(w, "job1", "CCCC")
  r <- report(w)
  expect_equal(r$status, 0L, info = r$out)
  expect_match(r$out, "=== study_area_run done ===", fixed = TRUE)
  out <- strsplit(r$out, "\n")[[1]]
  i <- grep("^  first try stopped by the statement bound: AAAA$", out)
  expect_length(i, 1L)
  expect_match(out[i + 1L], paste0("^    AAAA on dispatcher: try 1: cancelled at the statement bound after ",
                                   "0\\.[0-9] min; try 2: finished in 0\\.[0-9] min$"))
  expect_no_match(r$out, "statement bound hit", fixed = TRUE)
})

test_that("a group stuck on both tries is named with both, in a run that is incomplete", {
  skip_if_no_finish_lib()
  w <- finish_world()
  loop_log(w, "job1", c("AAAA", "BBBB"), list(
    BBBB_1 = c("echo '[wsg_run_one] BBBB TIMEOUT after 30min: SELECT 1'", bound_hit),
    BBBB_2 = c("echo '[wsg_run_one] BBBB TIMEOUT after 30min: SELECT 1'", bound_hit)))
  r <- report(w, "RUN_INCOMPLETE=1; COV_MISSING=BBBB; COV_NOROWS=BBBB")
  expect_equal(r$status, 1L, info = r$out)
  expect_match(r$out, "study_area_run INCOMPLETE", fixed = TRUE)
  expect_match(r$out, paste0("BBBB on job1: try 1: cancelled at the statement bound after 0\\.[0-9] min; ",
                             "try 2: cancelled at the statement bound again after 0\\.[0-9] min"))
  # The statement, as before.
  expect_match(r$out, "statement bound hit:             BBBB", fixed = TRUE)
  expect_match(r$out, "BBBB (bound 30min): SELECT 1", fixed = TRUE)
  # Before the branch that exits.
  expect_match(r$out, "(?s)first try stopped by the statement bound: BBBB.*INCOMPLETE", perl = TRUE)
})

test_that("run_retries gives the reason a second try failed, or was not run, or says there was none", {
  skip_if_no_finish_lib()
  w <- finish_world()
  loop_log(w, "local", "AAAA", list(AAAA_1 = bound_hit, AAAA_2 = "exit 1"))
  # Mid-line, as an R warning flushed without a newline leaves it, and a log
  # cut mid-glyph: both as for run_timeouts.
  run_log(w, "worker1", c(
    "  Warning.[wsg_run_bucket] BBBB try 1: cancelled at the statement bound after 30.2 min",
    "[wsg_run_bucket] BBBB try 2: not run, HEAD moved off abc123"))
  writeBin(c(charToRaw("[wsg_run_bucket] CCCC try 1: cancelled at the statement bound after 30.1 min\n"),
             as.raw(c(0xe2, 0x9c)), charToRaw("\n")),
           file.path(w, "logs", "20261018_000000_run_job1.log"))
  # Another run's log: never read.
  writeLines("[wsg_run_bucket] XXXX try 1: cancelled at the statement bound after 30.1 min",
             file.path(w, "logs", "20261019_000000_run_local.log"))
  r <- run_finish_sh(w, "unused", c("run_retries", "echo \"R=$RETRIED\"", "printf '%s\\n' \"$RETRY_LINES\"",
                                    "echo REACHED_END"))
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(printed(r, "R"), "AAAA,BBBB,CCCC")
  expect_match(r$out, "AAAA on dispatcher: try 1: cancelled .*; try 2: failed \\(exit 1\\) after 0\\.[0-9] min")
  expect_match(r$out, paste0("BBBB on worker1: try 1: cancelled at the statement bound after 30.2 min; ",
                             "try 2: not run, HEAD moved off abc123"), fixed = TRUE)
  expect_match(r$out, paste0("CCCC on job1: try 1: cancelled at the statement bound after 30.1 min; ",
                             "no second try recorded (the leg ended first)"), fixed = TRUE)
  expect_no_match(r$out, "XXXX", fixed = TRUE)
  expect_match(r$out, "REACHED_END", fixed = TRUE)
})

test_that("nothing is said of second tries when there were none, or no log", {
  skip_if_no_finish_lib()
  w <- finish_world()
  r <- report(w, model_row = TRUE)
  expect_equal(r$status, 0L, info = r$out)
  loop_log(w, "local", c("AAAA", "BBBB"), list(BBBB_1 = "exit 1"))
  r <- report(w, model_row = TRUE)
  expect_equal(r$status, 0L, info = r$out)
  expect_no_match(r$out, "first try stopped|try [12]:")
  expect_match(r$out, "host_speeds_calibrate.R --plan=", fixed = TRUE)
  expect_no_match(r$out, "--skip=\"", fixed = TRUE)
})

test_that("the host-speed command leaves out a leg that held a stuck statement", {
  skip_if_no_finish_lib()
  w <- finish_world()
  loop_log(w, "local", c("AAAA", "BBBB"), list(AAAA_1 = bound_hit, BBBB_1 = bound_hit))
  loop_log(w, "job1", "CCCC")
  loop_log(w, "worker1", "DDDD", list(DDDD_1 = bound_hit))
  r <- report(w, model_row = TRUE)
  expect_equal(r$status, 0L, info = r$out)
  line <- grep("--phases=", strsplit(r$out, "\n")[[1]], fixed = TRUE, value = TRUE)
  expect_length(line, 1L)
  # As a shell hands it over, then as the calibrator reads it: its own lines.
  typed <- sub(" \\[--.*$", "", line)
  args <- system2(hosts_bash(), c("-c", shQuote(paste("printf '%s\\n'", typed))), stdout = TRUE)
  src <- readLines(testthat::test_path("..", "..", "data-raw", "host_speeds_calibrate.R"))
  e <- new.env()
  e$args <- args
  for (a in c("^skips <- ", "^skip_reason <- ")) {
    at <- grep(a, src)
    expect_length(at, 1L)
    eval(parse(text = src[at]), envir = e)
  }
  expect_length(e$skips, 2L)
  expect_true(all(grepl("^[^:]+:.+$", e$skips)))
  # The keys run_wsgs.tsv and the phases file use, never the log's `local`.
  expect_setequal(names(e$skip_reason), c("dispatcher", "worker1"))
  expect_match(e$skip_reason[["dispatcher"]], "AAAA,BBBB", fixed = TRUE)
  expect_match(e$skip_reason[["worker1"]], "DDDD", fixed = TRUE)
})

test_that("a group whose newest row is open has not landed, and has once its second try closed one", {
  # A try that fails inside the pipeline leaves its log row open, and the
  # early recompute must not read that group until the second try has closed
  # a later one (link#745). Pins recompute_landed's query, which this does
  # not change.
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  writeLines(c("wsg\thost\tskip\trun_uid",
               sprintf("%s\tdispatcher\tno\t%s", c("AAAA", "CCCC"), finish_uid)),
             file.path(w, "logs", "T0_run_wsgs.tsv"))
  landed <- function() {
    r <- run_finish_sh(w, sc, c(
      'x=$(recompute_landed "$LOG_DIR/T0_run_wsgs.tsv" "$LOG_DIR/none.tsv")', 'echo "L=$x"'))
    expect_equal(r$status, 0L, info = r$out)
    printed(r, "L")
  }
  expect_identical(landed(), "AAAA")
  log_row <- function(run_id, day, date_end) {
    DBI::dbExecute(conn, sprintf(paste(
      "INSERT INTO %s.log (run_id, watershed_group_code, date_start, date_end, run_uid, config_name)",
      "VALUES ('%s', 'CCCC', '%s', %s, '%s', 'default')"), sc, run_id, day, date_end, finish_uid))
  }
  log_row("c2", "2026-10-19", "'2026-10-19'")
  expect_identical(landed(), "AAAA,CCCC")
  # built again and open: the closed row before it does not stand in
  log_row("c3", "2026-10-20", "NULL")
  expect_identical(landed(), "AAAA")
})

# --- groups outside the run that read it (link#274) --------------------------

# A world whose Rscript stub, called with recompute_readers_check.R, copies
# `readers` (lines of a readers table, or NULL to write nothing) to the path
# it is given last; and a dependency map holding `deps` rows.
readers_world <- function(readers, deps = c("GGGG\tline\tAAAA", "ZZZZ\tline\tBBBB"),
                          env = parent.frame()) {
  d <- finish_world(env)
  fx <- file.path(d, "readers_fixture.tsv")
  if (!is.null(readers)) writeLines(readers, fx)
  p <- file.path(d, "bin", "Rscript")
  writeLines(c(
    "#!/bin/sh",
    sprintf('echo "$*" >> "%s/rscript_calls"', d),
    'if [ "$1" = data-raw/recompute_readers_check.R ]; then',
    "  eval last=\\${$#}",
    sprintf('  [ -e "%s" ] && cp "%s" "$last"', fx, fx),
    "fi",
    "exit 0"
  ), p)
  Sys.chmod(p, "755")
  writeLines(c("wsg\trule\tdep", deps), file.path(d, "deps.tsv"))
  d
}
readers_body <- function(w, call) {
  c(sprintf("RC_DEPS=%s", shQuote(file.path(w, "deps.tsv"))), call)
}
recomputed_of <- function(w) {
  sort(sub("^data-raw/wsg_recompute_one\\.R ([A-Z]{4}) default$", "\\1",
           grep("wsg_recompute_one", rscript_calls(w), value = TRUE)))
}

test_that("a reader the check clears is recomputed, judged, and never compared", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- readers_world(c(
    "wsg\tclass\treason\treads",
    "GGGG\trecompute\t\tAAAA",
    "RRRR\trefused\tconfig_differs\tAAAA",
    "WWWW\twaiting\treads_unfinished:CCCC\tCCCC"
  ))
  r <- run_finish_sh(w, sc, readers_body(w, "run_finish AAAA,BBBB ''"))
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(recomputed_of(w), c("AAAA", "BBBB", "GGGG"))
  calls <- rscript_calls(w)
  expect_match(grep("study_area_compare", calls, value = TRUE), " AAAA,BBBB default$")
  expect_match(grep("fanout_judge", calls, value = TRUE), " AAAA,BBBB,GGGG recompute$")
  expect_match(r$out, "of them outside the run (readers of it): GGGG", fixed = TRUE)
  expect_match(r$out, "built at another version (refused):     RRRR", fixed = TRUE)
  expect_match(r$out, "read a run group that did not finish:   WWWW", fixed = TRUE)
  expect_match(r$out, "study_area_run done", fixed = TRUE)
  # The check is handed the run's groups and coverage's missing set.
  chk <- grep("recompute_readers_check", calls, value = TRUE)
  expect_length(chk, 1L)
  expect_match(chk, sprintf("^data-raw/recompute_readers_check.R default %s %s ", sc, finish_uid))
})

test_that("no outside reader: recompute, judge and compare are the run's groups, and nothing is named", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- readers_world("wsg\tclass\treason\treads")
  r <- run_finish_sh(w, sc, readers_body(w, "run_finish AAAA,BBBB ''"))
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(recomputed_of(w), c("AAAA", "BBBB"))
  calls <- rscript_calls(w)
  expect_match(grep("study_area_compare", calls, value = TRUE), " AAAA,BBBB default$")
  expect_match(grep("fanout_judge", calls, value = TRUE), " AAAA,BBBB recompute$")
  expect_no_match(r$out, "outside the run (readers of it)", fixed = TRUE)
  expect_no_match(r$out, "WARN: groups outside", fixed = TRUE)
  expect_match(r$out, "outside readers: 0 to recompute, 0 named", fixed = TRUE)
})

test_that("a check that writes nothing names the map's candidates unchecked, recomputes none", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- readers_world(NULL)
  r <- run_finish_sh(w, sc, readers_body(w, "run_finish AAAA,BBBB ''"))
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(recomputed_of(w), c("AAAA", "BBBB"))
  expect_match(r$out, "outside readers NOT checked", fixed = TRUE)
  expect_match(r$out, "not checked (see T0_outside_readers.log): GGGG,ZZZZ", fixed = TRUE)
  tab <- utils::read.delim(file.path(w, "logs", "T0_outside_readers.tsv"), colClasses = "character")
  expect_identical(tab$wsg, c("GGGG", "ZZZZ"))
  expect_identical(unique(tab$class), "unchecked")
})

test_that("a malformed readers table is unchecked, never taken as no readers", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- readers_world(c("wsg\tclass\treason\treads", "GGGG\tmaybe\t\tAAAA"))
  r <- run_finish_sh(w, sc, readers_body(w, "run_finish AAAA,BBBB ''"))
  expect_identical(recomputed_of(w), c("AAAA", "BBBB"))
  expect_match(r$out, "outside readers NOT checked", fixed = TRUE)
})

test_that("no dependency map: every outside group is said to be unchecked", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- readers_world("wsg\tclass\treason\treads")
  r <- run_finish_sh(w, sc, "run_finish AAAA,BBBB ''")
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(recomputed_of(w), c("AAAA", "BBBB"))
  expect_length(grep("recompute_readers_check", rscript_calls(w)), 0L)
  expect_match(r$out, "groups outside the run were NOT checked (no dependency map)", fixed = TRUE)
})

test_that("a recomputed reader that lifted gated segments is named with the re-model", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  DBI::dbExecute(conn, sprintf(paste(
    "INSERT INTO %s.log_recompute (recompute_id, watershed_group_code, date_start, date_end,",
    "run_uid, habitat_gate_lifted) VALUES ('g', 'GGGG', '2026-10-19', '2026-10-19', '%s', 4)"
  ), sc, finish_uid))
  w <- readers_world(c("wsg\tclass\treason\treads", "GGGG\trecompute\t\tAAAA"))
  r <- run_finish_sh(w, sc, readers_body(w, "run_finish AAAA,BBBB ''"))
  expect_equal(r$status, 0L, info = r$out)
  expect_match(r$out, "recomputed, but habitat the gate cleared stays cleared: GGGG", fixed = TRUE)
  expect_match(r$out, "LNK_GUARD_DOWNSTREAM=warn LNK_HABITAT_GATE=0", fixed = TRUE)
})

test_that("every recomputing mode computes the map, and only the early one waits before dispatch", {
  skip_if_no_finish_lib()
  drv <- readLines(finish_driver())
  fin <- readLines(finish_lib())
  expect_length(grep('Rscript data-raw/recompute_deps.R "$RC_DEPS" line )', drv, fixed = TRUE), 3L)
  expect_length(grep('if [ "$RECOMPUTE_EARLY" = "1" ] && [ -n "$RC_DEPS_PID" ]; then', drv,
                     fixed = TRUE), 1L)
  # --recompute-only starts it before it reads the run's groups.
  ro <- grep("^if \\[ \"\\$RECOMPUTE_ONLY\" = \"1\" \\]; then$", drv)
  ro_deps <- grep('Rscript data-raw/recompute_deps.R "$RC_DEPS" line )', drv, fixed = TRUE)
  ro_exp <- grep('run_expected_recompute_only "$WSGS_ARG" || exit 1', drv, fixed = TRUE)
  expect_true(any(ro_deps > ro[1] & ro_deps < ro_exp))
  # run_finish checks readers after coverage and before the recompute.
  rf <- grep("^run_finish\\(\\) \\{", fin)
  fb <- fin[rf:(rf + which(fin[-seq_len(rf)] == "}")[1])]
  chk <- grep("^  recompute_readers$", fb)
  uni <- grep('ALL_WSGS=$(.hosts_union "$COV_RECOMPUTE" "$READERS_RECOMPUTE")', fb, fixed = TRUE)
  rec <- grep("^    run_finish_recompute$", fb)
  expect_length(chk, 1L)
  expect_lt(grep("phase_end coverage", fb, fixed = TRUE), chk)
  expect_lt(chk, uni)
  expect_lt(uni, rec)
})

test_that("a failed recompute's summary prints each failed group's failure line", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  # BBBB's job fails with the prefixed line; AAAA's dies with none.
  writeLines(c(
    "#!/bin/sh", sprintf('echo "$*" >> "%s/rscript_calls"', w),
    'case "$*" in',
    '  *wsg_recompute_one*BBBB*) echo "[wsg_recompute_one] BBBB prologue 1 s"',
    '    echo "[wsg_recompute_one] BBBB FAILED (post-condition): BBBB: 1 group(s) on its lines holding no barrier rows" >&2',
    '    echo "the full message" >&2; exit 1 ;;',
    '  *wsg_recompute_one*AAAA*) exit 1 ;;',
    '  *fanout_judge*) exit 1 ;;',
    "esac", "exit 0"
  ), file.path(w, "bin", "Rscript"))
  r <- run_finish_sh(w, sc, "run_finish AAAA,BBBB ''")
  expect_equal(r$status, 1L, info = r$out)
  expect_match(r$out, "recompute incomplete", fixed = TRUE)
  expect_match(r$out, paste0("    BBBB FAILED (post-condition): BBBB: 1 group(s) on its ",
                             "lines holding no barrier rows"), fixed = TRUE)
  expect_match(r$out, "    AAAA: no failure line in ", fixed = TRUE)
})

# --- the groups the line rule added to a closure run (link#546) --------------

test_that("recompute_one hands the recompute the added groups and the run's groups, with defaults", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  writeLines(c("#!/bin/sh",
               sprintf('echo "$2 added=[$LNK_LINE_ADDED] run=[$LNK_RUN_WSGS]" >> "%s/rscript_calls"', w),
               "exit 0"), file.path(w, "bin", "Rscript"))
  r <- run_finish_sh(w, sc, c(
    'RC_DIR="$LOG_DIR/rc"; mkdir -p "$RC_DIR"',
    "LINE_ADDED=BBBB; LINE_RUN=AAAA,BBBB; recompute_one BBBB",
    # Unset under set -u, as recompute_parity.sh and recompute_sweep.sh eval it.
    "unset LINE_ADDED LINE_RUN; recompute_one AAAA"))
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(rscript_calls(w), c("BBBB added=[BBBB] run=[AAAA,BBBB]",
                                       "AAAA added=[] run=[]"))
})

test_that("an added group is recomputed but left out of the compare", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  r <- run_finish_sh(w, sc, "LINE_ADDED=BBBB; LINE_RUN=AAAA,BBBB; run_finish AAAA,BBBB ''")
  expect_equal(r$status, 0L, info = r$out)
  calls <- rscript_calls(w)
  expect_length(grep("wsg_recompute_one", calls), 2L)
  cmp <- grep("study_area_compare.R", calls, value = TRUE)
  expect_length(cmp, 1L)
  expect_match(cmp, " AAAA default$")
})

test_that("--recompute-only knows every group of the run, for an added group's check, in either form", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  writeLines(c("wsg\thost\tskip\trun_uid",
               sprintf("GGGG\tjob1\tno\t%s", finish_uid)), ro_file(w))
  r <- run_finish_sh(w, sc, c(
    "run_expected_recompute_only AAAA; echo \"ALL=$RO_RUN_ALL\"",
    "run_expected_recompute_only ''; echo \"BARE=$RO_RUN_ALL\""))
  expect_equal(r$status, 0L, info = r$out)
  expect_identical(printed(r, "ALL"), "AAAA,BBBB,CCCC,EEEE,GGGG,HHHH,IIII")
  expect_identical(printed(r, "BARE"), "AAAA,BBBB,CCCC,EEEE,GGGG,HHHH,IIII")
})

test_that("the summary names the groups recomputed unchecked by what each recompute recorded", {
  skip_if_no_finish_lib()
  w <- finish_world()
  # The run's concatenated recompute log: the per-job directory is gone by
  # the report once the recompute passed (the proof run's first summary).
  lg <- file.path(w, "logs", "T0_recompute.log")
  writeLines(c("[wsg_recompute_one] AAAA downstream check override in 0.5 s",
               # An added group whose check passed is checked, not unchecked.
               "[wsg_recompute_one] BBBB downstream check pass in 0.5 s"), lg)
  r <- run_finish_sh(w, "zz", c(sprintf("RECOMPUTE_LOG=%s; RC_DIR=/nonexistent", shQuote(lg)),
                                "LINE_ADDED=AAAA,BBBB; run_unchecked_report"))
  expect_equal(r$status, 0L, info = r$out)
  expect_match(r$out, "recomputed unchecked (post-condition overridden; reason in zz.log_recompute.notes): AAAA",
               fixed = TRUE)
  expect_match(r$out, "of the groups the line rule added (link#546): AAAA", fixed = TRUE)
  expect_no_match(r$out, "BBBB")
})

# -- The run's dump of the persist schema ----------------------------------

test_that("a run that ends well keeps its own dump, one that does not keeps both", {
  skip_if_no_finish_lib()
  conn <- skip_if_no_db()
  sc <- finish_fixture(conn)
  w <- finish_world()
  withr::local_envvar(XDG_STATE_HOME = file.path(w, "state"))
  d <- file.path(w, "state", "link", "backup")
  dir.create(d, recursive = TRUE)
  kept <- file.path(d, paste0(sc, "_pre_run.dump"))
  mine <- file.path(d, paste0(sc, "_pre_run_20261018_000000.dump"))
  writeLines("last good run", kept)
  writeLines("this run", mine)
  Sys.setFileTime(kept, Sys.time() - 3600)

  # CCCC has no rows from this run, so the run is not complete
  r <- run_finish_sh(w, sc, "run_finish AAAA,CCCC ''")
  expect_gt(r$status, 0L)
  expect_identical(readLines(kept), "last good run")
  expect_identical(readLines(mine), "this run")

  r <- run_finish_sh(w, sc, "run_finish AAAA,BBBB ''")
  expect_identical(r$status, 0L, info = r$out)
  expect_identical(readLines(kept), "this run")
  expect_false(file.exists(mine))
  # what callers read as the end is still the last line
  expect_match(r$out, "=== study_area_run done ===$")
})

test_that("a pass over part of a run's groups leaves the run's dump", {
  skip_if_no_finish_lib()
  w <- finish_world()
  withr::local_envvar(XDG_STATE_HOME = file.path(w, "state"))
  d <- file.path(w, "state", "link", "backup")
  dir.create(d, recursive = TRUE)
  kept <- file.path(d, "fresh_x_pre_run.dump")
  mine <- file.path(d, "fresh_x_pre_run_20261018_000000.dump")
  writeLines("last good run", kept)
  writeLines("failed run", mine)
  Sys.setFileTime(kept, Sys.time() - 3600)
  r <- run_finish_sh(w, "fresh_x", "RO_RUN_ALL=AAAA,BBBB,CCCC; RO_EXPECT=AAAA,BBBB; run_backup_keep")
  expect_match(r$out, "left out 1 of the run's groups, so the run's dump stays at", fixed = TRUE)
  expect_identical(readLines(kept), "last good run")
  expect_identical(readLines(mine), "failed run")
  # with no list of the run's groups here, all of them cannot be told from some
  r <- run_finish_sh(w, "fresh_x", "RO_RUN_ALL=AAAA,BBBB; RO_EXPECT=AAAA,BBBB; RO_RUN_KNOWN=0; run_backup_keep")
  expect_match(r$out, "says which groups the run had, so its dump stays at")
  expect_identical(readLines(kept), "last good run")
  # over all of them it is the run's own end
  r <- run_finish_sh(w, "fresh_x", "RO_RUN_ALL=AAAA,BBBB; RO_EXPECT=AAAA,BBBB; run_backup_keep")
  expect_identical(readLines(kept), "failed run")
  expect_false(file.exists(mine))
})

test_that("the rotation leaves a later run's dump and names a failed run's", {
  skip_if_no_finish_lib()
  w <- finish_world()
  withr::local_envvar(XDG_STATE_HOME = file.path(w, "state"))
  d <- file.path(w, "state", "link", "backup")
  # no dump, no folder: nothing to do, and nothing made
  r <- run_finish_sh(w, "fresh_x", "run_backup_keep")
  expect_identical(r$status, 0L)
  expect_identical(r$out, "")
  expect_false(dir.exists(d))

  dir.create(d, recursive = TRUE)
  kept <- file.path(d, "fresh_x_pre_run.dump")
  mine <- file.path(d, "fresh_x_pre_run_20261018_000000.dump")
  failed <- file.path(d, "fresh_x_pre_run_20261001_000000.dump")
  other <- file.path(d, "fresh_x_y_pre_run_20261001_000000.dump")
  for (f in c(kept, mine, failed, other)) writeLines(basename(f), f)
  Sys.setFileTime(mine, Sys.time() - 3600)
  r <- run_finish_sh(w, "fresh_x", "run_backup_keep")
  expect_match(r$out, "a later run's dump is in place")
  expect_match(r$out, paste("did not end well left", failed), fixed = TRUE)
  expect_no_match(r$out, basename(other), fixed = TRUE)
  expect_setequal(list.files(d), basename(c(kept, mine, failed, other)))
})

test_that("the driver's dump path is in the folder the backup makes private", {
  skip_if_no_finish_lib()
  script <- testthat::test_path("..", "..", "data-raw", "schema_consolidate.R")
  e <- new.env(parent = globalenv())
  sys.source(script, envir = e)
  w <- finish_world()
  for (x in c(file.path(w, "state"), "")) {
    withr::local_envvar(XDG_STATE_HOME = x)
    r <- run_finish_sh(w, "fresh_x", "run_backup_path")
    expect_identical(dirname(r$out), e$consolidate_backup_dir())
  }
  drv <- readLines(finish_driver())
  expect_length(grep("  BACKUP_DUMP=$(run_backup_path)", drv, fixed = TRUE), 1L)
  expect_length(grep('" "$SCHEMA" "$BACKUP_DUMP" )', drv, fixed = TRUE), 1L)
})
