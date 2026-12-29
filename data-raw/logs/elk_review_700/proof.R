#!/usr/bin/env Rscript
# proof.R — #700: the review bundle draws westslope cutthroat (WCT) rearing by
# its tuned rule, and changes nothing else.
#
#   R_LIBS=<lib with the pinned fresh> Rscript proof.R --compare=<review|parent> \
#     --out=<dir> [--alter=<gain|edge|elkr|pine, or spawn>]
#
# --compare=review: default_tuned_review against default_tuned_parent, in the
#   five groups. Four of them (MORR, BULK, PINE, SETN) model no WCT and are
#   published under default_tuned_parent, so they are the control: every row
#   must be equal. In ELKR only WCT rearing, and WCT's mapping code with it,
#   may differ.
# --compare=parent: ELKR's default_tuned_parent build against default_tuned,
#   #540's checks (data-raw/logs/tuned_parent_540/proof.R) for the fifth group.
# The two read different tables and can run at once.
#
# Rows are matched by group, stream and measures, never by a segment or run id:
# each build numbers its own.
#
# Stops (exit 1), naming why, on:
#   builds    an open or dirty build, builds not at one fresh commit, the new
#             ones not at one link commit, or an input one read and not the other
#   limits    the logged thresholds differing in any cell but the two (review)
#             or in any cell (parent)
#   segments  a segment of one build without its equal in the other, or any
#             streams column differing (parent: any but gradient)
#   gradient  (parent) a gradient that is not its streams_parent row's
#   access    any streams_access value differing
#   barriers  a barriers or barrier_overrides row differing
#   habitat   (review) a flag differing anywhere it may not (above); (parent) an
#             accessible flag differing, or a spawning flag on a segment whose
#             gradient did not change, sockeye and kokanee aside. Rearing that
#             moves on an unchanged gradient is counted by kind and not judged:
#             connection can move it, and the gradient changes so widely here
#             that no test of nearness could fail
#   lost      WCT rearing lost
#   gained    a gained segment that no rearing rule admits under the tuned
#             limits (every rule of the bundle, line types and waterbodies
#             included, compiled by fresh and read on the parent's gradient and
#             the discharge and width kept from the build) and that is not known
#             habitat; or one the rules admit under the old limits too, or known
#             habitat, that no chain of touching rearing segments (within 1 m)
#             joins to a segment only the new limits admit
#   mapping   a mapping code differing where WCT rearing did not, or in its
#             barrier token
#
# --alter changes one flag in this script's own copy of the new build, so the
# checks can be shown to fail: edge moves a WCT gain to a segment within the
# tuned limits whose line type or waterbody no rule takes; gain moves one to a
# stream line, in no waterbody, that fails the
# tuned rule, elkr flips a bull trout flag in ELKR, pine flips one in PINE; and
# for parent, spawn flips bull trout spawning on an unchanged gradient.
#
# Writes <compare>/: habitat.csv (km per group, species and flag under both
# builds), builds.csv, ids.csv (the builds and recomputes read), checks.csv,
# verdict.csv; and for review wct_km.csv (WCT in ELKR under `default` and both
# bundles), wct_gains.csv (the km gained by slope and river size) and
# wct_spawning.csv (what `default` and the review bundle each draw alone, and
# why); for parent habitat_classes.csv (its differences by kind).
# Kilometres count every line a flag is on, connection lines in lakes included.

suppressPackageStartupMessages(library(DBI))
argv <- commandArgs(trailingOnly = TRUE)
opt <- function(name, default = "") {
  hit <- grep(sprintf("^--%s=", name), argv, value = TRUE)
  if (length(hit)) sub(sprintf("^--%s=", name), "", hit[length(hit)]) else default
}
compare <- opt("compare")
alter <- opt("alter", "none")
stopifnot(compare %in% c("review", "parent"), nzchar(opt("out")),
          alter %in% if (compare == "review") c("none", "gain", "edge", "elkr", "pine") else c("none", "spawn"))
review <- compare == "review"
out <- file.path(opt("out"), compare)
dir.create(out, recursive = TRUE, showWarnings = FALSE)
unlink(file.path(out, "verdict.csv"))
# A: the build held to; B: the build under test.
CA <- if (review) "default_tuned_parent" else "default_tuned"
CB <- if (review) "default_tuned_review" else "default_tuned_parent"
A <- paste0("fresh_", CA)
B <- paste0("fresh_", CB)
WSGS <- if (review) c("BULK", "ELKR", "MORR", "PINE", "SETN") else "ELKR"
FLAGS <- c("accessible", "spawning", "rearing", "lake_rearing", "wetland_rearing")
G_NEW <- 0.25
G_OLD <- 0.0849
Q_MIN <- 0.03
Q_OLD <- 40
# WCT spawning's limits, `default`'s in every bundle.
S_MIN <- 0.164
S_MAX <- 59.15
S_GRAD <- 0.0549

conn <- dbConnect(RPostgres::Postgres(), dbname = "fwapg", host = "localhost", port = 5432L,
                  user = "postgres", password = "postgres", bigint = "numeric")
invisible(dbExecute(conn, "SET client_min_messages = warning"))
invisible(dbExecute(conn, "SET work_mem = '256MB'"))
# Whole-table joins on keys the planner has no statistics for: hashed, not looped.
invisible(dbExecute(conn, "SET enable_nestloop = off"))
q <- function(...) dbGetQuery(conn, sprintf(...))
run <- function(...) invisible(dbExecute(conn, sprintf(...)))
groups <- paste(sprintf("'%s'", WSGS), collapse = ", ")
checks <- list()
check <- function(what, ok, found) {
  ok <- isTRUE(ok)
  found <- paste(found, collapse = "; ")
  checks[[length(checks) + 1L]] <<- data.frame(check = what, result = if (ok) "pass" else "FAIL", found = found)
  message(format(Sys.time(), "%H:%M:%S", tz = "UTC"), " [", compare, "] ", if (ok) "pass" else "FAIL", "  ", what, ": ", found)
}
write <- function(d, f) {
  i <- vapply(d, is.numeric, NA)
  d[i] <- lapply(d[i], round, 4)
  utils::write.csv(d, file.path(out, f), row.names = FALSE, na = "")
}
cols_of <- function(tb, less = character()) {
  x <- lapply(c(A, B), function(s) q(
    "SELECT column_name FROM information_schema.columns
      WHERE table_schema = '%s' AND table_name = '%s' ORDER BY column_name", s, tb)$column_name)
  stopifnot(length(x[[1]]) > 0L, identical(x[[1]], x[[2]]))
  setdiff(x[[1]], less)
}
# Rows of two queries that are not in the other, both ways; each is read once.
both_ways <- function(a, b) {
  q("WITH a AS MATERIALIZED (%s), b AS MATERIALIZED (%s)
     SELECT (SELECT count(*) FROM a) AS n,
            (SELECT count(*) FROM (TABLE a EXCEPT ALL TABLE b) x) AS a_only,
            (SELECT count(*) FROM (TABLE b EXCEPT ALL TABLE a) x) AS b_only", a, b)
}
same <- function(d) d$n > 0 && d$a_only == 0 && d$b_only == 0
said <- function(d) sprintf("%.0f rows, %.0f only in %s, %.0f only in %s", d$n, d$a_only, CA, d$b_only, CB)

# --- builds and their inputs ---------------------------------------------------
newest <- function(s) {
  q("SELECT DISTINCT ON (watershed_group_code) '%1$s' AS schema, watershed_group_code::text AS wsg, run_id, run_uid,
            date_start, date_end, config_name, config_hash, link_sha, link_dirty, fresh_sha, fresh_dirty,
            token_cut, token_acc, token_grad, token_flow
       FROM %1$s.log WHERE watershed_group_code IN (%2$s) ORDER BY watershed_group_code, date_start DESC", s, groups)
}
ba <- newest(A)
bb <- newest(B)
b <- rbind(ba, bb)
write(b, "builds.csv")
# The rows this proof reads, by the build and the recompute that wrote them
# last: check_export.R refuses an export of any other.
write(do.call(rbind, lapply(c(CA, CB), function(k) q(
  "SELECT '%1$s' AS config, l.wsg, l.run_id, r.recompute_id FROM
     (SELECT DISTINCT ON (watershed_group_code) watershed_group_code::text AS wsg, run_id
        FROM fresh_%1$s.log WHERE watershed_group_code IN (%2$s) ORDER BY watershed_group_code, date_start DESC) l
     LEFT JOIN (SELECT DISTINCT ON (watershed_group_code) watershed_group_code::text AS wsg, recompute_id
        FROM fresh_%1$s.log_recompute WHERE watershed_group_code IN (%2$s) ORDER BY watershed_group_code, date_start DESC) r
     USING (wsg) ORDER BY 2", k, groups))), "ids.csv")
check("builds: every group is finished and clean in both",
      identical(ba$wsg, WSGS) && identical(bb$wsg, WSGS) && !anyNA(b$date_end) && all(b$link_dirty %in% FALSE) &&
        all(b$fresh_dirty %in% FALSE) && all(ba$config_name == CA) && all(bb$config_name == CB),
      paste(unique(b$run_uid), collapse = ", "))
sha_new <- unique(b$link_sha[b$schema == B | b$wsg == "ELKR"])
check("builds: the new ones are at one link commit, all on one fresh, each bundle on one hash",
      length(sha_new) == 1L && !is.na(sha_new) && length(unique(b$fresh_sha)) == 1L && !anyNA(b$fresh_sha) &&
        length(unique(bb$run_uid)) == 1L && length(unique(ba$config_hash)) == 1L && length(unique(bb$config_hash)) == 1L,
      sprintf("link %s, fresh %s", substr(sha_new, 1, 8), substr(unique(b$fresh_sha), 1, 8)))
tok <- c("token_cut", "token_acc", "token_flow", if (review) "token_grad")
check("builds: the tokens are equal", length(unique(do.call(paste, b[tok]))) == 1L, unique(do.call(paste, b[tok])))
ident <- "watershed_group_code::text, table_name, artifact_url, artifact_version_id, artifact_etag,
          artifact_loaded_at::text, artifact_content_md5, table_comment"
ids <- function(x) paste(sprintf("'%s'", x), collapse = ", ")
d <- both_ways(sprintf("SELECT %s FROM %s.log_input WHERE run_id IN (%s)", ident, A, ids(ba$run_id)),
               sprintf("SELECT %s FROM %s.log_input WHERE run_id IN (%s)", ident, B, ids(bb$run_id)))
check("builds: every input is the one the other build read", same(d), said(d))

# --- the logged thresholds -----------------------------------------------------
thr <- function(s, hash) {
  x <- q("SELECT * FROM %s.log_parameters_habitat_thresholds WHERE config_hash = '%s' ORDER BY species_code", s, hash)
  x[setdiff(names(x), "config_hash")]
}
ta <- thr(A, unique(ba$config_hash)[1])
tb <- thr(B, unique(bb$config_hash)[1])
stopifnot(nrow(ta) > 0L, identical(dim(ta), dim(tb)), identical(ta$species_code, tb$species_code))
moved <- do.call(rbind, lapply(names(ta), function(cl) {
  i <- which(!mapply(identical, ta[[cl]], tb[[cl]]))
  if (length(i)) data.frame(cell = paste(ta$species_code[i], cl), a = as.numeric(ta[[cl]][i]), b = as.numeric(tb[[cl]][i]))
}))
if (review) {
  if (!is.null(moved)) moved <- moved[order(moved$cell), ]
  check("limits: only WCT's rearing gradient and discharge maxima differ",
        identical(moved$cell, c("WCT rear_gradient_max", "WCT rear_mad_max")) &&
          isTRUE(all.equal(moved$a, c(G_OLD, Q_OLD))) && isTRUE(all.equal(moved$b, c(G_NEW, 9999))) &&
          isTRUE(all.equal(as.numeric(tb$rear_mad_min[tb$species_code == "WCT"]), Q_MIN)),
        sprintf("%s %s to %s", moved$cell, moved$a, moved$b))
} else {
  check("limits: the logged thresholds are equal", is.null(moved), sprintf("%d species", nrow(ta)))
}

# --- segments ------------------------------------------------------------------
run("CREATE TEMP TABLE s AS
     SELECT a.watershed_group_code::text AS wsg, a.id_segment AS id_a, b.id_segment AS id_b, a.linear_feature_id,
            a.blue_line_key, a.downstream_route_measure AS dm, a.upstream_route_measure AS um, a.length_metre AS len,
            a.edge_type, a.waterbody_key, a.gradient AS ga, b.gradient AS gb, a.gnis_name, a.geom
       FROM %s.streams a JOIN %s.streams b
         ON b.watershed_group_code = a.watershed_group_code AND b.blue_line_key = a.blue_line_key
        AND b.downstream_route_measure = a.downstream_route_measure AND b.upstream_route_measure = a.upstream_route_measure
      WHERE a.watershed_group_code IN (%s)", A, B, groups)
run("CREATE INDEX ON s (wsg, id_a)")
run("CREATE INDEX ON s (wsg, id_b)")
run("ANALYZE s")
m <- q("SELECT count(*) AS n, count(DISTINCT (wsg, id_a)) AS na, count(DISTINCT (wsg, id_b)) AS nb, count(DISTINCT wsg) AS g FROM s")
sc <- cols_of("streams", c("id_segment", "geom", if (!review) "gradient"))
row <- function(s) sprintf("SELECT %s, md5(ST_AsEWKB(geom)) AS geom FROM %s.streams WHERE watershed_group_code IN (%s)",
                           paste(sprintf("%s::text", sc), collapse = ", "), s, groups)
d <- both_ways(row(A), row(B))
check(paste0("segments: every column of every segment is equal", if (!review) ", its gradient aside"),
      same(d) && m$g == length(WSGS) && m$n == d$n && m$na == m$n && m$nb == m$n, said(d))

if (!review) {
  g <- q("SELECT count(*) AS n, count(*) FILTER (WHERE p.id_segment IS NULL) AS none,
                 count(*) FILTER (WHERE s.gb IS DISTINCT FROM p.gradient_minimal) AS other,
                 count(*) FILTER (WHERE s.gb IS DISTINCT FROM s.ga) AS changed
            FROM s LEFT JOIN %s.streams_parent p ON p.watershed_group_code = s.wsg AND p.id_segment = s.id_a", A)
  check("gradient: each is its minimal parent's", g$n == m$n && g$none == 0 && g$other == 0 && g$changed > 0,
        sprintf("%.0f segments, %.0f with another gradient than their own", g$n, g$changed))
}

# --- access and barriers --------------------------------------------------------
ac <- paste(sprintf("x.%s", cols_of("streams_access", c("id_segment", "watershed_group_code"))), collapse = ", ")
acc <- function(s, id) sprintf(
  "SELECT s.wsg, s.id_a, %s FROM s JOIN %s.streams_access x ON x.watershed_group_code = s.wsg AND x.id_segment = s.%s", ac, s, id)
d <- both_ways(acc(A, "id_a"), acc(B, "id_b"))
check("access: every column is equal", same(d) && d$n == m$n, said(d))
for (t in c("barriers", "barrier_overrides")) {
  cl <- paste(vapply(cols_of(t), function(x) {
    if (x == "geom") "md5(ST_AsEWKB(geom)) AS geom" else sprintf("%1$s::text AS %1$s", x)
  }, ""), collapse = ", ")
  d <- both_ways(sprintf("SELECT %s FROM %s.%s WHERE watershed_group_code IN (%s)", cl, A, t, groups),
                 sprintf("SELECT %s FROM %s.%s WHERE watershed_group_code IN (%s)", cl, B, t, groups))
  check(paste0("barriers: ", t, " are equal"), same(d), said(d))
}

# --- habitat -------------------------------------------------------------------
tables <- function(s) q("SELECT table_name FROM information_schema.tables WHERE table_schema = '%s'
    AND table_type = 'BASE TABLE' AND table_name ~ '^streams_habitat_[a-z]+$' ORDER BY 1", s)$table_name
stopifnot(identical(tables(A), tables(B)))
species <- sub("^streams_habitat_", "", tables(B))
stopifnot(all(c("bt", "wct") %in% species))
for (sp in species) {
  run("CREATE TEMP TABLE h_%1$s AS SELECT s.wsg, s.id_a, a.id_segment IS NOT NULL AS in_a, b.id_segment IS NOT NULL AS in_b, %2$s
         FROM s LEFT JOIN %3$s.streams_habitat_%1$s a ON a.watershed_group_code = s.wsg AND a.id_segment = s.id_a
                LEFT JOIN %4$s.streams_habitat_%1$s b ON b.watershed_group_code = s.wsg AND b.id_segment = s.id_b",
      sp, paste(sprintf("coalesce(a.%1$s, false) AS a_%1$s, coalesce(b.%1$s, false) AS b_%1$s", FLAGS), collapse = ", "), A, B)
  run("CREATE INDEX ON h_%s (wsg, id_a)", sp)
  run("ANALYZE h_%s", sp)
}
if (review) {
  # What can rear a line: a rule of the bundle, compiled by fresh under each pair
  # of limits, or the known-habitat table, matched on metre-rounded measures as
  # `habitat_range_mode: contain_round` does.
  suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
  cfg <- lnk_config(CB)
  # `mad`: ELKR is sized by flow, and fresh reads a rule's width test only under `cw`.
  rear <- getFromNamespace(".frs_stage_rules", "fresh")(list(rules = yaml::read_yaml(cfg$rules)$WCT), "rear", "mad")
  admits <- function(gradient, mad) {
    paste(vapply(rear, getFromNamespace(".frs_rule_to_sql", "fresh"), "",
                 csv_thresholds = list(gradient = c(0, gradient), mad_m3s = c(Q_MIN, mad))), collapse = " OR ")
  }
  stopifnot(length(rear) == 5L, identical(cfg$pipeline$habitat_range_mode, "contain_round"))
  known <- lnk_load_overrides(cfg)$user_habitat_classification
  known <- known[known$species_code == "WCT" & known$rearing %in% 1, c("blue_line_key", "downstream_route_measure", "upstream_route_measure")]
  stopifnot(nrow(known) > 0L)
  dbWriteTable(conn, "known", as.data.frame(lapply(known, as.numeric)), temporary = TRUE)
  kept <- paste(sprintf("SELECT '%s'::text AS wsg, id_segment, mad_m3s, channel_width FROM zz700_kept.%s", WSGS, tolower(WSGS)),
                collapse = " UNION ALL ")
  run("CREATE TEMP TABLE w AS
       SELECT s.*, s.mad_m3s AS q, coalesce(%1$s, false) AS pass_new, coalesce(%2$s, false) AS pass_old,
              EXISTS (SELECT 1 FROM known n WHERE n.blue_line_key = s.blue_line_key
                         AND n.downstream_route_measure <= round(s.dm) AND n.upstream_route_measure >= round(s.um)) AS known
         FROM (SELECT s.*, s.gb AS gradient, k.mad_m3s, k.channel_width, k.id_segment IS NOT NULL AS has_kept,
                      h.a_rearing, h.b_rearing
                 FROM s JOIN h_wct h USING (wsg, id_a)
                 LEFT JOIN (%3$s) k ON k.wsg = s.wsg AND k.id_segment = s.id_b
                WHERE s.wsg = 'ELKR') s", admits(G_NEW, 9999), admits(G_OLD, Q_OLD), kept)
  k <- q("SELECT count(*) AS n, count(*) FILTER (WHERE NOT has_kept) AS none, count(q) AS valued,
                 count(DISTINCT id_a) AS ids FROM w")
  check("segments: each ELKR segment's discharge was kept", k$n > 0 && k$none == 0 && k$ids == k$n && k$valued > 0,
        sprintf("%.0f segments, %.0f with a discharge", k$n, k$valued))
}
if (alter %in% c("gain", "edge")) {
  run("UPDATE w SET b_rearing = false WHERE id_a = (SELECT id_a FROM w WHERE b_rearing AND NOT a_rearing ORDER BY id_a LIMIT 1)")
  run("UPDATE w SET b_rearing = true WHERE id_a = (SELECT id_a FROM w WHERE NOT pass_new AND NOT known AND NOT b_rearing%s ORDER BY id_a LIMIT 1)",
      if (alter == "edge") sprintf(" AND gradient BETWEEN 0 AND %s AND q >= %s", G_NEW, Q_MIN)
      else sprintf(" AND edge_type IN (1000, 1100) AND waterbody_key IS NULL AND (gradient > %s OR q < %s)", G_NEW, Q_MIN))
  run("UPDATE h_wct h SET b_rearing = w.b_rearing FROM w WHERE h.wsg = w.wsg AND h.id_a = w.id_a")
}
if (alter == "spawn") {
  run("UPDATE h_bt h SET b_spawning = NOT b_spawning WHERE (wsg, id_a) = (
         SELECT s.wsg, s.id_a FROM s JOIN h_bt USING (wsg, id_a)
          WHERE s.ga IS NOT DISTINCT FROM s.gb AND h_bt.a_accessible ORDER BY s.id_a LIMIT 1)")
}
for (x in list(c("elkr", "ELKR"), c("pine", "PINE"))) {
  if (alter == x[1]) run("UPDATE h_bt SET b_rearing = NOT b_rearing WHERE (wsg, id_a) = (SELECT wsg, id_a FROM h_bt WHERE wsg = '%s' ORDER BY id_a LIMIT 1)", x[2])
}
hab <- do.call(rbind, lapply(species, function(sp) q(paste(vapply(FLAGS, function(fl) {
  sprintf("(SELECT s.wsg, '%1$s' AS species, '%2$s' AS flag,
            coalesce(sum(s.len) FILTER (WHERE h.a_%2$s), 0) / 1000 AS km_%3$s,
            coalesce(sum(s.len) FILTER (WHERE h.b_%2$s), 0) / 1000 AS km_%4$s,
            coalesce(sum(s.len) FILTER (WHERE h.b_%2$s AND NOT h.a_%2$s), 0) / 1000 AS km_gained,
            coalesce(sum(s.len) FILTER (WHERE h.a_%2$s AND NOT h.b_%2$s), 0) / 1000 AS km_lost,
            count(*) FILTER (WHERE h.a_%2$s <> h.b_%2$s) AS n_diff,
            count(*) FILTER (WHERE h.in_a <> h.in_b) AS n_rows_diff
       FROM s JOIN h_%1$s h USING (wsg, id_a) GROUP BY 1 ORDER BY 1)", sp, fl, CA, CB)
}, ""), collapse = " UNION ALL "))))
write(hab, "habitat.csv")
check("habitat: each species has rows in the same groups in both", all(hab$n_rows_diff == 0), sprintf("%d species", length(species)))

if (review) {
  four <- hab[hab$wsg != "ELKR", ]
  check("habitat: MORR, BULK, PINE and SETN are equal in every flag",
        length(unique(four$wsg)) == 4L && sum(four[[paste0("km_", CA)]]) > 0 && all(four$n_diff == 0),
        if (any(four$n_diff > 0)) sprintf("%s %s %s %.0f segments", four$wsg, four$species, four$flag, four$n_diff)[four$n_diff > 0] else
          sprintf("%.0f km over %d flags", sum(four[[paste0("km_", CA)]]), nrow(four)))
  e <- hab[hab$wsg == "ELKR" & !(hab$species == "wct" & hab$flag == "rearing"), ]
  check("habitat: in ELKR nothing but WCT rearing differs", all(e$n_diff == 0) && sum(e[[paste0("km_", CA)]]) > 0,
        if (any(e$n_diff > 0)) sprintf("%s %s %.0f segments", e$species, e$flag, e$n_diff)[e$n_diff > 0] else
          sprintf("%.0f km over %d flags", sum(e[[paste0("km_", CA)]]), nrow(e)))
  wr <- hab[hab$wsg == "ELKR" & hab$species == "wct" & hab$flag == "rearing", ]
  check("lost: no WCT rearing was lost", wr$km_lost == 0, sprintf("%.3f km", wr$km_lost))

  # Rearing segments that touch form one cluster; a gain the old limits passed
  # too, or known habitat, must share one with a segment only the new limits admit.
  run("CREATE TEMP TABLE c AS SELECT id_a, a_rearing, pass_new, pass_old, known, len, q, gb, gnis_name, geom,
              pass_new AND NOT pass_old AND NOT a_rearing AS admitted,
              ST_ClusterDBSCAN(geom, eps := 1, minpoints := 1) OVER () AS cid FROM w WHERE b_rearing")
  g <- q("WITH k AS (SELECT cid, bool_or(admitted) AS holds FROM c GROUP BY 1)
          SELECT count(*) AS n, sum(len) / 1000 AS km,
                 count(*) FILTER (WHERE admitted) AS n_admitted, sum(len) FILTER (WHERE admitted) / 1000 AS km_admitted,
                 count(*) FILTER (WHERE NOT pass_new AND NOT known) AS n_fails,
                 count(*) FILTER (WHERE NOT pass_new AND known) AS n_known,
                 count(*) FILTER (WHERE NOT admitted AND NOT holds) AS n_alone
            FROM c JOIN k USING (cid) WHERE NOT a_rearing")
  check("gained: a rearing rule admits every gain under the tuned limits, or it is known habitat", g$n > 0 && g$n_fails == 0,
        sprintf("%.0f segments, %.1f km gained; %.0f by known habitat alone, %.0f by neither", g$n, g$km, g$n_known, g$n_fails))
  check("gained: every other gain touches, through rearing, one only the new limits admit", g$n_admitted > 0 && g$n_alone == 0,
        sprintf("%.0f segments (%.1f km) admitted by the new limits, %.0f joined to one, %.0f alone",
                g$n_admitted, g$km_admitted, g$n - g$n_admitted - g$n_alone, g$n_alone))
  write(q("SELECT CASE WHEN gb <= 0.0849 THEN '1. up to 8.49 %%' WHEN gb <= 0.10 THEN '2. 8.49 to 10 %%' WHEN gb <= 0.15 THEN '3. 10 to 15 %%'
                       WHEN gb <= 0.20 THEN '4. 15 to 20 %%' WHEN gb <= 0.25 THEN '5. 20 to 25 %%' ELSE '6. over 25 %%' END AS slope,
                  CASE WHEN q IS NULL THEN 'no value' WHEN q < 0.1 THEN '1. under 0.1' WHEN q < 1 THEN '2. 0.1 to 1' WHEN q < 10 THEN '3. 1 to 10'
                       WHEN q <= 40 THEN '4. 10 to 40' ELSE '5. over 40' END AS m3s,
                  count(*) AS n, sum(len) / 1000 AS km, sum(len) FILTER (WHERE admitted) / 1000 AS km_admitted
             FROM c WHERE NOT a_rearing GROUP BY 1, 2 ORDER BY 1, 2"), "wct_gains.csv")
  dflt <- q("SELECT %s FROM zz700_kept.default_elkr WHERE species = 'WCT'",
            paste(sprintf("sum(length_metre) FILTER (WHERE %1$s) / 1000 AS %1$s", FLAGS), collapse = ", "))
  both <- q("SELECT sum(w.len) FILTER (WHERE d.rearing AND w.b_rearing) / 1000 AS both,
                    sum(w.len) FILTER (WHERE d.rearing AND NOT w.b_rearing) / 1000 AS default_only,
                    sum(w.len) FILTER (WHERE NOT d.rearing AND w.b_rearing) / 1000 AS review_only, count(*) AS n
               FROM w JOIN zz700_kept.default_elkr d ON d.species = 'WCT' AND d.blue_line_key = w.blue_line_key
                AND round(d.downstream_route_measure::numeric, 3) = round(w.dm::numeric, 3)")
  # Spawning has no tuned rule: what each side draws alone, by why the other does
  # not. `default` sizes by width (2 m), the bundle by flow, and only the bundle
  # reads the parent's slope. Known habitat is drawn on both sides, so it is in
  # neither row whatever its flow.
  write(q("SELECT CASE WHEN d.spawning THEN 'default only' ELSE 'review only' END AS side,
                  CASE WHEN NOT d.spawning THEN 'review only'
                       WHEN w.q IS NULL THEN 'no flow value' WHEN w.q < %1$s THEN 'flow under the minimum'
                       WHEN w.q > %2$s THEN 'flow over the maximum' WHEN w.gb > %3$s THEN 'slope of the parent'
                       ELSE 'other' END AS why, count(*) AS n, sum(w.len) / 1000 AS km
             FROM w JOIN h_wct h USING (wsg, id_a)
             JOIN zz700_kept.default_elkr d ON d.species = 'WCT' AND d.blue_line_key = w.blue_line_key
              AND round(d.downstream_route_measure::numeric, 3) = round(w.dm::numeric, 3)
            WHERE d.spawning <> h.b_spawning GROUP BY 1, 2 ORDER BY 1, 2", S_MIN, S_MAX, S_GRAD), "wct_spawning.csv")
  hw <- hab[hab$wsg == "ELKR" & hab$species == "wct", ]
  write(data.frame(flag = c(FLAGS, "rearing: both", "rearing: default only", "rearing: review only"),
                   km_default = c(unlist(dflt[FLAGS]), both$both, both$default_only, NA),
                   km_default_tuned_parent = c(hw[[paste0("km_", CA)]][match(FLAGS, hw$flag)], NA, NA, NA),
                   km_default_tuned_review = c(hw[[paste0("km_", CB)]][match(FLAGS, hw$flag)], both$both, NA, both$review_only)),
        "wct_km.csv")
  check("the published `default` holds the same ELKR segments", both$n == k$n, sprintf("%.0f", both$n))
} else {
  # What an unchanged gradient fixes, and what it does not. Spawning is each
  # segment's own size and slope, except sockeye's and kokanee's, which must
  # join a lake: so on an unchanged gradient any other species' spawning is the
  # same in both, and so is every species' access. Rearing can move there, since
  # a cluster is kept or dropped by its link to spawning, which reads slopes up
  # to 10 km down the stream. Those are counted by kind, not judged: `joined`,
  # touching (within 1 m, through rearing) a rearing segment whose gradient
  # changed; `whole`, a cluster that moved whole; `partial`, a cluster of which
  # some segment rears in both.
  un <- do.call(rbind, lapply(species, function(sp) {
    q("WITH x AS (SELECT s.geom, s.ga IS DISTINCT FROM s.gb AS changed, h.*
                    FROM s JOIN h_%1$s h USING (wsg, id_a)),
            m AS (SELECT *, ST_ClusterDBSCAN(geom, eps := 1, minpoints := 1) OVER () AS cid
                    FROM x WHERE a_rearing OR b_rearing),
            k AS (SELECT cid, bool_or(changed) AS holds, bool_or(a_rearing AND b_rearing) AS stays FROM m GROUP BY 1),
            r AS (SELECT count(*) FILTER (WHERE changed) AS n_rearing_own,
                         count(*) FILTER (WHERE NOT changed AND holds) AS n_rearing_joined,
                         count(*) FILTER (WHERE NOT changed AND NOT holds AND NOT stays) AS n_rearing_whole,
                         count(*) FILTER (WHERE NOT changed AND NOT holds AND stays) AS n_rearing_partial
                    FROM m JOIN k USING (cid) WHERE a_rearing <> b_rearing),
            f AS (SELECT count(*) FILTER (WHERE a_accessible <> b_accessible) AS n_access,
                         count(*) FILTER (WHERE a_spawning <> b_spawning) AS n_spawning,
                         count(*) FILTER (WHERE a_spawning <> b_spawning AND NOT changed) AS n_spawning_unchanged,
                         count(*) FILTER (WHERE NOT changed AND (a_accessible OR b_accessible)) AS n_unchanged,
                         count(*) FILTER (WHERE a_lake_rearing <> b_lake_rearing OR
                                                a_wetland_rearing <> b_wetland_rearing) AS n_lake_wetland FROM x)
       SELECT '%1$s' AS species, * FROM f CROSS JOIN r", sp)
  }))
  write(un, "habitat_classes.csv")
  own <- un[!un$species %in% c("sk", "ko"), ]
  stopifnot(nrow(own) > 0L)
  check("habitat: no accessible flag differs", all(un$n_access == 0), sprintf("%s %.0f", un$species, un$n_access))
  check("habitat: spawning differs only where the gradient changed, sockeye and kokanee aside",
        sum(own$n_spawning) > 0 && sum(own$n_unchanged) > 0 && all(own$n_spawning_unchanged == 0),
        sprintf("%s %.0f differ, %.0f on an unchanged gradient", own$species, own$n_spawning, own$n_spawning_unchanged))
  r <- colSums(un[grep("^n_rearing_", names(un))])
  message("  rearing differences by kind, counted and not judged: ",
          paste(sub("^n_rearing_", "", names(r)), r, sep = " ", collapse = ", "))
}

# --- mapping codes --------------------------------------------------------------
if (review) {
  map <- do.call(rbind, lapply(species, function(sp) {
    q("SELECT '%1$s' AS species, count(*) AS n, count(*) FILTER (WHERE moved) AS n_moved,
              count(*) FILTER (WHERE moved AND NOT (h.wsg = 'ELKR' AND '%1$s' = 'wct' AND h.a_rearing <> h.b_rearing)) AS n_other,
              count(*) FILTER (WHERE moved AND t_a IS DISTINCT FROM t_b) AS n_barrier
         FROM (SELECT s.wsg, s.id_a, a.mapping_code_%1$s IS DISTINCT FROM b.mapping_code_%1$s AS moved,
                      split_part(a.mapping_code_%1$s, ';', 2) AS t_a, split_part(b.mapping_code_%1$s, ';', 2) AS t_b
                 FROM s JOIN %2$s.streams_mapping_code a ON a.watershed_group_code = s.wsg AND a.id_segment = s.id_a
                        JOIN %3$s.streams_mapping_code b ON b.watershed_group_code = s.wsg AND b.id_segment = s.id_b) x
         JOIN h_%1$s h USING (wsg, id_a)", sp, A, B)
  }))
  check("mapping: a code differs only where WCT rearing does, never in its barrier token",
        all(map$n == m$n) && all(map$n_other == 0) && all(map$n_barrier == 0),
        sprintf("%s %.0f", map$species, map$n_moved)[map$n_moved > 0])
}
dbDisconnect(conn)

checks <- do.call(rbind, checks)
write(checks, "checks.csv")
bad <- checks[checks$result != "pass", ]
write(data.frame(compare = compare, altered = alter, run_uid = unique(bb$run_uid)[1], link_sha = sha_new[1],
                 run_at_utc = format(Sys.time(), tz = "UTC", usetz = TRUE), verdict = if (nrow(bad)) "fail" else "pass",
                 why = paste(sub(":.*$", "", bad$check), collapse = " | ")), "verdict.csv")
message("[", compare, "] ", nrow(checks) - nrow(bad), " of ", nrow(checks), " checks pass")
if (nrow(bad)) quit(status = 1L, save = "no")
