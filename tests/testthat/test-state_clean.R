# data-raw/state_clean.sh (link#181, link#677). The script runs from a copy in a
# temporary tree, and every command that touches a process, a host or a database
# is a stub on PATH, so no test kills a real process, drops a real table or
# reloads a real snapshot. data-raw/ is .Rbuildignore'd: absent under R CMD
# check, these skip.
#
# LNK_TEST_STATE_CLEAN points the tests at a mutant copy (proving they fail).

sc_source <- function() {
  p <- Sys.getenv("LNK_TEST_STATE_CLEAN")
  if (!nzchar(p)) p <- testthat::test_path("..", "..", "data-raw", "state_clean.sh")
  p <- normalizePath(p, mustWork = FALSE)
  testthat::skip_if_not(file.exists(p), "data-raw/state_clean.sh absent")
  testthat::skip_if_not(nzchar(hosts_bash()), "no bash >= 5.1 found")
  p
}

# Run the script with `args`, one string split on spaces, or I() of a vector with
# one argument in each element. The stub ssh runs its command as the remote shell
# would, on the same stubs, and exits `ssh_rc` whatever the command returned: 0
# is what Tailscale SSH to macOS does. `ssh_run = FALSE` is a server that ran
# nothing and printed nothing. The local checkout and the one the remote side
# changes into (under HOME) are separate trees, each with its own stub
# snapshot_bcfp.sh, so either reload can fail alone.
sc_run <- function(args, ps_out = "", psql_rc = 0L, docker_rc = 0L, ssh_rc = 0L,
                   ssh_run = TRUE, snap_local_rc = 0L, snap_remote_rc = 0L,
                   tofu_rc = 0L, tofu_out = "192.0.2.1",
                   env = parent.frame()) {
  src <- sc_source()
  d <- normalizePath(withr::local_tempdir(.local_envir = env))
  bin <- file.path(d, "bin")
  local <- file.path(d, "checkout", "data-raw")
  remote <- file.path(d, "home", "Projects", "repo", "link", "data-raw")
  # where the script asks tofu for a cloud host's address, as it names it
  sh <- readLines(src, warn = FALSE)
  cloud <- sub(".*cd ~/([^ ]+) && .*tofu output.*", "\\1",
               grep("cd ~/[^ ]+ && .*tofu output", sh, value = TRUE))
  stopifnot(length(cloud) == 1L)
  cloud <- file.path(d, "home", cloud)
  for (x in c(bin, local, remote, cloud, file.path(d, "tmp"))) {
    dir.create(x, recursive = TRUE)
  }
  rec <- file.path(d, "calls.log")
  exe <- function(path, ...) {
    writeLines(c("#!/bin/sh", ...), path)
    Sys.chmod(path, "755")
  }
  stub <- function(name, ...) exe(file.path(bin, name), ...)
  # SQL arrives on standard input, unless the query is an argument
  sql <- function(name, rc) {
    stub(name, sprintf('echo "%s $*" >> "%s"', name, rec),
         sprintf('case "$*" in *" -c "*) ;; *) cat >> "%s" ;; esac', rec),
         sprintf("exit %d", rc))
  }
  sql("psql", psql_rc)
  sql("docker", docker_rc)
  stub("ssh", 'while [ "$1" = "-o" ]; do shift 2; done',
       sprintf('echo "ssh $*" >> "%s"', rec), "shift",
       if (ssh_run) 'sh -c "$*"', sprintf("exit %d", ssh_rc))
  stub("ps", sprintf('printf "%%s\\n" "%s"', ps_out))
  stub("sleep", "exit 0")
  for (n in c("kill", "pkill", "xargs")) {
    stub(n, sprintf('echo "%s $*" >> "%s"', n, rec))
  }
  stub("tofu", sprintf('echo "tofu $*" >> "%s"', rec),
       sprintf("[ %d = 0 ] || exit %d", tofu_rc, tofu_rc),
       sprintf("printf '%%b' %s", shQuote(tofu_out)))
  for (f in c("state_clean.sh", "study_area_remote.sh")) {
    from <- if (f == "state_clean.sh") src else {
      testthat::test_path("..", "..", "data-raw", f)
    }
    stopifnot(file.copy(from, file.path(local, f)))
  }
  exe(file.path(local, "snapshot_bcfp.sh"),
      sprintf('echo "snapshot local $*" >> "%s"', rec), sprintf("exit %d", snap_local_rc))
  exe(file.path(remote, "snapshot_bcfp.sh"),
      sprintf('echo "snapshot remote $*" >> "%s"', rec), sprintf("exit %d", snap_remote_rc))

  withr::local_envvar(PATH = paste(bin, Sys.getenv("PATH"), sep = ":"),
                      HOME = file.path(d, "home"), TMPDIR = file.path(d, "tmp"))
  # Full mode drops every working and fresh schema and kills processes, so the
  # script does not start unless each command it reaches is a stub.
  tools <- c("psql", "docker", "ssh", "ps", "kill", "pkill", "xargs", "tofu")
  at <- system2(hosts_bash(), c("-c", shQuote(paste("type -P", paste(tools, collapse = " ")))),
                stdout = TRUE)
  stopifnot(identical(normalizePath(at), file.path(bin, tools)))
  out <- suppressWarnings(system2(
    hosts_bash(),
    c(shQuote(file.path(local, "state_clean.sh")),
      shQuote(if (inherits(args, "AsIs")) args else unlist(strsplit(args, " ", fixed = TRUE)))),
    stdout = TRUE, stderr = TRUE, stdin = "/dev/null"))
  list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L,
       calls = if (file.exists(rec)) readLines(rec) else character())
}

test_that("--tables= drops each listed table on the local host only, and kills nothing", {
  r <- sc_run("--tables=fresh_default.streams_parent,fresh.scratch_a")
  expect_equal(r$status, 0L)
  sql <- paste(r$calls, collapse = "\n")
  expect_match(sql, "DROP TABLE IF EXISTS fresh_default.streams_parent CASCADE;", fixed = TRUE)
  expect_match(sql, "DROP TABLE IF EXISTS fresh.scratch_a CASCADE;", fixed = TRUE)
  expect_false(any(grepl("^(kill|pkill|xargs|ssh|tofu) ", r$calls)))
  expect_match(r$out, "SKIPPED (--tables= kills nothing)", fixed = TRUE)
})

test_that("--tables= refuses an empty value and an entry that is not schema.table", {
  e <- sc_run("--tables=")
  expect_gt(e$status, 0L)
  expect_match(e$out, "FATAL: --tables= '' is not", fixed = TRUE)
  for (bad in c("streams", "a.b.c", "Fresh.t", "fresh.t;drop", "fresh.t'x")) {
    r <- sc_run(paste0("--tables=", bad))
    expect_gt(r$status, 0L, label = bad)
    expect_match(r$out, "each item is schema.table", info = bad)
    expect_length(r$calls, 0L)
  }
})

test_that("--tables= refuses while a study_area_run.sh is live", {
  r <- sc_run("--tables=fresh.t", ps_out = "501 123 1 0 9:00AM ttys001 bash study_area_run.sh --config=x")
  expect_gt(r$status, 0L)
  expect_match(r$out, "study_area_run.sh is live")
  expect_length(r$calls, 0L)
})

test_that("--tables= reaches another host only when it is named", {
  r <- sc_run("--tables=fresh.t --hosts=somehost")
  expect_equal(r$status, 0L)
  expect_true(any(grepl("^ssh somehost .*docker exec -i fresh-db psql", r$calls)))
  # the SQL reached the remote psql, once there and once here
  expect_identical(sum(r$calls == "DROP TABLE IF EXISTS fresh.t CASCADE;"), 2L)
  expect_match(r$out, "somehost: dropped", fixed = TRUE)
  r2 <- sc_run("--hosts=somehost")
  expect_gt(r2$status, 0L)
})

test_that("--tables= combines with --schemas=", {
  r <- sc_run("--schemas=fresh_x --tables=fresh.t --skip-m1 --skip-cy")
  expect_equal(r$status, 0L)
  sql <- paste(r$calls, collapse = "\n")
  expect_match(sql, "DROP SCHEMA", fixed = TRUE)
  expect_match(sql, "DROP TABLE IF EXISTS fresh.t CASCADE;", fixed = TRUE)
})

test_that("a failed drop fails the run, for --tables= and --schemas=", {
  for (a in c("--tables=fresh.t", "--schemas=fresh_x --skip-m1 --skip-cy")) {
    r <- sc_run(a, psql_rc = 1L)
    expect_gt(r$status, 0L, label = a)
    expect_match(r$out, "drop FAILED", info = a)
    expect_no_match(r$out, "schemas dropped", info = a)
  }
})

test_that("a remote drop is judged by what the remote prints, not by ssh's status (#677)", {
  # psql fails there and ssh exits 0 all the same
  r <- sc_run("--tables=fresh.t --hosts=hosta,hostb", docker_rc = 3L)
  expect_gt(r$status, 0L)
  expect_match(r$out, "hosta: drop FAILED", fixed = TRUE)
  expect_match(r$out, "hostb: drop FAILED", fixed = TRUE)
  expect_match(r$out, "local: dropped", fixed = TRUE)
  expect_no_match(r$out, "host[ab]: dropped")
  # a cloud host the same way
  r <- sc_run("--tables=fresh.t --cy-workspaces=job1", docker_rc = 3L)
  expect_gt(r$status, 0L)
  expect_match(r$out, "cy[job1]: drop FAILED", fixed = TRUE)
  expect_true(any(grepl("^ssh cypher@192.0.2.1 .*docker exec", r$calls)))
  # nothing printed at all, and a connection that failed
  r <- sc_run("--tables=fresh.t --hosts=hosta", ssh_run = FALSE)
  expect_gt(r$status, 0L)
  expect_match(r$out, "hosta: drop FAILED", fixed = TRUE)
  r <- sc_run("--tables=fresh.t --hosts=hosta", ssh_run = FALSE, ssh_rc = 255L)
  expect_gt(r$status, 0L)
  # each failure names a log of this run's own, and it is there to read
  log <- regmatches(r$out, regexpr("(?<=see ).*[.]log", r$out, perl = TRUE))
  expect_match(log, "/tmp/state_clean[.][^/]+/drop_[0-9]+_hosta[.]log$")
  # the full wipe stops at the failed drop, before any reload
  r <- sc_run("--skip-cy", docker_rc = 3L)
  expect_gt(r$status, 0L)
  expect_match(r$out, "m1: drop FAILED", fixed = TRUE)
  expect_false(any(grepl("^snapshot", r$calls)))
})

test_that("a failed reload is named by host and ends the run, on either side (#677)", {
  ok <- sc_run("--skip-cy")
  expect_identical(ok$status, 0L)
  expect_setequal(grep("^snapshot", ok$calls, value = TRUE),
                  c("snapshot local --force", "snapshot remote --force"))
  expect_match(ok$out, "local: reloaded", fixed = TRUE)
  expect_match(ok$out, "m1: reloaded", fixed = TRUE)
  expect_match(ok$out, "snapshot reloaded", fixed = TRUE)

  r <- sc_run("--skip-cy", snap_remote_rc = 1L)
  expect_gt(r$status, 0L)
  expect_match(r$out, "m1: reload FAILED", fixed = TRUE)
  expect_match(r$out, "local: reloaded", fixed = TRUE)
  expect_no_match(r$out, "snapshot reloaded|state_clean.sh complete")

  r <- sc_run("--skip-m1 --cy-workspaces=job1", snap_remote_rc = 1L)
  expect_gt(r$status, 0L)
  expect_match(r$out, "cy[job1]: reload FAILED", fixed = TRUE)

  r <- sc_run("--skip-cy --skip-m1", snap_local_rc = 1L)
  expect_gt(r$status, 0L)
  expect_match(r$out, "local: reload FAILED", fixed = TRUE)
  expect_no_match(r$out, "snapshot reloaded|state_clean.sh complete")
  expect_false(any(grepl("^ssh", r$calls)))
})

test_that("a cloud host asked for by name is not left out in silence (#677)", {
  # a workspace that is not up answers with a warning and exits 0; one that
  # cannot be read fails
  none <- "\\nWarning: No outputs found\\n\\nThe state file either has no outputs defined\\n"
  down <- list(list(tofu_out = none), list(tofu_rc = 1L), list(tofu_out = ""))
  for (x in down) {
    r <- do.call(sc_run, c("--tables=fresh.t --cy-workspaces=job1", x))
    expect_gt(r$status, 0L)
    expect_match(r$out, "no address for the cypher in workspace 'job1'", fixed = TRUE)
    expect_false(any(grepl("^(psql|ssh|docker)", r$calls)))
    # the default list is whichever are up
    r <- do.call(sc_run, c("--skip-m1", x))
    expect_identical(r$status, 0L)
    expect_match(r$out, "WARN: no cypher in workspace job1", fixed = TRUE)
    expect_no_match(r$out, "unbound variable")
    expect_match(r$out, "local: reloaded", fixed = TRUE)
    expect_false(any(grepl("^ssh", r$calls)))
  }
})

test_that("a list option is taken whole or refused: nothing asked for is left out (#677)", {
  ok <- c("--tables=" = "fresh.t", "--schemas=" = "fresh_x", "--hosts=" = "hosta",
          "--cy-workspaces=" = "job1")
  # every option of the script that takes a list is here
  src <- readLines(sc_source(), warn = FALSE)
  opts <- unique(unlist(regmatches(src, gregexpr("^ +--[a-z-]+=(?=\\*\\))", src, perl = TRUE))))
  expect_setequal(trimws(opts), names(ok))
  for (o in names(ok)) {
    v <- ok[[o]]
    base <- if (o %in% c("--tables=", "--schemas=")) character() else "--tables=fresh.t"
    for (bad in c("", ",", paste0(v, ",,", v), paste0(v, ","), paste0(v, "\n", v),
                  paste0("\n", v), paste0(v, " ", v), paste0(v, "'"))) {
      r <- sc_run(I(c(base, paste0(o, bad))))
      expect_gt(r$status, 0L, label = paste0(o, bad))
      expect_match(r$out, paste0("FATAL: ", o, " '"), fixed = TRUE, info = paste0(o, bad))
      expect_identical(r$calls, character(), info = paste0(o, bad))
    }
    r <- sc_run(I(c(base, paste0(o, v), paste0(o, v))))
    expect_gt(r$status, 0L, label = paste(o, "twice"))
    expect_match(r$out, paste0("FATAL: ", o, " is given twice"), fixed = TRUE, info = o)
    expect_identical(r$calls, character(), info = o)
  }
})
