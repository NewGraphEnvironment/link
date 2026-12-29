#!/usr/bin/env Rscript
# wsg_recompute_one.R — CHEAP post-consolidate recompute of access +
# mapping_code for ONE WSG, against PERSIST (link#205). Reuses the already-
# persisted streams / streams_habitat / barriers / barrier_overrides — does
# NOT re-run the full pipeline (no streams segmentation, no habitat classify).
# Run on the dispatcher AFTER consolidate to settle cross-WSG access/;DAM.
# Sibling of wsg_run_one.R (same LNK_LOAD + species-skip contract).
#
#   lnk_access(merge=TRUE)  -> surgically updates <persist>.streams_access
#                              (cross-WSG flags; preserves remediated + obs)
#   lnk_habitat_gate        -> settles <persist>.streams_habitat_<sp> on the
#                              updated access (link#349)
#   lnk_mapping_code        -> rebuilds mapping_code from the updated access,
#                              written into <persist>.streams_mapping_code via
#                              scratch + DELETE-WHERE-WSG + INSERT (JOIN streams
#                              for watershed_group_code; mirrors
#                              lnk_persist_write).
#
# Usage: [LNK_LOAD=loadall] Rscript wsg_recompute_one.R <WSG> <config>

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 1L) stop("usage: wsg_recompute_one.R <WSG> <config>", call. = FALSE)
wsg    <- toupper(args[1])
config <- if (length(args) >= 2L && nzchar(args[2])) args[2] else ""
if (!nzchar(config)) {
  message("wsg_recompute_one.R: config is required. Name a bundle from inst/extdata/configs/ ",
          "(bcfishpass and default both resolve to schema 'fresh'; any bundle ",
          "but bcfishpass needs an explicit LNK_SCHEMA).")
  quit(status = 2)
}
if (!identical(config, "bcfishpass") && !nzchar(Sys.getenv("LNK_SCHEMA"))) {
  message("wsg_recompute_one.R: LNK_SCHEMA is required with config '", config, "': it resolves to the ",
          "same persist schema as bcfishpass and would overwrite that build in place.")
  quit(status = 2)
}
# It goes into SQL: the same names state_clean.sh --tables= takes.
if (!grepl("^([a-z_][a-z0-9_]*)?$", Sys.getenv("LNK_SCHEMA"))) {
  message("wsg_recompute_one.R: LNK_SCHEMA '", Sys.getenv("LNK_SCHEMA"), "' is not a bare schema name ",
          "(lower-case letters, digits, underscore).")
  quit(status = 2)
}
source(file.path(dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1])),
                "run_label_check.R"))
run_label_require("wsg_recompute_one.R")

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

# Fail fast, never hang silently (link#205 / RUNBOOK.md §6): a runaway access
# walk cancels server-side (no orphaned backend to wedge later recomputes), and
# a DROP VIEW (lnk_barriers_views) blocked behind a zombie lock gives up rather
# than blocking forever. A clean error -> a completion/failure signal, not a
# silent hang that needs manual `pg_terminate_backend`.
DBI::dbExecute(conn, "SET statement_timeout = '600000'")  # 10 min / statement
DBI::dbExecute(conn, "SET lock_timeout = '60000'")        # 1 min on lock waits

cfg    <- lnk_config(config)
# LNK_SCHEMA env var (set by study_area_run.sh --schema=) overrides the
# config's YAML default persist schema. Recompute must match the schema
# used by the run/consolidate phases.
.lnk_schema_env <- Sys.getenv("LNK_SCHEMA")
if (nzchar(.lnk_schema_env)) cfg$pipeline$schema <- .lnk_schema_env
loaded <- lnk_load_overrides(cfg)

# Species the bundle pauses (#432) are not classified, but a group where only
# they are present is modelled for its segments and barriers, so it is
# recomputed too: its per-source access columns (dams, PSCIS) read other
# groups' barriers. `active` is then empty and the gate has nothing to settle.
active <- lnk_pipeline_species(cfg, loaded, wsg)
if (length(lnk_pipeline_species(cfg, loaded, wsg, paused = TRUE)) == 0L) {
  cat(sprintf("[wsg_recompute_one] %s SKIP - no modeled species\n", wsg))
  quit(status = 0)
}
# The bundle's presence groups (#292), through getFromNamespace for the reason
# given at .rc_start below.
pres <- lnk_presence(loaded$wsg_species_presence, wsg,
                     groups = utils::getFromNamespace(".lnk_presence_groups",
                                                      "link")(loaded))
sch  <- cfg$pipeline$schema
t0   <- Sys.time()
# The prologue above (R startup, load, connect, config, overrides) is outside
# t0 and outside log_recompute's date_start, so time it here, in the pool, for
# link#260: proc.time()'s elapsed counts from this R process's start.
cat(sprintf("[wsg_recompute_one] %s prologue %.2f s\n", wsg,
            proc.time()[["elapsed"]]))

# LNK_VIEWS_PREBUILT=1 — study_area_run.sh built the barrier views ONCE
# before fanning out (link#250, data-raw/barriers_views_build.R). Those views
# are SCHEMA-scoped and are the only shared mutation this script performs;
# rebuilding them per WSG under concurrency is a lock convoy, because
# CREATE OR REPLACE VIEW takes an AccessExclusiveLock and a queued exclusive
# request blocks every sibling's AccessShareLock behind it.
#
# Absent env var -> build them here, exactly as before. A 1-wide run and any
# hand-invocation of this script are unchanged. lnk_access VERIFIES the views
# exist when told to skip, so a mis-set flag fails loudly instead of erroring
# deep inside the network walk.
.lnk_views_prebuilt <- identical(Sys.getenv("LNK_VIEWS_PREBUILT"), "1")

# Provenance (link#262). Until now this script wrote NOTHING, while rewriting
# <persist>.streams_access and <persist>.streams_mapping_code — so fresh.log
# recorded when a WSG was MODELLED and said nothing about when its persisted
# access and mapping_code last CHANGED. The recompute's output is what ships,
# and #250 made it cheap enough to re-run casually over 217 WSGs in one command.
#
# Its own table, not a row in `log`: a recompute row in `log` would win
# lnk_log_read()'s DISTINCT ON and be returned as "what produced this network".
#
# The open is LOUD (a missing table means the schema was never initialised, and
# that is worth knowing before the work, not after); everything after it is
# soft, exactly like lnk_pipeline_run's log.
#
# LNK_LOG=0 opts out. data-raw/recompute_sweep.sh re-runs the SAME WSG set at
# widths 1, 2, 4, 8 to measure the pool, and recompute_parity.sh shuffles the
# order for its invariance pass. Those are benchmarks, not dispatches, and their
# rows would be byte-indistinguishable from a real post-consolidate recompute —
# so study_area_verify.sql's "every WSG has both a model and a recompute
# record" would pass on benchmark noise. Mirrors lnk_pipeline_run(log = FALSE),
# which exists for the same reason.
#
# getFromNamespace, NOT `link:::`. This script runs in BOTH modes (see the
# usage header): LNK_LOAD=loadall on the dispatcher, plain library(link) on a
# hand invocation. `link:::` resolves against the INSTALLED namespace in both,
# so under load_all it would silently call a different copy of the package than
# the one being tested — the data-raw staleness trap. getFromNamespace() asks
# whichever namespace is actually loaded, which is the right one either way.
.rc_log <- !identical(Sys.getenv("LNK_LOG"), "0")
.rc_start <- utils::getFromNamespace(".lnk_log_recompute_start", "link")
.rc_finish <- utils::getFromNamespace(".lnk_log_recompute_finish", "link")
.rc_fail <- utils::getFromNamespace(".lnk_log_recompute_fail", "link")
.mc_persist <- utils::getFromNamespace(".lnk_mapping_code_persist", "link")
.gate_overlay <- utils::getFromNamespace(".lnk_habitat_gate_overlay", "link")
.rc_post <- utils::getFromNamespace(".lnk_recompute_postcondition", "link")
.rc_lines <- utils::getFromNamespace(".lnk_recompute_failure_lines", "link")
.check_added <- utils::getFromNamespace(".lnk_wsg_check_added", "link")
habitat_gate <- NULL

rlog <- if (.rc_log) {
  .rc_start(conn, cfg = cfg, aoi = wsg, views_prebuilt = .lnk_views_prebuilt)
} else {
  NULL
}

# Explicit failure marking, NOT on.exit. `on.exit()` registered at the TOP
# LEVEL of an Rscript never fires: it attaches to the global environment, which
# never exits, so the handler is registered and simply never called. Measured
# 2026-09-01 —
#
#   $ printf 'on.exit(cat("H\n"));cat("start\n");stop("boom")' | Rscript -
#   start
#   Error: boom
#   Execution halted            <- "H" was never printed
#
# — and the same on quit(). It looks correct because it IS correct inside a
# function. This file already carried two dead handlers for exactly that reason
# (dbDisconnect above, and the scratch-table DROP below), which is the likely
# source of the 49 orphaned `zz_lnk_mc_scratch_*` tables recorded in link#246's
# findings.
#
# Without this, an error between here and the post-condition would leave
# date_end NULL AND notes NULL — which this design defines as "SIGKILL / OOM /
# reboot, nothing ran". That mislabels the commonest failure as the rarest, and
# silently: the row looks like a machine that died, not like work that broke.
rc_fail_mark <- function(e) {
  if (!.rc_log) {
    return(invisible(NULL))
  }
  try(.rc_fail(conn, cfg, rlog$recompute_id,
               message = paste0("recompute failed: ", conditionMessage(e))),
      silent = TRUE)
  invisible(NULL)
}

# The work runs inside a function so that on.exit() is real (see above). The
# scratch-table DROP in particular has to fire: registered at top level it never
# did, which is how `zz_lnk_mc_scratch_*` tables accumulated.
recompute_wsg <- function() {

# 0. The group's access as it stands, so the gate can count segments this
# recompute lifts while their habitat stays settled FALSE (link#349).
prior_name <- paste0("zz_lnk_access_prior_", tolower(wsg))
prior      <- paste0(sch, ".", prior_name)
on.exit(try(DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", prior)),
            silent = TRUE), add = TRUE)
DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", prior))
# Guarded: paste0() over an empty `active` is "access_", not nothing.
if (length(active) > 0L) {
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s AS SELECT id_segment, watershed_group_code, %s
     FROM %s.streams_access WHERE watershed_group_code = %s",
    prior, paste0("access_", tolower(active), collapse = ", "), sch,
    DBI::dbQuoteLiteral(conn, wsg)))
}

# 1. Surgically recompute streams_access (cross-WSG cols) in place.
lnk_access(conn, cfg, aoi = wsg,
  table_streams  = paste0(sch, ".streams"),
  table_barriers = paste0(sch, ".barriers"),
  table_to       = paste0(sch, ".streams_access"),
  merge = TRUE, presence = pres, species = active,
  build_views = !.lnk_views_prebuilt)

# 2. Settle the persisted habitat flags on the recomputed access (link#349):
# where access_<sp> = 0, accessible / spawning / rearing / lake_rearing /
# wetland_rearing go FALSE; known-habitat overlay rows keep spawning and
# rearing. One-way: a segment this lifts back is counted, and only a re-model
# restores its habitat.
if (length(active) > 0L) {
  habitat_gate <<- lnk_habitat_gate(conn, aoi = wsg,
    table_habitat = paste0(sch, ".streams_habitat"),
    table_access  = paste0(sch, ".streams_access"),
    table_streams = paste0(sch, ".streams"),
    species = active,
    overlay = .gate_overlay(cfg, loaded),
    table_access_prior = prior)
}

# 3. Rebuild mapping_code from the updated access and settled habitat ->
# scratch -> persist (one transaction; lnk_pipeline_run builds it the same way).
.mc_persist(conn, schema = sch, aoi = wsg, species = active, presence = pres,
            cfg = cfg)

# Post-condition (link#227). study_area_run.sh runs the per-WSG guard in
# `warn` mode, because on a multi-host run a downstream group can legitimately
# be mid-flight on another cypher. That deferral is only honest if something
# enforces it afterwards — this is that something. By now every WSG has been
# modelled and consolidated, so the guard MUST pass; a failure here means the
# consolidate genuinely dropped a downstream group and this WSG's access is
# built on barriers that never landed.
  # LNK_GUARD_DOWNSTREAM_NOTE, a written reason, lets a deliberate partial run
  # (a scratch build of a few groups) through and records it, as at model
  # time: from 0.93.0 the check also names groups on the downstream lines that
  # hold no barrier rows (link#386), which such a run lacks by construction.
  note <- Sys.getenv("LNK_GUARD_DOWNSTREAM_NOTE", "")
  # A group a closure run added by one level of the line rule (link#546)
  # can read groups outside the run. Its check refuses only what
  # names a group of the run itself, and records the rest as an override, so
  # its log row says it was recomputed unchecked. study_area_run.sh names the
  # added groups and the run's groups; an operator's written reason above
  # still applies to every group, added or not.
  .added <- toupper(strsplit(Sys.getenv("LNK_LINE_ADDED", ""), ",")[[1]])
  .run   <- toupper(strsplit(Sys.getenv("LNK_RUN_WSGS", ""), ",")[[1]])
  # The check raises a plain error, so it is wrapped to be named apart from
  # the recompute's own failures on the failure line (link#527).
  g <- tryCatch(
    if (!nzchar(trimws(note)) && wsg %in% .added) {
      if (!length(.run[nzchar(.run)])) {
        stop("LNK_LINE_ADDED names ", wsg, " but LNK_RUN_WSGS is empty: ",
             "the run's groups are needed to check an added group", call. = FALSE)
      }
      .check_added(conn, aoi = wsg, cfg = cfg, loaded = loaded, run = .run)
    } else {
      lnk_wsg_downstream_check(conn, aoi = wsg, cfg = cfg, loaded = loaded,
                               on_fail = "error",
                               override = if (nzchar(trimws(note))) note else NA_character_)
    },
    error = function(e) stop(.rc_post(e)))
  # The check's own seconds, beside the recompute's (link#461).
  cat(sprintf("[wsg_recompute_one] %s downstream check %s in %.1f s\n",
              wsg, g$status, g$elapsed_s))
  g
}

# The post-condition is part of the work, so a failure marks the row the same
# way any other error does. The failure line names which failed, because the
# remedy differs: a post-condition failure means a group the walk reads holds
# no rows (a consolidate dropped it, or the run left it out), not that this
# WSG's recompute broke. Stage and reason sit on the prefixed line, so a log
# view keeping only `[wsg_recompute_one]` lines still shows them (link#527);
# the full message follows.
guard <- NULL
ok <- tryCatch({
  guard <- recompute_wsg()
  TRUE
}, error = function(e) {
  for (l in .rc_lines(wsg, e)) message(l)
  rc_fail_mark(e)
  FALSE
})

if (!ok) {
  try(DBI::dbDisconnect(conn), silent = TRUE)
  quit(status = 1)
}

# Closed only after the post-condition passes. `date_end` therefore means
# "recomputed AND verified", which is what a reader of this table needs. An
# override (an operator's reason, or an added group's, link#546) writes its
# note in the same UPDATE: `guard(override)` on a closed row is a group
# recomputed without the check passing.
.rc_note <- if (!is.null(guard) && identical(guard$status, "override")) guard$note else NA_character_
if (.rc_log) .rc_finish(conn, cfg, rlog$recompute_id, species = active,
                       habitat_gate = habitat_gate, notes = .rc_note)
if (!is.null(habitat_gate)) {
  g <- habitat_gate[habitat_gate$flag == "accessible", ]
  lifted <- sum(g$n_lifted_settled, na.rm = TRUE)
  cat(sprintf("[wsg_recompute_one] %s habitat gate: %d segments (%.3f km) settled%s\n",
              wsg, sum(g$n_segments), sum(g$km),
              if (lifted > 0) sprintf("; %d lifted segments need a re-model", lifted) else ""))
}
try(DBI::dbDisconnect(conn), silent = TRUE)

cat(sprintf("[wsg_recompute_one] %s recomputed in %.2f min (persist=%s)\n",
            wsg, as.numeric(difftime(Sys.time(), t0, units = "mins")), sch))
