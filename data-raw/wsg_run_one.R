#!/usr/bin/env Rscript
# wsg_run_one.R — run link's modelling + mapping_code pipeline for ONE WSG
# against the LOCAL fwapg (localhost:5432), persisting streams /
# streams_habitat_<sp> / barriers / barrier_overrides / streams_access /
# streams_mapping_code into the bundle's persist schema (cfg$pipeline$schema).
#
# Tunnel-free and host-agnostic: byte-identical invocation on the dispatcher
# and on every cypher. This is the atomic unit of the study-area run
# (data-raw/study_area_run.sh). Run the WSGs of a drainage DS-first (most-
# downstream first) so a WSG's downstream dam barriers are already persisted
# when its access / mapping_code is computed — that is what makes cross-WSG
# `;DAM` appear without any post-consolidate recompute (link#175).
#
# That precondition is ENFORCED as of link#227 by lnk_wsg_downstream_check().
# Set LNK_GUARD_DOWNSTREAM=warn to defer to the post-consolidate recompute
# (what study_area_run.sh does on multi-host runs, where downstream groups are
# legitimately mid-flight on another host).
#
# Statement bound (link#371). study_area_run.sh sets
# PGOPTIONS='-c statement_timeout=<N>min' on both modelling legs, so a statement
# that runs past it is cancelled server-side and the group fails, with an exit
# status of its own (below). Each group prints the bound in effect (SHOW statement_timeout) and,
# given LNK_STATEMENT_TIMEOUT_MIN, refuses to run on any other; a
# cancelled statement is named on a `TIMEOUT` line the driver's report reads.
#   LNK_TEST_STALL_WSG=<WSG>    -> that group runs SELECT pg_sleep(3600) first, to
#                                  exercise the bound; refused when none is set.
#   LNK_TEST_STALL_WSG=<WSG>:1  -> only on its first try.
#
# Exit status (link#745, data-raw/wsg_run_try.R): 0 done or skipped; 75 failed
# on a statement the bound cancelled; 1 any other error; 2 refused before
# link was loaded. A run's loop (data-raw/wsg_run_bucket.sh) builds a group that
# exited 75 once more, in a new process and session. The stall belongs to the
# session, which keeps the plan it was given. A second try starts clean:
# lnk_pipeline_setup() drops working_<wsg> and makes it again, and the persist
# step replaces every table's rows for the group, so nothing the first try
# left half-written survives it.
#
# Stall samples (link#487). Beside each group, data-raw/wsg_stall_sample.R
# watches this connection's backend from a second one. While one statement runs
# past LNK_STALL_AFTER_MIN minutes (unset: 10, or half this connection's
# statement bound when that is shorter), it writes what the backend, its
# parallel workers and its blockers are doing into this log, one
# `[wsg_stall] <WSG>` line per backend at most every LNK_STALL_EVERY_S seconds
# (default 60); the driver splits a run log's lines into <TS>_stall_<WSG>.tsv.
# It ends with this process and cannot fail the group: a bad setting, a
# threshold at or above the bound, or a failed start prints one
# `stall sampler off` line and the group runs without it.
#
# LNK_KEEP_WORKING=1 keeps working_<wsg> after the run; otherwise it is dropped
# once the run's log row is closed (link#525).
#
# Usage: [LNK_LOAD=loadall] Rscript wsg_run_one.R <WSG> <config> [<try>]
#   <try>            -> 1 (the default) or 2: which try of a run this is. Only
#                       the stall hook reads it.
#   LNK_LOAD=loadall -> pkgload::load_all() (dispatcher dev checkout)
#   default          -> library(link)       (pak-installed, e.g. cyphers)

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 1L) stop("usage: wsg_run_one.R <WSG> <config> [<try>]", call. = FALSE)
wsg    <- toupper(args[1])
config <- if (length(args) >= 2L && nzchar(args[2])) args[2] else ""
if (!nzchar(config)) {
  message("wsg_run_one.R: config is required. Name a bundle from inst/extdata/configs/ ",
          "(bcfishpass and default both resolve to schema 'fresh'; any bundle ",
          "but bcfishpass needs an explicit LNK_SCHEMA).")
  quit(status = 2)
}
if (!identical(config, "bcfishpass") && !nzchar(Sys.getenv("LNK_SCHEMA"))) {
  message("wsg_run_one.R: LNK_SCHEMA is required with config '", config, "': it resolves to the ",
          "same persist schema as bcfishpass and would overwrite that build in place.")
  quit(status = 2)
}
# It goes into the SQL below: the same names state_clean.sh --tables= takes.
if (!grepl("^([a-z_][a-z0-9_]*)?$", Sys.getenv("LNK_SCHEMA"))) {
  message("wsg_run_one.R: LNK_SCHEMA '", Sys.getenv("LNK_SCHEMA"), "' is not a bare schema name ",
          "(lower-case letters, digits, underscore).")
  quit(status = 2)
}
script_dir <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1]))
source(file.path(script_dir, "run_label_check.R"))
source(file.path(script_dir, "wsg_run_try.R"))
run_label_require("wsg_run_one.R")
# Read here, before anything connects, so a typo refuses at once.
stall <- tryCatch({
  try_n <- wsg_try_number(args)
  wsg_stall_hook(Sys.getenv("LNK_TEST_STALL_WSG"), wsg, try_n)
}, error = function(e) {
  message("wsg_run_one.R: ", conditionMessage(e))
  quit(status = 2)
})

if (identical(Sys.getenv("LNK_LOAD"), "loadall")) {
  suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
} else {
  suppressPackageStartupMessages(library(link))
}
suppressPackageStartupMessages({
  library(DBI); library(RPostgres)
})

conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
on.exit(try(DBI::dbDisconnect(conn), silent = TRUE), add = TRUE)

cfg    <- lnk_config(config)
# LNK_SCHEMA env var (set by study_area_run.sh --schema=) overrides the
# config's YAML default persist schema — used for side-by-side bundle
# compares so e.g. `--config=default --schema=fresh_default` doesn't
# clobber an earlier `--config=bcfishpass` run sitting in `fresh`.
.lnk_schema_env <- Sys.getenv("LNK_SCHEMA")
if (nzchar(.lnk_schema_env)) cfg$pipeline$schema <- .lnk_schema_env
loaded <- lnk_load_overrides(cfg)

# Defensive skip (link#157): a WSG with no bundle-species presence can't be
# modelled — lnk_pipeline_run errors "No species resolved for AOI". The
# study-area closure is already species-filtered (study_area_wsgs.R), so this
# is belt-and-suspenders: skip cleanly (exit 0) rather than fail the host run.
# Species the bundle pauses count (#432): a group where only they are present
# is built for its segments and barriers, with no habitat.
active <- lnk_pipeline_species(cfg, loaded, wsg, paused = TRUE)
if (length(active) == 0L) {
  cat(sprintf("[wsg_run_one] %s SKIP — no modeled species in this AOI\n", wsg))
  quit(status = 0)
}

# Downstream-state guard (link#227). Accessibility is computed from the
# ALREADY-PERSISTED barriers of the WSGs downstream, so running out of order
# marks dammed-off segments accessible and still exits 0. This verifies the
# DS-first precondition stated in the header above rather than trusting it.
#   LNK_GUARD_DOWNSTREAM=error (default) | warn | ignore
#   LNK_GUARD_DOWNSTREAM_NOTE=<justification>  -> proceed, recorded in the log
# LNK_KEEP_WORKING (link#525) is read at the end, and checked here, so a typo
# refuses before the model rather than after it.
keep_working <- Sys.getenv("LNK_KEEP_WORKING", "0")
if (!keep_working %in% c("0", "1")) {
  stop("LNK_KEEP_WORKING must be 0 or 1 (got '", keep_working, "')", call. = FALSE)
}
guard_mode <- Sys.getenv("LNK_GUARD_DOWNSTREAM", "error")
if (!guard_mode %in% c("error", "warn", "ignore")) {
  stop("LNK_GUARD_DOWNSTREAM must be error, warn or ignore (got '",
       guard_mode, "') - a typo must not silently disable the guard",
       call. = FALSE)
}
# The statement bound in effect (link#371), checked against the one the driver
# asked for when it says (LNK_STATEMENT_TIMEOUT_MIN, both legs): a leg whose
# PGOPTIONS went missing then fails its first group instead of running unbound.
# pg_settings gives milliseconds; SHOW's text normalises (60min reads 1h).
bound <- DBI::dbGetQuery(conn, "SHOW statement_timeout")[[1]]
bound_ms <- as.numeric(DBI::dbGetQuery(conn,
  "SELECT setting FROM pg_settings WHERE name = 'statement_timeout'")[[1]])
cat(sprintf("[wsg_run_one] %s statement_timeout=%s\n", wsg, bound))
want_min <- Sys.getenv("LNK_STATEMENT_TIMEOUT_MIN")
if (nzchar(want_min) && !identical(bound_ms, as.numeric(want_min) * 60000)) {
  stop("LNK_STATEMENT_TIMEOUT_MIN=", want_min, " but this connection's ",
       "statement_timeout is ", bound, ": PGOPTIONS did not reach it",
       call. = FALSE)
}
# The threshold is decided here, where the bound is known: every caller
# (the driver, the pre-run gate, a printed re-model) gets the same default.
stall_set <- nzchar(Sys.getenv("LNK_STALL_AFTER_MIN"))
stall_after_min <- if (stall_set) {
  suppressWarnings(as.numeric(Sys.getenv("LNK_STALL_AFTER_MIN")))
} else if (bound_ms > 0) {
  min(10, bound_ms / 60000 / 2)
} else {
  10
}
stall_every_s <- suppressWarnings(as.numeric(Sys.getenv("LNK_STALL_EVERY_S", "60")))
stall_file <- NULL
stall_marker <- tempfile("stall_seen_")
self <- sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE))
sampler <- file.path(dirname(self[1]), "wsg_stall_sample.R")
if (!isTRUE(stall_after_min > 0 && stall_after_min <= 1440 &&
              stall_every_s >= 1 && stall_every_s <= 3600)) {
  cat(sprintf(paste("[wsg_run_one] %s stall sampler off: LNK_STALL_AFTER_MIN=%s",
                    "(above 0, at most 1440) or LNK_STALL_EVERY_S=%s (1 to 3600) out of range\n"),
              wsg, Sys.getenv("LNK_STALL_AFTER_MIN"), Sys.getenv("LNK_STALL_EVERY_S")))
} else if (bound_ms > 0 && stall_after_min * 60000 >= bound_ms) {
  cat(sprintf("[wsg_run_one] %s stall sampler off: LNK_STALL_AFTER_MIN=%s is not below the bound (%s)\n",
              wsg, Sys.getenv("LNK_STALL_AFTER_MIN"), bound))
} else if (length(self) != 1L || !file.exists(sampler)) {
  cat(sprintf("[wsg_run_one] %s stall sampler off: %s not found\n", wsg, sampler))
} else {
  started <- tryCatch({
    backend <- DBI::dbGetQuery(conn, "SELECT pg_backend_pid() AS p")$p
    system2(file.path(R.home("bin"), "Rscript"),
            c(shQuote(sampler), wsg, backend, Sys.getpid(),
              stall_after_min * 60, stall_every_s, bound_ms / 1000, shQuote(stall_marker)),
            wait = FALSE)
    TRUE
  }, error = function(e) {
    cat(sprintf("[wsg_run_one] %s stall sampler off: %s\n", wsg,
                gsub("[[:space:]]+", " ", conditionMessage(e))))
    FALSE
  })
  # This process cannot tell whether its output is a run log the driver will
  # split, so it names the lines, and the file a driver run makes of them.
  if (started) {
    uid <- Sys.getenv("LNK_RUN_UID")
    stall_file <- sprintf("the [wsg_stall] %s lines above%s", wsg,
                          if (nzchar(uid)) {
                            sprintf(" (%s_stall_%s.tsv in a driver run)", sub("-.*$", "", uid), wsg)
                          } else {
                            ""
                          })
  }
}
# Called by wsg_try() from a calling handler, so the stack still holds the
# cancelled statement; the try then ends with its exit status, and its log
# row, if it had opened one, stays open. Naming must never replace the error it names.
name_timeout <- function(e) {
  tryCatch({
    s <- link:::.lnk_timeout_statement(e, sys.frames())
    if (!is.null(s)) {
      cat(sprintf("[wsg_run_one] %s TIMEOUT after %s: %s\n", wsg, bound, s))
      # Named only once the sampler has written a row: it creates the marker
      # then (a stall can end before its first check lands).
      if (!is.null(stall_file) && file.exists(stall_marker)) {
        cat(sprintf("[wsg_run_one] %s stall samples: %s\n", wsg, stall_file))
      }
    }
  }, error = function(err) NULL)
}

guard_note <- Sys.getenv("LNK_GUARD_DOWNSTREAM_NOTE", "")
guard <- wsg_try(
  lnk_wsg_downstream_check(
    conn, aoi = wsg, cfg = cfg, loaded = loaded,
    on_fail = guard_mode,
    override = if (nzchar(guard_note)) guard_note else NA_character_),
  name_timeout, message_only = TRUE)
# The check's own seconds, beside the pipeline's below (link#461): the run's
# "done in" clock starts after it.
cat(sprintf("[wsg_run_one] %s downstream check %s in %.1f s (%s)\n",
            wsg, guard$status, guard$elapsed_s,
            paste(sprintf("%s %.1f", names(guard$steps_s), guard$steps_s),
                  collapse = ", ")))

t0 <- Sys.time()
# LNK_HABITAT_GATE=0 leaves fresh's classify-time habitat flags unsettled,
# to measure what the gate does (link#349); anything else settles them.
gate_env <- Sys.getenv("LNK_HABITAT_GATE", "1")
if (!gate_env %in% c("0", "1")) {
  stop("LNK_HABITAT_GATE must be 0 or 1 (got '", gate_env, "')", call. = FALSE)
}
if (stall && bound_ms == 0) {
  stop("LNK_TEST_STALL_WSG=", wsg, " needs a statement bound (PGOPTIONS=",
       "'-c statement_timeout=<N>min'); without one it would sleep an hour",
       call. = FALSE)
}
invisible(wsg_try({
  if (stall) DBI::dbExecute(conn, "SELECT pg_sleep(3600) -- LNK_TEST_STALL_WSG")
  lnk_pipeline_run(conn, aoi = wsg, cfg = cfg, loaded = loaded,
                   schema = paste0("working_", tolower(wsg)),
                   mapping_code = TRUE, cleanup_working = FALSE,
                   habitat_gate = identical(gate_env, "1"),
                   notes = guard$note)
}, name_timeout))
cat(sprintf("[wsg_run_one] %s done in %.1f min (persist=%s)\n",
            wsg, as.numeric(difftime(Sys.time(), t0, units = "mins")),
            cfg$pipeline$schema))

# The working schema is dropped once the run's log row is closed (link#525),
# so a failed drop (a lock, a timeout) cannot leave a persisted group's row
# open for coverage to read as failed. LNK_KEEP_WORKING=1 keeps it, for the
# research scripts that read `working_<wsg>` after a model (breaks_diff.R,
# crossings_parity.R, exp_gradient_extra_breaks.R). Its seconds sit outside
# the "done in" clock, which the pre-run gate reads.
working <- paste0("working_", tolower(wsg))
if (identical(keep_working, "1")) {
  cat(sprintf("[wsg_run_one] %s kept %s (LNK_KEEP_WORKING=1)\n", wsg, working))
} else {
  t_drop <- Sys.time()
  dropped <- tryCatch({
    DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", working))
    TRUE
  }, error = function(e) {
    warning(sprintf("%s: could not drop %s: %s", wsg, working, conditionMessage(e)),
            call. = FALSE)
    FALSE
  })
  if (dropped) {
    cat(sprintf("[wsg_run_one] %s dropped %s in %.1f s\n", wsg, working,
                as.numeric(difftime(Sys.time(), t_drop, units = "secs"))))
  }
}
