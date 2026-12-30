# Tests for data-raw/schema_consolidate.R's handling of the log tables
# (link#354). The script runs over ssh, so these drive its two pure helpers
# and, live, the destination-side psql script it writes.
#
# data-raw/ is .Rbuildignore'd, so an installed package legitimately does not
# have the script; that, not skip_on_cran(), is the honest guard.
consolidate_script <- function() {
  testthat::test_path("..", "..", "data-raw", "schema_consolidate.R")
}

source_consolidate <- function(env = parent.frame()) {
  script <- consolidate_script()
  testthat::skip_if_not(file.exists(script),
                        "data-raw/schema_consolidate.R not in this tree")
  e <- new.env(parent = globalenv())
  sys.source(script, envir = e)
  e
}

test_that("log tables are split from persist tables, in discovery order", {
  e <- source_consolidate()
  wgc <- c("barriers", "log", "log_input", "log_recompute", "streams",
           "streams_habitat_bt")
  out <- e$consolidate_tables_split(wgc)
  expect_identical(out$history, c("log", "log_input", "log_recompute"))
  expect_identical(out$persist, c("barriers", "streams", "streams_habitat_bt"))
  # Every log table is history, including the config-hash ones that carry no
  # watershed_group_code today and so are never discovered.
  expect_identical(e$consolidate_tables_split(names(.lnk_log_specs()))$persist,
                   character(0))
})

test_that("the swap replaces a bucket's persist rows, and log rows by key only", {
  e <- source_consolidate()
  sql <- e$consolidate_swap_sql("s", "stg", list(
    log_input = c("run_id", "watershed_group_code", "table_name", "row_count"),
    log = c("run_id", "watershed_group_code"),
    streams = c("id_segment", "watershed_group_code")), c("ADMS", "BULK"))
  # the log tables last: every group a dispatcher models beside this writes them
  expect_identical(names(sql), c("streams", "log_input", "log"))
  expect_identical(sql$streams, list(
    delete = "DELETE FROM s.streams WHERE watershed_group_code IN ('ADMS', 'BULK')",
    insert = paste("INSERT INTO s.streams (id_segment, watershed_group_code)",
                   "SELECT id_segment, watershed_group_code FROM stg.streams")))
  expect_identical(sql$log_input$delete, paste(
    "DELETE FROM s.log_input d USING stg.log_input s",
    "WHERE (d.run_id, d.table_name) = (s.run_id, s.table_name)"))
  # a log table's group is never what its rows are deleted by
  expect_no_match(c(sql$log$delete, sql$log_input$delete), "watershed_group_code")
  expect_error(
    e$consolidate_swap_sql("s", "stg", list(log = c("watershed_group_code", "host")), "ADMS"),
    "primary key column\\(s\\) run_id of s.log are not shared")
})

test_that("a table is loaded into the staging schema, by name", {
  e <- source_consolidate()
  cmd <- e$consolidate_stage_cmd("stg", "streams", c("id_segment", "geom"), "/tmp/x.tsv")
  expect_match(cmd, "psql -X -v ON_ERROR_STOP=1 -c \"COPY stg.streams (id_segment, geom) FROM STDIN\" < ",
               fixed = TRUE)
})

test_that("a group whose destination log is newer refuses the source", {
  e <- source_consolidate()
  dest <- data.frame(watershed_group_code = c("ADMS", "BULK", "DUNC", "KOTL"),
                     newest = c(100, 200, 300, 400))
  src <- data.frame(watershed_group_code = c("ADMS", "BULK", "DUNC", "NEWW"),
                    newest = c(100, 250, 299, 1))
  # ADMS same build, BULK older here: fine. DUNC newer here, KOTL logged here
  # and not on the source: refused. NEWW has no row here: fine.
  expect_identical(e$consolidate_newer_on_dest(dest, src), c("DUNC", "KOTL"))
  expect_identical(
    e$consolidate_newer_on_dest(dest[0, ], src), character(0))
})

# -- The whole copy, from a source to here ---------------------------------
# Both sides are schemas of this test's own on the local database. The stub ssh
# runs the remote command here with the destination's name read as the source's,
# so the script's own SQL runs unchanged.

# `conn` is the test's own: skip_if_no_db() closes it when its caller ends.
consol_world <- function(conn, env = parent.frame()) {
  e <- source_consolidate()
  skip_if(!nzchar(Sys.which("psql")), "psql not on PATH")
  info <- DBI::dbGetInfo(conn)
  skip_if(!identical(as.character(info$port), "5432") ||
            !info$host %in% c("localhost", "127.0.0.1"),
          "not the local docker fwapg the script writes to")
  DBI::dbExecute(conn, "SET client_min_messages TO warning")
  dst <- local_test_schema(conn, "consol_dst", env = env)
  src <- local_test_schema(conn, "consol_src", env = env)
  run <- function(...) DBI::dbExecute(conn, sprintf(...))
  for (sc in c(dst, src)) {
    link:::.lnk_log_create_tables(conn, sc)
    for (t in c("streams", "streams_habitat_bt")) {
      run("CREATE TABLE %s.%s (id_segment int, watershed_group_code text, build text)", sc, t)
    }
  }
  # the key is the destination's, so a source can hold rows it will refuse
  run("ALTER TABLE %s.streams ADD PRIMARY KEY (id_segment, watershed_group_code)", dst)
  # here: ADMS as an earlier run built it (B still open), and BULK, which no
  # source sends
  run("INSERT INTO %s.streams VALUES (1,'ADMS','old'), (2,'ADMS','old'), (1,'BULK','old')", dst)
  run("INSERT INTO %s.streams_habitat_bt VALUES (1,'ADMS','old'), (1,'BULK','old')", dst)
  run("INSERT INTO %s.log (run_id, watershed_group_code, date_start, date_end)
       VALUES ('A','ADMS','2026-08-01','2026-08-01'), ('B','ADMS','2026-10-01',NULL),
              ('D','BULK','2026-10-01','2026-10-01')", dst)
  run("INSERT INTO %s.log_input (run_id, watershed_group_code, table_name, row_count)
       VALUES ('A','ADMS','streams',1), ('B','ADMS','streams',2)", dst)
  # there: ADMS built again (C), B now closed, and GONE, which is not asked for
  run("INSERT INTO %s.streams VALUES (1,'ADMS','new'), (2,'ADMS','new'), (3,'ADMS','new'),
                                     (1,'GONE','new')", src)
  run("INSERT INTO %s.streams_habitat_bt VALUES (3,'ADMS','new')", src)
  run("INSERT INTO %s.log (run_id, watershed_group_code, date_start, date_end)
       VALUES ('B','ADMS','2026-10-01','2026-10-02'), ('C','ADMS','2026-10-17','2026-10-17')", src)
  run("INSERT INTO %s.log_input (run_id, watershed_group_code, table_name, row_count)
       VALUES ('B','ADMS','streams',20), ('C','ADMS','streams',3)", src)
  d <- withr::local_tempdir(.local_envir = env)
  rows <- function(sc) {
    q <- function(sql) do.call(paste, DBI::dbGetQuery(conn, sprintf(sql, sc)))
    list(streams = q("SELECT watershed_group_code, id_segment, build FROM %s.streams ORDER BY 1, 2"),
         habitat = q("SELECT watershed_group_code, id_segment, build FROM %s.streams_habitat_bt ORDER BY 1, 2"),
         log = q("SELECT run_id, date_end::date FROM %s.log ORDER BY 1"),
         log_input = q("SELECT run_id, row_count FROM %s.log_input ORDER BY 1"))
  }
  # fail_on: a remote command matching it exits 1 with nothing sent. itself: the
  # host's database is the destination's own, schema and all.
  consolidate <- function(fail_on = NULL, itself = FALSE, ...) {
    writeLines(c("#!/bin/sh", 'for a in "$@"; do last="$a"; done',
                 if (!is.null(fail_on)) sprintf(
                   'case "$last" in *%s*) echo __LNK_RC__=1 >&2; exit 0 ;; esac', shQuote(fail_on)),
                 sprintf('sh -c "$(printf "%%s" "$last" | sed "s/%s/%s/g")"', dst,
                         if (itself) dst else src)),
               file.path(d, "ssh"))
    Sys.chmod(file.path(d, "ssh"), "755")
    withr::local_path(d)
    out <- NULL
    printed <- utils::capture.output(out <- e$schema_consolidate(
      dst, list(list(host = "h", via = "psql", bucket = "ADMS")),
      backup = FALSE, dest_conn = conn, verify = FALSE, ...))
    c(out$sources$h, list(printed = paste(printed, collapse = "\n")))
  }
  staging <- function() e$consolidate_staging_leftovers(conn, dst)
  list(e = e, conn = conn, dst = dst, src = src, run = run, rows = rows,
       consolidate = consolidate, staging = staging)
}

test_that("a copied bucket replaces the old rows and keeps the log's history (live)", {
  w <- consol_world(skip_if_no_db())
  r <- w$consolidate()
  expect_true(r$ok, info = r$printed)
  got <- w$rows(w$dst)
  expect_identical(got$streams, c("ADMS 1 new", "ADMS 2 new", "ADMS 3 new", "BULK 1 old"))
  expect_identical(got$habitat, c("ADMS 3 new", "BULK 1 old"))
  # A survives, B is replaced (its end set), C is added, BULK's D is untouched
  expect_identical(got$log, c("A 2026-08-01", "B 2026-10-02", "C 2026-10-17", "D 2026-10-01"))
  expect_identical(got$log_input, c("A 1", "B 20", "C 3"))
  # the source gives up what was asked for and nothing else
  expect_identical(w$rows(w$src)$streams, "GONE 1 new")
  expect_length(w$staging(), 0L)
})

test_that("collecting the same groups again passes and changes nothing (live)", {
  w <- consol_world(skip_if_no_db())
  expect_true(w$consolidate(keep_source = TRUE)$ok)
  once <- w$rows(w$dst)
  r <- w$consolidate(keep_source = TRUE)
  expect_true(r$ok, info = r$printed)
  expect_identical(w$rows(w$dst), once)
})

test_that("a copy that fails leaves the old rows, here and there (live)", {
  w <- consol_world(skip_if_no_db())
  here <- w$rows(w$dst)
  there <- w$rows(w$src)
  # one table of four, and not the first
  r <- w$consolidate(fail_on = paste0(w$dst, ".streams_habitat_bt WHERE"))
  expect_false(r$ok)
  expect_identical(r$stage, "source_copy")
  expect_identical(r$errored, "streams_habitat_bt")
  expect_identical(w$rows(w$dst), here)
  expect_identical(w$rows(w$src), there)
  expect_length(w$staging(), 0L)

  # rows the destination refuses: every table is rolled back, not only that one
  w$run("INSERT INTO %s.streams VALUES (3,'ADMS','twice')", w$src)
  there <- w$rows(w$src)
  r <- w$consolidate()
  expect_false(r$ok)
  expect_identical(r$stage, "swap")
  expect_match(r$printed, "rolled back")
  expect_identical(w$rows(w$dst), here)
  expect_identical(w$rows(w$src), there)
  expect_length(w$staging(), 0L)
})

test_that("a source with no rows for its bucket clears nothing (live)", {
  w <- consol_world(skip_if_no_db())
  w$run("DELETE FROM %s.streams WHERE watershed_group_code = 'ADMS'", w$src)
  w$run("DELETE FROM %s.streams_habitat_bt", w$src)
  here <- w$rows(w$dst)
  # its log says the group was built, and its log rows would be new here
  r <- w$consolidate()
  expect_false(r$ok)
  expect_identical(r$stage, "copy_empty")
  expect_identical(w$rows(w$dst), here)
})

test_that("a source that is the destination's own database is refused (live)", {
  w <- consol_world(skip_if_no_db())
  here <- w$rows(w$dst)
  r <- w$consolidate(itself = TRUE)
  expect_false(r$ok)
  expect_identical(r$stage, "source_is_dest")
  expect_identical(w$rows(w$dst), here)
  expect_length(w$staging(), 0L)
  # and one that cannot be asked
  r <- w$consolidate(fail_on = "pg_namespace")
  expect_false(r$ok)
  expect_identical(r$stage, "source_identity")
  expect_match(r$printed, "could not ask")
  expect_identical(w$rows(w$dst), here)
})

test_that("a staging schema whose consolidate is still running is left (live)", {
  w <- consol_world(skip_if_no_db())
  busy <- DBI::dbConnect(RPostgres::Postgres(), host = "localhost", port = 5432L,
                         dbname = "fwapg", user = "postgres", password = "postgres")
  withr::defer(if (DBI::dbIsValid(busy)) DBI::dbDisconnect(busy))
  theirs <- w$e$consolidate_staging_create(busy, w$dst, function(...) NULL)
  withr::defer(w$run("DROP SCHEMA IF EXISTS %s CASCADE", theirs), priority = "first")
  Sys.sleep(1.1)   # a name is to the second
  r <- w$consolidate()
  expect_true(r$ok, info = r$printed)
  expect_match(r$printed, paste("leaving", theirs), fixed = TRUE)
  expect_identical(w$staging(), theirs)
  # once its connection has ended, however that came about, the next one drops it
  DBI::dbDisconnect(busy)
  Sys.sleep(1.1)
  r <- w$consolidate(keep_source = TRUE)
  expect_match(r$printed, paste("dropping", theirs), fixed = TRUE)
  expect_length(w$staging(), 0L)
})

test_that("a staging schema an earlier call left is dropped, and said (live)", {
  w <- consol_world(skip_if_no_db())
  other <- paste0(w$dst, "_other")
  left <- w$e$consolidate_staging_create(w$conn, w$dst, function(...) NULL)
  # another schema's: its consolidate may be running now
  theirs <- sprintf("zz_consolidate_260101000000_%d", Sys.getpid())
  withr::defer(w$run("DROP SCHEMA IF EXISTS %s CASCADE", theirs), priority = "first")
  w$run("CREATE SCHEMA %s", theirs)
  w$run("COMMENT ON SCHEMA %s IS '%s'", theirs, w$e$consolidate_staging_comment(other))
  expect_identical(w$staging(), left)
  Sys.sleep(1.1)   # a name is to the second
  r <- w$consolidate()
  expect_true(r$ok, info = r$printed)
  expect_match(r$printed, paste("dropping", left), fixed = TRUE)
  expect_length(w$staging(), 0L)
  expect_identical(w$e$consolidate_staging_leftovers(w$conn, other), theirs)
})

test_that("a destination missing link's persist tables refuses the source", {
  e <- source_consolidate()
  # An image's leftovers seen in every 2026 consolidate log: not link's.
  leftovers <- c("streams_bt", "streams_ch", "streams_habitat", "streams_v2")
  expect_identical(e$consolidate_missing_persist(leftovers), character(0))
  # A habitat table for a species outside the run's config is a leftover too.
  expect_identical(
    e$consolidate_missing_persist(c("streams", "streams_habitat_ko", "streams_v2",
                                    "barriers", "streams_mapping_code")),
    c("streams", "barriers", "streams_mapping_code"))
})

test_that("a backup that fails stops, and one that works names its file (live)", {
  e <- source_consolidate()
  conn <- skip_if_no_db()
  skip_if(!nzchar(Sys.which("pg_dump")), "pg_dump not on PATH")
  info <- DBI::dbGetInfo(conn)
  skip_if(!identical(as.character(info$port), "5432") ||
            !info$host %in% c("localhost", "127.0.0.1"),
          "not the local docker fwapg the dump reads")
  d <- withr::local_tempdir()
  absent <- paste0("lnk_test_absent_", Sys.getpid())
  expect_error(suppressMessages(
    e$schema_consolidate_backup(absent, file.path(d, "a.dump"))),
    "pg_dump of lnk_test_absent_[0-9]+ failed")

  sc <- paste0("lnk_test_consol_bak_", Sys.getpid())
  DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", sc))
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", sc)))
  DBI::dbExecute(conn, sprintf("CREATE TABLE %s.t AS SELECT 1 AS x", sc))
  p <- file.path(d, "b.dump")
  expect_identical(suppressMessages(e$schema_consolidate_backup(sc, p)), p)
  expect_gt(file.size(p), 0)
  # neither leaves a part-written dump, and the failed one no dump at all
  expect_identical(list.files(d), "b.dump")

  # the default is a folder no other account can read, whatever it was before
  withr::local_envvar(XDG_STATE_HOME = file.path(d, "state"))
  dir.create(e$consolidate_backup_dir(), recursive = TRUE, mode = "0755")
  p <- suppressMessages(e$schema_consolidate_backup(sc))
  expect_identical(dirname(p), file.path(d, "state", "link", "backup"))
  expect_identical(format(file.mode(dirname(p))), "700")
  expect_gt(file.size(p), 0)
})

# -- An ssh that exits 0 whatever the remote command returned (link#376) ----
# Tailscale SSH to macOS does this. Every remote call goes through
# consolidate_remote(), which reads the status the remote shell prints.

# A stub ssh on PATH: runs the remote command (its last argument) locally,
# then exits with `exit_with` whatever that command returned.
stub_ssh <- function(env = parent.frame(), exit_with = 0L, run = TRUE) {
  d <- withr::local_tempdir(.local_envir = env)
  body <- if (run) "sh -c \"$last\"" else ":"
  writeLines(c("#!/bin/sh", 'for a in "$@"; do last="$a"; done', body,
               sprintf("exit %d", exit_with)), file.path(d, "ssh"))
  Sys.chmod(file.path(d, "ssh"), "755")
  withr::local_envvar(PATH = paste(d, Sys.getenv("PATH"), sep = ":"),
                      .local_envir = env)
  d
}

test_that("a failed remote command fails even when ssh exits 0", {
  e <- source_consolidate()
  stub_ssh()
  r <- e$consolidate_remote("h", "echo partial; exit 3")
  expect_identical(r$rc, 3L)
  expect_identical(r$out, "partial")
  r <- e$consolidate_remote("h", "echo 'A|1'; echo 'B|2'")
  expect_identical(r$rc, 0L)
  expect_identical(r$out, c("A|1", "B|2"))
})

test_that("a status the remote shell never printed is a failure", {
  e <- source_consolidate()
  # The session ran nothing it could report (dropped, or killed), and ssh
  # still exited 0: no trailer is never read as success.
  stub_ssh(run = FALSE)
  expect_identical(e$consolidate_remote("h", "true")$rc, 255L)
})

test_that("ssh's own failure wins over anything printed", {
  e <- source_consolidate()
  stub_ssh(exit_with = 255L)
  expect_identical(e$consolidate_remote("h", "true")$rc, 255L)
})

test_that("a copy to a file keeps the data clean of the trailer", {
  e <- source_consolidate()
  stub_ssh()
  f <- withr::local_tempfile(fileext = ".tsv")
  r <- e$consolidate_remote("h", "printf 'a\\tb\\n'; echo oops >&2; exit 2",
                            stdout_path = f)
  expect_identical(r$rc, 2L)
  expect_identical(readLines(f), "a\tb")
  expect_identical(r$err, "oops")
  r <- e$consolidate_remote("h", "printf 'a\\tb\\n'", stdout_path = f)
  expect_identical(r$rc, 0L)
  expect_identical(readLines(f), "a\tb")
})

test_that("the remote command's own quotes survive the round trip", {
  e <- source_consolidate()
  stub_ssh()
  r <- e$consolidate_remote("h", "printf '%s\\n' \"it's\" 'A','B'")
  expect_identical(r$rc, 0L)
  expect_identical(r$out, c("it's", "A,B"))
})

test_that("schema_consolidate reaches a source only through consolidate_remote", {
  e <- source_consolidate()
  body <- paste(deparse(body(e$schema_consolidate)), collapse = "\n")
  # A raw ssh call there would trust ssh's exit status again.
  expect_no_match(body, "ssh '", fixed = TRUE)
  expect_match(body, "consolidate_remote(", fixed = TRUE)
})

test_that("a load is counted from psql's COPY tag, never assumed", {
  e <- source_consolidate()
  expect_identical(e$consolidate_copy_count("COPY 12"), 12L)
  expect_identical(e$consolidate_copy_count("COPY 0"), 0L)
  # No tag, or anything else: unknown, which never equals what was sent.
  expect_identical(e$consolidate_copy_count(character()), NA_integer_)
  expect_identical(e$consolidate_copy_count(c("COPY 1", "COPY 2")), NA_integer_)
  expect_identical(e$consolidate_copy_count("ERROR: x"), NA_integer_)
})

test_that("every table's load is checked against what was sent", {
  e <- source_consolidate()
  body <- paste(deparse(body(e$schema_consolidate)), collapse = "\n")
  expect_match(body, "consolidate_copy_count(dest_out)", fixed = TRUE)
  expect_match(body, "copy_count", fixed = TRUE)
  # and what lands is held to what was staged
  conn <- skip_if_no_db()
  s <- local_test_schema(conn, "consol_swap")
  DBI::dbExecute(conn, sprintf("CREATE TABLE %s.t AS SELECT 1 AS x", s))
  sql <- list(t = list(delete = sprintf("DELETE FROM %s.t", s),
                       insert = sprintf("INSERT INTO %s.t SELECT 2", s)))
  expect_error(e$consolidate_swap(conn, sql, c(t = 2L)), "took 1 rows of 2 staged")
  expect_identical(DBI::dbGetQuery(conn, sprintf("SELECT x FROM %s.t", s))$x, 1L)
})

test_that("consolidate takes link's tables only, never a schema's primitives", {
  e <- source_consolidate()
  # What `fresh` held on 2026-10-24: persist, log, primitives and reference.
  fresh <- c("barrier_overrides", "barriers", "crossings_vw_bcfp", "log",
             "log_input", "log_recompute", "modelled_stream_crossings", "pscis",
             "streams", "streams_access", "streams_habitat_bt",
             "streams_habitat_ch", "streams_mapping_code", "streams_vw_bcfp",
             "streams_habitat", "streams_v2")
  expect_identical(e$consolidate_link_tables(fresh), c(
    "barrier_overrides", "barriers", "log", "log_input", "log_recompute",
    "pscis", "streams", "streams_access", "streams_habitat_bt",
    "streams_habitat_ch", "streams_mapping_code"))
})

test_that("every table lnk_persist_init creates is one consolidate takes (live)", {
  e <- source_consolidate()
  conn <- skip_if_no_db()
  sc <- paste0("lnk_test_consol_init_", Sys.getpid())
  DBI::dbExecute(conn, "SET client_min_messages TO warning")
  DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", sc))
  withr::defer(DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", sc)))
  cfg <- lnk_config("default")
  cfg$pipeline$schema <- sc
  suppressMessages(lnk_persist_init(conn, cfg, cfg$species))
  link:::.lnk_log_create_tables(conn, sc)
  made <- DBI::dbGetQuery(conn, sprintf(paste(
    "SELECT c.table_name FROM information_schema.columns c",
    "JOIN information_schema.tables t USING (table_schema, table_name)",
    "WHERE c.table_schema = '%s' AND c.column_name = 'watershed_group_code'",
    "AND t.table_type = 'BASE TABLE'"), sc))$table_name
  expect_gt(length(made), 5L)
  # A table link adds later that consolidate does not take would be left on
  # a burned host: this fails first.
  expect_setequal(e$consolidate_link_tables(made), made)
})

test_that("a source's lift_rule refuses a destination evidence table without it (#236)", {
  e <- source_consolidate()
  t <- "barrier_override_evidence"
  new <- list(c("evidence_key", "lift_rule")); names(new) <- t
  old <- list(c("evidence_key")); names(old) <- t
  expect_true(e$consolidate_evidence_unmigrated(dest_cols = old, src_cols = new))
  expect_false(e$consolidate_evidence_unmigrated(dest_cols = new, src_cols = new))
  # an older source into a migrated destination: refused too, before the
  # delete, because the copy itself would fail after it
  expect_true(e$consolidate_evidence_unmigrated(dest_cols = new, src_cols = old))
  expect_false(e$consolidate_evidence_unmigrated(dest_cols = old, src_cols = old))
  expect_false(e$consolidate_evidence_unmigrated(dest_cols = list(), src_cols = new))
  # the refusal sits before anything is copied
  txt <- readLines(consolidate_script())
  expect_lt(grep("consolidate_evidence_unmigrated(dest_cols, src_cols)", txt,
                 fixed = TRUE),
            grep("staged <- integer()", txt, fixed = TRUE))
})
