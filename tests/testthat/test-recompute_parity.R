# data-raw/recompute_parity.sh: the rows it measures over are put back when a
# pass fails, a signal ends it or its output closes. The script runs from a copy
# in a temporary tree with `psql` and `Rscript` as stubs on PATH, so nothing
# reaches a database. The stub psql records the SQL it is given; the stub Rscript
# stands in for a pass's jobs.
# data-raw/ is .Rbuildignore'd: absent under R CMD check, these skip.
#
# LNK_TEST_PARITY points the tests at a mutant copy (proving they fail).

parity_world <- function(env = parent.frame()) {
  dr <- testthat::test_path("..", "..", "data-raw")
  src <- Sys.getenv("LNK_TEST_PARITY", file.path(dr, "recompute_parity.sh"))
  testthat::skip_if_not(file.exists(src), "data-raw/recompute_parity.sh absent")
  testthat::skip_if_not(nzchar(hosts_bash()), "no bash >= 5.1 found")
  d <- normalizePath(withr::local_tempdir(.local_envir = env))
  for (x in c("bin", "repo/data-raw")) dir.create(file.path(d, x), recursive = TRUE)
  file.copy(src, file.path(d, "repo", "data-raw", "recompute_parity.sh"))
  file.copy(file.path(dr, "study_area_run.sh"), file.path(d, "repo", "data-raw"))
  exe <- function(name, ...) {
    p <- file.path(d, "bin", name)
    writeLines(c("#!/bin/bash", sprintf("D=%s", shQuote(d)), ...), p)
    Sys.chmod(p, "755")
  }
  # One line per transaction, by what it does.
  exe("psql",
      'case "$*" in',
      '  *to_regnamespace*) cat "$D/leftover" "$D/copy_there" 2>/dev/null; exit 0 ;;',
      '  *information_schema.tables*) echo streams_habitat_bt; exit 0 ;;',
      '  *pg_terminate_backend*) echo "end sessions" >> "$D/calls"; exit 0 ;;',
      '  *pg_stat_activity*) echo 0; exit 0 ;;',
      '  *"count(DISTINCT"*) echo 1; exit 0 ;;',
      '  *recompute_checksum*) echo tbl,wsg,md5',
      '    [ ! -f "$D/slow_digest" ] || { rm "$D/slow_digest"; echo digest >> "$D/calls"; sleep 2; }',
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
      '    [ ! -f "$D/slow_restore" ] || { rm "$D/slow_restore"; sleep 2; }',
      # the copy goes in the transaction that puts its rows back
      '    case "$in" in *"DROP SCHEMA"*"COMMIT;"*) [ ! -f "$D/slow_drop" ] || { echo last >> "$D/calls"; sleep 2; }',
      '      rm -f "$D/copy_there"; echo "drop copy" >> "$D/calls" ;; esac ;;',
      "esac")
  exe("Rscript",
      'case "$1" in',
      "  *wsg_recompute_one.R)",
      '    echo "job start" >> "$D/calls"',
      '    if [ -f "$D/slow" ]; then s=$(cat "$D/slow"); sleep "${s:-20}"; fi',
      '    echo "job end" >> "$D/calls"',
      '    [ ! -f "$D/job_fails" ] || exit 1 ;;',
      "  *fanout_judge.R)",
      '    ! grep -q "	[1-9]" "$2" ;;',
      "esac")
  d
}

# reader_gone: both outputs go to a reader that has ended before the signal, as
# `... 2>&1 | tee log` leaves them after Ctrl-C.
parity_run <- function(d, before = character(), during = NULL, reader_gone = FALSE,
                       bash = hosts_bash(), at = "job start", group = FALSE) {
  for (f in setdiff(before, list.files(d))) file.create(file.path(d, f))
  sh <- file.path(d, "run.sh")
  cmd <- sprintf("%s %s AAAA bcfishpass 2", shQuote(bash),
                 shQuote(file.path(d, "repo", "data-raw", "recompute_parity.sh")))
  # job control, or a command started with & ignores INT and QUIT
  writeLines(if (is.null(during)) cmd else c("set -m",
    if (reader_gone) c(sprintf("mkfifo %1$s; cat %1$s > /dev/null & r=$!",
                               shQuote(file.path(d, "out"))),
                       sprintf("%s > %s 2>&1 &", cmd, shQuote(file.path(d, "out"))))
    else paste(cmd, "&"),
    "p=$!",
    sprintf("for i in $(seq 1 100); do grep -qsx '%s' %s && break; sleep 0.1; done",
            at, shQuote(file.path(d, "calls"))),
    if (reader_gone) "kill $r; wait $r 2>/dev/null",
    # the group: the script and what it is running, as a closed terminal does
    sprintf("kill -%s %s", during, if (group) "-- -$p" else "$p"), "wait $p"), sh)
  t0 <- Sys.time()
  out <- withr::with_envvar(
    c(PATH = paste(file.path(d, "bin"), Sys.getenv("PATH"), sep = ":"), LNK_SCHEMA = NA),
    suppressWarnings(system2(hosts_bash(), sh, stdout = TRUE, stderr = TRUE)))
  calls <- file.path(d, "calls")
  list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L,
       calls = if (file.exists(calls)) readLines(calls) else character(),
       secs = as.numeric(difftime(Sys.time(), t0, units = "secs")))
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
    expect_lt(r$secs, 18)
  }
})

test_that("a signal puts the rows back when nothing reads the output any more", {
  d <- parity_world()
  r <- parity_run(d, before = "slow", during = "TERM", reader_gone = TRUE)
  expect_identical(r$calls, c("copy", "job start", "end sessions", "restore", "drop copy"))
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
      writeLines("1", file.path(d, "slow"))
      if (fails) file.create(file.path(d, "job_fails"))
      r <- parity_run(d, during = sig, reader_gone = gone, bash = b)
      what <- paste(b, sig, gone, fails)
      expect_identical(tail(r$calls, 3L), c("end sessions", "restore", "drop copy"), info = what)
      expect_identical(sum(r$calls == "restore"), 1L, info = what)
      expect_gt(r$status, 0L, label = what)
      expect_lt(r$secs, 20, label = what)
    }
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
