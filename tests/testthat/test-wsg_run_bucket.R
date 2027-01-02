# data-raw/wsg_run_bucket.sh: one loop over a host's groups for every leg of a
# run, which builds a group once more when its first try was cancelled at the
# statement bound (link#745). Run with a stub Rscript that exits by group and
# try (bucket_world(), setup.R); no database.
#
# data-raw/ is .Rbuildignore'd, so under R CMD check the script is absent and
# these skip; devtools::test() from the source tree runs them.

driver_path_745 <- function() {
  normalizePath(testthat::test_path("..", "..", "data-raw", "study_area_run.sh"), mustWork = FALSE)
}

skip_if_no_data_raw <- function() {
  testthat::skip_if_not(file.exists(driver_path_745()), "data-raw/study_area_run.sh absent")
}

# A worker may have only bash 3.2 (macOS's own), so each case runs under that
# as well where it is here.
bashes <- function() {
  b <- hosts_bash()
  if (!nzchar(b)) testthat::fail("no bash >= 5.1 found")
  v <- suppressWarnings(system2("/bin/bash", c("-c", shQuote("echo $BASH_VERSINFO")), stdout = TRUE))
  unique(c(b, if (identical(v, "3")) "/bin/bash"))
}

run_bucket <- function(world, bash, args) {
  out <- withr::with_dir(
    file.path(world, "repo"),
    withr::with_envvar(
      c(PATH = paste(file.path(world, "bin"), Sys.getenv("PATH"), sep = ":")),
      suppressWarnings(system2(bash, c("data-raw/wsg_run_bucket.sh", shQuote(args)),
                               stdout = TRUE, stderr = TRUE))))
  list(lines = as.character(out), out = paste(out, collapse = "\n"),
       status = attr(out, "status") %||% 0L)
}
said <- function(r) grep("[wsg_run_bucket]", r$lines, fixed = TRUE, value = TRUE)
warned <- function(r) grep("[WARN]", r$lines, fixed = TRUE, value = TRUE)

test_that("with nothing stuck every group is built once, in order", {
  skip_if_no_data_raw()
  for (b in bashes()) {
    w <- bucket_world()
    r <- run_bucket(w, b, c("job1", "default", "AAAA", "BBBB", "CCCC"))
    expect_identical(r$status, 0L, info = r$out)
    expect_identical(bucket_calls(w), c("AAAA default 1", "BBBB default 1", "CCCC default 1"))
    expect_length(said(r), 0L)
    expect_length(warned(r), 0L)
    # An empty bucket is nothing to do.
    r <- run_bucket(w, b, c("job1", "default"))
    expect_identical(r$status, 0L, info = r$out)
    expect_length(bucket_calls(w), 3L)
  }
})

test_that("a group stuck on its first try alone is built again straight away", {
  skip_if_no_data_raw()
  for (b in bashes()) {
    w <- bucket_world()
    bucket_do(w, "BBBB", 1, "exit 75")
    r <- run_bucket(w, b, c("job1", "default", "AAAA", "BBBB", "CCCC"))
    expect_identical(r$status, 0L, info = r$out)
    expect_identical(bucket_calls(w),
                     c("AAAA default 1", "BBBB default 1", "BBBB default 2", "CCCC default 1"))
    expect_length(said(r), 2L)
    expect_match(said(r)[1], "^\\[wsg_run_bucket\\] BBBB try 1: cancelled at the statement bound after 0\\.[0-9] min")
    expect_match(said(r)[2], "^\\[wsg_run_bucket\\] BBBB try 2: finished in 0\\.[0-9] min$")
    expect_length(warned(r), 0L)
  }
})

test_that("a group stuck on both tries is built twice, never three times", {
  skip_if_no_data_raw()
  for (b in bashes()) {
    w <- bucket_world()
    # Stuck for six calls and no more, so a loop with no limit fails this test
    # where it would otherwise never end.
    for (i in 1:6) bucket_do(w, "AAAA", i, '[ "$(wc -l < "$W/calls")" -gt 6 ] || exit 75')
    r <- run_bucket(w, b, c("job1", "default", "AAAA", "BBBB"))
    expect_identical(r$status, 0L, info = r$out)
    expect_identical(bucket_calls(w), c("AAAA default 1", "AAAA default 2", "BBBB default 1"))
    expect_match(said(r)[2], "AAAA try 2: cancelled at the statement bound again after 0\\.[0-9] min")
    expect_identical(warned(r), "[WARN] job1 WSG AAAA failed (continuing)")
  }
})

test_that("a second try that fails for another reason says which", {
  skip_if_no_data_raw()
  for (b in bashes()) {
    w <- bucket_world()
    bucket_do(w, "AAAA", 1, "exit 75")
    bucket_do(w, "AAAA", 2, "exit 1")
    r <- run_bucket(w, b, c("job1", "default", "AAAA", "BBBB"))
    expect_identical(r$status, 0L, info = r$out)
    expect_identical(bucket_calls(w), c("AAAA default 1", "AAAA default 2", "BBBB default 1"))
    expect_match(said(r)[2], "AAAA try 2: failed (exit 1) after", fixed = TRUE)
    expect_length(warned(r), 1L)
  }
})

test_that("any other failure is one try", {
  skip_if_no_data_raw()
  for (b in bashes()) {
    # 1 and 2 are the script's own; 124 is the pre-run gate's kill; the last
    # two are the group's own process killed.
    for (how in c("exit 1", "exit 2", "exit 124", "kill -9 $$", "kill -15 $$")) {
      w <- bucket_world()
      bucket_do(w, "AAAA", 1, how)
      r <- run_bucket(w, b, c("job1", "default", "AAAA", "BBBB"))
      expect_identical(r$status, 0L, info = paste(how, r$out))
      expect_identical(bucket_calls(w), c("AAAA default 1", "BBBB default 1"), info = how)
      expect_length(said(r), 0L)
      expect_identical(warned(r), "[WARN] job1 WSG AAAA failed (continuing)", info = how)
    }
  }
})

test_that("the script killed part way is not an ended leg", {
  skip_if_no_data_raw()
  for (b in bashes()) {
    w <- bucket_world()
    bucket_do(w, "AAAA", 1, "kill -15 $PPID; exit 0")
    r <- run_bucket(w, b, c("job1", "default", "AAAA", "BBBB"))
    expect_false(r$status == 0L, info = r$out)
    expect_identical(bucket_calls(w), "AAAA default 1")
  }
})

test_that("with --head= no group runs once HEAD has moved, nor a second try", {
  skip_if_no_data_raw()
  move <- "git -c user.email=t@t -c user.name=t commit -q --allow-empty -m y"
  for (b in bashes()) {
    w <- bucket_world()
    head <- bucket_head(w)
    r <- run_bucket(w, b, c(paste0("--head=", head), "worker1", "default", "AAAA", "BBBB"))
    expect_identical(bucket_calls(w), c("AAAA default 1", "BBBB default 1"), info = r$out)
    # Another commit, and no commit at all: nothing runs.
    for (h in c("abc123", "")) {
      w <- bucket_world()
      r <- run_bucket(w, b, c(paste0("--head=", h), "worker1", "default", "AAAA", "BBBB"))
      expect_identical(r$status, 0L, info = r$out)
      expect_length(bucket_calls(w), 0L)
      expect_length(grep("not run: HEAD", warned(r), fixed = TRUE), 2L)
      expect_length(said(r), 0L)
    }
    # Moved while the first try ran: no second try, and the line says why.
    w <- bucket_world()
    head <- bucket_head(w)
    bucket_do(w, "AAAA", 1, c(move, "exit 75"))
    r <- run_bucket(w, b, c(paste0("--head=", head), "worker1", "default", "AAAA", "BBBB"))
    expect_identical(bucket_calls(w), "AAAA default 1", info = r$out)
    expect_length(said(r), 2L)
    expect_match(said(r)[2], paste0("AAAA try 2: not run, HEAD moved off ", head), fixed = TRUE)
  }
})

test_that("a checkout that is no git repository runs nothing under --head=", {
  skip_if_no_data_raw()
  w <- bucket_world()
  head <- bucket_head(w)
  unlink(file.path(w, "repo", ".git"), recursive = TRUE)
  withr::local_envvar(GIT_CEILING_DIRECTORIES = w)
  r <- run_bucket(w, hosts_bash(), c(paste0("--head=", head), "worker1", "default", "AAAA"))
  expect_length(bucket_calls(w), 0L)
  expect_match(r$out, "not run: HEAD", fixed = TRUE)
})

test_that("no line the loop prints reads as a group finished or skipped", {
  skip_if_no_data_raw()
  w <- bucket_world()
  bucket_do(w, "AAAA", 1, "exit 75")
  for (i in 1:2) bucket_do(w, "BBBB", i, '[ "$(wc -l < "$W/calls")" -gt 9 ] || exit 75')
  bucket_do(w, "CCCC", 1, "exit 1")
  r <- run_bucket(w, hosts_bash(), c("job1", "default", "AAAA", "BBBB", "CCCC"))
  expect_length(grep("\\[wsg_run_one\\]", r$lines), 0L)
  log <- file.path(w, "leg.log")
  writeLines(r$lines, log)
  hosts <- normalizePath(testthat::test_path("..", "..", "data-raw", "study_area_hosts.sh"))
  f <- file.path(w, "q.sh")
  writeLines(c("set -euo pipefail", sprintf("source %s", shQuote(hosts)),
               sprintf("host_log_reported %s done; host_log_reported %s SKIP; echo END",
                       shQuote(log), shQuote(log))), f)
  expect_identical(system2(hosts_bash(), f, stdout = TRUE, stderr = TRUE), "END")
})

# --- the dispatcher's leg ------------------------------------------------------

# The driver's own text from the model phase's start to the leg's pid.
driver_leg <- function() {
  drv <- readLines(driver_path_745())
  from <- grep("^phase_begin model dispatcher$", drv)
  to <- grep("^LOCAL_PID=\\$!$", drv)
  expect_length(from, 1L)
  expect_length(to, 1L)
  drv[(from + 1L):to]
}

# Run the leg, as the driver has it, in a script whose name is `name`; `edit`
# changes its text. Returns the process's pid file and log paths at once.
start_leg <- function(world, name, edit = identity, bucket = "AAAA,BBBB,CCCC") {
  f <- file.path(world, name)
  writeLines(c(
    "set -euo pipefail",
    sprintf("REPO_ROOT=%s LOG_DIR=%s TS=T0", shQuote(file.path(world, "repo")), shQuote(world)),
    sprintf("CONFIG=default DISP_BUCKET=%s STATEMENT_TIMEOUT_MIN=7 STALL_AFTER_MIN= KEEP_WORKING=0", bucket),
    "phase_end() { echo \"PHASE $*\"; }; csv_count() { echo 3; }",
    grep('^source "\\$REPO_ROOT/data-raw/wsg_run_bucket.sh"', readLines(driver_path_745()), value = TRUE),
    edit(driver_leg()),
    'rc=0; wait "$LOCAL_PID" || rc=$?',
    sprintf("echo \"$rc\" > %s", shQuote(file.path(world, "leg_rc")))
  ), f)
  withr::with_envvar(
    c(PATH = paste(file.path(world, "bin"), Sys.getenv("PATH"), sep = ":"), PGOPTIONS = "-c work_mem=1MB"),
    system2(hosts_bash(), shQuote(f), stdout = file.path(world, "out"), stderr = file.path(world, "err"),
            wait = FALSE))
  file.path(world, "T0_run_local.log")
}
wait_for <- function(cond, secs = 20) {
  until <- Sys.time() + secs
  while (Sys.time() < until) {
    if (isTRUE(cond())) return(TRUE)
    Sys.sleep(0.1)
  }
  FALSE
}

test_that("the dispatcher's leg builds its bucket through the loop, with the run's environment", {
  skip_if_no_data_raw()
  w <- bucket_world()
  bucket_do(w, "BBBB", 1, "exit 75")
  log <- start_leg(w, "leg_ok.sh")
  expect_true(wait_for(function() file.exists(file.path(w, "leg_rc")) &&
                         length(readLines(file.path(w, "leg_rc"))) == 1L))
  expect_identical(readLines(file.path(w, "leg_rc")), "0")
  expect_identical(bucket_calls(w),
                   c("AAAA default 1", "BBBB default 1", "BBBB default 2", "CCCC default 1"))
  lines <- readLines(log)
  # Every build of every try gets the bound (after the operator's own options)
  # and the ungated habitat.
  got <- grep("^GROUP", lines, value = TRUE)
  expect_length(got, 4L)
  expect_true(all(grepl("bound=-c work_mem=1MB -c statement_timeout=7min gate=0", got, fixed = TRUE)))
  expect_match(paste(lines, collapse = "\n"), "PHASE model dispatcher 3 ok quiet", fixed = TRUE)
})

test_that("killing the driver by its name stops the dispatcher's loop between two groups", {
  skip_if_no_data_raw()
  # What `pkill -f study_area_run` does, for one name nothing else has:
  # every process whose command line holds it is killed.
  kill_named <- function(name) {
    ps <- system2("ps", c("-axo", "pid=,command="), stdout = TRUE)
    pids <- as.integer(sub("^ *([0-9]+) .*$", "\\1", grep(name, ps, fixed = TRUE, value = TRUE)))
    expect_gt(length(pids), 0L)
    for (p in pids) tools::pskill(p, tools::SIGTERM)
  }
  # `slow` blocks until the test lets it go, so the kill always lands mid-group.
  run <- function(edit) {
    w <- bucket_world()
    name <- basename(tempfile("lnk745_driver_"))
    bucket_do(w, "AAAA", 1, 'n=0; while [ ! -f "$W/go" ] && [ $n -lt 300 ]; do sleep 0.1; n=$((n + 1)); done')
    start_leg(w, name, edit)
    expect_true(wait_for(function() length(bucket_calls(w)) == 1L))
    kill_named(name)
    Sys.sleep(0.3)
    file.create(file.path(w, "go"))
    wait_for(function() length(bucket_calls(w)) > 1L, secs = 3)
    bucket_calls(w)
  }
  expect_identical(run(identity), "AAAA default 1")
  # The same loop as a process of its own outlives the driver, which is what
  # this test must be able to see.
  apart <- function(leg) {
    out <- sub("wsg_run_bucket dispatcher", "bash data-raw/wsg_run_bucket.sh dispatcher", leg, fixed = TRUE)
    expect_false(identical(out, leg))
    out
  }
  expect_gt(length(run(apart)), 1L)
})

test_that("the driver sources the loop and starts no process for it", {
  skip_if_no_data_raw()
  drv <- readLines(driver_path_745())
  drv <- drv[!grepl("^[[:space:]]*#", drv)]
  expect_length(grep('^source "\\$REPO_ROOT/data-raw/wsg_run_bucket.sh"', drv), 1L)
  leg <- driver_leg()
  leg <- leg[!grepl("^[[:space:]]*#", leg)]
  expect_length(grep("wsg_run_bucket dispatcher \"$CONFIG\"", leg, fixed = TRUE), 1L)
  expect_length(grep("\\b(ba)?sh\\b", leg), 0L)
  # One loop: neither leg calls the group script itself.
  remote <- readLines(testthat::test_path("..", "..", "data-raw", "study_area_remote.sh"))
  remote <- remote[!grepl("^[[:space:]]*#", remote)]
  expect_length(grep("Rscript data-raw/wsg_run_one.R", c(leg, remote), fixed = TRUE), 0L)
})

test_that("the script's work starts from its last line, which bash has read whole by then", {
  skip_if_no_data_raw()
  src <- readLines(bucket_lib())
  last <- src[length(src)]
  expect_match(last, "wsg_run_bucket \"$@\"", fixed = TRUE)
  expect_match(last, "exit", fixed = TRUE)
  # Shown by changing the file under a running loop: lines appended while it
  # runs are never executed.
  w <- bucket_world()
  bucket_do(w, "AAAA", 1, 'echo "echo APPENDED" >> data-raw/wsg_run_bucket.sh')
  r <- run_bucket(w, hosts_bash(), c("job1", "default", "AAAA"))
  expect_identical(r$status, 0L)
  expect_no_match(r$out, "APPENDED", fixed = TRUE)
  # Sourced, it defines the function and runs nothing.
  f <- file.path(w, "s.sh")
  writeLines(c("set -euo pipefail", "set -- AAAA default BBBB",
               sprintf("source %s", shQuote(bucket_lib())), "type -t wsg_run_bucket"), f)
  expect_identical(system2(hosts_bash(), f, stdout = TRUE, stderr = TRUE), "function")
})
