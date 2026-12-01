#!/usr/bin/env Rscript
# count.R — the lifts a second BT rule adds, province-wide, at HEAD's rules
# (link#520, backlog move 23, #535).
#
# The candidate: BT also lifts where two or more salmon or steelhead records
# since 1990 sit upstream (rule `salmon`: CH;CM;CO;PK;SK;ST, threshold 2,
# floor 1990-01-01, buffer 20 m, control applied).
#
# Per group, in its own scratch schema `w535_<wsg>`: prepare's steps up to the
# lifts (`lnk_pipeline_setup()`, then `.lnk_pipeline_prep_load_aux()`,
# `_prep_observations()`, `_prep_gradient()` and `_prep_natural()`; no crossings,
# network or near-river work), then `lnk_barrier_overrides()` twice, with the
# arguments `.lnk_pipeline_prep_overrides()` passes: once with the bundle's own
# lift rules, once with the candidate added, each with its evidence table. A
# held-barrier table names the natural barriers the group holds (the gradient
# rows `.lnk_sql_gradient_held()` gives it, with their class, and its own falls),
# which is what `.lnk_sql_override_held()` keeps a lift beside at persist. The
# four lift tables and the held table are copied into `zz535` with the group
# code, the group is marked done, and `w535_<wsg>` is dropped.
#
# Once per run: `zz535.user_definite` (the bundle's user-definite barriers,
# never lifted) and `zz535.presence` (each group's present species, as
# `lnk_presence()` gives them with the bundle's groups), and a `zz535.run` row
# stamping link's sha, fresh's version and the observations' loaded version.
#
# Runs from a frozen worktree (<code dir>), so later commits on the branch do
# not change what later groups run; refuses a dirty tree there. Skips a group
# `zz535.done` already holds.
#
# `--threshold=N` changes the candidate's record count and `--zz=<schema>` the
# collecting schema: the mutation checks (threshold 99 adds nothing, 1 adds
# more) run into their own schema, never `zz535`.
#
# Usage: Rscript count.R <code dir> <config> <out dir> <WSG,...|all>
#          [--jobs=N] [--threshold=N] [--zz=<schema>]
args <- commandArgs(trailingOnly = TRUE)
opt <- function(name, default) {
  a <- grep(sprintf("^--%s=", name), args, value = TRUE)
  if (length(a)) sub(sprintf("^--%s=", name), "", a[[1]]) else default
}
jobs_arg <- opt("jobs", "1")
cand_threshold <- as.numeric(opt("threshold", "2"))
zz <- opt("zz", "zz535")
stopifnot(grepl("^zz535[a-z0-9_]*$", zz), !is.na(cand_threshold))
args <- args[!grepl("^--", args)]
stopifnot(length(args) == 4L)
code_dir <- normalizePath(args[[1]], mustWork = TRUE)
config <- args[[2]]; out <- args[[3]]
jobs <- as.integer(jobs_arg)
stopifnot(!is.na(jobs), jobs >= 1L, jobs <= 8L)

dirty <- system2("git", c("-C", code_dir, "status", "--porcelain",
                          "--untracked-files=no"), stdout = TRUE)
if (length(dirty) > 0L) stop("code dir has uncommitted changes:\n",
                             paste(dirty, collapse = "\n"), call. = FALSE)
link_sha <- system2("git", c("-C", code_dir, "rev-parse", "HEAD"), stdout = TRUE)

suppressPackageStartupMessages(pkgload::load_all(code_dir, quiet = TRUE))
db <- function() lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                             user = "postgres", password = "postgres")
conn <- db()
# SQL here names the collecting schema `ZZ`; it becomes `zz` (default zz535).
zzsub <- function(sql, zz) gsub("\\bZZ\\b", zz, sql)
q <- function(sql, con = conn) DBI::dbGetQuery(con, zzsub(sql, zz))
x <- function(sql, con = conn) invisible(DBI::dbExecute(con, zzsub(sql, zz)))

cfg <- lnk_config(config)
loaded <- suppressWarnings(lnk_load_overrides(cfg))
modelled <- lnk_wsg_resolve(cfg, loaded)
wsgs <- if (identical(toupper(args[[4]]), "ALL")) modelled else
  toupper(strsplit(args[[4]], ",")[[1]])
bad <- setdiff(wsgs, modelled)
if (length(bad)) stop("not modelled under ", config, ": ",
                      paste(bad, collapse = ", "), call. = FALSE)

# ---- once per run ----
x(paste("CREATE SCHEMA IF NOT EXISTS", zz))
x("CREATE TABLE IF NOT EXISTS ZZ.run (
     started_at timestamptz, config text, link_sha text, fresh_version text,
     observations_version text, n_modelled int, wsgs text)")
obs_version <- q("SELECT version_id FROM provenance.source_artifact
                   WHERE table_name = 'bcfishobs.observations'
                   ORDER BY recorded_at DESC LIMIT 1")$version_id
obs_version <- if (length(obs_version)) obs_version else NA_character_
x(sprintf("INSERT INTO ZZ.run VALUES (now(), %s, %s, %s, %s, %d, %s)",
          .lnk_quote_literal(config), .lnk_quote_literal(link_sha),
          .lnk_quote_literal(as.character(utils::packageVersion("fresh"))),
          .lnk_quote_literal(obs_version), length(modelled),
          .lnk_quote_literal(paste(wsgs, collapse = ","))))
x("CREATE TABLE IF NOT EXISTS ZZ.done (
     wsg text PRIMARY KEY, seconds numeric, finished_at timestamptz)")

ud <- loaded$user_barriers_definite
if (!is.null(ud) && nrow(ud) > 0L) {
  ud <- ud[, c("watershed_group_code", "blue_line_key", "downstream_route_measure")]
  DBI::dbWriteTable(conn, DBI::Id(schema = zz, table = "user_definite"), ud,
                    overwrite = TRUE)
}
grp <- .lnk_presence_groups(loaded)
pres <- do.call(rbind, lapply(modelled, function(w) {
  p <- lnk_presence(loaded$wsg_species_presence, w, groups = grp)$present
  if (length(p)) data.frame(wsg = w, species_code = toupper(p)) else NULL
}))
DBI::dbWriteTable(conn, DBI::Id(schema = zz, table = "presence"), pres,
                  overwrite = TRUE)

# ---- per group ----
count_one <- function(w, cfg, loaded, modelled, code_dir, zz, cand_threshold) {
  if (!exists("lnk_db_conn", mode = "function")) {
    suppressPackageStartupMessages(pkgload::load_all(code_dir, quiet = TRUE))
  }
  con <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                     user = "postgres", password = "postgres")
  on.exit(DBI::dbDisconnect(con), add = TRUE)
  zzsub <- function(sql) gsub("\\bZZ\\b", zz, sql)
  ex <- function(sql) invisible(DBI::dbExecute(con, zzsub(sql)))
  done <- DBI::dbGetQuery(con, zzsub(sprintf(
    "SELECT 1 FROM ZZ.done WHERE wsg = %s", .lnk_quote_literal(w))))
  if (nrow(done)) return(sprintf("[count] %s skipped (done)", w))
  t0 <- Sys.time()
  s <- paste0(sub("^zz535", "w535", zz), "_", tolower(w))
  lnk_pipeline_setup(con, s, overwrite = TRUE)
  .lnk_pipeline_prep_load_aux(con, w, loaded, s)
  .lnk_pipeline_prep_observations(con, w, loaded, s, cfg = cfg)
  .lnk_pipeline_prep_gradient(con, w, loaded, s,
                              classes = .lnk_resolve_classes(NULL, cfg))
  .lnk_pipeline_prep_natural(con, w, cfg, loaded, s)

  own <- .lnk_lift_rules(cfg, loaded)
  cand_row <- data.frame(
    species_code = "BT", rule = "salmon", barrier_kinds = "natural",
    observation_species = "CH;CM;CO;PK;SK;ST", observation_threshold = cand_threshold,
    observation_date_min = "1990-01-01", observation_buffer_m = 20,
    observation_control_apply = TRUE, date = "2026-11-30", source = "candidate",
    notes = "")
  extra <- loaded$parameters_barrier_lifts
  cand <- .lnk_lift_rules(cfg, c(
    loaded["parameters_fresh"],
    list(parameters_barrier_lifts = if (is.null(extra)) cand_row else
      rbind(extra[, names(cand_row)], cand_row))))
  common <- list(conn = con, barriers = paste0(s, ".natural_barriers"),
    observations = paste0(s, ".observations_province"),
    habitat = if (!is.null(loaded$user_habitat_classification))
      paste0(s, ".user_habitat_classification"),
    control = if (!is.null(loaded$user_barriers_definite_control))
      paste0(s, ".barriers_definite_control"),
    verbose = FALSE)
  do.call(lnk_barrier_overrides, c(common, list(params = own,
    to = paste0(s, ".lift_own"), evidence = paste0(s, ".ev_own"))))
  do.call(lnk_barrier_overrides, c(common, list(params = cand,
    to = paste0(s, ".lift_cand"), evidence = paste0(s, ".ev_cand"))))

  # The natural barriers this group holds: its owned gradient rows (with their
  # class label) and its own falls (fresh's falls.csv, filtered to the group).
  ex(sprintf(
    "CREATE TABLE %1$s.held AS
     SELECT g.blue_line_key, g.downstream_route_measure,
            'GRADIENT'::text AS kind, g.gradient_class::text AS label,
            g.wscode_ltree, g.localcode_ltree
       FROM %1$s.gradient_barriers_raw g
     %2$s
     UNION ALL
     SELECT DISTINCT n.blue_line_key, n.downstream_route_measure,
            'FALLS'::text, 'falls'::text, n.wscode_ltree, n.localcode_ltree
       FROM %1$s.natural_barriers n
      WHERE n.label = 'blocked'
        AND EXISTS (SELECT 1 FROM %1$s.falls f
                     WHERE f.blue_line_key = n.blue_line_key
                       AND round(f.downstream_route_measure) = n.downstream_route_measure)",
    s, .lnk_sql_gradient_held(paste0(s, ".gradient_barriers_raw"), "g", w,
                              modelled)))

  lit <- .lnk_quote_literal(w)
  DBI::dbWithTransaction(con, {
    for (t in c("held", "lift_own", "lift_cand", "ev_own", "ev_cand")) {
      have <- DBI::dbGetQuery(con, zzsub(sprintf(
        "SELECT 1 FROM information_schema.tables
          WHERE table_schema = 'ZZ' AND table_name = '%s'", t)))
      if (nrow(have)) {
        ex(sprintf("INSERT INTO ZZ.%2$s SELECT %3$s::text AS wsg, t.* FROM %1$s.%2$s t",
                   s, t, lit))
      } else {
        ex(sprintf("CREATE TABLE ZZ.%2$s AS SELECT %3$s::text AS wsg, t.* FROM %1$s.%2$s t",
                   s, t, lit))
      }
    }
    secs <- round(as.numeric(difftime(Sys.time(), t0, units = "secs")), 1)
    ex(sprintf("INSERT INTO ZZ.done VALUES (%s, %s, now())", lit, secs))
  })
  ex(sprintf("DROP SCHEMA %s CASCADE", s))
  sprintf("[count] %s done in %.1f s", w,
          as.numeric(difftime(Sys.time(), t0, units = "secs")))
}

# The first group runs here, alone, so the zz535 tables are created once;
# the rest run on the pool.
todo <- setdiff(wsgs, q("SELECT wsg FROM ZZ.done")$wsg)
run_safely <- function(w) {
  tryCatch(count_one(w, cfg, loaded, modelled, code_dir, zz, cand_threshold),
           error = function(e) sprintf("[count] %s FAILED: %s", w,
                                       conditionMessage(e)))
}
if (length(todo)) {
  cat(run_safely(todo[[1]]), "\n", sep = "")
  rest <- todo[-1]
  if (length(rest)) {
    if (jobs > 1L) {
      # Stopped explicitly below: on.exit() at a script's top level never fires.
      cl <- parallel::makeCluster(jobs)
      parallel::clusterCall(cl, function(d) {
        suppressPackageStartupMessages(pkgload::load_all(d, quiet = TRUE))
        NULL
      }, code_dir)
      parallel::clusterExport(cl, c("cfg", "loaded", "modelled", "code_dir", "zz", "cand_threshold",
                                    "count_one", "run_safely"),
                              envir = environment())
      res <- parallel::clusterApplyLB(cl, rest, function(w) {
        msg <- run_safely(w)
        cat(msg, "\n", sep = "")
        msg
      })
      parallel::stopCluster(cl)
      if (!is.null(res)) cat(unlist(res), sep = "\n")
    } else {
      for (w in rest) cat(run_safely(w), "\n", sep = "")
    }
  }
}

done <- q("SELECT wsg, seconds FROM ZZ.done ORDER BY wsg")
missing <- setdiff(wsgs, done$wsg)
dir.create(out, showWarnings = FALSE, recursive = TRUE)
utils::write.csv(done[done$wsg %in% wsgs, ], file.path(out, "count_seconds.csv"),
                 row.names = FALSE)
cat(sprintf("[count] %d of %d groups done; missing: %s\n",
            sum(wsgs %in% done$wsg), length(wsgs),
            if (length(missing)) paste(missing, collapse = ",") else "none"))
