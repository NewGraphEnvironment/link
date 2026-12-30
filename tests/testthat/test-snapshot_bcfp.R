# data-raw/snapshot_bcfp.sh: when it skips, when it loads, and what it exits
# with. The script drops and reloads real tables, so it runs only from a copy in
# a temporary tree where every command it reaches is a stub, and the copy's own
# PATH line, which puts the installed tools first, is made to put the stubs
# first; the run does not start unless each one resolves to its stub. data-raw/ is .Rbuildignore'd:
# absent under R CMD check, these skip.
#
# LNK_TEST_SNAPSHOT_DIR points the tests at an altered copy of data-raw/
# (proving they fail).

snap_dir <- function() {
  d <- Sys.getenv("LNK_TEST_SNAPSHOT_DIR", testthat::test_path("..", "..", "data-raw"))
  testthat::skip_if_not(file.exists(file.path(d, "snapshot_bcfp.sh")),
                        "data-raw/snapshot_bcfp.sh absent")
  normalizePath(d)
}

snap_stub <- function(bin, name, ...) {
  writeLines(c("#!/bin/bash", ...), file.path(bin, name))
  Sys.chmod(file.path(bin, name), "755")
}

# ledger: is this host's row the upstream build. check: what artifact_record.R
# --check prints ("" = all there). views, pscis: is each whole. db: what the
# connection test does ("up", or the words psql fails with). fail: the table whose
# ogr2ogr load fails. empty: the table that loads with no rows. features: the count in a view's file (the stub loads 7 rows).
# stamp_rc: the ledger write's status. settings: lines of the
# per-host settings file, NULL for none.
snap_run <- function(args = character(), ledger = TRUE, check = "", views = TRUE, pscis = TRUE,
                     db = "up", fail = "", empty = "none", stamp_rc = 0L, features = "7", settings = NULL,
                     env = c(PGUSER = "u", PGPASSWORD = "p", PGHOST = "127.0.0.1",
                             PGPORT = "1", PGDATABASE = "d")) {
  src <- snap_dir()
  d <- normalizePath(withr::local_tempdir())
  bin <- file.path(d, "bin")
  for (x in c("bin", "repo/data-raw", "home/.config", "tmp")) {
    dir.create(file.path(d, x), recursive = TRUE)
  }
  rec <- shQuote(file.path(d, "calls"))
  # every argument each tool was given, and the password it found in its environment
  seen <- function(name) c(
    sprintf('echo "%s $*" >> %s', name, shQuote(file.path(d, "args"))),
    sprintf('echo "%s ${PGPASSWORD:-}" >> %s', name, shQuote(file.path(d, "passwords"))),
    sprintf('case "$*" in *artifact_record*) echo "record ${ARTIFACT_PGPASSWORD:-} $DATABASE_URL" >> %s ;; esac',
            shQuote(file.path(d, "passwords"))))
  sh <- readLines(file.path(src, "snapshot_bcfp.sh"))
  at <- grep("^export PATH=", sh)
  stopifnot(length(at) == 1L)
  sh[at] <- sprintf("export PATH=%s:/usr/bin:/bin", shQuote(bin))
  writeLines(sh, file.path(d, "repo", "data-raw", "snapshot_bcfp.sh"))
  file.copy(file.path(src, "snapshot_bcfp_lib.sh"), file.path(d, "repo", "data-raw"))
  if (!is.null(settings)) {
    writeLines(settings, file.path(d, "home", ".config", "snapshot-bcfp.env"))
  }
  yes <- function(x) if (x) "true" else "false"
  snap_stub(bin, "psql", seen("psql"), sprintf('echo "psql $*" >> %s', rec),
            'case "$*" in',
            '  *"SELECT 1") ',
            if (db == "up") "echo 1 ;;" else sprintf("echo %s >&2; exit 2 ;;", shQuote(db)),
            '  *"to_regclass("*"IS NOT NULL"*)',
            # a table that was not here is, once loaded
            sprintf('    case "$*" in *pscis_design*) %s || grep -q "^load .*design" %s && echo t || echo f ;; *) echo t ;; esac ;;',
                    yes(pscis), rec),
            '  *obj_description*)',
            sprintf('    case "$*" in *streams_vw*) %s && echo "snapshot_bcfp.sh: loaded whole" ;; *) echo "snapshot_bcfp.sh: loaded whole" ;; esac; true ;;',
                    yes(views)),
            sprintf('  *"count(*) FROM %s") echo 0 ;;', empty),
            '  *"count(*)"*) echo 7 ;;',
            '  *"attnum IN (1, 2)"*) echo ogc_fid,geom ;;',
            '  *" -c "*) ;;',
            "  *) cat > /dev/null ;;",
            "esac")
  snap_stub(bin, "Rscript", seen("Rscript"), sprintf('echo "Rscript $(echo "$*" | tr "\\n" " " | cut -c1-60)" >> %s', rec),
            'case "$*" in',
            sprintf('  *--check) printf %%s %s; exit %d ;;', shQuote(check), if (nzchar(check)) 3L else 0L),
            sprintf("  *lnk_baseline_current*) printf %s ;;", if (ledger) "TRUE" else "FALSE"),
            sprintf('  *lnk_baseline_append*) echo stamp >> %s; exit %d ;;', rec, stamp_rc),
            "esac")
  snap_stub(bin, "ogr2ogr", seen("ogr2ogr"),
            'case "$*" in *--formats*) echo "  Parquet -vector-"; exit 0 ;; esac',
            'while [ $# -gt 0 ]; do [ "$1" = -nln ] && t="$2"; shift; done',
            sprintf('echo "load $t" >> %s', rec),
            sprintf('[ "$t" != %s ]', shQuote(fail)))
  snap_stub(bin, "ogrinfo", sprintf("echo 'Feature Count: %s'", features))
  snap_stub(bin, "bcdata", seen("bcdata"), sprintf('echo "load $2" >> %s', rec))
  snap_stub(bin, "curl", 'case "$*" in *-sI*) printf "HTTP/1.1 200 OK\\nx-amz-version-id: 1\\n" ;; esac')
  for (n in c("unzip", "aws", "uv", "sleep")) snap_stub(bin, n, "exit 0")
  tools <- c("psql", "Rscript", "ogr2ogr", "ogrinfo", "bcdata", "curl", "unzip", "aws", "uv", "sleep")
  bash <- "/bin/bash"
  if (!file.exists(bash)) bash <- Sys.which("bash")
  found <- system2(bash, c("-c", shQuote(paste0(sh[at], "; type -P ", paste(tools, collapse = " ")))),
                   stdout = TRUE)
  stopifnot(identical(normalizePath(found), file.path(bin, tools)))
  clear <- c(DATABASE_URL = NA, PGUSER = NA, PGPASSWORD = NA, PGHOST = NA, PGPORT = NA,
             PGDATABASE = NA, PGSERVICE = NA, SNAPSHOT_BCFP_NO_PARQUET = NA,
             SNAPSHOT_BCFP_CONN = NA, HOME = file.path(d, "home"), TMPDIR = file.path(d, "tmp"))
  clear[names(env)] <- env
  out <- withr::with_envvar(clear, suppressWarnings(system2(
    bash, c(shQuote(file.path(d, "repo", "data-raw", "snapshot_bcfp.sh")), args),
    stdout = TRUE, stderr = TRUE, stdin = "/dev/null")))
  calls <- if (file.exists(file.path(d, "calls"))) readLines(file.path(d, "calls")) else character()
  lines <- function(f) if (file.exists(file.path(d, f))) readLines(file.path(d, f)) else character()
  list(out = paste(out, collapse = "\n"), status = attr(out, "status") %||% 0L, calls = calls,
       args = lines("args"), passwords = lines("passwords"),
       loads = sub("^load ", "", grep("^load ", calls, value = TRUE)))
}
snap_primitives <- c("whse_fish.pscis_assessment_svw", "whse_fish.pscis_design_proposal_svw",
                     "whse_fish.pscis_habitat_confirmation_svw", "whse_fish.pscis_remediation_svw",
                     "cabd.dams_load", "fresh.modelled_stream_crossings", "bcfishobs.observations")
snap_views <- c("fresh.crossings_vw_bcfp", "fresh.streams_vw_bcfp")

test_that("it skips only where the ledger's build and every table are here", {
  r <- snap_run()
  expect_identical(r$status, 0L)
  expect_match(r$out, "its tables are here; skipping")
  expect_length(r$loads, 0L)
  # nothing is dropped, cleared or stamped on the way to that answer
  expect_false(any(grepl("DROP|CREATE|--clear|stamp", r$calls)))

  # an interrupted load cleared the records at its start; a dropped table
  # outlives its record: the check says each, and either loads
  for (why in c("cabd.dams: no record of a whole load",
                "fresh.modelled_stream_crossings: recorded, but the table is gone")) {
    r <- snap_run(check = why)
    expect_identical(r$status, 0L, info = r$out)
    expect_match(r$out, paste0("its tables do not; loading:\n  ", why), fixed = TRUE)
    expect_identical(r$loads, snap_primitives)
    expect_true("stamp" %in% r$calls)
  }
  # one of the tables no record covers
  r <- snap_run(pscis = FALSE)
  expect_match(r$out, "whse_fish.pscis_design_proposal_svw: not loaded", fixed = TRUE)
  expect_identical(r$loads, snap_primitives)
  # another build upstream
  r <- snap_run(ledger = FALSE)
  expect_identical(r$loads, snap_primitives)
})

test_that("a comparison view that never finished is loaded again, when the views are asked for", {
  r <- snap_run("--with-bcfp-views")
  expect_match(r$out, "skipping")
  r <- snap_run("--with-bcfp-views", views = FALSE)
  expect_match(r$out, "fresh.streams_vw_bcfp: not loaded whole", fixed = TRUE)
  expect_identical(r$loads, c(snap_primitives, snap_views))
  # each is marked whole after its own load, never before
  marks <- grep("COMMENT ON TABLE", r$calls)
  expect_length(marks, 2L)
  expect_true(all(marks > match(paste("load", snap_views), r$calls)))
  r <- snap_run(views = FALSE)
  expect_match(r$out, "skipping")
  # an ogr2ogr that exits 0 on a download that broke off: short of its file's own
  # count, or a count that cannot be read, and neither is marked
  for (n in c("8", "?")) {
    r <- snap_run(c("--with-bcfp-views", "--force"), features = n)
    expect_identical(r$status, 0L)
    expect_match(r$out, "WARNING: fresh.streams_vw_bcfp is not whole: 7 rows")
    expect_false(any(grepl("COMMENT ON TABLE", r$calls)))
  }
  # one that dies part way is not marked, and the run fails
  r <- snap_run(c("--with-bcfp-views", "--force"), fail = "fresh.streams_vw_bcfp")
  expect_gt(r$status, 0L)
  expect_false(r$status %in% c(110L, 111L))
  expect_match(grep("COMMENT ON TABLE", r$calls, value = TRUE), "crossings_vw_bcfp")
})

test_that("a table that loads with no rows stops the snapshot, a comparison view too", {
  for (t in c("cabd.dams_load", "fresh.modelled_stream_crossings", "bcfishobs.observations", snap_views)) {
    r <- snap_run(c("--with-bcfp-views", "--force"), empty = t)
    expect_identical(r$status, 1L, info = t)
    expect_match(r$out, sprintf("FATAL: %s loaded with 0 rows", t), fixed = TRUE)
    # it is the last thing loaded: nothing after it, and no ledger row
    all <- c(snap_primitives, snap_views)
    expect_identical(r$loads, all[seq_len(match(t, all))], info = t)
    expect_false("stamp" %in% r$calls, info = t)
    # and a view with no rows is not marked whole
    expect_false(any(grepl(paste("COMMENT ON TABLE", t), r$calls, fixed = TRUE)), info = t)
  }
})

test_that("--force loads whatever is here", {
  r <- snap_run("--force")
  expect_identical(r$status, 0L)
  expect_match(r$out, "--force given")
  expect_identical(r$loads, snap_primitives)
  expect_true(any(grepl("--clear", r$calls)))
})

test_that("a stamp that fails has a status of its own, and a load that fails another", {
  r <- snap_run("--force", stamp_rc = 1L)
  expect_identical(r$status, 110L)
  expect_match(r$out, "WARNING: the tables are loaded, but the baseline stamp failed")
  expect_identical(r$loads, snap_primitives)
  r <- snap_run("--force", fail = "fresh.modelled_stream_crossings")
  expect_gt(r$status, 0L)
  expect_false(r$status %in% c(110L, 111L))
})

test_that("a database that is down is a warning, and nothing is loaded", {
  # as psql prints it for a name with two addresses
  two <- function(first, second) paste0(
    "psql: error: connection to server at \"localhost\" (::1), port 1 failed: ", first,
    "\n\tIs the server running on that host and accepting TCP/IP connections?\n",
    "connection to server at \"localhost\" (127.0.0.1), port 1 failed: ", second)
  down <- c("connection to server failed: Connection refused",
            two("Connection refused", "Connection refused"),
            two("Connection refused", "FATAL:  the database system is starting up"),
            two("Connection refused", "server closed the connection unexpectedly\n\tThis probably means the server terminated"),
            # what a server adds to its own message, and what psql says of the password file
            two("Connection refused", "FATAL:  the database system is not yet accepting connections\nDETAIL:  Consistent recovery state has not been yet reached."),
            two("Connection refused", "FATAL:  the database system is starting up\nHINT:  x\nCONTEXT:  x\nQUERY:  x\nLOCATION:  x"),
            paste0("WARNING: password file \"/h/.pgpass\" has group or world access; permissions should be u=rw (0600) or less\n",
                   two("Connection refused", "Connection refused")),
            "connection to server failed: FATAL:  the database system is starting up",
            "could not connect: No such file or directory",
            "timeout expired")
  for (args in list(character(), "--force")) {
    for (x in down) {
      r <- snap_run(args, db = x)
      expect_identical(r$status, 111L, info = x)
      expect_match(r$out, "\nWARNING: nothing loaded: the database could not be reached: ")
      expect_length(r$calls, 1L)
    }
  }
  # a server that answers and refuses is a fault, not a stopped database, and so is
  # what cannot be read as either
  for (x in c('connection failed: FATAL:  password authentication failed for user "u"',
              "connection failed: fe_sendauth: no password supplied",
              two("Connection refused", "fe_sendauth: no password supplied"),
              two("Connection refused", "FATAL:  no such database"),
              two("Connection refused", "server does not support SSL, but SSL was required"),
              two("Connection refused", "received invalid response to SSL negotiation: H"),
              two("FATAL:  no such database", "Connection refused"), "",
              two("Connection refused", "FATAL:  no pg_hba.conf entry\nDETAIL:  the server is starting up"),
              "WARNING: password file \"/h/.pgpass\" is not a plain file",
              'invalid integer value "x" for connection option "port"',
              'could not translate host name "h" to address')) {
    r <- snap_run(db = x)
    expect_identical(r$status, 1L, info = x)
    expect_match(r$out, "FATAL: the database refused the connection, or the address is wrong")
    expect_length(r$calls, 1L)
  }
})

test_that("with no settings it warns and loads nothing; settings that name no database are a fault", {
  r <- snap_run(env = character())
  expect_identical(r$status, 111L)
  expect_match(r$out, "WARNING: nothing loaded: .*snapshot-bcfp.env is missing")
  expect_length(r$calls, 0L)
  r <- snap_run(env = character(), settings = "PGUSER=u")
  expect_identical(r$status, 1L)
  expect_match(r$out, "FATAL: .*snapshot-bcfp.env gives neither")
  expect_length(r$calls, 0L)
  # the settings file alone is what a scheduled run has
  r <- snap_run(env = character(), settings = c("PGUSER=u", "PGPASSWORD=p", "PGDATABASE=d"))
  expect_identical(r$status, 0L)
  expect_match(r$out, "skipping")
})

test_that("artifact_record.R --check names what is not loaded, and writes nothing (live)", {
  conn <- skip_if_no_db()
  info <- DBI::dbGetInfo(conn)
  skip_if(!info$host %in% c("localhost", "127.0.0.1"), "not the local docker fwapg")
  script <- file.path(snap_dir(), "artifact_record.R")
  check <- function(host, password = "postgres") {
    out <- withr::with_dir(testthat::test_path("..", ".."), suppressWarnings(system2(
      file.path(R.home("bin"), "Rscript"), c(shQuote(script), "--check"), stdout = TRUE,
      stderr = FALSE,
      env = c("DATABASE_URL=postgresql://postgres@localhost:5432/fwapg",
              paste0("ARTIFACT_PGPASSWORD=", password), paste0("LNK_HOST_ALIAS=", host)))))
    list(out = as.character(out), status = attr(out, "status") %||% 0L)
  }
  n <- function() DBI::dbGetQuery(conn, "SELECT count(*)::int n FROM provenance.source_artifact")$n
  skip_if_not(isTRUE(DBI::dbGetQuery(conn, "SELECT to_regclass('provenance.source_artifact') IS NOT NULL t")$t),
              "no provenance table")
  before <- n()
  r <- check("no-such-host")
  expect_identical(r$status, 3L)
  expect_setequal(r$out, paste0(link:::.lnk_vintage_primitives(), ": no record of a whole load"))
  expect_identical(n(), before)
  # the password is the one it was handed: another is refused
  r <- check("no-such-host", "not-the-password")
  expect_identical(r$status, 1L)
  expect_length(r$out, 0L)
})

test_that("the password reaches every tool, and no command line and no log line", {
  pw <- "p@ss/w%41rd \\n:x"
  pg <- c(PGUSER = "u", PGPASSWORD = pw, PGHOST = "127.0.0.1", PGPORT = "1", PGDATABASE = "d")
  url <- "DATABASE_URL='postgresql://u:p%40ss%2Fw%2541rd%20%5Cn%3Ax@127.0.0.1:1/d'"   # gitleaks:allow
  runs <- list(snap_run(c("--force", "--with-bcfp-views"), env = pg),
               snap_run(c("--force", "--with-bcfp-views"), env = character(), settings = url))
  for (r in runs) {
    expect_identical(r$status, 0L, info = r$out)
    expect_identical(r$loads, c(snap_primitives, snap_views))
    for (part in c("p@ss", "p%40ss", "w%41rd", "w%2541rd")) {
      expect_false(any(grepl(part, c(r$args, r$out), fixed = TRUE)), label = part)
    }
    expect_match(r$out, "snapshot_bcfp: the database is postgresql://u@127.0.0.1:1/d\n", fixed = TRUE)
    # (the look at GDAL's formats comes before any database is named)
    expect_setequal(setdiff(r$passwords, "ogr2ogr "), c(paste(c("psql", "Rscript", "ogr2ogr", "bcdata"), pw),
                                   paste("record", pw, "postgresql://u@127.0.0.1:1/d")))
  }
  # it is named before anything is dropped
  r <- snap_run("--force", env = pg, db = "connection refused")
  expect_match(r$out, "^snapshot_bcfp: the database is ")
})

test_that("a caller's database is the one loaded, whatever a settings file names", {
  there <- "DATABASE_URL=postgresql://su:sp@settings.invalid:9/sd"
  pg <- c(PGUSER = "u", PGPASSWORD = "p", PGHOST = "127.0.0.1", PGPORT = "1", PGDATABASE = "d",
          DATABASE_URL = "postgresql://iu:ip@inherited.invalid:8/id")
  address <- function(r) unique(sub(".*(postgresql://[^ ]*).*", "\\1", grep("^psql ", r$args, value = TRUE)))
  r <- snap_run("--force", settings = there, env = c(pg, SNAPSHOT_BCFP_CONN = "caller"))
  expect_identical(r$status, 0L, info = r$out)
  expect_identical(address(r), "postgresql://u@127.0.0.1:1/d")
  expect_false(any(grepl("invalid", c(r$args, r$out, r$passwords))))
  # not asked to, the settings file decides, as a scheduled run has it
  r <- snap_run("--force", settings = there, env = pg)
  expect_identical(address(r), "postgresql://su@settings.invalid:9/sd")
  # and over an inherited address when it uses the other form
  r <- snap_run("--force", settings = c("PGUSER=su", "PGPASSWORD=sp", "PGDATABASE=sd", "PGHOST=settings.invalid"),
                env = pg)
  expect_identical(address(r), "postgresql://su@settings.invalid:1/sd")
  # a caller that names none is a fault, and nothing else is fallen back on
  r <- snap_run("--force", settings = there, env = c(SNAPSHOT_BCFP_CONN = "caller"))
  expect_identical(r$status, 1L)
  expect_match(r$out, "FATAL: SNAPSHOT_BCFP_CONN=caller needs")
  expect_length(r$calls, 0L)
  r <- snap_run("--force", env = c(pg, SNAPSHOT_BCFP_CONN = "Caller"))
  expect_identical(r$status, 1L)
  expect_length(r$calls, 0L)
  # an address that cannot be split is not printed
  r <- snap_run("--force", env = c(DATABASE_URL = "postgresql://u:hid/den@h/d"))   # gitleaks:allow
  expect_identical(r$status, 1L)
  expect_match(r$out, "FATAL: the database's address is not")
  expect_no_match(r$out, "den")
  expect_length(r$calls, 0L)
})

test_that("every script that reloads the snapshot names its own database", {
  d <- snap_dir()
  for (f in c("study_area_run.sh", "state_clean.sh", "cypher_prep.sh")) {
    sh <- grep("^ *#", readLines(file.path(d, f)), value = TRUE, invert = TRUE)
    expect_length(grep("SNAPSHOT_BCFP_CONN=caller", sh), 1L)
    # and before it runs the loader (the driver names it in a message too)
    expect_lt(grep("SNAPSHOT_BCFP_CONN=caller", sh),
              max(grep("bash (data-raw/)?snapshot_bcfp.sh", sh)))
  }
})
