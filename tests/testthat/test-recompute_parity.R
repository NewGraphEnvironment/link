# data-raw/recompute_parity.sh: the rows it measures over are put back when a
# pass fails, a signal ends it or its output closes. The script runs from a copy
# in a temporary tree with `psql` and `Rscript` as stubs on PATH, so nothing
# reaches a database. The stub psql records the SQL it is given; the stub Rscript
# stands in for a pass's jobs.
# data-raw/ is .Rbuildignore'd: absent under R CMD check, these skip.
#
# Nothing here waits for a length of time (link#732). A stub that stands for a slow
# step writes its line to `calls` and holds until the run has done what the test is
# about: sent its signal, or let the job go. Every wait has a deadline, and a run that
# passes one is killed and reported, so a broken script fails and cannot hang.
#
# LNK_TEST_PARITY points the tests at a mutant copy (proving they fail), and
# LNK_TEST_PARITY_HOLD shortens the deadlines for it: seconds a stub holds, 90 when
# not set. The others follow from it (parity_run).

parity_world <- function(env = parent.frame()) {
  dr <- testthat::test_path("..", "..", "data-raw")
  src <- Sys.getenv("LNK_TEST_PARITY", file.path(dr, "recompute_parity.sh"))
  testthat::skip_if_not(file.exists(src), "data-raw/recompute_parity.sh absent")
  testthat::skip_if_not(nzchar(hosts_bash()), "no bash >= 5.1 found")
  testthat::skip_if_not(nzchar(Sys.which("perl")), "perl not installed")
  d <- normalizePath(withr::local_tempdir(.local_envir = env))
  for (x in c("bin", "repo/data-raw")) dir.create(file.path(d, x), recursive = TRUE)
  file.copy(src, file.path(d, "repo", "data-raw", "recompute_parity.sh"))
  file.copy(file.path(dr, "study_area_run.sh"), file.path(d, "repo", "data-raw"))
  exe <- function(name, ...) {
    p <- file.path(d, "bin", name)
    writeLines(c("#!/bin/bash", sprintf("D=%s", shQuote(d)),
                 # until the run leaves file $1, the deadline passes ($2 times HOLD), or the
                 # test is over
                 "hold() { local end=$((SECONDS + HOLD * ${2:-1}))",
                 '  until [ -e "$D/$1" ] || [ "$SECONDS" -ge "$end" ] || [ ! -d "$D" ]; do sleep 0.1; done; }',
                 ...), p)
    Sys.chmod(p, "755")
  }
  # One line per transaction, by what it does.
  exe("psql",
      'case "$*" in',
      '  *to_regnamespace*) cat "$D/leftover" "$D/copy_there" 2>/dev/null; exit 0 ;;',
      '  *information_schema.tables*) echo streams_habitat_bt; exit 0 ;;',
      '  *pg_terminate_backend*) echo "end sessions" >> "$D/calls"',
      '    [ ! -f "$D/slow_end" ] || hold signalled; exit 0 ;;',
      '  *pg_stat_activity*) echo 0; exit 0 ;;',
      '  *"count(DISTINCT"*) echo 1; exit 0 ;;',
      '  *recompute_checksum*) echo tbl,wsg,md5',
      '    [ ! -f "$D/slow_digest" ] || { rm "$D/slow_digest"; echo digest >> "$D/calls"; hold signalled; }',
      '    n=$(grep -c "^job end" "$D/calls"); d=$(cat "$D/differs" 2>/dev/null)',
      '    [ "$n" = "${d:-x}" ] && m=y || m=x',
      '    for t in streams_access streams_habitat_bt streams_mapping_code; do echo "$t,AAAA,$m"; done; exit 0 ;;',
      '  *"DROP SCHEMA"*) echo "drop alone" >> "$D/calls"; exit 0 ;;',
      "esac",
      'in=$(cat)',
      'case "$in" in',
      '  *"CREATE SCHEMA"*) echo "copy" >> "$D/calls"; printf "%s\\n" "$in" > "$D/copy.sql"; echo zz > "$D/copy_there" ;;',
      '  *"DELETE FROM"*) echo "restore" >> "$D/calls"; printf "%s\\n" "$in" > "$D/restore.sql"',
      '    [ ! -f "$D/restore_fails" ] || exit 3',
      '    [ ! -f "$D/slow_restore" ] || { rm "$D/slow_restore"; hold signalled; }',
      # the copy goes in the transaction that puts its rows back
      '    case "$in" in *"DROP SCHEMA"*"COMMIT;"*) [ ! -f "$D/slow_drop" ] || { echo last >> "$D/calls"; hold signalled; }',
      '      rm -f "$D/copy_there"; echo "drop copy" >> "$D/calls" ;; esac ;;',
      "esac")
  exe("Rscript",
      'case "$1" in',
      "  *wsg_recompute_one.R)",
      '    echo $$ >> "$D/job_pids"; echo "job start" >> "$D/calls"',
      '    [ ! -f "$D/slow" ] || hold released',
      # past every deadline of the run, and still not for ever
      '    [ ! -f "$D/stuck" ] || hold never 5',
      '    echo "job end" >> "$D/calls"',
      '    [ ! -f "$D/job_fails" ] || exit 1 ;;',
      "  *fanout_judge.R)",
      '    ! grep -q "	[1-9]" "$2" ;;',
      "esac")
  d
}

# `during`: the signal to send once `calls` holds the line `at`; "0" sends none and
# lets a held job go instead. `reader_gone`: both outputs go to a reader that has
# ended before that, as `... 2>&1 | tee log` leaves them after Ctrl-C. `group`: the
# signal goes to the script and what it is running, as a closed terminal's does.
#
# Returns the jobs still there once the script has ended, in `left`. Status 98 is a
# run that never wrote `at`, 99 one that did not end: both are killed, and fail the
# test unless it is about them (`cut_off`).
#
# A test run started with & or nohup from a script passes its ignored INT, QUIT or HUP
# on to all it starts, and a shell cannot trap a signal that was ignored when it began.
# So run.sh starts through perl, which sets them back; `ignored` are signals to ignore
# first, to show that it does.
parity_run <- function(d, before = character(), during = NULL, reader_gone = FALSE,
                       bash = hosts_bash(), at = "job start", group = FALSE,
                       hold = as.numeric(Sys.getenv("LNK_TEST_PARITY_HOLD", "90")), cut_off = FALSE,
                       ignored = character()) {
  for (f in setdiff(before, list.files(d))) file.create(file.path(d, f))
  sh <- file.path(d, "run.sh")
  writeLines(c(
    # job control: the script gets a process group of its own, and a command started
    # with & would ignore INT and QUIT without it
    "set -m",
    sprintf("D=%s; cd \"$D\"; export HOLD=%d; r=", shQuote(d), ceiling(hold)),
    sprintf("AT_S=%d; LIMIT_S=%d; GONE_S=%d", ceiling(hold * 2 / 3), ceiling(hold * 8 / 3), ceiling(hold / 3)),
    # the jobs by id too: a changed script may give them a group of their own
    'cut_off() { kill -KILL -- "-$p" $r $(cat job_pids 2>/dev/null) 2>/dev/null; wait "$p" $r 2>/dev/null; echo "CUT OFF: $2"; exit "$1"; }',
    sprintf("set -- %s %s AAAA bcfishpass 2", shQuote(bash),
            shQuote(file.path(d, "repo", "data-raw", "recompute_parity.sh"))),
    if (reader_gone) c('mkfifo out; cat out > /dev/null & r=$!', '"$@" < /dev/null > out 2>&1 &')
    else '"$@" < /dev/null &',
    "p=$!; echo $p > script_pid; SECONDS=0",
    if (!is.null(during)) c(
      sprintf("until grep -qsx %s calls; do", shQuote(at)),
      sprintf('  kill -0 "$p" 2>/dev/null || grep -qsx %1$s calls || cut_off 98 "ended with no line: "%1$s', shQuote(at)),
      sprintf('  [ "$SECONDS" -lt "$AT_S" ] || cut_off 98 "no line after $AT_S s: "%s', shQuote(at)),
      "  sleep 0.1", "done",
      if (reader_gone) 'kill "$r"; wait "$r" 2>/dev/null; r=',
      # the file stays: a stub the script runs while it ends finds it there
      if (during == "0") "touch released"
      else sprintf('kill -%s %s; touch signalled', during, if (group) '-- "-$p"' else '"$p"')),
    'while kill -0 "$p" 2>/dev/null; do',
    '  [ "$SECONDS" -lt "$LIMIT_S" ] || cut_off 99 "still running after $LIMIT_S s"',
    "  sleep 0.1", "done",
    'wait "$p"; rc=$?',
    # a job told to stop may take a moment on a busy machine; one left behind holds on
    "end=$((SECONDS + GONE_S))",
    "left() { for j in $(cat job_pids 2>/dev/null); do ! kill -0 $j 2>/dev/null || echo $j; done; }",
    'while [ -n "$(left)" ] && [ "$SECONDS" -lt "$end" ]; do sleep 0.1; done',
    'left > jobs_left; exit "$rc"'), sh)
  out <- withr::with_envvar(
    c(PATH = paste(file.path(d, "bin"), Sys.getenv("PATH"), sep = ":"), LNK_SCHEMA = NA),
    suppressWarnings(system2(hosts_bash(), c("-c", shQuote(paste0(
      if (length(ignored)) sprintf("trap '' %s; ", paste(ignored, collapse = " ")),
      "exec perl -e '$SIG{$_} = q(DEFAULT) for qw(HUP INT QUIT PIPE TERM); exec @ARGV' ",
      shQuote(hosts_bash()), " ", shQuote(sh)))), stdout = TRUE, stderr = TRUE)))
  lines <- function(f) if (file.exists(file.path(d, f))) readLines(file.path(d, f)) else character()
  r <- list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L,
            calls = lines("calls"), left = lines("jobs_left"))
  if (!cut_off && r$status %in% c(98L, 99L)) testthat::fail(r$out)
  r
}

test_that("a clean run puts the rows back and drops its copy once", {
  d <- parity_world()
  r <- parity_run(d)
  expect_identical(r$status, 0L, info = r$out)
  expect_match(r$out, "recompute parity PASSED", fixed = TRUE)
  expect_identical(r$calls, c("copy", rep(c("job start", "job end"), 2), "restore",
                              "job start", "job end", "restore", "drop copy"))
  # the copy is one transaction, so one that is there is whole
  sql <- readLines(file.path(d, "copy.sql"))
  expect_identical(sql[c(1L, length(sql))], c("BEGIN;", "COMMIT;"))
  expect_no_match(paste(sql, collapse = "\n"), "DROP SCHEMA")
  for (t in c("streams_access", "streams_mapping_code", "streams_habitat_bt")) {
    expect_match(paste(sql, collapse = "\n"), paste0("zz_lnk_parity_bak.", t), fixed = TRUE)
  }
})

test_that("a pass that fails still puts the rows back", {
  d <- parity_world()
  r <- parity_run(d, before = "job_fails")
  expect_identical(r$status, 1L)
  expect_match(r$out, "FATAL: pass A did not complete")
  expect_identical(r$calls, c("copy", "job start", "job end", "end sessions",
                              "restore", "drop copy"))
  expect_match(r$out, "restored; fresh is as it was")
})

test_that("a signal during a pass stops its jobs, then puts the rows back", {
  for (sig in c("TERM", "HUP", "INT", "QUIT")) {
    d <- parity_world()
    r <- parity_run(d, before = "slow", during = sig)
    expect_identical(r$status, c(TERM = 143L, HUP = 129L, INT = 130L, QUIT = 131L)[[sig]], info = r$out)
    # the job never got to its end, and nothing is put back before its session is over
    expect_identical(r$calls, c("copy", "job start", "end sessions", "restore", "drop copy"),
                     info = sig)
    expect_identical(r$left, character(), info = sig)
  }
})

test_that("a signal puts the rows back when nothing reads the output any more", {
  d <- parity_world()
  r <- parity_run(d, before = "slow", during = "TERM", reader_gone = TRUE)
  expect_identical(r$calls, c("copy", "job start", "end sessions", "restore", "drop copy"))
  expect_identical(r$left, character())
  expect_gt(r$status, 0L)
})

# The shell on a Mac's PATH is 3.2, and nothing in the script asks for a newer one.
parity_shells <- function() {
  unique(c(hosts_bash(), if (file.exists("/bin/bash")) "/bin/bash"))
}

test_that("however it ends, with or without a reader, in either bash, the rows go back", {
  # signal 0 sends nothing: with the reader gone, the script's own next line ends it
  for (b in parity_shells()) for (sig in c("HUP", "TERM", "INT", "QUIT", "PIPE", "0")) for (gone in c(FALSE, TRUE)) {
    if (sig == "0" && !gone) next   # a clean run, below
    for (fails in if (sig == "0") c(TRUE, FALSE) else FALSE) {
      d <- parity_world()
      r <- parity_run(d, before = c("slow", if (fails) "job_fails"), during = sig, reader_gone = gone, bash = b)
      what <- paste(b, sig, gone, fails)
      expect_identical(tail(r$calls, 3L), c("end sessions", "restore", "drop copy"), info = what)
      expect_identical(sum(r$calls == "restore"), 1L, info = what)
      expect_gt(r$status, 0L, label = what)
      expect_identical("job end" %in% r$calls, sig == "0", info = what)
      expect_identical(r$left, character(), info = what)
    }
  }
})

test_that("a signal while a failed pass is being put back does not stop that", {
  for (b in parity_shells()) for (sig in c("TERM", "INT", "HUP", "QUIT", "PIPE")) {
    r <- parity_run(parity_world(), before = c("job_fails", "slow_end"), during = sig, bash = b,
                    at = "end sessions")
    expect_identical(r$status, 1L, info = paste(b, sig))
    expect_identical(r$calls, c("copy", "job start", "job end", "end sessions", "restore", "drop copy"),
                     info = paste(b, sig))
    expect_match(r$out, "restored; fresh is as it was", info = paste(b, sig))
  }
})

test_that("a signal during the last restore finds the rows back, and says so", {
  for (b in parity_shells()) for (sig in c("TERM", "INT", "HUP", "QUIT", "PIPE")) {
    r <- parity_run(parity_world(), before = "slow_drop", during = sig, bash = b, at = "last")
    expect_match(r$out, "restored; fresh is as it was", info = paste(b, sig))
    expect_no_match(r$out, "FATAL", info = paste(b, sig))
    expect_identical(tail(r$calls, 1L), "end sessions", info = paste(b, sig))
    expect_identical(sum(r$calls == "drop copy"), 1L)
    expect_gt(r$status, 0L)
  }
})

test_that("a terminal that closes on the script and its reader leaves the rows back", {
  at <- c(slow = "job start", slow_digest = "digest", slow_restore = "restore", slow_drop = "last")
  for (b in parity_shells()) for (sig in c("HUP", "INT", "QUIT", "TERM", "PIPE")) for (s in names(at)) {
    d <- parity_world()
    r <- parity_run(d, before = s, during = sig, reader_gone = TRUE, bash = b, at = at[[s]], group = TRUE)
    what <- paste(b, sig, s)
    expect_false(file.exists(file.path(d, "copy_there")), label = what)
    expect_identical(sum(r$calls == "drop copy"), 1L, info = what)
    expect_true("end sessions" %in% r$calls, label = what)
    expect_gt(r$status, 0L, label = what)
  }
})

test_that("digests that differ are both compared, and the verdict is printed", {
  for (b in parity_shells()) {
    d <- parity_world()
    r <- parity_run(d, bash = b)
    expect_match(r$out, "recompute parity PASSED", info = b)
    for (pass in c(B = "2", C = "3")) {
      d <- parity_world()
      writeLines(pass, file.path(d, "differs"))
      r <- parity_run(d, bash = b)
      expect_identical(r$status, 1L)
      expect_match(r$out, if (pass == "2") "FAIL A != B" else "FAIL A != C", fixed = TRUE)
      expect_match(r$out, if (pass == "2") "ok   A == C" else "ok   A == B", fixed = TRUE)
      expect_match(r$out, "digest covers 3 table-WSG")
      expect_match(r$out, "recompute parity FAILED")
      expect_no_match(r$out, "ended early")
      expect_identical(tail(r$calls, 2L), c("restore", "drop copy"))
    }
  }
})

test_that("a restore that fails keeps the copy and says where it is", {
  d <- parity_world()
  r <- parity_run(d, before = c("job_fails", "restore_fails"))
  expect_identical(r$status, 1L)
  expect_match(r$out, "could not put the rows back. They are in zz_lnk_parity_bak", fixed = TRUE)
  expect_false("drop copy" %in% r$calls)
})

test_that("a copy left by an earlier run is refused, and nothing is touched", {
  d <- parity_world()
  writeLines("zz_lnk_parity_bak", file.path(d, "leftover"))
  r <- parity_run(d)
  expect_identical(r$status, 1L)
  expect_match(r$out, "FATAL: the schema zz_lnk_parity_bak is there", fixed = TRUE)
  expect_length(r$calls, 0L)
})

# The harness itself: a script that waits for ever fails a test, and leaves nothing.
test_that("a run that does not end is cut off, with its jobs", {
  d <- parity_world()
  r <- parity_run(d, before = "stuck", hold = 3, cut_off = TRUE)
  expect_identical(r$status, 99L, info = r$out)
  expect_match(r$out, "CUT OFF: still running after 8 s", fixed = TRUE)
  pids <- as.integer(c(readLines(file.path(d, "script_pid")), readLines(file.path(d, "job_pids"))))
  expect_length(pids, 2L)
  # a killed job's entry goes when the system has collected it
  for (i in 1:100) if (any(tools::pskill(pids, 0L))) Sys.sleep(0.1)
  expect_false(any(tools::pskill(pids, 0L)))
  # a job nothing stopped writes this before it is gone, so it is read last
  expect_false("job end" %in% readLines(file.path(d, "calls")))
})

test_that("a line that never comes sends no signal", {
  d <- parity_world()
  r <- parity_run(d, before = "slow", during = "TERM", at = "never", hold = 3, cut_off = TRUE)
  expect_identical(r$status, 98L, info = r$out)
  expect_match(r$out, "CUT OFF: no line after 2 s: never", fixed = TRUE)
  expect_false(file.exists(file.path(d, "signalled")))
  r <- parity_run(parity_world(), during = "TERM", at = "never", cut_off = TRUE)
  expect_match(r$out, "CUT OFF: ended with no line: never", fixed = TRUE)
})

test_that("signals the caller ignores still reach the script", {
  for (sig in c("INT", "QUIT", "HUP")) {
    r <- parity_run(parity_world(), before = "slow", during = sig, ignored = c("INT", "QUIT", "HUP"))
    expect_identical(r$calls, c("copy", "job start", "end sessions", "restore", "drop copy"), info = sig)
    expect_identical(r$left, character(), info = sig)
  }
})
