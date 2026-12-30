#!/usr/bin/env Rscript
# data-raw/schema_consolidate.R
#
# Consolidate a Postgres schema from multiple remote hosts onto the
# local fwapg via bucket-filtered COPY streaming over SSH.
#
# Usage:
#   Source this file (or Rscript), then:
#     schema_consolidate(
#       schema = "fresh",
#       sources = list(
#         list(host = "m1",                  via = "docker",
#              bucket = c("ADMS","BULK","DEAD")),
#         list(host = "cypher@<host>", via = "docker",
#              bucket = c("ELKR","FOXR"))),
#       backup = TRUE,
#       verbose = TRUE)
#
# `bucket` is REQUIRED per source — whole-schema dump was removed in
# favour of per-table `COPY (SELECT * FROM <t> WHERE wsg IN (bucket))
# TO STDOUT` piped over SSH to local `COPY <t> FROM STDIN`. This
# filters at the source so any out-of-bucket rows the source happens
# to carry (leftover from prior runs in a different bucket) don't
# transfer + collide on destination PK.
#
# Why COPY streaming over pg_dump/restore: the old flow pg_dump'd the
# whole schema (no row-level filter), scp'd the binary archive, then
# pg_restore --data-only. When the source carried WSGs outside the
# bucket (e.g. M1 running Peace while still holding study-area
# leftover), pg_restore collided on destination's existing WSG rows.
# COPY-streaming with `WHERE wsg IN (bucket)` at source eliminates the
# over-fetch class entirely.
#
# The rows a source sends are loaded beside the destination's first, into a
# staging schema of this call's own (zz_consolidate_<time>_<pid>), and replace
# them in one transaction once every table has arrived whole. A copy that fails
# leaves the destination's rows, and the source's, as they were.
#
# The log tables are the exception to "replace the bucket" (link#354). The
# three that carry `watershed_group_code` (`log`, `log_input`,
# `log_recompute`) are discovered and copied like the rest, but they are
# history: a group's earlier builds must survive a later build copied home
# from another host. On the destination their rows are replaced by primary
# key (`.lnk_log_specs()`), never deleted by group; step 5 still clears them
# from the source once copied. The config-snapshot log tables carry no
# `watershed_group_code`, so they are never discovered and never travel.
#
# Cross-refs: an internal issue (general orchestrator); link#112 (first usage);
# link#180 (additive Step 0 unblocked by this source-filter fix).

#' Split discovered tables into persist tables and log (history) tables.
#'
#' Persist tables hold one group's current build and are replaced per group.
#' Log tables are those `.lnk_log_specs()` names (link#354).
#'
#' @param wgc_tables Character. Tables discovered on both sides.
#' @param specs The log table specs, named by table.
#' @return `list(persist = , history = )`, each in `wgc_tables` order.
consolidate_tables_split <- function(wgc_tables,
                                     specs = link:::.lnk_log_specs()) {
  is_history <- wgc_tables %in% names(specs)
  list(persist = wgc_tables[!is_history], history = wgc_tables[is_history])
}

#' The staging schemas an earlier consolidate into `schema` left behind.
#'
#' A call drops its own staging schema when it ends; one whose R was killed
#' could not. Matched on the name this script gives them and on the comment
#' saying which schema they were for, so another schema's consolidate is never
#' touched. One into the same schema may be running too: whether a schema's
#' owner is alive is `consolidate_staging_lock()`'s to say.
#'
#' @param conn DBI connection to the destination.
#' @param schema Character. Destination schema.
#' @return Character vector of schema names.
consolidate_staging_leftovers <- function(conn, schema) {
  DBI::dbGetQuery(conn, sprintf(
    "SELECT nspname FROM pg_catalog.pg_namespace
      WHERE nspname ~ '^zz_consolidate_[0-9]{12}_[0-9]+$'
        AND obj_description(oid, 'pg_namespace') = %s
      ORDER BY nspname",
    DBI::dbQuoteLiteral(conn, consolidate_staging_comment(schema))))$nspname
}

consolidate_staging_comment <- function(schema) {
  paste("schema_consolidate() staging for", schema)
}

#' Take, or give back, a staging schema's lock.
#'
#' A call holds its own staging schema's lock on its connection for as long as
#' it runs, and the server drops it when that connection ends, however it ends.
#' So a lock that can be taken is a schema whose owner is gone.
#'
#' @param conn DBI connection to the destination.
#' @param staging Character. A staging schema's name.
#' @return `TRUE` when this connection now holds it (`_lock`).
consolidate_staging_lock <- function(conn, staging) {
  isTRUE(DBI::dbGetQuery(conn, sprintf(
    "SELECT pg_try_advisory_lock(hashtextextended(%s, 0)) AS got",
    DBI::dbQuoteLiteral(conn, staging)))$got)
}

consolidate_staging_unlock <- function(conn, staging) {
  DBI::dbGetQuery(conn, sprintf(
    "SELECT pg_advisory_unlock(hashtextextended(%s, 0))",
    DBI::dbQuoteLiteral(conn, staging)))
  invisible(NULL)
}

#' Does a source's database hold this call's staging schema?
#'
#' It does only where the source is the destination's own database, and then the
#' rows swapped in would be the ones step 5 deletes from "the source".
#'
#' @param staging,schema The staging schema and the persist schema it is for.
#' @return The query, on one line: it answers 0 for a database of its own.
consolidate_self_sql <- function(staging, schema) {
  sprintf(paste(
    "SELECT count(*) FROM pg_catalog.pg_namespace WHERE nspname = '%s'",
    "AND obj_description(oid, 'pg_namespace') = '%s'"),
    staging, consolidate_staging_comment(schema))
}

#' Make this call's staging schema, after dropping any an earlier one left.
#'
#' Its lock is held from before it can be seen; the caller gives it back.
#'
#' @param conn DBI connection to the destination.
#' @param schema Character. Destination schema.
#' @param log Function that prints a progress line.
#' @return The staging schema's name.
consolidate_staging_create <- function(conn, schema, log = message) {
  for (old in consolidate_staging_leftovers(conn, schema)) {
    if (!consolidate_staging_lock(conn, old)) {
      log("leaving ", old, ": the consolidate into ", schema, " that made it ",
          "is still running")
      next
    }
    log("dropping ", old, ", staged rows an earlier consolidate into ", schema,
        " left behind")
    DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", old))
    consolidate_staging_unlock(conn, old)
  }
  staging <- sprintf("zz_consolidate_%s_%d",
                     format(Sys.time(), "%y%m%d%H%M%S", tz = "UTC"), Sys.getpid())
  if (!consolidate_staging_lock(conn, staging)) {
    stop("schema_consolidate: could not lock ", staging, call. = FALSE)
  }
  # Together, so no staging schema exists that a later call could not match.
  DBI::dbWithTransaction(conn, {
    DBI::dbExecute(conn, sprintf("CREATE SCHEMA %s", staging))
    DBI::dbExecute(conn, sprintf(
      "COMMENT ON SCHEMA %s IS %s", staging,
      DBI::dbQuoteLiteral(conn, consolidate_staging_comment(schema))))
  })
  staging
}

#' Shell command that loads one table's COPY file into its staging table.
#'
#' `-X` keeps a `~/.psqlrc` out of it.
#'
#' @param staging,table The staging schema and table.
#' @param cols Character. The shared columns, in the order of `tsv`'s fields.
#' @param tsv Path of the COPY text-format file.
#' @return The command, a single string.
consolidate_stage_cmd <- function(staging, table, cols, tsv) {
  psql <- "PGHOST=localhost PGPORT=5432 PGDATABASE=fwapg PGUSER=postgres PGPASSWORD=postgres psql -X -v ON_ERROR_STOP=1"
  sprintf("%s -c \"COPY %s.%s (%s) FROM STDIN\" < %s", psql, staging, table,
          paste(cols, collapse = ", "), shQuote(tsv))
}

#' The statements that put a bucket's staged rows in place of the destination's.
#'
#' A persist table's rows for the bucket are deleted and the staged ones
#' inserted. A log table's rows are history (link#354): only a row whose primary
#' key is staged is replaced (the same build copied again, or a log row whose
#' `date_end` was set later), and every other row stays, whatever its group. The
#' log tables come last, so what they lock, which every group a dispatcher
#' models beside this writes to, is held for the shortest time.
#'
#' @param schema,staging Destination and staging schemas.
#' @param shared_cols Named list: each table's shared columns.
#' @param bucket Character. The source's watershed groups.
#' @param specs The log table specs, named by table.
#' @return A list named by table, each `list(delete = , insert = )`.
consolidate_swap_sql <- function(schema, staging, shared_cols, bucket,
                                 specs = link:::.lnk_log_specs()) {
  wsg_list_sql <- paste0("'", bucket, "'", collapse = ", ")
  tables <- unlist(consolidate_tables_split(names(shared_cols), specs),
                   use.names = FALSE)
  out <- lapply(tables, function(t) {
    cols <- paste(shared_cols[[t]], collapse = ", ")
    pk <- specs[[t]]$pk
    if (!all(pk %in% shared_cols[[t]])) {
      stop("consolidate_swap_sql: primary key column(s) ",
           paste(setdiff(pk, shared_cols[[t]]), collapse = ", "), " of ", schema,
           ".", t, " are not shared by source and destination", call. = FALSE)
    }
    list(
      delete = if (is.null(pk)) {
        sprintf("DELETE FROM %s.%s WHERE watershed_group_code IN (%s)",
                schema, t, wsg_list_sql)
      } else {
        sprintf("DELETE FROM %s.%s d USING %s.%s s WHERE (%s) = (%s)",
                schema, t, staging, t, paste0("d.", pk, collapse = ", "),
                paste0("s.", pk, collapse = ", "))
      },
      insert = sprintf("INSERT INTO %s.%s (%s) SELECT %s FROM %s.%s",
                       schema, t, cols, cols, staging, t))
  })
  stats::setNames(out, tables)
}

#' Run the swap as one transaction, each insert held to the rows staged.
#'
#' @param conn DBI connection to the destination.
#' @param sql What [consolidate_swap_sql()] returns.
#' @param staged Named integer: rows staged per table.
#' @return Invisibly `TRUE`; an error rolls every table back.
consolidate_swap <- function(conn, sql, staged) {
  DBI::dbWithTransaction(conn, {
    for (t in names(sql)) {
      DBI::dbExecute(conn, sql[[t]]$delete)
      n <- DBI::dbExecute(conn, sql[[t]]$insert)
      if (!isTRUE(n == staged[[t]])) {
        stop(t, " took ", n, " rows of ", staged[[t]], " staged", call. = FALSE)
      }
    }
  })
  invisible(TRUE)
}

#' Run a command on a source host and judge it by the status it prints.
#'
#' Some ssh servers exit 0 whatever the remote command returned (Tailscale
#' SSH to macOS does, link#376), so `ssh`'s own exit status cannot say whether
#' a COPY finished. The remote shell prints the command's status as a trailer
#' on stderr, which stays out of a COPY's data on stdout, and that trailer is
#' the verdict. The command runs in a subshell, so an `exit` inside it still
#' reaches the trailer. No trailer is a failure: a session that ran nothing it could
#' report is never read as success. A non-zero `ssh` status (it could not
#' connect, or the link dropped) wins over anything printed.
#'
#' @param host Character. The ssh target.
#' @param inner Character. The command to run there.
#' @param stdout_path Character or `NULL`. Where the command's stdout goes;
#'   `NULL` returns it as `out`.
#' @return `list(rc = , out = , err = )`: the status, stdout lines (empty
#'   when `stdout_path` is given) and stderr lines less the trailer.
consolidate_remote <- function(host, inner, stdout_path = NULL) {
  err_path <- tempfile("consolidate_err_")
  on.exit(unlink(err_path), add = TRUE)
  remote <- paste0("(", inner, "); echo __LNK_RC__=$? >&2")
  cmd <- sprintf("ssh '%s' '%s'", host,
                 gsub("'", "'\\''", remote, fixed = TRUE))
  if (is.null(stdout_path)) {
    out <- suppressWarnings(system(
      paste(cmd, "2>", shQuote(err_path)), intern = TRUE))
    ssh_rc <- attr(out, "status") %||% 0L
    attributes(out) <- NULL
  } else {
    ssh_rc <- system(paste(cmd, ">", shQuote(stdout_path), "2>",
                           shQuote(err_path)))
    out <- character()
  }
  err <- if (file.exists(err_path)) readLines(err_path, warn = FALSE) else character()
  # Matched to the end of a line, not its start: stderr written without a
  # final newline puts the trailer mid-line.
  at <- regexpr("__LNK_RC__=[0-9]+$", err)
  hit <- regmatches(err, at)
  remote_rc <- if (length(hit)) {
    as.integer(sub("__LNK_RC__=", "", hit[length(hit)], fixed = TRUE))
  } else {
    NA_integer_
  }
  err <- sub("__LNK_RC__=[0-9]+$", "", err)
  err <- err[nzchar(err)]
  rc <- if (ssh_rc != 0L) as.integer(ssh_rc) else if (is.na(remote_rc)) 255L else remote_rc
  list(rc = rc, out = out, err = err)
}

#' The rows a `COPY ... FROM STDIN` took, from psql's command tag.
#'
#' @param out Character. psql's stdout for the load.
#' @return Integer, or `NA` when no `COPY n` tag was printed.
consolidate_copy_count <- function(out) {
  tag <- grep("^COPY [0-9]+$", out, value = TRUE)
  if (length(tag) != 1L) return(NA_integer_)
  as.integer(sub("^COPY ", "", tag))
}

#' link's persist tables among those only the source has.
#'
#' A destination missing one of these was not initialised: the dispatcher's
#' groups create them when they persist, and a host consolidated before that
#' would copy only the log tables, report success, and delete its log rows at
#' the source (link#369). Only the tables every species set has: a
#' `streams_habitat_<sp>` the destination lacks can be a species outside the
#' run's config, left on a host by an earlier build, so it is skipped with a
#' note as before. Tables of other shapes (an image's leftovers, such as
#' `streams_bt` or `streams_v2`) are not link's and are skipped too.
#'
#' @param tables Character. Tables only the source has.
#' @return The persist tables among them.
consolidate_missing_persist <- function(tables) {
  tables[tables %in% consolidate_persist_core]
}

#' Do the source's and destination's evidence tables disagree on lift_rule?
#' (link#236)
#'
#' Either way the copy goes wrong: a destination without it would drop which
#' rule each record counted under, and a destination with it (NOT NULL, in
#' the key) refuses a source's rows without it, once every table has been copied
#' over. So both are refused before anything is.
#'
#' @param dest_cols,src_cols Named lists of column names per table.
#' @return TRUE when exactly one side carries the column.
consolidate_evidence_unmigrated <- function(dest_cols, src_cols) {
  t <- "barrier_override_evidence"
  if (is.null(dest_cols[[t]]) || is.null(src_cols[[t]])) return(FALSE)
  xor("lift_rule" %in% src_cols[[t]], "lift_rule" %in% dest_cols[[t]])
}

#' link's persist tables every species set has. host_drop_partials in
#' data-raw/study_area_hosts.sh names the same set; a test holds them equal.
consolidate_persist_core <- c("streams", "barriers", "barrier_overrides",
                              "barrier_override_evidence",
                              "streams_access", "streams_mapping_code",
                              "streams_near_river", "pscis")

#' The tables consolidate may copy and delete: link's own.
#'
#' Its persist tables (the core above and `streams_habitat_<sp>`) and its log
#' tables. A persist schema can hold others with a `watershed_group_code`
#' column: in `fresh`, the bcfishpass config's schema, the snapshot primitives
#' (`modelled_stream_crossings`) and the bcfp reference (`streams_vw_bcfp`,
#' `crossings_vw_bcfp`) sit beside the persist tables. Copying those would put
#' a source's primitives over the destination's, and step 5 would delete them
#' from the source, which on a persistent worker is a database other sessions
#' read (link#376).
#'
#' @param tables Character. Discovered tables.
#' @param specs The log table specs, named by table.
#' @return The subset of `tables` that is link's, in its order.
consolidate_link_tables <- function(tables, specs = link:::.lnk_log_specs()) {
  tables[tables %in% c(consolidate_persist_core, names(specs)) |
           grepl("^streams_habitat_[a-z]+$", tables)]
}

#' The folder the dumps go to: `link/backup` under the user's state folder.
#'
#' run_backup_path() in data-raw/study_area_finish.sh names the same one; a test
#' holds them equal.
#'
#' @return Character path; not made here.
consolidate_backup_dir <- function() {
  state <- Sys.getenv("XDG_STATE_HOME")
  if (!nzchar(state)) state <- file.path(Sys.getenv("HOME"), ".local", "state")
  file.path(state, "link", "backup")
}

#' pg_dump the destination schema before anything is copied into it.
#'
#' Called once per run by the driver, before the dispatcher's leg writes
#' (link#369), and by [schema_consolidate()] when `backup = TRUE`. Stops when
#' pg_dump fails or leaves an empty file: a backup that silently did not
#' happen is worse than none, because a restore would be attempted from it. So
#' the dump is written as `<path>.partial` and takes its name once it is whole.
#'
#' @param schema Character. Destination schema.
#' @param path Character. Dump path. The default is in
#'   [consolidate_backup_dir()], which is made, and closed to other accounts,
#'   when `path` is in it.
#' @return `path`, invisibly.
schema_consolidate_backup <- function(schema, path = file.path(
  consolidate_backup_dir(), sprintf("%s_pre_consolidate_%s.dump", schema,
                                    format(Sys.time(), "%Y%m%d%H%M")))) {
  if (identical(dirname(path), consolidate_backup_dir())) {
    dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE, mode = "0700")
    # An existing folder keeps its own mode, so it is set either way.
    if (!isTRUE(Sys.chmod(dirname(path), "0700", use_umask = FALSE))) {
      stop("schema_consolidate_backup: could not make ", dirname(path),
           " private", call. = FALSE)
    }
  }
  partial <- paste0(path, ".partial")
  message(sprintf("[%s] backup local %s -> %s (provenance.source_artifact is ",
                  format(Sys.time(), "%H:%M:%S"), schema, path),
          "not in it: after restoring, re-run snapshot_bcfp.sh --force so the ",
          "load records match the tables)")
  rc <- system(sprintf(
    "PGHOST=localhost PGPORT=5432 PGDATABASE=fwapg PGUSER=postgres PGPASSWORD=postgres pg_dump --schema=%s -Fc -f %s",
    schema, shQuote(partial)), intern = FALSE)
  size <- file.size(partial)
  if (rc != 0L || is.na(size) || size == 0 || !file.rename(partial, path)) {
    unlink(partial)
    stop("schema_consolidate_backup: pg_dump of ", schema, " failed (exit ",
         rc, ", ", if (is.na(size)) "no file" else paste(size, "bytes"),
         ")", call. = FALSE)
  }
  message(sprintf("[%s] backup ok: %.1f MB", format(Sys.time(), "%H:%M:%S"),
                  size / 1e6))
  invisible(path)
}

#' Groups whose newest log row on the destination is not the source's.
#'
#' The persist tables carry no run id: a group's newest `log` row is what says
#' which build they hold. Consolidating a group whose destination log is newer
#' than the source's (or whose source has no log row) would put an older
#' build in the persist tables under a log that names a newer one, so the
#' source is refused (link#354). Before #354 the bucket DELETE removed the
#' destination's log rows, which hid the mismatch.
#'
#' @param dest,src Data frames of `watershed_group_code` and `newest` (epoch
#'   seconds of the group's latest `date_start`), one row per group with a
#'   log row on that side.
#' @return Character vector of groups, sorted.
consolidate_newer_on_dest <- function(dest, src) {
  m <- merge(dest, src, by = "watershed_group_code", all.x = TRUE,
             suffixes = c("_dest", "_src"))
  sort(m$watershed_group_code[is.na(m$newest_src) |
                                m$newest_dest > m$newest_src])
}

#' Consolidate a Postgres schema from N remote hosts onto local fwapg.
#'
#' @param schema Character. Schema to consolidate (must already exist on
#'   destination with the expected tables; `lnk_persist_init` creates them).
#' @param sources List of source-host specs. Each list element:
#'   \itemize{
#'     \item `host` — SSH target (e.g. `"m1"`, `"cypher@<host>"`).
#'     \item `via` — `"docker"` (run psql inside container) or
#'           `"psql"` (host has psql in PATH).
#'     \item `container` — Docker container name when `via = "docker"`.
#'           Defaults to `"fresh-db"`.
#'     \item `pg_user`, `pg_db` — Postgres user + db. Default `"postgres"` /
#'           `"fwapg"`.
#'     \item `bucket` — REQUIRED character vector of `watershed_group_code`
#'           values. Drives both the source-side row filter (`COPY (SELECT
#'           * FROM <t> WHERE wsg IN (bucket)) TO STDOUT`) and which of the
#'           destination's rows the staged ones replace.
#'   }
#' @param backup Logical. If TRUE (default), pg_dump local destination
#'   before consolidating — rollback safety net. Saved to
#'   `<schema>_pre_consolidate_<TS>.dump` in [consolidate_backup_dir()]. The driver passes FALSE and
#'   takes the run's one backup itself, before its dispatcher leg writes
#'   ([schema_consolidate_backup()], link#369).
#' @param dest_conn DBI connection for verification queries. Default
#'   `NULL` — function constructs a connection to local fwapg
#'   (`localhost:5432/fwapg`, postgres/postgres) to match the COPY
#'   commands' hardcoded target. Pass an explicit connection only when
#'   you're running against a non-standard local fwapg layout. Note:
#'   `link::lnk_db_conn()` is NOT a safe default — on M4 it routes to
#'   the tunnel (`localhost:63333/bcfishpass`), which causes the
#'   `wgc_tables` enumeration to return empty and silently skip every
#'   source. Caught after #180 first integration run (Peace Tier 2,
#'   2026-05-15: 12 of 16 Peace WSGs lost because consolidate skipped
#'   M1 + both cyphers).
#' @param verbose Logical.
#' @param verify Logical. If TRUE (default), print every destination
#'   table's row count at the end. The driver passes FALSE for its per-host
#'   calls: the counts are whole-table, slow on a full schema, and move while
#'   the dispatcher models (link#369).
#' @param keep_source Logical. When FALSE (default), drop the source
#'   schema on each remote host after a successful COPY — workers
#'   are one-shot ETL and the source copy is dead weight once consolidated.
#'   Pass TRUE to preserve the source for debugging or re-restore. Drop
#'   is rc-guarded: failed COPY leaves source schema in place for retry.
#'
#' @return Invisibly: list of per-source COPY outcomes (ok, stage, rc, and for
#'   a source copied, the rows each table took).
schema_consolidate <- function(schema,
                                sources,
                                backup = TRUE,
                                dest_conn = NULL,
                                verbose = TRUE,
                                keep_source = FALSE,
                                verify = TRUE) {
  stopifnot(
    is.character(schema), length(schema) == 1L, nzchar(schema),
    is.list(sources), length(sources) > 0L
  )

  # Construct destination connection if not passed. Default is local
  # fwapg (matches the hardcoded `PGHOST=localhost PGPORT=5432 PGDATABASE=fwapg`
  # in the COPY shellouts below). DO NOT default to `link::lnk_db_conn()`
  # — on M4 that returns a tunnel:63333/bcfishpass connection, which
  # silently breaks the `wgc_tables` enumeration and skips every source.
  if (is.null(dest_conn)) {
    dest_conn <- DBI::dbConnect(RPostgres::Postgres(),
      host = "localhost", port = 5432L,
      dbname = "fwapg", user = "postgres", password = "postgres")
    on.exit(try(DBI::dbDisconnect(dest_conn), silent = TRUE), add = TRUE)
  }

  log <- function(...) if (verbose) cat(sprintf("[%s] %s\n",
    format(Sys.time(), "%H:%M:%S"), paste0(...)))

  # 0. Bring the destination's log tables up to this link's columns. Each
  #    table below is COPYed over the columns BOTH sides share, so a source
  #    carrying a column the destination lacks -- e.g. log_input.artifact_*
  #    (link#265), when the destination host modelled nothing at this link
  #    version -- loses it, and a cypher is burned right after. Here rather
  #    than in each caller: both drivers consolidate through this function.
  #    Fails loud: consolidating anyway would drop columns silently.
  link:::.lnk_log_create_tables(dest_conn, schema)

  # 1. Backup destination (rollback safety net).
  if (backup) schema_consolidate_backup(schema)

  # 1.5. A staging schema of this call's own, never inside the persist schema,
  #      where a backup or the closing counts would see it. Dropped on any exit,
  #      before the connection above closes.
  staging <- consolidate_staging_create(dest_conn, schema, log)
  on.exit({
    try(DBI::dbExecute(dest_conn, sprintf(
      "DROP SCHEMA IF EXISTS %s CASCADE", staging)), silent = TRUE)
    try(consolidate_staging_unlock(dest_conn, staging), silent = TRUE)
  }, add = TRUE, after = FALSE)

  results <- list()
  for (i in seq_along(sources)) {
    src <- sources[[i]]
    via <- src$via %||% "psql"
    pg_user <- src$pg_user %||% "postgres"
    pg_db   <- src$pg_db   %||% "fwapg"
    container <- src$container %||% "fresh-db"
    # 2. Bucket required for bucket-filtered COPY streaming.
    # Previously this function pg_dump'd the whole source schema and
    # relied on a destination-only DELETE-WHERE-WSG to avoid collisions.
    # That approach failed when the source had WSGs outside the bucket
    # that overlapped the destination's existing data (e.g. M1 carries
    # leftover study-area WSGs while running a Peace bucket; pg_restore
    # then collided on the leftover). The new flow filters at the
    # source via per-table `COPY (SELECT ... WHERE wsg IN (bucket))`,
    # eliminating the over-fetch class.
    if (is.null(src$bucket) || length(src$bucket) == 0L) {
      stop("schema_consolidate: each source must specify `bucket = c(<WSGs>)`. ",
           "Whole-schema dump is no longer supported; bucket-filtered ",
           "COPY streaming is required.", call. = FALSE)
    }
    wsg_list_sql <- paste0("'", src$bucket, "'", collapse = ", ")

    # 2.5. The source must be another database than the destination's.
    self_sql <- consolidate_self_sql(staging, schema)
    self_res <- consolidate_remote(src$host, if (via == "docker") {
      sprintf("docker exec %s psql -X -U %s -d %s -t -A -c \"%s\"",
              container, pg_user, pg_db, self_sql)
    } else {
      sprintf("PGHOST=localhost PGPORT=5432 PGDATABASE=%s PGUSER=%s PGPASSWORD=postgres psql -X -t -A -c \"%s\"",
              pg_db, pg_user, self_sql)
    })
    self_n <- trimws(self_res$out[nzchar(trimws(self_res$out))])
    if (self_res$rc != 0L || !identical(self_n, "0")) {
      self <- self_res$rc == 0L && identical(self_n, "1")
      log(src$host, " -> ERROR: ", if (self) {
        "its database is the destination's own"
      } else {
        paste0("could not ask whether its database is the destination's own (exit ",
               self_res$rc, ")")
      }, " — nothing deleted or copied")
      results[[src$host]] <- list(
        ok = FALSE, stage = if (self) "source_is_dest" else "source_identity",
        rc = if (self) -1L else self_res$rc)
      next
    }

    # 3. Enumerate persistent tables on BOTH destination AND source,
    # then iterate the intersection. Destination accumulates tables
    # across runs (e.g. M4 carries `streams_habitat_<sp>` residue from
    # prior runs with study-area WSGs whose species presence covered
    # the full set). Source hosts only create habitat tables for
    # species their assigned bucket actually models (lnk_persist_init
    # is per-species-in-bucket). If we drove the loop off the
    # destination list, the COPY would hit the first dest-only table
    # and fail with `relation does not exist` on source — caught
    # 2026-05-15 in Peace Tier 2: cyphers had BT/GR/RB habitat only;
    # M4 had all 9 species; loop broke at `_ch` so `_gr`/`_rb` never
    # copied (link#185). Driving off intersection avoids that class.
    # JOIN against information_schema.tables WHERE table_type = 'BASE
    # TABLE' so views with a watershed_group_code column don't land
    # in the loop (DELETE + COPY FROM STDIN both fail on views).
    wgc_query <- sprintf(
      "SELECT c.table_name FROM information_schema.columns c
       JOIN information_schema.tables t
         ON t.table_schema = c.table_schema AND t.table_name = c.table_name
       WHERE c.table_schema = '%s' AND c.column_name = 'watershed_group_code'
         AND t.table_type = 'BASE TABLE'
       ORDER BY c.table_name", schema)
    dest_wgc <- DBI::dbGetQuery(dest_conn, wgc_query)$table_name
    if (length(dest_wgc) == 0L) {
      log(src$host, " -> ERROR: no tables with watershed_group_code in '",
          schema, "' on destination (did lnk_persist_init run?)")
      results[[src$host]] <- list(ok = FALSE, stage = "no_wgc_tables", rc = -1L)
      next
    }
    # Source enumeration via SSH + psql. Same query, same shape, just
    # tab-separated rows piped back over ssh. `\t` + `\a` for clean
    # parse-as-lines. Every remote call goes through consolidate_remote(),
    # which quotes it and reads its status from what it prints.
    src_wgc_sql <- gsub("\n\\s+", " ", wgc_query)
    src_wgc_inner <- if (via == "docker") {
      sprintf("docker exec %s psql -U %s -d %s -t -A -c \"%s\"",
              container, pg_user, pg_db, src_wgc_sql)
    } else {
      sprintf("PGHOST=localhost PGPORT=5432 PGDATABASE=%s PGUSER=%s PGPASSWORD=postgres psql -t -A -c \"%s\"",
              pg_db, pg_user, src_wgc_sql)
    }
    src_wgc_res <- consolidate_remote(src$host, src_wgc_inner)
    if (src_wgc_res$rc != 0L) {
      log(src$host, " -> ERROR: could not list the source's tables (exit ",
          src_wgc_res$rc, ") — nothing deleted or copied")
      results[[src$host]] <- list(ok = FALSE, stage = "source_tables",
                                   rc = src_wgc_res$rc)
      next
    }
    src_wgc <- src_wgc_res$out[nzchar(src_wgc_res$out)]
    if (length(src_wgc) == 0L) {
      log(src$host, " -> ERROR: no tables with watershed_group_code in '",
          schema, "' on source (lnk_persist_init may not have run)")
      results[[src$host]] <- list(ok = FALSE, stage = "no_source_wgc_tables",
                                   rc = -1L)
      next
    }
    # link's tables only (consolidate_link_tables, link#376): never the
    # schema's primitives or reference tables.
    not_links <- setdiff(union(src_wgc, dest_wgc),
                         consolidate_link_tables(union(src_wgc, dest_wgc)))
    if (length(not_links) > 0L) {
      log(src$host, " -> NOTE: leaving ", length(not_links),
          " tables that are not link's persist or log tables: ",
          paste(not_links, collapse = ", "))
    }
    src_wgc <- consolidate_link_tables(src_wgc)
    dest_wgc <- consolidate_link_tables(dest_wgc)
    wgc_tables <- intersect(src_wgc, dest_wgc)
    skipped_source_only <- setdiff(src_wgc, dest_wgc)
    skipped_dest_only <- setdiff(dest_wgc, src_wgc)
    if (length(skipped_source_only) > 0L) {
      log(src$host, " -> NOTE: skipping ", length(skipped_source_only),
          " source-only tables (absent on destination): ",
          paste(skipped_source_only, collapse = ", "))
    }
    if (length(skipped_dest_only) > 0L) {
      log(src$host, " -> NOTE: skipping ", length(skipped_dest_only),
          " destination-only tables (absent on source): ",
          paste(skipped_dest_only, collapse = ", "))
    }
    if (length(wgc_tables) == 0L) {
      log(src$host, " -> ERROR: no overlap between source and destination ",
          "tables in '", schema, "'")
      results[[src$host]] <- list(ok = FALSE, stage = "no_table_overlap",
                                   rc = -1L)
      next
    }
    dest_missing <- consolidate_missing_persist(skipped_source_only)
    if (length(dest_missing) > 0L) {
      log(src$host, " -> ERROR: the destination has no ",
          paste(dest_missing, collapse = ", "), " (was the dispatcher's ",
          "persist initialised?) — nothing deleted or copied")
      results[[src$host]] <- list(ok = FALSE, stage = "dest_missing_tables",
                                   rc = -1L, table = dest_missing[[1]])
      next
    }

    # 3.4. Per-table SHARED-column resolution for shape-tolerant COPY.
    # `COPY (SELECT *) TO STDOUT` -> `COPY <t> FROM STDIN` is positional:
    # it breaks ("extra data after last expected column") the moment a
    # source table's column set differs from the destination's. This
    # happens across hosts whenever a wide per-species table
    # (streams_access, streams_mapping_code) was created from a different
    # species set — e.g. a warm cypher snapshot baked an 11-species
    # streams_access (ct/dv/rb included) while the dispatcher's persist
    # is 8-species. Caught 2026-05-25 in the 3-WSG smoke (link#175).
    #
    # Fix: enumerate columns on BOTH sides, COPY only the intersection,
    # BY NAME, in destination ordinal order. Source-only columns are
    # dropped at SELECT; destination-only columns take their default /
    # NULL. Both COPY statements list the same ordered column vector, so
    # ordinal drift between hosts no longer matters.
    tbl_list_sql <- paste(sprintf("'%s'", wgc_tables), collapse = ", ")
    cols_sql <- gsub("\n\\s+", " ", sprintf(
      "SELECT table_name, column_name FROM information_schema.columns
       WHERE table_schema = '%s' AND table_name IN (%s)
       ORDER BY table_name, ordinal_position", schema, tbl_list_sql))
    dest_cols_df <- DBI::dbGetQuery(dest_conn, cols_sql)
    dest_cols <- split(dest_cols_df$column_name, dest_cols_df$table_name)
    src_cols_inner <- if (via == "docker") {
      sprintf("docker exec %s psql -U %s -d %s -t -A -c \"%s\"",
              container, pg_user, pg_db, cols_sql)
    } else {
      sprintf("PGHOST=localhost PGPORT=5432 PGDATABASE=%s PGUSER=%s PGPASSWORD=postgres psql -t -A -c \"%s\"",
              pg_db, pg_user, cols_sql)
    }
    src_cols_res <- consolidate_remote(src$host, src_cols_inner)
    if (src_cols_res$rc != 0L) {
      log(src$host, " -> ERROR: could not read the source's columns (exit ",
          src_cols_res$rc, ") — nothing deleted or copied")
      results[[src$host]] <- list(ok = FALSE, stage = "source_columns",
                                   rc = src_cols_res$rc)
      next
    }
    src_cols_raw <- src_cols_res$out[nzchar(src_cols_res$out)]
    src_cols_split <- strsplit(src_cols_raw, "|", fixed = TRUE)
    src_cols <- split(
      vapply(src_cols_split, `[`, character(1), 2L),
      vapply(src_cols_split, `[`, character(1), 1L))
    # Destination ordinal order, restricted to columns present on source.
    shared_cols <- lapply(wgc_tables, function(t) {
      dc <- dest_cols[[t]]
      dc[dc %in% src_cols[[t]]]
    })
    names(shared_cols) <- wgc_tables
    for (t in wgc_tables) {
      dc <- dest_cols[[t]]; sc <- src_cols[[t]]; sh <- shared_cols[[t]]
      if (length(sh) < length(dc) || length(sh) < length(sc)) {
        log(src$host, " -> NOTE: column drift on '", t, "' — COPY ",
            length(sh), " shared cols (dest=", length(dc), ", src=",
            length(sc), "); src-only: ",
            paste(setdiff(sc, dc), collapse = ","), "; dest-only: ",
            paste(setdiff(dc, sc), collapse = ","))
      }
    }

    # The source's and destination's evidence tables disagree on lift_rule
    # (link#236, 0.93.0): refuse before anything is deleted; lnk_persist_init()
    # on the side without it migrates it.
    ev_unmigrated <- consolidate_evidence_unmigrated(dest_cols, src_cols)
    if (ev_unmigrated) {
      log(src$host, " -> ERROR: barrier_override_evidence has lift_rule on one ",
          "side only; run lnk_persist_init() on the side without it first ",
          "— nothing deleted or copied")
      results[[src$host]] <- list(ok = FALSE, stage = "evidence_unmigrated",
                                   rc = -1L)
      next
    }

    # 3.5. What must hold before anything is copied.
    split_tables <- consolidate_tables_split(wgc_tables)
    log_specs <- link:::.lnk_log_specs()
    # Never overwrite a group's persist
    # rows with a build older than the one its log already names.
    if ("log" %in% split_tables$history) {
      newest_sql <- sprintf(paste(
        "SELECT watershed_group_code, extract(epoch FROM max(date_start))",
        "AS newest FROM %s.log WHERE watershed_group_code IN (%s) GROUP BY 1"),
        schema, wsg_list_sql)
      dest_newest <- DBI::dbGetQuery(dest_conn, newest_sql)
      src_newest_inner <- if (via == "docker") {
        sprintf("docker exec %s psql -X -U %s -d %s -t -A -c \"%s\"",
                container, pg_user, pg_db, newest_sql)
      } else {
        sprintf("PGHOST=localhost PGPORT=5432 PGDATABASE=%s PGUSER=%s PGPASSWORD=postgres psql -X -t -A -c \"%s\"",
                pg_db, pg_user, newest_sql)
      }
      src_newest_res <- consolidate_remote(src$host, src_newest_inner)
      # A failed query would read as "no log rows on the source" and refuse
      # under the wrong reason; name it instead.
      if (src_newest_res$rc != 0L) {
        log(src$host, " -> ERROR: could not read the source's log (exit ",
            src_newest_res$rc, ") — nothing deleted or copied")
        results[[src$host]] <- list(ok = FALSE, stage = "source_log_query",
                                     rc = src_newest_res$rc)
        next
      }
      src_newest_raw <- strsplit(src_newest_res$out[nzchar(src_newest_res$out)],
                                 "|", fixed = TRUE)
      src_newest <- data.frame(
        watershed_group_code = vapply(src_newest_raw, `[`, character(1), 1L),
        newest = as.numeric(vapply(src_newest_raw, `[`, character(1), 2L)))
      dest_newest$newest <- as.numeric(dest_newest$newest)
      newer <- consolidate_newer_on_dest(dest_newest, src_newest)
      if (length(newer) > 0L) {
        log(src$host, " -> ERROR: the destination's newest log row is not ",
            "this source's for ", paste(newer, collapse = ", "),
            " (newer here, or none on the source) — nothing deleted or copied")
        results[[src$host]] <- list(ok = FALSE, stage = "dest_log_newer",
                                     rc = -1L, groups = newer)
        next
      }
    }
    # A log table whose key is not shared cannot be replaced by key.
    pk_unshared <- Filter(function(t) !all(log_specs[[t]]$pk %in% shared_cols[[t]]),
                          split_tables$history)
    if (length(pk_unshared) > 0L) {
      log(src$host, " -> ERROR: primary key not shared on log table(s) ",
          paste(pk_unshared, collapse = ", "), " — nothing deleted or copied")
      results[[src$host]] <- list(ok = FALSE, stage = "log_pk_unshared",
                                   rc = -1L, table = pk_unshared[[1]])
      next
    }

    # 4. Per-table COPY: bucket-filtered SELECT on source via SSH ->
    # local temp file -> COPY FROM STDIN into a staging table here. Nothing in
    # the destination schema is touched until every table has arrived.
    #
    # Two-stage (temp file) instead of one-pipe because the WSG list
    # literal `'A','B','C'` contains single quotes that conflict with
    # `bash -c 'set -o pipefail; ...'` body quoting. With the temp
    # file: each stage runs as its own system() call, each rc checked
    # explicitly, no pipefail magic required. Per-table file released
    # between tables; largest case (streams in a 13-WSG bucket) is
    # ~100 MB transient.
    #
    # Every table is tried, so the log names every one that failed and not
    # only the first (link#185); any failure leaves the destination as it was.
    staged <- integer()
    errored_tables <- character()
    first_err_stage <- NA_character_
    first_err_table <- NA_character_
    log(src$host, " -> COPY (bucket-filtered) for ", length(wgc_tables),
        " tables")
    for (t in wgc_tables) {
      t_start <- Sys.time()
      col_list <- paste(shared_cols[[t]], collapse = ", ")
      src_sql <- sprintf(
        "COPY (SELECT %s FROM %s.%s WHERE watershed_group_code IN (%s)) TO STDOUT",
        col_list, schema, t, wsg_list_sql)
      src_inner <- if (via == "docker") {
        sprintf("docker exec -i %s psql -U %s -d %s -c \"%s\"",
                container, pg_user, pg_db, src_sql)
      } else {
        sprintf("PGHOST=localhost PGPORT=5432 PGDATABASE=%s PGUSER=%s PGPASSWORD=postgres psql -c \"%s\"",
                pg_db, pg_user, src_sql)
      }
      # Stage 1: source -> local temp file, judged by the status the
      # remote shell prints (consolidate_remote, link#376): on an ssh that
      # exits 0 regardless, a COPY that died part-way would otherwise load
      # its partial file and, with the bucket's rows still rising, let step
      # 5 delete the source.
      tmpf <- tempfile(pattern = sprintf("consolidate_%s_", t),
                       fileext = ".tsv")
      src_copy <- consolidate_remote(src$host, src_inner, stdout_path = tmpf)
      if (src_copy$rc != 0L) {
        log(src$host, " -> WARN: source_copy failed on table '", t,
            "' (exit ", src_copy$rc, "; continuing)",
            if (length(src_copy$err)) paste0(": ", paste(src_copy$err, collapse = " | ")))
        errored_tables <- c(errored_tables, t)
        if (is.na(first_err_table)) {
          first_err_stage <- "source_copy"; first_err_table <- t
        }
        unlink(tmpf)
        next
      }
      # Stage 2: local temp file -> staging COPY FROM STDIN. Same explicit
      # shared-column list as the source SELECT so the transfer is by-name
      # (shape-tolerant), not positional. The load is also counted (link#376):
      # the rows staged must be the rows the source sent, one per line of COPY
      # text, or the table has not arrived.
      sent <- as.integer(trimws(system(sprintf("wc -l < %s", shQuote(tmpf)),
                                       intern = TRUE)))
      DBI::dbExecute(dest_conn, sprintf("DROP TABLE IF EXISTS %s.%s", staging, t))
      DBI::dbExecute(dest_conn, sprintf(
        "CREATE UNLOGGED TABLE %s.%s AS SELECT %s FROM %s.%s WITH NO DATA",
        staging, t, col_list, schema, t))
      dest_out <- suppressWarnings(system(
        consolidate_stage_cmd(staging, t, shared_cols[[t]], tmpf), intern = TRUE))
      rc_dest <- attr(dest_out, "status") %||% 0L
      unlink(tmpf)
      if (rc_dest != 0L) {
        log(src$host, " -> WARN: dest_copy failed on table '", t,
            "' (continuing)")
        errored_tables <- c(errored_tables, t)
        if (is.na(first_err_table)) {
          first_err_stage <- "dest_copy"; first_err_table <- t
        }
        next
      }
      took <- consolidate_copy_count(dest_out)
      if (!identical(took, sent)) {
        log(src$host, " -> WARN: dest_copy on table '", t, "' took ",
            took, " rows of ", sent, " sent (continuing)")
        errored_tables <- c(errored_tables, t)
        if (is.na(first_err_table)) {
          first_err_stage <- "copy_count"; first_err_table <- t
        }
        next
      }
      staged[[t]] <- took
      log(src$host, " -> ", t, " staged in ", sprintf("%.1f",
          as.numeric(difftime(Sys.time(), t_start, units = "secs"))), " s")
    }
    if (length(errored_tables) > 0L) {
      log(src$host, " -> ERROR: ", length(errored_tables),
          " of ", length(wgc_tables), " tables failed: ",
          paste(errored_tables, collapse = ", "),
          " (first failure: ", first_err_stage, " on '",
          first_err_table, "'); the destination's rows are as they were")
      results[[src$host]] <- list(
        ok = FALSE, stage = first_err_stage, rc = -1L,
        table = first_err_table,
        copied = character(), errored = errored_tables,
        skipped_source_only = skipped_source_only,
        skipped_dest_only = skipped_dest_only)
      next
    }

    # 4.5. A source that sent no persist rows at all is a failure, not an empty
    # success (a host that ran zero WSGs because its bucket was misconfigured,
    # or a typo), and must not clear what is here. Judged on the rows staged:
    # they are this source's alone, whatever a dispatcher writes meanwhile
    # (link#369), and a second collect of the same groups stages them again.
    if (sum(staged[split_tables$persist]) == 0L) {
      log(src$host, " -> WARN: the source sent no rows for its bucket; ",
          "flagging as failure, and the destination's rows are as they were")
      results[[src$host]] <- list(ok = FALSE, stage = "copy_empty", rc = 0L)
      next
    }

    # 4.6. Put the staged rows in place of the bucket's, in one transaction.
    log(src$host, " -> replace the bucket (", length(src$bucket), " WSGs) in ",
        length(split_tables$persist), " tables; ", length(split_tables$history),
        " log tables keep their history")
    swapped <- tryCatch(
      consolidate_swap(dest_conn, consolidate_swap_sql(
        schema, staging, shared_cols, src$bucket, log_specs), staged),
      error = function(e) conditionMessage(e))
    if (!isTRUE(swapped)) {
      log(src$host, " -> ERROR: the replace failed and was rolled back; the ",
          "destination's rows are as they were: ", swapped)
      results[[src$host]] <- list(ok = FALSE, stage = "swap", rc = -1L)
      next
    }

    # 5. Bucket-scoped source cleanup (rc-guarded — only on successful
    # COPY). Worker hosts are one-shot ETL for THIS bucket; the rows
    # we transferred are dead weight on the source.
    #
    # CRITICAL: bucket-scoped, NOT whole-schema. Under the old whole-
    # schema pg_dump flow, DROP SCHEMA was symmetric — everything on
    # source had transferred to destination. Under the new bucket-
    # filtered COPY flow, source may still hold WSGs outside the bucket
    # (the very leftover-WSG case this rewrite was designed to ignore
    # at SELECT time). DROP SCHEMA would silently destroy them. So we
    # do per-table DELETE-WHERE-WSG IN (bucket) instead.
    #
    # Pass keep_source = TRUE to skip the cleanup entirely (debug).
    if (!isTRUE(keep_source)) {
      log(src$host, " -> DELETE bucket from source (post-COPY cleanup)")
      # Build a single multi-statement psql -c "..." for tables we
      # successfully COPYed. `;`-separated DELETE statements wrapped in
      # one psql invocation — fewer ssh round-trips than per-table.
      # Reached only when every table arrived and was swapped in.
      delete_stmts <- paste(
        vapply(names(staged), function(t) sprintf(
          "DELETE FROM %s.%s WHERE watershed_group_code IN (%s)",
          schema, t, wsg_list_sql), character(1)),
        collapse = "; ")
      # ON_ERROR_STOP=1 so mid-batch SQL error propagates as non-zero
      # rc (otherwise psql continues past failures and returns 0).
      cleanup_cmd <- if (via == "docker") {
        sprintf("docker exec %s psql -U %s -d %s -v ON_ERROR_STOP=1 -c \"%s\"",
                container, pg_user, pg_db, delete_stmts)
      } else {
        sprintf("PGHOST=localhost PGPORT=5432 PGDATABASE=%s PGUSER=%s PGPASSWORD=postgres psql -v ON_ERROR_STOP=1 -c \"%s\"",
                pg_db, pg_user, delete_stmts)
      }
      # A cleanup that failed only leaves rows on the source, which the
      # driver's release measures again before it lets the host go.
      drop_rc <- consolidate_remote(src$host, cleanup_cmd)$rc
      if (drop_rc != 0L) {
        log(src$host, " -> WARN: source DELETE returned rc=", drop_rc,
            " — COPY succeeded, source not cleaned, recoverable")
      }
    }

    results[[src$host]] <- list(
      ok = TRUE, stage = "complete",
      rows = staged,
      copied = names(staged), errored = character(),
      skipped_source_only = skipped_source_only,
      skipped_dest_only = skipped_dest_only)
  }

  # 5. Verification: per-table row + WSG counts on destination.
  tables <- DBI::dbGetQuery(dest_conn, sprintf(
    "SELECT tablename FROM pg_tables WHERE schemaname = '%s' ORDER BY tablename",
    schema))$tablename
  if (verify && length(tables) > 0L) {
    log("verify destination tables in schema '", schema, "'")
    counts <- lapply(tables, function(t) {
      qry <- sprintf("SELECT '%s' AS tbl, count(*) AS rows FROM %s.%s",
        t, schema, t)
      DBI::dbGetQuery(dest_conn, qry)
    })
    print(do.call(rbind, counts))
  }

  invisible(list(sources = results, tables = tables))
}

# ---------------------------------------------------------------------------
# Default invocation — link#112 trifecta consolidation.
# ---------------------------------------------------------------------------
if (!interactive() && length(commandArgs(trailingOnly = TRUE)) == 0L &&
    sys.nframe() == 0L) {
  schema_consolidate(
    schema = "fresh",
    sources = list(
      list(host = "m1",                  via = "docker"),
      list(host = "cypher@<host>", via = "docker")
    ),
    backup = TRUE)
}
