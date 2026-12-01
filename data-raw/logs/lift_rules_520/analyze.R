#!/usr/bin/env Rscript
# analyze.R — the second BT rule's lifts, counted three ways, the stream km
# they open, and the records under them (link#520, backlog move 23, #535).
#
# Reads what count.R collected in `zz535` (or `--zz=`): per group, the natural
# barriers the group holds (`held`), the lifts under the bundle's own rules
# (`lift_own`) and with the candidate added (`lift_cand`), their evidence, the
# bundle's user-definite barriers and each group's present species. Writes its
# working tables into the same schema (prefix `a_`).
#
# Counts, each position once, at the group holding it:
#   1. every lift the candidate adds for BT;
#   2. of those, the lifts at a position that blocks BT (gradient class 2500 or
#      3000, or a falls);
#   3. of those, the lifts that open BT-present stream nothing else blocks.
#
# Km: S_before is every held BT-blocking natural barrier less BT's own lifts,
# plus every user-definite barrier; S_after is S_before less the count-2 lifts.
# A kept FWA segment (as `.lnk_pipeline_prep_network()` keeps one: localcode not
# null, edge type not 6010, code not under 999) in a group where BT is present
# is open under a set when no barrier of the set is downstream of its start;
# the part of a segment above the lowest barrier on it is closed. The km a lift
# opens is the open length under S_after of the segments upstream of it (and of
# the segment holding it, from the lift up) less their open length under
# S_before. FWA-line resolution, an estimate, not habitat.
#
# `--validate=<WSG>:<persist schema>` instead compares, for one group, its
# kept km less the km closed under S_before (restricted to rows the group holds
# and its own user-definite barriers) with BT's accessible km from
# `lnk_rollup_wsg()` on a build of that group.
#
# `--only=<csv>` keeps only the count-2 lifts listed in a CSV with columns wsg,
# blue_line_key, downstream_route_measure (records.R's count2_lifts.csv
# filtered), so the km of a subset is measured without double counting.
#
# Usage: Rscript analyze.R <out dir> [--zz=<schema>] [--validate=<WSG>:<schema>]
#          [--only=<csv>]
args <- commandArgs(trailingOnly = TRUE)
opt <- function(name, default = NULL) {
  a <- grep(sprintf("^--%s=", name), args, value = TRUE)
  if (length(a)) sub(sprintf("^--%s=", name), "", a[[1]]) else default
}
zz <- opt("zz", "zz535")
validate <- opt("validate")
only <- opt("only")
out <- args[!grepl("^--", args)][[1]]
stopifnot(grepl("^zz535[a-z0-9_]*$", zz))
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
sub_zz <- function(sql) gsub("\\bZZ\\b", zz, sql)
q <- function(sql) DBI::dbGetQuery(conn, sub_zz(sql))
# Statements separated by a semicolon at a line end run one at a time.
x <- function(sql) {
  for (st in strsplit(sub_zz(sql), ";[[:space:]]*\n")[[1]]) {
    st <- trimws(sub(";[[:space:]]*$", "", st))
    if (nzchar(st)) DBI::dbExecute(conn, st)
  }
  invisible(NULL)
}
dir.create(out, showWarnings = FALSE, recursive = TRUE)
wcsv <- function(d, f) utils::write.csv(d, file.path(out, f), row.names = FALSE)

# BT-blocking positions, the group holding each (a position held as gradient
# and as falls is one position). BT's access gradient is 0.25 (default's
# parameters_fresh.csv), so classes 2500 and 3000 and falls block it.
bt_classes <- c("2500", "3000")
x(sprintf(
  "DROP TABLE IF EXISTS ZZ.a_bt_block;
   CREATE TABLE ZZ.a_bt_block AS
   SELECT DISTINCT ON (wsg, blue_line_key, round(downstream_route_measure))
          wsg, blue_line_key, round(downstream_route_measure)::double precision
            AS downstream_route_measure, kind, label, wscode_ltree, localcode_ltree
     FROM ZZ.held
    WHERE kind = 'FALLS' OR label IN (%s)
    ORDER BY wsg, blue_line_key, round(downstream_route_measure), kind",
  paste(sprintf("'%s'", bt_classes), collapse = ", ")))

# The lifts the candidate adds for BT, matched to the group holding a natural
# barrier there (what persist keeps). `blocks_bt`: a BT-blocking row there.
x("DROP TABLE IF EXISTS ZZ.a_added;
   CREATE TABLE ZZ.a_added AS
   WITH added AS (
     SELECT wsg, blue_line_key, downstream_route_measure FROM ZZ.lift_cand
      WHERE species_code = 'BT'
     EXCEPT
     SELECT wsg, blue_line_key, downstream_route_measure FROM ZZ.lift_own
      WHERE species_code = 'BT')
   SELECT a.wsg, a.blue_line_key, a.downstream_route_measure,
          string_agg(DISTINCT h.kind || ':' || h.label, ';') AS held_as,
          bool_or(h.kind = 'FALLS' OR h.label IN ('2500', '3000')) AS blocks_bt,
          min(h.wscode_ltree::text)::ltree AS wscode_ltree,
          min(h.localcode_ltree::text)::ltree AS localcode_ltree
     FROM added a
     JOIN ZZ.held h
       ON h.wsg = a.wsg AND h.blue_line_key = a.blue_line_key
      AND abs(h.downstream_route_measure - a.downstream_route_measure) < 1
    GROUP BY a.wsg, a.blue_line_key, a.downstream_route_measure")

# Each held position once: the per-group held positions must sum to the
# distinct positions province-wide (one holder per position).
chk <- q("SELECT (SELECT count(*) FROM (SELECT DISTINCT wsg, blue_line_key,
                    round(downstream_route_measure) FROM ZZ.held) t)::int AS per_group,
                 (SELECT count(*) FROM (SELECT DISTINCT blue_line_key,
                    round(downstream_route_measure) FROM ZZ.held) t)::int AS distinct_pos")
cat(sprintf("[analyze] held positions: %d per group, %d distinct\n",
            chk$per_group, chk$distinct_pos))

# User-definite barriers, located on FWA.
x("DROP TABLE IF EXISTS ZZ.a_ud;
   CREATE TABLE ZZ.a_ud AS
   SELECT DISTINCT ON (u.blue_line_key, u.downstream_route_measure)
          u.watershed_group_code AS wsg, u.blue_line_key,
          u.downstream_route_measure::double precision AS downstream_route_measure,
          s.wscode_ltree, s.localcode_ltree
     FROM ZZ.user_definite u
     JOIN whse_basemapping.fwa_stream_networks_sp s
       ON s.blue_line_key = u.blue_line_key
      AND u.downstream_route_measure >= s.downstream_route_measure
      AND u.downstream_route_measure < s.upstream_route_measure
    ORDER BY u.blue_line_key, u.downstream_route_measure, s.downstream_route_measure")

# S_before: held BT-blocking rows less BT's own lifts at them, plus user-definite.
x("DROP TABLE IF EXISTS ZZ.a_s_before;
   CREATE TABLE ZZ.a_s_before AS
   SELECT b.wsg, b.blue_line_key, b.downstream_route_measure,
          b.wscode_ltree, b.localcode_ltree, 'natural'::text AS src
     FROM ZZ.a_bt_block b
    WHERE NOT EXISTS (SELECT 1 FROM ZZ.lift_own o
                       WHERE o.species_code = 'BT' AND o.wsg = b.wsg
                         AND o.blue_line_key = b.blue_line_key
                         AND abs(o.downstream_route_measure - b.downstream_route_measure) < 1)
   UNION ALL
   SELECT wsg, blue_line_key, downstream_route_measure, wscode_ltree,
          localcode_ltree, 'user_definite' FROM ZZ.a_ud;
   CREATE INDEX ON ZZ.a_s_before USING gist (wscode_ltree);
   CREATE INDEX ON ZZ.a_s_before (blue_line_key, downstream_route_measure);
   ANALYZE ZZ.a_s_before")

# Open length of each segment in ZZ.<segs> under barrier table <bars>:
# 0 when a barrier is downstream of the segment's start, or on the segment
# below `from_m` (the lift on it, else its start); else from `from_m` to the
# lowest barrier on it at or above `from_m`.
open_len_sql <- function(segs, bars) sprintf(
  "SELECT s.linear_feature_id, s.watershed_group_code,
          CASE WHEN EXISTS (
                 SELECT 1 FROM ZZ.%2$s b
                  WHERE b.wscode_ltree @> s.wscode_ltree
                    AND fwa_upstream(b.blue_line_key, b.downstream_route_measure,
                          b.wscode_ltree, b.localcode_ltree,
                          s.blue_line_key, s.downstream_route_measure + 0.01,
                          s.wscode_ltree, s.localcode_ltree, false, 0.001))
                 OR EXISTS (
                 SELECT 1 FROM ZZ.%2$s b
                  WHERE b.blue_line_key = s.blue_line_key
                    AND b.downstream_route_measure >= s.downstream_route_measure
                    AND b.downstream_route_measure < s.from_m)
               THEN 0
               ELSE least(s.upstream_route_measure,
                          coalesce((SELECT min(b.downstream_route_measure) FROM ZZ.%2$s b
                                     WHERE b.blue_line_key = s.blue_line_key
                                       AND b.downstream_route_measure >= s.from_m
                                       AND b.downstream_route_measure < s.upstream_route_measure),
                                   s.upstream_route_measure)) - s.from_m
          END AS open_m
     FROM ZZ.%1$s s", segs, bars)

kept <- "s.localcode_ltree IS NOT NULL AND s.edge_type != 6010
         AND s.fwa_watershed_code NOT LIKE '999%'"

if (!is.null(validate)) {
  parts <- strsplit(validate, ":", fixed = TRUE)[[1]]
  w <- parts[[1]]; schema <- parts[[2]]
  x(sprintf(
    "DROP TABLE IF EXISTS ZZ.a_v_bars;
     CREATE TABLE ZZ.a_v_bars AS SELECT * FROM ZZ.a_s_before WHERE wsg = %1$s;
     CREATE INDEX ON ZZ.a_v_bars USING gist (wscode_ltree);
     ANALYZE ZZ.a_v_bars;
     DROP TABLE IF EXISTS ZZ.a_v_segs;
     CREATE TABLE ZZ.a_v_segs AS
     SELECT s.linear_feature_id, s.watershed_group_code::text AS watershed_group_code,
            s.blue_line_key, s.downstream_route_measure, s.upstream_route_measure,
            s.downstream_route_measure AS from_m, s.wscode_ltree, s.localcode_ltree
       FROM whse_basemapping.fwa_stream_networks_sp s
      WHERE s.watershed_group_code = %1$s AND %2$s",
    .lnk_quote_literal(w), kept))
  est <- q(sprintf("SELECT sum(open_m) / 1000 AS open_km FROM (%s) t",
                   open_len_sql("a_v_segs", "a_v_bars")))
  tot <- q("SELECT sum(upstream_route_measure - downstream_route_measure) / 1000 AS km
              FROM ZZ.a_v_segs")
  roll <- as.data.frame(lnk_rollup_wsg(conn, aoi = w, species = "BT", schema = schema))
  acc <- as.numeric(roll$accessible_km[toupper(roll$species) == "BT"])
  res <- data.frame(wsg = w, schema = schema, kept_km = round(tot$km, 3),
                    estimate_open_km = round(est$open_km, 3),
                    rollup_accessible_km = round(acc, 3),
                    diff_pct = round(100 * (est$open_km - acc) / acc, 3))
  print(res)
  wcsv(res, sprintf("validate_%s.csv", w))
  quit(save = "no", status = 0)
}

# ---- counts ----
x("DROP TABLE IF EXISTS ZZ.a_count2;
   CREATE TABLE ZZ.a_count2 AS SELECT * FROM ZZ.a_added WHERE blocks_bt")
if (!is.null(only)) {
  keep <- utils::read.csv(only)[, c("wsg", "blue_line_key", "downstream_route_measure")]
  DBI::dbWriteTable(conn, DBI::Id(schema = zz, table = "a_only"), keep, overwrite = TRUE)
  x("DELETE FROM ZZ.a_count2 c WHERE NOT EXISTS (SELECT 1 FROM ZZ.a_only o
       WHERE o.wsg = c.wsg AND o.blue_line_key = c.blue_line_key
         AND o.downstream_route_measure = c.downstream_route_measure)")
}
x("
   DROP TABLE IF EXISTS ZZ.a_s_after;
   CREATE TABLE ZZ.a_s_after AS
   SELECT b.* FROM ZZ.a_s_before b
    WHERE NOT (b.src = 'natural' AND EXISTS (
            SELECT 1 FROM ZZ.a_count2 c
             WHERE c.wsg = b.wsg AND c.blue_line_key = b.blue_line_key
               AND abs(c.downstream_route_measure - b.downstream_route_measure) < 1));
   CREATE INDEX ON ZZ.a_s_after USING gist (wscode_ltree);
   CREATE INDEX ON ZZ.a_s_after (blue_line_key, downstream_route_measure);
   ANALYZE ZZ.a_s_after")

# Segments a count-2 lift can open: kept segments in BT-present groups whose
# start is upstream of the lift, and the segment holding the lift, from it up.
x(sprintf(
  "DROP TABLE IF EXISTS ZZ.a_region;
   CREATE TABLE ZZ.a_region AS
   SELECT DISTINCT ON (c.wsg, c.blue_line_key, c.downstream_route_measure, s.linear_feature_id)
          c.wsg AS lift_wsg, c.blue_line_key AS lift_blk,
          c.downstream_route_measure AS lift_m,
          s.linear_feature_id, s.watershed_group_code::text AS watershed_group_code,
          s.blue_line_key, s.downstream_route_measure, s.upstream_route_measure,
          CASE WHEN s.blue_line_key = c.blue_line_key
                AND s.downstream_route_measure < c.downstream_route_measure
               THEN c.downstream_route_measure ELSE s.downstream_route_measure END AS from_m,
          s.wscode_ltree, s.localcode_ltree
     FROM ZZ.a_count2 c
     JOIN whse_basemapping.fwa_stream_networks_sp s
       ON s.wscode_ltree <@ c.wscode_ltree
      AND (fwa_upstream(c.blue_line_key, c.downstream_route_measure,
             c.wscode_ltree, c.localcode_ltree,
             s.blue_line_key, s.downstream_route_measure,
             s.wscode_ltree, s.localcode_ltree, false, 0.001)
           OR (s.blue_line_key = c.blue_line_key
               AND s.downstream_route_measure < c.downstream_route_measure
               AND s.upstream_route_measure > c.downstream_route_measure))
    WHERE %s
      AND s.watershed_group_code::text IN (
            SELECT wsg FROM ZZ.presence WHERE species_code = 'BT')", kept))

# Distinct segments across lifts for the province total (a segment above two
# lifts counts once), and per lift for the per-lift column.
x("DROP TABLE IF EXISTS ZZ.a_segs;
   CREATE TABLE ZZ.a_segs AS
   SELECT DISTINCT ON (linear_feature_id) linear_feature_id, watershed_group_code,
          blue_line_key, downstream_route_measure, upstream_route_measure,
          min(from_m) OVER (PARTITION BY linear_feature_id) AS from_m,
          wscode_ltree, localcode_ltree
     FROM ZZ.a_region ORDER BY linear_feature_id")
open_b <- q(sprintf("SELECT linear_feature_id, watershed_group_code, open_m AS before_m FROM (%s) t",
                    open_len_sql("a_segs", "a_s_before")))
open_a <- q(sprintf("SELECT linear_feature_id, open_m AS after_m FROM (%s) t",
                    open_len_sql("a_segs", "a_s_after")))
seg <- merge(open_b, open_a, by = "linear_feature_id")
seg$added_m <- pmax(seg$after_m - seg$before_m, 0)
km_group <- stats::aggregate(added_m ~ watershed_group_code, seg, sum)
km_group$added_km <- round(km_group$added_m / 1000, 3); km_group$added_m <- NULL

# Per lift: the km of the segments in its region the rule opens. A lift
# nested above another shares segments, so per-lift km do not sum to the total.
reg <- q("SELECT lift_wsg, lift_blk, lift_m, linear_feature_id FROM ZZ.a_region")
reg <- merge(reg, seg[, c("linear_feature_id", "added_m")], by = "linear_feature_id")
km_lift <- if (nrow(reg)) stats::aggregate(added_m ~ lift_wsg + lift_blk + lift_m, reg, sum) else
  data.frame(lift_wsg = character(), lift_blk = integer(), lift_m = numeric(), added_m = numeric())

added <- q("SELECT a.wsg, a.blue_line_key, a.downstream_route_measure, a.held_as,
                   a.blocks_bt,
                   EXISTS (SELECT 1 FROM ZZ.presence p WHERE p.wsg = a.wsg
                            AND p.species_code = 'BT') AS bt_present_in_holder,
                   (SELECT s.gnis_name FROM whse_basemapping.fwa_stream_networks_sp s
                     WHERE s.blue_line_key = a.blue_line_key AND s.gnis_name IS NOT NULL
                     LIMIT 1) AS stream_name
              FROM ZZ.a_added a ORDER BY a.wsg, a.blue_line_key, a.downstream_route_measure")
added <- merge(added, km_lift, all.x = TRUE,
               by.x = c("wsg", "blue_line_key", "downstream_route_measure"),
               by.y = c("lift_wsg", "lift_blk", "lift_m"))
added$added_km <- round(ifelse(is.na(added$added_m), 0, added$added_m) / 1000, 3)
added$added_m <- NULL
added$opens_bt_water <- added$blocks_bt & added$added_km > 0
wcsv(added, "added_lifts.csv")

own <- q("SELECT wsg, count(*)::int AS lifts_own_bt FROM ZZ.lift_own
           WHERE species_code = 'BT' GROUP BY wsg")
done <- q("SELECT wsg, seconds FROM ZZ.done")
per <- merge(done, own, all.x = TRUE)
per$lifts_own_bt[is.na(per$lifts_own_bt)] <- 0L
cnt <- function(f) { t <- table(added$wsg[f]); stats::setNames(as.integer(t), names(t)) }
c1 <- cnt(rep(TRUE, nrow(added))); c2 <- cnt(added$blocks_bt); c3 <- cnt(added$opens_bt_water)
per$count1 <- unname(ifelse(per$wsg %in% names(c1), c1[per$wsg], 0L))
per$count2 <- unname(ifelse(per$wsg %in% names(c2), c2[per$wsg], 0L))
per$count3 <- unname(ifelse(per$wsg %in% names(c3), c3[per$wsg], 0L))
per <- merge(per, km_group, by.x = "wsg", by.y = "watershed_group_code", all.x = TRUE)
per$added_km[is.na(per$added_km)] <- 0
per$bt_present <- per$wsg %in% q("SELECT wsg FROM ZZ.presence WHERE species_code = 'BT'")$wsg
wcsv(per[order(per$wsg), ], "candidate_province.csv")

# Checks: every added lift's candidate evidence is two or more distinct records.
ev <- q("SELECT a.wsg, a.blue_line_key, a.downstream_route_measure,
                count(DISTINCT e.evidence_key) AS n_records
           FROM ZZ.a_added a
           LEFT JOIN ZZ.ev_cand e
             ON e.wsg = a.wsg AND e.blue_line_key = a.blue_line_key
            AND e.downstream_route_measure = a.downstream_route_measure
            AND e.species_code = 'BT' AND e.lift_rule = 'salmon'
          GROUP BY 1, 2, 3")
stopifnot(all(ev$n_records >= 2))
n_mod <- q("SELECT n_modelled FROM ZZ.run ORDER BY started_at DESC LIMIT 1")$n_modelled
tot <- data.frame(
  groups = nrow(done), groups_modelled = n_mod,
  held_positions_per_group = chk$per_group, held_positions_distinct = chk$distinct_pos,
  count1 = nrow(added), count2 = sum(added$blocks_bt),
  count3 = sum(added$opens_bt_water), added_km = round(sum(seg$added_m) / 1000, 3),
  groups_with_count3 = length(unique(added$wsg[added$opens_bt_water])))
print(tot)
wcsv(tot, "candidate_totals.csv")
if (tot$groups != tot$groups_modelled) warning("groups counted differ from groups modelled")
if (tot$held_positions_per_group != tot$held_positions_distinct)
  warning("a held position has more than one holder")
