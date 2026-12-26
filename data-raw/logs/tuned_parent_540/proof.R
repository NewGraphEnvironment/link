#!/usr/bin/env Rscript
# proof.R — #540: does a default_tuned_parent build differ from default_tuned
# only where the parent gradient reaches? Adapted from
# data-raw/logs/grad_parent_463/proof.R. Reads persisted tables, and the
# minimal build's working streams run.sh kept in zz540_minimal.
#
#   R_LIBS=<lib with the pinned fresh> Rscript proof.R --wsgs=MORR,BULK,PINE,SETN [--out=<dir>]
#
# The control is the full build the parents were joined on, fresh_default_tuned:
# it was built at the parent build's commit, so no second control is needed.
# Segments are keyed by (blue_line_key, downstream and upstream measure to the
# mm), never by id_segment (each build numbers its own).
#
# Stops (exit 1), naming why, on:
#   builds    an open or dirty build; control, parent and minimal not at one
#             link_sha and fresh_sha; tokens other than the bundles' own; a
#             parent row whose notes do not name the group's newest full and
#             minimal runs; R/, inst/ or DESCRIPTION changed since the builds
#   checks    a parent-build recompute whose downstream check was overridden,
#             or a control one: the four must pass on the rows they hold
#   segments  control and parent not holding the same segments
#   gradient  a parent gradient that is not its streams_parent gradient_minimal
#   access    any streams_access value differing between control and parent
#   habitat   a habitat flag differing on a segment whose gradient did not
#             change and that no connectivity reach explains (below)
#
# A habitat difference is classed:
#   own_gradient  the segment's gradient changed
#   connectivity  not accessible, the segment lies in a cluster, with links of
#                 at most 10 km straight-line, of segments that changed gradient
#                 or differ in that species' habitat, and the cluster holds a
#                 changed segment
#   unexplained   anything else, and every `accessible` difference
#
# near_river.csv: what the near-river distances cost when they stay the
# segment's own (#462 measured one pair, on 1050/1150 lines). For each of
# default_tuned's pairs, over accessible segments on the lines its rules read
# that fail the species' discharge minimum and pass its gradient maximum: km the
# parent's distance would let in (own beyond the pair's distance, the parent
# within it) and km it would drop. An upper bound: connectivity can still drop
# what the pair lets in. It also gives the km already rearing or spawning.

suppressPackageStartupMessages({
  library(DBI)
})

argv <- commandArgs(trailingOnly = TRUE)
opt <- function(name, default = "") {
  hit <- grep(sprintf("^--%s=", name), argv, value = TRUE)
  if (length(hit)) sub(sprintf("^--%s=", name), "", hit[length(hit)]) else default
}
file_arg <- grep("^--file=", commandArgs(FALSE), value = TRUE)
here <- normalizePath(dirname(sub("^--file=", "", file_arg[1])))
repo <- normalizePath(file.path(here, "..", "..", ".."))
out <- opt("out", here)
wsgs <- strsplit(toupper(opt("wsgs")), ",", fixed = TRUE)[[1]]
stopifnot(length(wsgs) > 0, all(grepl("^[A-Z]{4}$", wsgs)))
dir.create(out, recursive = TRUE, showWarnings = FALSE)

S_CONTROL <- "fresh_default_tuned"
S_PARENT <- "fresh_default_tuned_parent"
S_FULL <- S_CONTROL
S_MINIMAL <- "fresh_default_minimal_mad"
S_KEPT <- "zz540_minimal"
suppressPackageStartupMessages(pkgload::load_all(repo, helpers = FALSE, quiet = TRUE))
cfg <- lnk_config("default_tuned_parent")
SPECIES <- tolower(cfg$species)  # every species the bundle models, KO and RB included
FLAGS <- c("accessible", "spawning", "rearing", "lake_rearing", "wetland_rearing")
REACH_M <- 10000

conn <- dbConnect(RPostgres::Postgres(), dbname = "fwapg", host = "localhost",
                  port = 5432L, user = "postgres", password = "postgres")
on.exit(try(dbDisconnect(conn), silent = TRUE), add = TRUE)
dbExecute(conn, "SET client_min_messages = warning")
q <- function(...) dbGetQuery(conn, sprintf(...))
lit <- function(x) paste0("'", gsub("'", "''", x), "'")
in_wsgs <- paste(vapply(wsgs, lit, ""), collapse = ", ")
fail <- character()
stop_on <- function(cond, msg) if (isTRUE(cond)) fail <<- c(fail, msg)
write <- function(d, f) {
  utils::write.csv(d, file.path(out, f), row.names = FALSE, na = "")
  message("[proof] wrote ", f, " (", nrow(d), " rows)")
}
# system2() only warns on a non-zero exit, so a failed git call would read as
# empty output; refuse it instead.
git <- function(...) {
  out <- suppressWarnings(system2("git", c("-C", repo, ...), stdout = TRUE))
  st <- attr(out, "status")
  if (!is.null(st) && st != 0L) stop("git ", paste(c(...), collapse = " "), " failed (", st, ")", call. = FALSE)
  out
}

# --- builds ------------------------------------------------------------------
newest <- function(s) {
  q("SELECT DISTINCT ON (watershed_group_code) watershed_group_code AS wsg, %s AS schema,
            run_id, run_uid, date_start, date_end, config_name, link_sha, link_dirty,
            fresh_sha, fresh_dirty, token_cut, token_acc, token_grad, token_flow, notes
       FROM %s.log WHERE watershed_group_code IN (%s)
      ORDER BY watershed_group_code, date_start DESC", lit(s), s, in_wsgs)
}
b <- rbind(newest(S_CONTROL), newest(S_PARENT), newest(S_MINIMAL))
pair <- rbind(newest(S_FULL)[, c("wsg", "schema", "run_id")], newest(S_MINIMAL)[, c("wsg", "schema", "run_id")])
write(b, "builds.csv")
for (s in c(S_CONTROL, S_PARENT, S_MINIMAL)) {
  miss <- setdiff(wsgs, b$wsg[b$schema == s])
  stop_on(length(miss) > 0, sprintf("builds: %s has no build of %s", s, paste(miss, collapse = ", ")))
}
stop_on(anyNA(b$date_end), "builds: an open build")
stop_on(!all(b$link_dirty %in% FALSE) || !all(b$fresh_dirty %in% FALSE), "builds: a dirty build")
stop_on(length(unique(b$link_sha)) != 1L || anyNA(b$link_sha), "builds: not one link_sha")
stop_on(length(unique(b$fresh_sha)) != 1L || anyNA(b$fresh_sha), "builds: not one fresh_sha")
# Each schema's tokens are its bundle's own, resolved from the code here.
for (x in list(c(S_CONTROL, "default_tuned"), c(S_PARENT, "default_tuned_parent"),
               c(S_MINIMAL, "default_minimal_mad"))) {
  d <- b[b$schema == x[1], ]
  tok <- lnk_vocabulary_resolve(lnk_config(x[2]))
  # %in% so a NULL token fails rather than reading as NA (isTRUE(!NA) is FALSE).
  ok <- nrow(d) > 0 && all(d$config_name %in% x[2] & d$token_cut %in% tok[["cut"]] &
                             d$token_acc %in% tok[["acc"]] & d$token_grad %in% tok[["grad"]] &
                             d$token_flow %in% tok[["flow"]])
  stop_on(!ok, sprintf("builds: %s's tokens are not %s's (%s)", x[1], x[2], paste(unlist(tok), collapse = " ")))
}
for (w in wsgs) {
  note <- b$notes[b$schema == S_PARENT & b$wsg == w]
  rf <- pair$run_id[pair$schema == S_FULL & pair$wsg == w]
  r_min <- pair$run_id[pair$schema == S_MINIMAL & pair$wsg == w]
  ok <- length(note) == 1L && isTRUE(grepl(sprintf("run_id_full %s, run_id_minimal %s in %s", rf, r_min, S_MINIMAL),
                                    note, fixed = TRUE))
  stop_on(!ok, sprintf("builds: %s's parent notes do not name %s and %s", w, rf, r_min))
}
sha <- unique(b$link_sha)[1]
if (!is.na(sha)) {
  moved <- git("diff", "--name-only", sha, "HEAD", "--", "R", "inst", "DESCRIPTION")
  stop_on(length(moved) > 0, paste("builds: changed since the builds:", paste(moved, collapse = ", ")))
}

# --- the recomputes' downstream checks ----------------------------------------
rc <- do.call(rbind, lapply(c(S_CONTROL, S_PARENT), function(s) {
  q("SELECT DISTINCT ON (watershed_group_code) watershed_group_code AS wsg, %s AS schema,
            run_uid, date_end, link_sha, link_dirty, notes
       FROM %s.log_recompute WHERE watershed_group_code IN (%s)
      ORDER BY watershed_group_code, date_start DESC", lit(s), s, in_wsgs)
}))
rc$overridden <- grepl("guard(override)", rc$notes, fixed = TRUE)
write(rc, "recomputes.csv")
stop_on(nrow(rc) != 2L * length(wsgs) || anyNA(rc$date_end), "checks: a group has no finished recompute")
stop_on(any(rc$overridden), paste("checks: overridden, not passed:",
                                  paste(rc$schema[rc$overridden], rc$wsg[rc$overridden], collapse = ", ")))

# --- segments ----------------------------------------------------------------
key <- "blue_line_key, round(downstream_route_measure::numeric, 3) AS dm,
        round(upstream_route_measure::numeric, 3) AS um"
invisible(dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.k_c, pg_temp.k_p, pg_temp.k_f"))
for (x in list(c("k_c", S_CONTROL), c("k_p", S_PARENT), c("k_f", S_FULL))) {
  dbExecute(conn, sprintf(
    "CREATE TEMP TABLE %s AS SELECT watershed_group_code AS wsg, id_segment, %s, gradient,
            length_metre, edge_type, waterbody_key, channel_width, geom
       FROM %s.streams WHERE watershed_group_code IN (%s)", x[1], key, x[2], in_wsgs))
  dbExecute(conn, sprintf("CREATE INDEX ON pg_temp.%s (wsg, blue_line_key, dm)", x[1]))
  dbExecute(conn, sprintf("ANALYZE pg_temp.%s", x[1]))
}
seg <- q(
  "SELECT w.wsg,
          (SELECT count(*) FROM pg_temp.k_c c WHERE c.wsg = w.wsg) AS n_control,
          (SELECT count(*) FROM pg_temp.k_p p WHERE p.wsg = w.wsg) AS n_parent,
          (SELECT count(*) FROM pg_temp.k_f f WHERE f.wsg = w.wsg) AS n_full,
          (SELECT count(*) FROM pg_temp.k_c c JOIN pg_temp.k_p p USING (wsg, blue_line_key, dm, um)
            WHERE c.wsg = w.wsg) AS n_control_parent,
          (SELECT count(*) FROM pg_temp.k_c c JOIN pg_temp.k_f f USING (wsg, blue_line_key, dm, um)
            WHERE c.wsg = w.wsg) AS n_control_full,
          (SELECT round(sum(length_metre)::numeric / 1000, 3) FROM pg_temp.k_p p WHERE p.wsg = w.wsg) AS km
     FROM unnest(ARRAY[%s]) AS w(wsg) ORDER BY 1", in_wsgs)
seg[-1] <- lapply(seg[-1], as.numeric)
write(seg, "segments.csv")
stop_on(any(seg$n_control == 0), "segments: a group has no segments, so nothing would be compared")
stop_on(any(seg$n_control != seg$n_parent | seg$n_control != seg$n_full |
              seg$n_control_parent != seg$n_control | seg$n_control_full != seg$n_control),
        "segments: control and parent do not hold the same segments")

# One row per segment: both builds' ids, gradients and the parent's.
dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.s")
dbExecute(conn, sprintf(
  "CREATE TEMP TABLE s AS
   SELECT c.wsg, c.id_segment AS id_c, p.id_segment AS id_p, f.id_segment AS id_f,
          c.blue_line_key, c.dm, c.length_metre, c.edge_type, c.waterbody_key, c.channel_width, c.geom,
          c.gradient AS g_control, p.gradient AS g_parent, f.gradient AS g_full,
          pr.gradient_minimal AS g_minimal, pr.id_segment_minimal AS id_m
     FROM pg_temp.k_c c
     JOIN pg_temp.k_p p USING (wsg, blue_line_key, dm, um)
     JOIN pg_temp.k_f f USING (wsg, blue_line_key, dm, um)
     LEFT JOIN %s.streams_parent pr
       ON pr.id_segment = f.id_segment AND pr.watershed_group_code = f.wsg", S_FULL))
dbExecute(conn, "CREATE INDEX ON pg_temp.s (wsg, id_c)")
dbExecute(conn, "CREATE INDEX ON pg_temp.s (wsg, id_p)")
dbExecute(conn, "ANALYZE pg_temp.s")

# --- gradient ----------------------------------------------------------------
grad <- q(
  "SELECT wsg, count(*) AS n,
          count(*) FILTER (WHERE g_minimal IS NULL) AS n_no_parent,
          count(*) FILTER (WHERE g_parent IS DISTINCT FROM g_minimal) AS n_parent_not_minimal,
          count(*) FILTER (WHERE g_control IS DISTINCT FROM g_full) AS n_control_not_full,
          count(*) FILTER (WHERE g_parent IS DISTINCT FROM g_control) AS n_changed,
          round(sum(length_metre) FILTER (WHERE g_parent IS DISTINCT FROM g_control)::numeric / 1000, 3)
            AS km_changed,
          round(sum(length_metre)::numeric / 1000, 3) AS km
     FROM pg_temp.s GROUP BY 1 ORDER BY 1")
grad[-1] <- lapply(grad[-1], as.numeric)
write(grad, "gradient.csv")
stop_on(any(grad$n_no_parent > 0 | grad$n_parent_not_minimal > 0),
        "gradient: a parent gradient is not its streams_parent gradient_minimal")

# --- access ------------------------------------------------------------------
acc_cols <- q("SELECT column_name FROM information_schema.columns
                WHERE table_schema = %s AND table_name = 'streams_access'
                  AND column_name NOT IN ('id_segment', 'watershed_group_code')
                ORDER BY ordinal_position", lit(S_CONTROL))$column_name
diffs <- paste(sprintf("count(*) FILTER (WHERE a.%1$s IS DISTINCT FROM b.%1$s) AS %1$s", acc_cols),
               collapse = ",\n")
acc <- q(
  "SELECT s.wsg, count(*) AS n, count(a.id_segment) AS n_control_rows,
          count(b.id_segment) AS n_parent_rows, %s
     FROM pg_temp.s s
     LEFT JOIN %s.streams_access a ON a.id_segment = s.id_c AND a.watershed_group_code = s.wsg
     LEFT JOIN %s.streams_access b ON b.id_segment = s.id_p AND b.watershed_group_code = s.wsg
    GROUP BY 1 ORDER BY 1", diffs, S_CONTROL, S_PARENT)
acc[-1] <- lapply(acc[-1], as.numeric)
write(acc, "access.csv")
stop_on(any(acc$n_control_rows != acc$n | acc$n_parent_rows != acc$n), "access: a segment has no access row")
stop_on(any(as.matrix(acc[acc_cols]) != 0), "access: control and parent differ")

# --- habitat -----------------------------------------------------------------
hab <- list()
cls <- list()
for (sp in SPECIES) {
  tc <- sprintf("%s.streams_habitat_%s", S_CONTROL, sp)
  tp <- sprintf("%s.streams_habitat_%s", S_PARENT, sp)
  dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.h")
  sel <- paste(sprintf("coalesce(hc.%1$s, false) AS c_%1$s, coalesce(hp.%1$s, false) AS p_%1$s", FLAGS),
               collapse = ", ")
  dbExecute(conn, sprintf(
    "CREATE TEMP TABLE h AS
     SELECT s.wsg, s.id_c, s.length_metre, s.geom,
            s.g_parent IS DISTINCT FROM s.g_control AS changed, %s
       FROM pg_temp.s s
       LEFT JOIN %s hc ON hc.id_segment = s.id_c AND hc.watershed_group_code = s.wsg
       LEFT JOIN %s hp ON hp.id_segment = s.id_p AND hp.watershed_group_code = s.wsg",
    sel, tc, tp))
  any_diff <- paste(sprintf("c_%1$s <> p_%1$s", FLAGS), collapse = " OR ")
  hab[[sp]] <- do.call(rbind, lapply(FLAGS, function(fl) {
    d <- q(
      "SELECT wsg, %1$s AS species, %2$s AS flag,
              round(sum(length_metre) FILTER (WHERE c_%3$s)::numeric / 1000, 3) AS km_control,
              round(sum(length_metre) FILTER (WHERE p_%3$s)::numeric / 1000, 3) AS km_parent,
              count(*) FILTER (WHERE c_%3$s <> p_%3$s) AS n_diff,
              round(coalesce(sum(length_metre) FILTER (WHERE p_%3$s AND NOT c_%3$s), 0)::numeric / 1000, 3)
                AS km_gained,
              round(coalesce(sum(length_metre) FILTER (WHERE c_%3$s AND NOT p_%3$s), 0)::numeric / 1000, 3)
                AS km_lost
         FROM pg_temp.h GROUP BY wsg ORDER BY wsg", lit(sp), lit(fl), fl)
    d
  }))
  # Clusters (10 km straight-line links) over the segments that changed gradient
  # or differ in this species' habitat; a difference is explained by
  # connectivity when its cluster holds a changed segment.
  dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.hc")
  dbExecute(conn, sprintf(
    "CREATE TEMP TABLE hc AS
     SELECT wsg, id_c, changed, %s,
            ST_ClusterDBSCAN(geom, eps := %d, minpoints := 1) OVER (PARTITION BY wsg) AS cid
       FROM pg_temp.h WHERE changed OR %s",
    paste(sprintf("c_%1$s, p_%1$s", FLAGS), collapse = ", "), REACH_M, any_diff))
  cls[[sp]] <- do.call(rbind, lapply(FLAGS, function(fl) {
    q(
      "WITH x AS (SELECT wsg, cid, bool_or(changed) AS has_changed FROM pg_temp.hc GROUP BY 1, 2)
       SELECT hc.wsg, %1$s AS species, %2$s AS flag,
              CASE WHEN %2$s = 'accessible' THEN 'unexplained'
                   WHEN hc.changed THEN 'own_gradient'
                   WHEN %4$s THEN 'connectivity' ELSE 'unexplained' END AS class,
              count(*) AS n
         FROM pg_temp.hc hc JOIN x USING (wsg, cid)
        WHERE hc.c_%3$s <> hc.p_%3$s
        GROUP BY 1, 2, 3, 4 ORDER BY 1, 4", lit(sp), lit(fl), fl, "x.has_changed")
  }))
}
hab <- do.call(rbind, hab)
hab[c("km_control", "km_parent", "n_diff", "km_gained", "km_lost")] <-
  lapply(hab[c("km_control", "km_parent", "n_diff", "km_gained", "km_lost")], as.numeric)
cls <- do.call(rbind, cls)
cls$n <- as.numeric(cls$n)
write(hab, "habitat.csv")
write(cls, "habitat_classes.csv")
un <- cls[cls$class == "unexplained", ]
stop_on(nrow(un) > 0, sprintf("habitat: %d differences unexplained (%s)", as.integer(sum(un$n)),
                              paste(unique(paste(un$wsg, un$species, un$flag)), collapse = "; ")))

# --- the near-river distances' transfer cost ----------------------------------
thr <- utils::read.csv(cfg$files$parameters_habitat_thresholds$path, stringsAsFactors = FALSE)
rules <- yaml::yaml.load(readLines(cfg$rules, encoding = "UTF-8"))
pairs <- do.call(rbind, lapply(c("spawn", "rear"), function(st) {
  d <- thr[!is.na(thr[[paste0(st, "_river_distance_max")]]), ]
  if (!nrow(d)) return(NULL)
  data.frame(species = d$species_code, stage = st, measure = d[[paste0(st, "_river_measure")]],
             q_min = d[[paste0(st, "_river_discharge_min")]], d_max = d[[paste0(st, "_river_distance_max")]],
             mad_min = d[[paste0(st, "_mad_min")]], g_max = d[[paste0(st, "_gradient_max")]])
}))
stop_on(nrow(pairs) == 0L || any(pairs$measure != "discharge"), "near_river: a pair is not measured by discharge")
near <- do.call(rbind, lapply(seq_len(nrow(pairs)), function(i) {
  p <- pairs[i, ]
  # The lines the pair is read on: the stage's rules that carry an edge list and
  # are not stamped near_river: false, each with its own in_waterbody term.
  rs <- Filter(function(r) !is.null(r$edge_types_explicit) && !isFALSE(r$near_river) && !isFALSE(r$thresholds),
               rules[[p$species]][[p$stage]])
  plain <- Filter(function(r) is.null(r$waterbody_type), rs)
  open_edges <- unlist(lapply(Filter(function(r) is.null(r$in_waterbody), plain), `[[`, "edge_types_explicit"))
  # A polygon rule adds no line where a plain rule already reads its edge types
  # everywhere; one that would add lines has no term here, so refuse it.
  extra <- setdiff(unlist(lapply(setdiff(rs, plain), `[[`, "edge_types_explicit")), open_edges)
  if (!length(plain) || length(extra)) stop("near_river: ", p$species, " ", p$stage, "'s rules are not read here", call. = FALSE)
  lines <- paste(vapply(plain, function(r) {
    wb <- if (is.null(r$in_waterbody)) "" else if (isTRUE(r$in_waterbody)) " AND s.waterbody_key IS NOT NULL" else " AND s.waterbody_key IS NULL"
    sprintf("(s.edge_type IN (%s)%s)", paste(r$edge_types_explicit, collapse = ", "), wb)
  }, ""), collapse = " OR ")
  do.call(rbind, lapply(wsgs, function(w) {
    kept <- sprintf("%s.%s", S_KEPT, tolower(w))
    walk <- sprintf("%s.near_%s_%s_%s", S_KEPT, tolower(w), tolower(p$species), p$stage)
    dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", walk))
    fresh::frs_near_river(conn, kept, walk, threshold = p$q_min, distance_max = p$d_max,
                          measure = "discharge", wsg_code = w, verbose = FALSE)
    flag <- if (p$stage == "spawn") "spawning" else "rearing"
    d <- q(
      "WITH own AS (
         SELECT id_segment, dist_m FROM %1$s.streams_near_river
          WHERE watershed_group_code = %2$s AND measure = 'discharge'
            AND threshold = %3$s AND distance_max = %4$s),
       x AS (
         SELECT s.length_metre AS len, coalesce(own.dist_m <= %4$s, false) AS own_near,
                coalesce(par.dist_m <= %4$s, false) AS par_near, coalesce(h.%5$s, false) AS hab
           FROM pg_temp.s s
           JOIN %1$s.streams_access a ON a.id_segment = s.id_p AND a.watershed_group_code = s.wsg
           JOIN %6$s m ON m.id_segment = s.id_m
           LEFT JOIN %1$s.streams_habitat_%7$s h ON h.id_segment = s.id_p AND h.watershed_group_code = s.wsg
           LEFT JOIN own ON own.id_segment = s.id_p
           LEFT JOIN %8$s par ON par.id_segment = s.id_m
          WHERE s.wsg = %2$s AND a.access_%7$s >= 1 AND (%9$s)
            AND (m.mad_m3s IS NULL OR m.mad_m3s < %10$s) AND s.g_parent <= %11$s)
       SELECT count(*) AS n, coalesce(sum(len), 0) / 1000 AS km_read,
              coalesce(sum(len) FILTER (WHERE own_near), 0) / 1000 AS km_own_near,
              coalesce(sum(len) FILTER (WHERE par_near), 0) / 1000 AS km_parent_near,
              coalesce(sum(len) FILTER (WHERE par_near AND NOT own_near), 0) / 1000 AS km_let_in,
              coalesce(sum(len) FILTER (WHERE par_near AND NOT own_near AND hab), 0) / 1000 AS km_let_in_already,
              coalesce(sum(len) FILTER (WHERE own_near AND NOT par_near), 0) / 1000 AS km_dropped
         FROM x",
      S_PARENT, lit(w), format(p$q_min), format(p$d_max), flag, kept, tolower(p$species), walk,
      lines, format(p$mad_min), format(p$g_max))
    cbind(data.frame(wsg = w, species = p$species, stage = p$stage, q_min = p$q_min, d_max = p$d_max), round(as.data.frame(lapply(d, as.numeric)), 3))
  }))
}))
write(near, "near_river.csv")
# No own-near row at all would mean the persisted pairs were not matched.
for (i in seq_len(nrow(pairs))) {
  r <- near[near$species == pairs$species[i] & near$stage == pairs$stage[i], ]
  stop_on(sum(r$n) > 0 && sum(r$km_own_near) == 0 && sum(r$km_parent_near) > 0,
          sprintf("near_river: no persisted %s %s pair rows matched", pairs$species[i], pairs$stage[i]))
}

stamp <- data.frame(
  proof_link_sha = git("rev-parse", "HEAD"), builds_link_sha = sha,
  fresh_sha = unique(b$fresh_sha)[1], run_at_utc = format(Sys.time(), tz = "UTC", usetz = TRUE),
  verdict = if (length(fail)) "fail" else "pass", why = paste(fail, collapse = " | "))
write(stamp, "verdict.csv")
if (length(fail)) {
  message("[proof] FAILED:\n  ", paste(fail, collapse = "\n  "))
  quit(status = 1, save = "no")
}
message("[proof] every check passed")
