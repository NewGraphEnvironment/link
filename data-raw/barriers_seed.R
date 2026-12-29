#!/usr/bin/env Rscript
# data-raw/barriers_seed.R — give a persist schema the barrier rows of groups
# it will not model, from another build of the same network (link#480).
#
# Why: a closure run (study_area_run.sh) adds the groups one level of the line
# rule names for its closure groups (link#546), because each group's access
# walk reads the barriers and barrier overrides persisted by every group on its
# downstream lines. Those groups often cost more than the closure itself
# (link#480: 50 groups, 174 group-minutes, beside a 19-group closure of 80,
# at the last provincial run: data-raw/logs/default_mad_389/group_minutes.csv).
# When several bundles are built on the same groups, the barrier rows are the
# same in every build whose bundles share the `cut` and `acc` tokens (the
# vocabulary keys a network on those two, research/output_vocabulary.md) and
# read the same inputs to those rows (below), so the line-rule groups need
# building once: this loads their rows into the
# other bundles' schemas, after which the run finds them held and adds none.
#
# It uses the export path a one-group machine uses (RUNBOOK §6d, "What a
# one-group run reads from the export"): lnk_scenario_export() of the source
# schema's groups into a local root, then, per target group,
# lnk_downstream_files() and lnk_downstream_load() into the target schema,
# which records every load in <schema>.log_downstream_load. The root can as
# well be the published bucket, or one a cloud host reads.
#
# Refuses before writing anything when the two bundles resolve to another
# `cut` or `acc` token, model other species, read another override file (bar
# the habitat thresholds and method table) or another pipeline key (bar the
# schema, the discharge source and fill, and the gradient source); when a
# source group's newest
# finished build is not the source bundle as it is now (tokens, config name,
# config_hash); and when --root holds other builds of a group than that one.
#
# Usage:
#   Rscript data-raw/barriers_seed.R \
#     --from=<config>:<schema>   the build holding the groups' rows
#     --to=<config>:<schema>     the schema the next run writes, and its bundle
#     --groups=A,B,...           the groups to load (the line-rule groups the
#                                run would add, <TS>_line_added.tsv of the
#                                source run)
#     --targets=C,D,...          the groups the next run models; only the
#                                dependencies of these are loaded
#     --root=<dir>               a directory for the export (written once,
#                                reused when its manifest names the groups)
#
# Local docker fwapg (localhost:5432), as the run drivers; PG* is not read.

suppressPackageStartupMessages({
  pkgload::load_all(quiet = TRUE)
  library(DBI)
})

opt <- function(name) {
  a <- grep(paste0("^--", name, "="), commandArgs(trailingOnly = TRUE),
            value = TRUE)
  if (length(a) == 0L) return("")
  sub(paste0("^--", name, "="), "", a[length(a)])
}
split_csv <- function(x) {
  v <- trimws(strsplit(x, ",")[[1]])
  toupper(v[nzchar(v)])
}
pair <- function(x, what) {
  p <- strsplit(x, ":", fixed = TRUE)[[1]]
  if (length(p) != 2L || !all(nzchar(p))) {
    stop("--", what, " must be <config>:<schema>", call. = FALSE)
  }
  if (!grepl("^[a-z_][a-z0-9_]*$", p[2])) {
    stop("--", what, " '", p[2], "' is not a bare schema name (lower-case ",
         "letters, digits, underscore)", call. = FALSE)
  }
  list(config = p[1], schema = p[2])
}

from <- opt("from")
to <- opt("to")
if (!nzchar(from) || !nzchar(to)) {
  stop("config is required: --from=<config>:<schema> and --to=<config>:<schema>",
       call. = FALSE)
}
from <- pair(from, "from")
to <- pair(to, "to")
groups <- split_csv(opt("groups"))
targets <- split_csv(opt("targets"))
root <- opt("root")
if (length(groups) == 0L || length(targets) == 0L || !nzchar(root)) {
  stop("--groups, --targets and --root are required", call. = FALSE)
}
if (length(intersect(groups, targets)) > 0L) {
  stop("a group the next run models cannot be seeded: ",
       paste(intersect(groups, targets), collapse = ", "), call. = FALSE)
}

cfg_from <- lnk_config(from$config)
cfg_to <- lnk_config(to$config)
cfg_to$pipeline$schema <- to$schema
tok_from <- lnk_vocabulary_resolve(cfg_from)
tok_to <- lnk_vocabulary_resolve(cfg_to)
for (ax in c("cut", "acc")) {
  if (!identical(tok_from[[ax]], tok_to[[ax]])) {
    stop(sprintf("%s resolves to %s %s and %s to %s: their barrier rows differ",
                 from$config, ax, tok_from[[ax]], to$config, tok_to[[ax]]),
         call. = FALSE)
  }
}
# The tokens key the network, but a barrier row also reads files and keys
# they do not cover (barrier rules, field assessments, the crossing and dam
# correction files, the definite, control and habitat-classification rows,
# observation records and exclusions, cabd_additions_barriers): every loaded
# override file but the habitat thresholds and method table, and every
# pipeline key but the schema, the discharge source and fill, and the
# gradient source, must be the same in both bundles. The gradient source
# (`pipeline: gradient:`, link#463) sets each segment's gradient after the
# streams are cut, and no barrier row reads a segment's gradient: gradient
# barriers are found on the FWA lines before that (link#540). (bundle_cfg() in habitat_variants_build.R compares
# the override files the same way; it does not compare pipeline keys).
if (!identical(cfg_from$species, cfg_to$species) ||
    !identical(cfg_from$species_paused, cfg_to$species_paused)) {
  stop(from$config, " and ", to$config, " model other species", call. = FALSE)
}
ld_from <- suppressWarnings(lnk_load_overrides(cfg_from))
ld_to <- suppressWarnings(lnk_load_overrides(cfg_to))
own <- c("parameters_habitat_thresholds", "parameters_habitat_method")
k <- setdiff(union(names(ld_from), names(ld_to)), own)
dk <- k[!vapply(k, function(x) identical(ld_from[[x]], ld_to[[x]]), logical(1))]
pk <- setdiff(union(names(cfg_from$pipeline), names(cfg_to$pipeline)),
              c("schema", "discharge_source", "discharge_fill", "gradient"))
dp <- pk[!vapply(pk, function(x) identical(cfg_from$pipeline[[x]],
                                           cfg_to$pipeline[[x]]), logical(1))]
if (length(dk) + length(dp) > 0L) {
  stop(from$config, " and ", to$config, " read other inputs to their barrier ",
       "rows: ", paste(c(dk, paste0("pipeline: ", dp)), collapse = ", "),
       call. = FALSE)
}
message(sprintf("tokens: %s and %s share cut %s, acc %s", from$config,
                to$config, tok_from[["cut"]], tok_from[["acc"]]))

# The local fwapg the run drivers write (wsg_run_one.R), named explicitly: a
# user's ~/.Renviron can set PG* to another host, and wins over an export.
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
on.exit(DBI::dbDisconnect(conn), add = TRUE)

# Each source group's newest finished build must carry the tokens the source
# bundle resolves to now: rows from an older network are not this network's.
src <- DBI::dbGetQuery(conn, sprintf(
  "SELECT DISTINCT ON (watershed_group_code) watershed_group_code::text AS w,
          run_id::text AS run_id, token_cut, token_acc, config_name,
          config_hash
     FROM %s.log
    WHERE date_end IS NOT NULL AND watershed_group_code = ANY($1)
    ORDER BY watershed_group_code, date_start DESC", from$schema),
  params = list(paste0("{", paste(groups, collapse = ","), "}")))
miss <- setdiff(groups, src$w)
if (length(miss) > 0L) {
  stop(from$schema, " holds no finished build of ",
       paste(miss, collapse = ", "), call. = FALSE)
}
bad <- src$w[is.na(src$token_cut) | is.na(src$token_acc) |
               src$token_cut != tok_from[["cut"]] | src$token_acc != tok_from[["acc"]] |
               src$config_name != from$config |
               is.na(src$config_hash) |
               src$config_hash != .lnk_config_hash(cfg_from)]
if (length(bad) > 0L) {
  stop("in ", from$schema, " the newest build of ", paste(bad, collapse = ", "),
       " is not ", from$config, " as it is now (", tok_from[["cut"]], " ",
       tok_from[["acc"]], ", its config_hash)",
       call. = FALSE)
}

manifest <- file.path(root, "manifest.json")
have <- if (file.exists(manifest)) {
  m <- jsonlite::read_json(manifest)
  gp <- Filter(function(x) identical(x$config, from$config), m$group_parts)
  unique(vapply(gp, function(x) x$wsg, character(1)))
} else {
  character(0)
}
if (!all(groups %in% have)) {
  message("exporting ", length(groups), " group(s) of ", from$schema, " to ",
          root)
  lnk_scenario_export(conn, stats::setNames(from$schema, from$config), root,
                      wsgs = groups)
}

# Every target's dependency list first, checked whole, so a refusal comes
# before any load: the rows loaded must be the builds checked above, and a
# reused root can hold an older export of the source, or another schema's
# under the same config.
plan <- list()
claimed <- character(0)
for (tg in targets) {
  f <- lnk_downstream_files(manifest, wsg = tg, config = from$config)
  keep <- f$class == "exported" & f$wsg %in% setdiff(groups, claimed)
  if (!any(keep)) next
  ff <- f[keep, , drop = FALSE]
  at <- attributes(f)
  for (nm in setdiff(names(at), c("names", "row.names", "class"))) {
    attr(ff, nm) <- at[[nm]]
  }
  plan[[tg]] <- ff
  claimed <- c(claimed, ff$wsg)
}
all_rows <- do.call(rbind, lapply(plan, function(x) as.data.frame(x)[, c("wsg", "run_id")]))
stale <- if (is.null(all_rows)) character(0) else
  unique(all_rows$wsg[all_rows$run_id != src$run_id[match(all_rows$wsg, src$w)]])
if (length(stale) > 0L) {
  stop(root, " holds other builds of ", paste(stale, collapse = ", "),
       " than ", from$schema, "'s newest: use a new --root", call. = FALSE)
}
done <- character(0)
for (tg in names(plan)) {
  r <- lnk_downstream_load(conn, plan[[tg]], cfg_to)
  done <- c(done, r$wsg)
  message(sprintf("%s: loaded %s", tg, paste(r$wsg, collapse = ", ")))
}
unread <- setdiff(groups, done)
message(sprintf("seeded %d of %d group(s) into %s%s", length(done),
                length(groups), to$schema,
                if (length(unread) > 0L) paste0("; no target reads ",
                                                paste(unread, collapse = ", "))
                else ""))
