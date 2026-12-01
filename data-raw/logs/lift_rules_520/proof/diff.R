#!/usr/bin/env Rscript
# diff.R — what BT's salmon lift rule moves, on proof builds before and after
# (link#520, #535). Written for this move: barrier_copies_386/diff.R's
# categories are that move's.
#
# Reads two persist schemas built by proof/build.R from the same groups, before
# (`fresh_535_before`, the frozen tree at 153f6154) and after (the branch with
# default's parameters_barrier_lifts.csv), and checks, per group:
#   1. lifts: BT's overrides and evidence gain rows, every added evidence row
#      carries lift_rule `salmon`; no lift of any species is lost; no other
#      species' overrides move;
#   2. segments: those identical in both builds (line, start, length), and the
#      re-cut ones (where an added lift removes a BT cut or exposes the BT
#      barriers above it), listed with per-species km before and after;
#   3. on identical segments, no other species' access, habitat or mapping
#      code moves; BT's may; on re-cut lines other species' habitat is
#      reported (re-segmentation moves where a gradient test reads);
#   4. BT accessible km after less before (lnk_rollup_wsg()) against the
#      estimate from analyze.R's restricted S_before and S_after for that group
#      (run analyze.R with --only=run/only_salmon.csv first, so S_after is the
#      salmon rule's), within 1 %;
#   5. log_parameters_barrier_lifts in the after schema: one row per config_hash.
# Writes CSVs into its out dir and stops on any check that fails.
#
# Usage: Rscript diff.R <out dir> <before schema> <after schema> <WSG,...> [--zz=<schema>]
args <- commandArgs(trailingOnly = TRUE)
zz_arg <- grep("^--zz=", args, value = TRUE)
zz <- if (length(zz_arg)) sub("^--zz=", "", zz_arg) else "zz535"
args <- args[!grepl("^--", args)]
stopifnot(length(args) == 4L)
out <- args[[1]]; sb <- args[[2]]; sa <- args[[3]]
wsgs <- strsplit(args[[4]], ",")[[1]]
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
q <- function(sql) DBI::dbGetQuery(conn, sql)
dir.create(out, showWarnings = FALSE, recursive = TRUE)
wcsv <- function(d, f) utils::write.csv(d, file.path(out, f), row.names = FALSE)
lit <- function(v) paste(sprintf("'%s'", v), collapse = ", ")
W <- lit(wsgs)
fails <- character()
check <- function(ok, msg) {
  cat(sprintf("[diff] %s %s\n", if (isTRUE(ok)) "PASS" else "FAIL", msg))
  if (!isTRUE(ok)) fails <<- c(fails, msg)
}

# 1. lifts
ov <- q(sprintf(
  "SELECT coalesce(a.watershed_group_code, b.watershed_group_code) AS wsg,
          coalesce(a.species_code, b.species_code) AS species_code,
          count(*) FILTER (WHERE b.species_code IS NULL)::int AS added,
          count(*) FILTER (WHERE a.species_code IS NULL)::int AS lost
     FROM (SELECT * FROM %1$s.barrier_overrides WHERE watershed_group_code IN (%3$s)) b
     FULL JOIN (SELECT * FROM %2$s.barrier_overrides WHERE watershed_group_code IN (%3$s)) a
       ON a.watershed_group_code = b.watershed_group_code
      AND a.species_code = b.species_code AND a.blue_line_key = b.blue_line_key
      AND a.downstream_route_measure = b.downstream_route_measure
    GROUP BY 1, 2 HAVING count(*) FILTER (WHERE b.species_code IS NULL OR a.species_code IS NULL) > 0
    ORDER BY 1, 2", sb, sa, W))
wcsv(ov, "overrides_moved.csv")
check(all(ov$lost == 0), "no lift of any species is lost")
check(all(ov$species_code == "BT"), "only BT's lifts move")
check(sum(ov$added) > 0, sprintf("BT gains %d lifts", as.integer(sum(ov$added))))
ev <- q(sprintf(
  "SELECT a.watershed_group_code AS wsg, a.lift_rule, count(*) AS n
     FROM %2$s.barrier_override_evidence a
    WHERE a.watershed_group_code IN (%3$s)
      AND NOT EXISTS (SELECT 1 FROM %1$s.barrier_override_evidence b
                       WHERE b.watershed_group_code = a.watershed_group_code
                         AND b.species_code = a.species_code
                         AND b.blue_line_key = a.blue_line_key
                         AND b.downstream_route_measure = a.downstream_route_measure
                         AND b.evidence_key IS NOT DISTINCT FROM a.evidence_key
                         AND b.lift_rule = a.lift_rule)
    GROUP BY 1, 2 ORDER BY 1, 2", sb, sa, W))
wcsv(ev, "evidence_added.csv")
check(nrow(ev) > 0 && all(ev$lift_rule == "salmon"),
      "every added evidence row carries lift_rule salmon")
ev_lost <- q(sprintf(
  "SELECT count(*)::int AS n FROM %1$s.barrier_override_evidence b
    WHERE b.watershed_group_code IN (%3$s)
      AND NOT EXISTS (SELECT 1 FROM %2$s.barrier_override_evidence a
                       WHERE a.watershed_group_code = b.watershed_group_code
                         AND a.species_code = b.species_code
                         AND a.blue_line_key = b.blue_line_key
                         AND a.downstream_route_measure = b.downstream_route_measure
                         AND a.evidence_key IS NOT DISTINCT FROM b.evidence_key
                         AND a.lift_rule = b.lift_rule)", sb, sa, W))$n
check(ev_lost == 0, "no evidence row is lost")

# 2. segments
seg <- q(sprintf(
  "WITH b AS (SELECT watershed_group_code, blue_line_key, downstream_route_measure,
                     round(length_metre::numeric, 3) AS len FROM %1$s.streams
               WHERE watershed_group_code IN (%3$s)),
        a AS (SELECT watershed_group_code, blue_line_key, downstream_route_measure,
                     round(length_metre::numeric, 3) AS len FROM %2$s.streams
               WHERE watershed_group_code IN (%3$s))
   SELECT coalesce(a.watershed_group_code, b.watershed_group_code) AS wsg,
          count(*) FILTER (WHERE a.len IS NOT NULL AND b.len IS NOT NULL) AS identical,
          count(*) FILTER (WHERE a.len IS NULL) AS before_only,
          count(*) FILTER (WHERE b.len IS NULL) AS after_only
     FROM b FULL JOIN a USING (watershed_group_code, blue_line_key,
                               downstream_route_measure, len)
    GROUP BY 1 ORDER BY 1", sb, sa, W))
wcsv(seg, "segments.csv")

# Re-cut stretches, by line: per-species accessible km before and after on
# the segments that are not identical.
sp <- c("bt", "ch", "cm", "co", "pk", "sk", "st", "wct", "rb", "gr")
acc_cols <- function(s) paste(sprintf(
  "round(sum(s.length_metre) FILTER (WHERE x.access_%1$s IN (1, 2))::numeric / 1000, 3) AS %1$s_%2$s",
  sp, s), collapse = ", ")
recut <- function(this, other, tag) q(sprintf(
  "SELECT s.watershed_group_code AS wsg, s.blue_line_key, %4$s
     FROM %1$s.streams s
     JOIN %1$s.streams_access x USING (id_segment, watershed_group_code)
    WHERE s.watershed_group_code IN (%3$s)
      AND NOT EXISTS (SELECT 1 FROM %2$s.streams o
                       WHERE o.watershed_group_code = s.watershed_group_code
                         AND o.blue_line_key = s.blue_line_key
                         AND o.downstream_route_measure = s.downstream_route_measure
                         AND round(o.length_metre::numeric, 3) = round(s.length_metre::numeric, 3))
    GROUP BY 1, 2", this, other, W, acc_cols(tag)))
rb <- recut(sb, sa, "before"); ra <- recut(sa, sb, "after")
rc <- merge(rb, ra, by = c("wsg", "blue_line_key"), all = TRUE)
wcsv(rc, "recut_lines.csv")
nonbt <- setdiff(sp, "bt")
coalesce0 <- function(v) ifelse(is.na(v), 0, v)
moved_other <- vapply(nonbt, function(s) {
  sum(abs(coalesce0(rc[[paste0(s, "_after")]]) - coalesce0(rc[[paste0(s, "_before")]])))
}, numeric(1))
# Other species' habitat on the re-cut lines: re-segmentation moves where a
# gradient test reads, so it can move; reported, not asserted.
hab_recut <- do.call(rbind, lapply(nonbt, function(s) {
  t <- paste0("streams_habitat_", s)
  got <- function(this, other) q(sprintf(
    "SELECT round(coalesce(sum(st.length_metre) FILTER (WHERE h.spawning), 0)::numeric, 1) AS spawning_m,
            round(coalesce(sum(st.length_metre) FILTER (WHERE h.rearing), 0)::numeric, 1) AS rearing_m
       FROM %1$s.streams st
       JOIN %1$s.%4$s h USING (id_segment, watershed_group_code)
      WHERE st.watershed_group_code IN (%3$s)
        AND NOT EXISTS (SELECT 1 FROM %2$s.streams o
                         WHERE o.watershed_group_code = st.watershed_group_code
                           AND o.blue_line_key = st.blue_line_key
                           AND o.downstream_route_measure = st.downstream_route_measure
                           AND round(o.length_metre::numeric, 3) = round(st.length_metre::numeric, 3))",
    this, other, W, t))
  if (!nrow(q(sprintf("SELECT 1 FROM information_schema.tables WHERE table_schema = '%s'
                         AND table_name = '%s'", sb, t)))) return(NULL)
  b <- got(sb, sa); a <- got(sa, sb)
  data.frame(species = s, spawning_m_before = b$spawning_m, spawning_m_after = a$spawning_m,
             rearing_m_before = b$rearing_m, rearing_m_after = a$rearing_m)
}))
wcsv(hab_recut, "recut_habitat_other_species.csv")
print(hab_recut)
cat(sprintf("[diff] re-cut lines: %d; other species' accessible km moved on them: %s\n",
            nrow(rc), paste(sprintf("%s %.3f", nonbt, moved_other), collapse = ", ")))
check(all(moved_other < 0.01), "on re-cut lines no other species' accessible km moves")

# 3. identical segments: no other species' value moves
same <- function(tbl, cols) {
  cmp <- paste(sprintf("b.%1$s IS DISTINCT FROM a.%1$s", cols), collapse = " OR ")
  q(sprintf(
    "WITH k AS (
       SELECT b.watershed_group_code, b.id_segment AS idb, a.id_segment AS ida
         FROM %1$s.streams b JOIN %2$s.streams a
           ON a.watershed_group_code = b.watershed_group_code
          AND a.blue_line_key = b.blue_line_key
          AND a.downstream_route_measure = b.downstream_route_measure
          AND round(a.length_metre::numeric, 3) = round(b.length_metre::numeric, 3)
        WHERE b.watershed_group_code IN (%3$s))
     SELECT count(*)::int AS n
       FROM k JOIN %1$s.%4$s b ON b.id_segment = k.idb AND b.watershed_group_code = k.watershed_group_code
              JOIN %2$s.%4$s a ON a.id_segment = k.ida AND a.watershed_group_code = k.watershed_group_code
      WHERE %5$s", sb, sa, W, tbl, cmp))$n
}
acc_other <- c(paste0("access_", nonbt), paste0("has_barriers_", nonbt, "_dnstr"),
               "has_barriers_anthropogenic_dnstr", "dam_dnstr_ind")
acc_other <- intersect(acc_other, q(sprintf(
  "SELECT column_name FROM information_schema.columns
    WHERE table_schema = '%s' AND table_name = 'streams_access'", sb))$column_name)
mc_other <- intersect(paste0("mapping_code_", nonbt), q(sprintf(
  "SELECT column_name FROM information_schema.columns
    WHERE table_schema = '%s' AND table_name = 'streams_mapping_code'", sb))$column_name)
n_acc <- same("streams_access", acc_other)
n_mc <- same("streams_mapping_code", mc_other)
check(n_acc == 0, sprintf("identical segments: other species' access unchanged (%d differ)", n_acc))
check(n_mc == 0, sprintf("identical segments: other species' mapping codes unchanged (%d differ)", n_mc))
hab_cols <- c("accessible", "spawning", "rearing", "lake_rearing", "wetland_rearing")
for (s in nonbt) {
  t <- paste0("streams_habitat_", s)
  cols <- intersect(hab_cols, q(sprintf(
    "SELECT column_name FROM information_schema.columns
      WHERE table_schema = '%s' AND table_name = '%s'", sb, t))$column_name)
  if (length(cols) == 0L) next
  n <- same(t, cols)
  check(n == 0, sprintf("identical segments: %s habitat unchanged (%d differ)", s, n))
}
n_bt_acc <- same("streams_access", "access_bt")
cat(sprintf("[diff] identical segments whose BT access moved: %d\n", n_bt_acc))

# 4. BT accessible km against the estimate
roll <- function(s) {
  r <- do.call(rbind, lapply(wsgs, function(w)
    as.data.frame(lnk_rollup_wsg(conn, aoi = w, species = "BT", schema = s))))
  r[, c("wsg", "accessible_km")]
}
kb <- roll(sb); ka <- roll(sa)
km <- merge(kb, ka, by = "wsg", suffixes = c("_before", "_after"))
km$measured_km <- as.numeric(km$accessible_km_after) - as.numeric(km$accessible_km_before)
open_len <- function(w, bars) q(gsub("\\bZZ\\b", zz, sprintf(
  "SELECT coalesce(sum(CASE WHEN EXISTS (
            SELECT 1 FROM ZZ.%2$s b WHERE b.wsg = %1$s AND b.wscode_ltree @> s.wscode_ltree
               AND fwa_upstream(b.blue_line_key, b.downstream_route_measure,
                     b.wscode_ltree, b.localcode_ltree, s.blue_line_key,
                     s.downstream_route_measure + 0.01, s.wscode_ltree,
                     s.localcode_ltree, false, 0.001))
          THEN 0 ELSE least(s.upstream_route_measure,
            coalesce((SELECT min(b.downstream_route_measure) FROM ZZ.%2$s b
                       WHERE b.wsg = %1$s AND b.blue_line_key = s.blue_line_key
                         AND b.downstream_route_measure >= s.downstream_route_measure
                         AND b.downstream_route_measure < s.upstream_route_measure),
                     s.upstream_route_measure)) - s.downstream_route_measure END), 0) / 1000 AS km
     FROM whse_basemapping.fwa_stream_networks_sp s
    WHERE s.watershed_group_code = %1$s AND s.localcode_ltree IS NOT NULL
      AND s.edge_type != 6010 AND s.fwa_watershed_code NOT LIKE '999%%'",
  .lnk_quote_literal(w), bars)))$km
km$estimate_km <- vapply(km$wsg, function(w)
  open_len(w, "a_s_after") - open_len(w, "a_s_before"), numeric(1))
km$diff_pct <- round(100 * (km$measured_km - km$estimate_km) /
                       pmax(km$estimate_km, 1e-9), 2)
print(km)
wcsv(km, "bt_accessible_km.csv")
tot_m <- sum(km$measured_km); tot_e <- sum(km$estimate_km)
check(abs(tot_m - tot_e) <= 0.01 * tot_e,
      sprintf("BT accessible km gained %.2f against the estimate %.2f (within 1 %%)", tot_m, tot_e))

# 5. the run log
lg <- q(sprintf("SELECT config_hash, count(*)::int AS n FROM %s.log_parameters_barrier_lifts
                  GROUP BY 1", sa))
print(lg)
check(nrow(lg) >= 1 && all(lg$n == 1),
      "log_parameters_barrier_lifts: one row per config_hash")

if (length(fails)) stop("checks failed:\n", paste(fails, collapse = "\n"), call. = FALSE)
cat("[diff] all checks pass\n")
