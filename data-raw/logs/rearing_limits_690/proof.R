#!/usr/bin/env Rscript
# proof.R — #690: opening the three rearing discharge maxima changed rearing for
# chinook, coho and steelhead, on and beside the rivers above the old limits,
# and nothing else. Old build (zz690_before, run.sh's `before`) against new.
#
#   R_LIBS=<lib with the pinned fresh> Rscript proof.R --bundle=<default_tuned|default_tuned_parent> \
#     --out=<dir> [--alter=<far_gain|loss|pine>]
#
# Reads persisted tables and, for the discharge each segment was judged on, the
# working streams run.sh kept in zz690_kept. Rows are matched by group, stream
# and measures (to the mm), never by a segment or run id: each build numbers
# its own. PINE models none of the three species, so it is the control.
#
# Stops (exit 1), naming why, on:
#   builds     an open or dirty build; not one new link_sha; another fresh than
#              the old build's; an input that is not the one the old build read
#   limits     the logged thresholds differing in any cell but the three maxima
#   segments   a segment, its gradient or any other streams column differing
#   parents    a streams_parent row differing in gradient_minimal,
#              length_minimal, overlap_m or straddle_m (default_tuned only: its
#              schema holds the table)
#   access     any streams_access value differing
#   barriers   a barriers or barrier_overrides row differing
#   habitat    a flag differing for another species, in PINE, or other than rearing
#   lost       rearing lost anywhere (losses.csv names the segments, and the gain
#              nearest each)
#   gained     a gain that is neither on a segment above its old limit nor in a
#              cluster of gained segments, with straight-line links of at most
#              10 km, that holds one
#   mapping    a mapping code differing where that species' rearing did not, or
#              in its barrier token
#
# --alter changes one thing in this script's own copy of the new flags, so each
# check above can be shown to fail: far_gain moves a gain to the segment
# farthest from every river that gained, loss drops one rearing segment, pine
# flips one flag in PINE.
#
# Writes habitat.csv (km before and after per group, species and flag),
# gains.csv (km gained per river, with its discharge), not_drawn.csv (km above
# the old limit still not rearing, and why), builds.csv, ids.csv (the builds and
# recomputes read), checks.csv, verdict.csv.

suppressPackageStartupMessages(library(DBI))
argv <- commandArgs(trailingOnly = TRUE)
opt <- function(name, default = "") {
  hit <- grep(sprintf("^--%s=", name), argv, value = TRUE)
  if (length(hit)) sub(sprintf("^--%s=", name), "", hit[length(hit)]) else default
}
bundle <- opt("bundle")
out <- opt("out")
alter <- opt("alter", "none")
stopifnot(bundle %in% c("default_tuned", "default_tuned_parent"), nzchar(out),
          alter %in% c("none", "far_gain", "loss", "pine"))
dir.create(out, recursive = TRUE, showWarnings = FALSE)
unlink(file.path(out, "verdict.csv"))
NEW <- paste0("fresh_", bundle)
OLD <- paste0("zz690_before.", if (bundle == "default_tuned") "tuned" else "parent", "_")
WSGS <- c("BULK", "MORR", "PINE", "SETN")
OPENED <- c("ch", "co", "st")
FLAGS <- c("accessible", "spawning", "rearing", "lake_rearing", "wetland_rearing")
REACH_M <- 10000

conn <- dbConnect(RPostgres::Postgres(), dbname = "fwapg", host = "localhost", port = 5432L,
                  user = "postgres", password = "postgres", bigint = "numeric")
invisible(dbExecute(conn, "SET client_min_messages = warning"))
invisible(dbExecute(conn, "SET work_mem = '256MB'"))
q <- function(...) dbGetQuery(conn, sprintf(...))
run <- function(...) invisible(dbExecute(conn, sprintf(...)))
groups <- paste(sprintf("'%s'", WSGS), collapse = ", ")
checks <- list()
check <- function(what, ok, found) {
  ok <- isTRUE(ok)
  checks[[length(checks) + 1L]] <<- data.frame(check = what, result = if (ok) "pass" else "FAIL",
                                              found = paste(found, collapse = "; "))
  message(format(Sys.time(), "%H:%M:%S", tz = "UTC"), " [proof] ", if (ok) "pass" else "FAIL", "  ", what, ": ", paste(found, collapse = "; "))
}
write <- function(d, f) utils::write.csv(d, file.path(out, f), row.names = FALSE, na = "")
cols_of <- function(tb, less) {
  x <- q("SELECT column_name FROM information_schema.columns
           WHERE table_schema = '%s' AND table_name = '%s' ORDER BY ordinal_position", NEW, tb)$column_name
  stopifnot(length(x) > 0L)
  setdiff(x, less)
}
# Rows of two queries that are not in the other, both ways.
both_ways <- function(a, b) {
  # Each side is read once.
  q("WITH a AS MATERIALIZED (%s), b AS MATERIALIZED (%s)
     SELECT (SELECT count(*) FROM a) AS n,
            (SELECT count(*) FROM (TABLE a EXCEPT ALL TABLE b) x) AS old_only,
            (SELECT count(*) FROM (TABLE b EXCEPT ALL TABLE a) x) AS new_only", a, b)
}
same <- function(d) d$n > 0 && d$old_only == 0 && d$new_only == 0
said <- function(d) sprintf("%.0f rows, %.0f only in the old, %.0f only in the new", d$n, d$old_only, d$new_only)

# --- builds and their inputs ---------------------------------------------------
newest <- function(tb, which) {
  q("SELECT DISTINCT ON (watershed_group_code) '%s' AS build, watershed_group_code AS wsg, run_id, run_uid,
            date_start, date_end, config_name, config_hash, link_sha, link_dirty, fresh_sha, fresh_dirty,
            token_cut, token_acc, token_grad, token_flow
       FROM %s WHERE watershed_group_code IN (%s) ORDER BY watershed_group_code, date_start DESC", which, tb, groups)
}
b_old <- newest(paste0(OLD, "log"), "old")
b_new <- newest(paste0(NEW, ".log"), "new")
b <- rbind(b_old, b_new)
write(b, "builds.csv")
# The rows this proof reads, named by the build and the recompute that wrote
# them last: check_export.R refuses an export of any other. A run_uid would not
# do, since a group can be built or recomputed again under the same one.
write(q("SELECT l.wsg, l.run_id, r.recompute_id FROM
           (SELECT DISTINCT ON (watershed_group_code) watershed_group_code::text AS wsg, run_id
              FROM %1$s.log WHERE watershed_group_code IN (%2$s) ORDER BY watershed_group_code, date_start DESC) l
           LEFT JOIN (SELECT DISTINCT ON (watershed_group_code) watershed_group_code::text AS wsg, recompute_id
              FROM %1$s.log_recompute WHERE watershed_group_code IN (%2$s) ORDER BY watershed_group_code, date_start DESC) r
           USING (wsg) ORDER BY 1", NEW, groups), "ids.csv")
check("builds: the four groups are finished and clean in both",
      identical(b_old$wsg, WSGS) && identical(b_new$wsg, WSGS) && !anyNA(b$date_end) &&
        all(b$link_dirty %in% FALSE) && all(b$fresh_dirty %in% FALSE) && all(b$config_name == bundle),
      paste(unique(b$run_uid), collapse = ", "))
check("builds: one new run at one commit, on the old build's fresh and tokens",
      !any(b_new$run_id %in% b_old$run_id) && length(unique(b_new$run_uid)) == 1L &&
        length(unique(b_new$link_sha)) == 1L && length(unique(b$fresh_sha)) == 1L && !anyNA(b$fresh_sha) &&
        length(unique(do.call(paste, b[grep("^token_", names(b))]))) == 1L,
      paste("link", substr(unique(b_new$link_sha), 1, 8), "fresh", substr(unique(b$fresh_sha), 1, 8)))
ident <- "watershed_group_code::text, table_name, artifact_url, artifact_version_id, artifact_etag,
          artifact_loaded_at::text, artifact_content_md5, table_comment"
ids <- function(x) paste(sprintf("'%s'", x), collapse = ", ")
d <- both_ways(sprintf("SELECT %s FROM %slog_input WHERE run_id IN (%s)", ident, OLD, ids(b_old$run_id)),
               sprintf("SELECT %s FROM %s.log_input WHERE run_id IN (%s)", ident, NEW, ids(b_new$run_id)))
check("builds: every input is the one the old build read", same(d), said(d))

# --- the logged thresholds -----------------------------------------------------
thr <- function(tb, hash) {
  x <- q("SELECT * FROM %s WHERE config_hash = '%s' ORDER BY species_code", tb, hash)
  x[setdiff(names(x), "config_hash")]
}
t_old <- thr(paste0(OLD, "log_parameters_habitat_thresholds"), unique(b_old$config_hash))
t_new <- thr(paste0(NEW, ".log_parameters_habitat_thresholds"), unique(b_new$config_hash))
stopifnot(identical(dim(t_old), dim(t_new)), identical(t_old$species_code, t_new$species_code))
moved <- do.call(rbind, lapply(names(t_old), function(cl) {
  i <- which(!mapply(identical, t_old[[cl]], t_new[[cl]]))
  if (length(i)) data.frame(sp = t_old$species_code[i], cell = cl, old = t_old[[cl]][i], new = t_new[[cl]][i])
}))
moved <- moved[order(moved$sp), ]
check("limits: only the three rearing maxima moved, to 9999",
      identical(tolower(moved$sp), OPENED) && all(moved$cell == "rear_mad_max") && all(as.numeric(moved$new) == 9999),
      sprintf("%s %s %s to %s", moved$sp, moved$cell, moved$old, moved$new))
limit <- stats::setNames(as.numeric(moved$old), tolower(moved$sp))
g_max <- stats::setNames(as.numeric(t_new$rear_gradient_max), tolower(t_new$species_code))

# --- segments ------------------------------------------------------------------
pos <- "%1$s.blue_line_key, round(%1$s.downstream_route_measure::numeric, 3) AS dm, round(%1$s.upstream_route_measure::numeric, 3) AS um"
sc <- cols_of("streams", c("id_segment", "geom"))
row <- function(tb) sprintf("SELECT %s, md5(ST_AsEWKB(geom)) AS geom FROM %s WHERE watershed_group_code IN (%s)",
                            paste(sprintf("%s::text", sc), collapse = ", "), tb, groups)
d <- both_ways(row(paste0(OLD, "streams")), row(paste0(NEW, ".streams")))
check("segments: every column of every segment is the old build's", same(d), said(d))
kept <- paste(sprintf("SELECT '%s'::text AS wsg, blue_line_key, round(downstream_route_measure::numeric, 3) AS dm,
                              round(upstream_route_measure::numeric, 3) AS um, mad_m3s FROM zz690_kept.%s",
                      WSGS, tolower(WSGS)), collapse = " UNION ALL ")
# Whole-table joins on unanalyzed or rounded keys: hashed, not looped. Moves no row.
run("SET enable_nestloop = off")
run("CREATE TEMP TABLE kept AS %s", kept)
run("CREATE INDEX ON kept (wsg, blue_line_key, dm, um)")
run("ANALYZE kept")
run("CREATE TEMP TABLE s AS
     SELECT o.watershed_group_code::text AS wsg, o.id_segment AS id_o, n.id_segment AS id_n, %s,
            o.length_metre AS len, o.edge_type, o.gradient, o.gnis_name, o.geom, k.mad_m3s, k.wsg IS NOT NULL AS has_kept
       FROM %sstreams o
       LEFT JOIN %s.streams n ON n.watershed_group_code = o.watershed_group_code AND n.blue_line_key = o.blue_line_key
                AND n.downstream_route_measure = o.downstream_route_measure AND n.upstream_route_measure = o.upstream_route_measure
       LEFT JOIN kept k ON k.wsg = o.watershed_group_code AND k.blue_line_key = o.blue_line_key
                AND k.dm = round(o.downstream_route_measure::numeric, 3) AND k.um = round(o.upstream_route_measure::numeric, 3)",
    sprintf(pos, "o"), OLD, NEW)
for (k in c("id_o", "id_n")) run("CREATE INDEX ON s (wsg, %s)", k)
run("ANALYZE s")
m <- q("SELECT count(*) AS n, count(DISTINCT (wsg, id_o)) AS o, count(DISTINCT (wsg, id_n)) AS nw,
               count(*) FILTER (WHERE NOT has_kept) AS no_kept, count(mad_m3s) AS valued FROM s")
check("segments: each old segment has one new one, and its discharge was kept",
      m$n == d$n && m$o == m$n && m$nw == m$n && m$no_kept == 0 && m$valued > 0,
      sprintf("%.0f segments, %.0f with a discharge", m$n, m$valued))

# --- parents -------------------------------------------------------------------
if (bundle == "default_tuned") {
  par <- function(p, st) sprintf(
    "SELECT s.watershed_group_code::text, %s, p.gradient_minimal, p.length_minimal, p.overlap_m, p.straddle_m
       FROM %s p JOIN %s s USING (id_segment, watershed_group_code) WHERE s.watershed_group_code IN (%s)",
    sprintf(pos, "s"), p, st, groups)
  d <- both_ways(par(paste0(OLD, "streams_parent"), paste0(OLD, "streams")),
                 par(paste0(NEW, ".streams_parent"), paste0(NEW, ".streams")))
  check("parents: every segment's parent is the old build's", same(d) && d$n == m$n, said(d))
}

# --- access and barriers --------------------------------------------------------
ac <- paste(sprintf("a.%s", cols_of("streams_access", c("id_segment", "watershed_group_code"))), collapse = ", ")
d <- both_ways(sprintf("SELECT s.wsg, s.id_o, %s FROM s JOIN %sstreams_access a ON a.watershed_group_code = s.wsg AND a.id_segment = s.id_o", ac, OLD),
               sprintf("SELECT s.wsg, s.id_o, %s FROM s JOIN %s.streams_access a ON a.watershed_group_code = s.wsg AND a.id_segment = s.id_n", ac, NEW))
check("access: every column is the old build's", same(d) && d$n == m$n, said(d))
for (tb in c("barriers", "barrier_overrides")) {
  cl <- paste(ifelse((x <- cols_of(tb, character())) == "geom", "md5(ST_AsEWKB(geom)) AS geom", sprintf("%1$s::text AS %1$s", x)), collapse = ", ")
  d <- both_ways(sprintf("SELECT %s FROM %s%s", cl, OLD, tb),
                 sprintf("SELECT %s FROM %s.%s WHERE watershed_group_code IN (%s)", cl, NEW, tb, groups))
  check(paste0("barriers: ", tb, " are the old build's"), same(d), said(d))
}

# --- habitat -------------------------------------------------------------------
species <- sub("^streams_habitat_", "", q(
  "SELECT table_name FROM information_schema.tables WHERE table_schema = '%s'
      AND table_type = 'BASE TABLE' AND table_name ~ '^streams_habitat_[a-z]+$' ORDER BY 1", NEW)$table_name)
stopifnot(all(OPENED %in% species))
for (sp in species) {
  run("CREATE TEMP TABLE h_%1$s AS SELECT s.wsg, s.id_o, o.id_segment IS NOT NULL AS in_old, n.id_segment IS NOT NULL AS in_new, %2$s
         FROM s LEFT JOIN %3$sstreams_habitat_%1$s o ON o.watershed_group_code = s.wsg AND o.id_segment = s.id_o
                LEFT JOIN %4$s.streams_habitat_%1$s n ON n.watershed_group_code = s.wsg AND n.id_segment = s.id_n",
      sp, paste(sprintf("coalesce(o.%1$s, false) AS o_%1$s, coalesce(n.%1$s, false) AS n_%1$s", FLAGS), collapse = ", "), OLD, NEW)
  run("CREATE INDEX ON h_%s (wsg, id_o)", sp)
  run("ANALYZE h_%s", sp)
}
run("RESET enable_nestloop")
gain <- "h.n_rearing AND NOT h.o_rearing"
if (alter == "far_gain") {
  # The gain goes to a stream far from every segment above the old limit.
  x <- q("WITH big AS (SELECT s.geom FROM s JOIN h_co h USING (wsg, id_o) WHERE s.wsg = 'BULK' AND %s),
               far AS (SELECT s.id_o, min(ST_Distance(s.geom, big.geom)) AS m FROM s JOIN h_co h USING (wsg, id_o), big
                        WHERE s.wsg = 'BULK' AND NOT h.n_rearing AND s.mad_m3s < 0.05 GROUP BY 1)
          SELECT id_o, m FROM far ORDER BY m DESC LIMIT 1", gain)
  message("[proof] altered: a BULK coho gain moved to a segment ", round(x$m / 1000, 1), " km from every gain")
  run("UPDATE h_co h SET n_rearing = false WHERE (wsg, id_o) = (SELECT wsg, id_o FROM h_co h WHERE wsg = 'BULK' AND %s ORDER BY id_o LIMIT 1)", gain)
  run("UPDATE h_co SET n_rearing = true WHERE wsg = 'BULK' AND id_o = %.0f", x$id_o)
}
if (alter == "loss") {
  run("UPDATE h_ch SET n_rearing = false WHERE (wsg, id_o) = (SELECT wsg, id_o FROM h_ch WHERE o_rearing AND n_rearing ORDER BY wsg, id_o LIMIT 1)")
}
if (alter == "pine") {
  run("UPDATE h_bt SET n_rearing = NOT n_rearing WHERE (wsg, id_o) = (SELECT wsg, id_o FROM h_bt WHERE wsg = 'PINE' ORDER BY id_o LIMIT 1)")
}
hab <- do.call(rbind, lapply(species, function(sp) q(paste(vapply(FLAGS, function(fl) {
  sprintf("(SELECT s.wsg, '%1$s' AS species, '%2$s' AS flag,
            coalesce(sum(s.len) FILTER (WHERE h.o_%2$s), 0) / 1000 AS km_before,
            coalesce(sum(s.len) FILTER (WHERE h.n_%2$s), 0) / 1000 AS km_after,
            coalesce(sum(s.len) FILTER (WHERE h.n_%2$s AND NOT h.o_%2$s), 0) / 1000 AS km_gained,
            coalesce(sum(s.len) FILTER (WHERE h.o_%2$s AND NOT h.n_%2$s), 0) / 1000 AS km_lost,
            count(*) FILTER (WHERE h.o_%2$s <> h.n_%2$s) AS n_diff,
            count(*) FILTER (WHERE h.in_old <> h.in_new) AS n_rows_diff
       FROM s JOIN h_%1$s h USING (wsg, id_o) GROUP BY 1 ORDER BY 1)", sp, fl)
}, ""), collapse = " UNION ALL "))))
km <- grep("^km_", names(hab))
hab[km] <- lapply(hab[km], round, 3)
write(hab, "habitat.csv")
check("habitat: each species has rows in the same groups in both", all(hab$n_rows_diff == 0), sprintf("%d species", length(species)))
other <- hab[hab$n_diff > 0 & !(hab$species %in% OPENED & hab$flag == "rearing" & hab$wsg != "PINE"), ]
check("habitat: nothing but chinook, coho and steelhead rearing moved, and nothing in PINE", nrow(other) == 0,
      if (nrow(other)) sprintf("%s %s %s %.0f segments", other$wsg, other$species, other$flag, other$n_diff) else
        sprintf("%.0f flags compared", length(FLAGS) * length(species) * m$n))
control <- hab[hab$wsg == "PINE" & hab$flag == "rearing" & hab$km_before > 0, ]
check("habitat: the control holds rearing to compare", nrow(control) > 0, sprintf("%s %.0f km", control$species, control$km_before))

gains <- list()
losses <- list()
left <- list()
for (sp in OPENED) {
  run("DROP TABLE IF EXISTS pg_temp.g")
  run("CREATE TEMP TABLE g AS
       SELECT s.*, coalesce(s.mad_m3s > %1$s, false) AS above,
              ST_ClusterDBSCAN(s.geom, eps := %2$d, minpoints := 1) OVER (PARTITION BY s.wsg) AS cid
         FROM s JOIN h_%3$s h USING (wsg, id_o) WHERE %4$s", format(limit[[sp]]), REACH_M, sp, gain)
  run("CREATE INDEX ON g USING gist (geom)")
  run("ANALYZE g")
  gains[[sp]] <- q("
    WITH c AS (SELECT wsg, cid, bool_or(above) AS holds FROM g GROUP BY 1, 2)
    SELECT g.wsg, '%s' AS species,
           CASE WHEN g.above THEN 'above the old limit' WHEN c.holds THEN 'connected to one' ELSE 'unexplained' END AS class,
           coalesce(g.gnis_name, '(unnamed)') AS river, count(*) AS n, sum(g.len) / 1000 AS km,
           min(g.mad_m3s) AS q_min, max(g.mad_m3s) AS q_max,
           max(CASE WHEN g.above THEN 0 ELSE (SELECT ST_Distance(g.geom, a.geom) FROM g a WHERE a.above AND a.wsg = g.wsg
                                               ORDER BY a.geom <-> g.geom LIMIT 1) END) AS m_to_one_above
      FROM g JOIN c USING (wsg, cid) GROUP BY 1, 2, 3, 4 ORDER BY 1, 3, 6 DESC", sp)
  losses[[sp]] <- q("SELECT s.wsg, '%1$s' AS species, s.blue_line_key, s.dm, s.um, s.gnis_name, s.len, s.gradient, s.mad_m3s,
                            (SELECT g.gnis_name FROM g WHERE g.wsg = s.wsg ORDER BY g.geom <-> s.geom LIMIT 1) AS nearest_gain,
                            (SELECT min(ST_Distance(g.geom, s.geom)) FROM g WHERE g.wsg = s.wsg) AS m_to_gain
                       FROM s JOIN h_%1$s h USING (wsg, id_o) WHERE h.o_rearing AND NOT h.n_rearing ORDER BY 1, 3, 4", sp)
  left[[sp]] <- q("SELECT s.wsg, '%1$s' AS species, coalesce(s.gnis_name, '(unnamed)') AS river, s.edge_type,
                          CASE WHEN a.access_%1$s < 1 THEN 'not accessible' WHEN s.gradient > %3$s THEN 'too steep'
                               ELSE 'line type or connectivity' END AS why,
                          count(*) AS n, sum(s.len) / 1000 AS km, min(s.mad_m3s) AS q_min, max(s.mad_m3s) AS q_max
                     FROM s JOIN h_%1$s h USING (wsg, id_o)
                     JOIN %4$s.streams_access a ON a.watershed_group_code = s.wsg AND a.id_segment = s.id_n
                    WHERE h.in_new AND s.mad_m3s > %2$s AND NOT h.n_rearing GROUP BY 1, 2, 3, 4, 5 ORDER BY 1, 7 DESC",
                  sp, format(limit[[sp]]), format(g_max[[sp]]), NEW)
}
gains <- do.call(rbind, gains)
losses <- do.call(rbind, losses)
left <- do.call(rbind, left)
round_all <- function(d) {
  i <- vapply(d, is.numeric, NA)
  d[i] <- lapply(d[i], round, 3)
  d
}
write(round_all(gains), "gains.csv")
write(round_all(left), "not_drawn.csv")
write(losses, "losses.csv")
check("lost: no rearing was lost", nrow(losses) == 0, sprintf("%d segments", nrow(losses)))
un <- gains[gains$class == "unexplained", ]
conn_km <- gains$m_to_one_above[gains$class == "connected to one"]
check("gained: every gain is above an old limit or connected to one that is",
      nrow(un) == 0 && all(OPENED %in% gains$species[gains$class == "above the old limit"]),
      if (nrow(un)) sprintf("%s %s %s %.3f km", un$wsg, un$species, un$river, un$km) else
        sprintf("%.1f km above, %.1f km connected, at most %.1f km from one above",
                sum(gains$km[gains$class == "above the old limit"]), sum(gains$km[gains$class == "connected to one"]),
                max(0, conn_km) / 1000))

# --- mapping codes --------------------------------------------------------------
map <- do.call(rbind, lapply(species, function(sp) {
  q("SELECT '%1$s' AS species, count(*) AS n, count(*) FILTER (WHERE moved) AS n_moved,
            count(*) FILTER (WHERE moved AND h.o_rearing = h.n_rearing) AS n_no_rearing,
            count(*) FILTER (WHERE moved AND b_o IS DISTINCT FROM b_n) AS n_barrier
       FROM (SELECT s.wsg, s.id_o, o.mapping_code_%1$s IS DISTINCT FROM n.mapping_code_%1$s AS moved,
                    split_part(o.mapping_code_%1$s, ';', 2) AS b_o, split_part(n.mapping_code_%1$s, ';', 2) AS b_n
               FROM s JOIN %2$sstreams_mapping_code o ON o.watershed_group_code = s.wsg AND o.id_segment = s.id_o
                      JOIN %3$s.streams_mapping_code n ON n.watershed_group_code = s.wsg AND n.id_segment = s.id_n) x
       JOIN h_%1$s h USING (wsg, id_o)", sp, OLD, NEW)
}))
check("mapping: a code moved only where that species' rearing did, never in its barrier token",
      all(map$n == m$n) && all(map$n_no_rearing == 0) && all(map$n_barrier == 0) && all(map$species[map$n_moved > 0] %in% OPENED),
      sprintf("%s %.0f", map$species, map$n_moved)[map$n_moved > 0])
dbDisconnect(conn)

checks <- do.call(rbind, checks)
write(checks, "checks.csv")
bad <- checks[checks$result != "pass", ]
write(data.frame(bundle = bundle, altered = alter, new_run = unique(b_new$run_uid)[1], link_sha = unique(b_new$link_sha)[1],
                 run_at_utc = format(Sys.time(), tz = "UTC", usetz = TRUE), verdict = if (nrow(bad)) "fail" else "pass",
                 why = paste(sub(":.*$", "", bad$check), collapse = " | ")), "verdict.csv")
message("[proof] ", nrow(checks) - nrow(bad), " of ", nrow(checks), " checks pass")
if (nrow(bad)) quit(status = 1L, save = "no")
