#!/usr/bin/env Rscript
# count_province.R — the FWA lines that cross one of `default`'s flow limits
# between the flow built on 2026-10-24 and the one loaded now (link#687).
#   Rscript count_province.R --share=i/n [--wsgs=A,B]
# Per group the annual pick is read from each table and filled as a build with
# `discharge_source: wet` and `discharge_fill: true` fills it. A line is inside
# a species' limits when min <= flow <= max of its spawning or rearing
# columns; only species the group models are counted. This is the flow test
# alone: slope, access and edge type are not applied, so it bounds the change
# in habitat and does not measure it. Lines are split by whether the published
# flow was corrected to the segment's own area (`area_source =
# 'mainflow_tree'` on the picked annual row) or not.
suppressPackageStartupMessages({library(DBI); pkgload::load_all(quiet = TRUE)})
a <- commandArgs(TRUE)
opt <- function(n, d = "") { h <- grep(sprintf("^--%s=", n), a, value = TRUE); if (length(h)) sub(sprintf("^--%s=", n), "", h[1]) else d }
sh <- as.integer(strsplit(opt("share", "1/1"), "/")[[1]])
D <- "data-raw/logs/wet_reload_687"; NEW <- "discharge.fwa_v1_segment_monthly"; OLD <- "discharge.fwa_v1_segment_monthly_20261024"
conn <- dbConnect(RPostgres::Postgres(), host = "localhost", port = 5432L, dbname = "fwapg", user = "postgres", password = "postgres", bigint = "numeric")
invisible(dbExecute(conn, "SET client_min_messages = warning"))
cfg <- lnk_config("default_mad"); loaded <- lnk_load_overrides(cfg)
lim <- utils::read.csv("inst/extdata/configs/default/parameters_habitat_thresholds.csv")
wsgs <- dbGetQuery(conn, "SELECT watershed_group_code w FROM fresh_default.streams GROUP BY 1 ORDER BY count(*) DESC, 1")$w
wsgs <- wsgs[(seq_along(wsgs) - 1L) %% sh[2] == sh[1] - 1L]
if (nzchar(opt("wsgs"))) wsgs <- intersect(wsgs, strsplit(opt("wsgs"), ",")[[1]])
out <- list(); flow <- list()
for (w in wsgs) {
  s <- .lnk_discharge_sql(w, fill = TRUE, source = "wet"); stopifnot(grepl(NEW, s, fixed = TRUE))
  for (side in c("new", "old")) {
    dbExecute(conn, sprintf("DROP TABLE IF EXISTS pg_temp.f_%s", side))
    dbExecute(conn, sprintf("CREATE TEMP TABLE f_%s AS SELECT linear_feature_id, mad_m3s, mad_m3s_source FROM %s d", side,
                            if (side == "new") s else gsub(NEW, OLD, s, fixed = TRUE)))
  }
  dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.j")
  dbExecute(conn, sprintf("CREATE TEMP TABLE j AS
    SELECT s.linear_feature_id, s.length_metre / 1000 AS km, o.mad_m3s::float8 AS q_old, n.mad_m3s::float8 AS q_new,
           coalesce(a.area_source = 'mainflow_tree', false) AS corrected
      FROM whse_basemapping.fwa_stream_networks_sp s
      LEFT JOIN f_old o USING (linear_feature_id) LEFT JOIN f_new n USING (linear_feature_id)
      LEFT JOIN (SELECT linear_feature_id, area_source FROM %s WHERE scenario = 'historical' AND month = 0 AND pick) a USING (linear_feature_id)
     WHERE s.watershed_group_code = '%s'", NEW, w))
  n <- dbGetQuery(conn, "SELECT count(*) n, count(DISTINCT linear_feature_id) u FROM j"); stopifnot(n$n == n$u)
  flow[[w]] <- cbind(wsg = w, dbGetQuery(conn, "SELECT corrected, count(*) n_lines, count(q_old) n_old, count(q_new) n_new,
      count(*) FILTER (WHERE q_old IS DISTINCT FROM q_new) n_differ, count(*) FILTER (WHERE q_new < q_old) n_down, count(*) FILTER (WHERE q_new > q_old) n_up,
      count(*) FILTER (WHERE abs(q_new / nullif(q_old, 0) - 1) > 0.05) n_over5, count(*) FILTER (WHERE abs(q_new / nullif(q_old, 0) - 1) > 0.25) n_over25,
      percentile_cont(0.5) WITHIN GROUP (ORDER BY q_new / nullif(q_old, 0) - 1) median_change FROM j GROUP BY 1"))
  for (sp in lnk_pipeline_species(cfg, loaded, w)) for (st in c("spawn", "rear")) {
    i <- match(sp, lim$species_code); lo <- lim[[paste0(st, "_mad_min")]][i]; hi <- lim[[paste0(st, "_mad_max")]][i]
    if (is.na(i) || is.na(lo) || is.na(hi)) next
    out[[length(out) + 1L]] <- cbind(wsg = w, species = sp, stage = st, dbGetQuery(conn, sprintf(
      "WITH t AS (SELECT km, corrected, coalesce(q_old >= %1$s AND q_old <= %2$s, false) o, coalesce(q_new >= %1$s AND q_new <= %2$s, false) n FROM j)
       SELECT corrected, count(*) FILTER (WHERE o) n_in_old, count(*) FILTER (WHERE n) n_in_new, count(*) FILTER (WHERE o AND NOT n) n_leave,
              count(*) FILTER (WHERE n AND NOT o) n_enter, coalesce(sum(km) FILTER (WHERE o AND NOT n), 0) km_leave,
              coalesce(sum(km) FILTER (WHERE n AND NOT o), 0) km_enter FROM t GROUP BY 1", format(lo, digits = 15), format(hi, digits = 15))))
  }
}
utils::write.csv(do.call(rbind, out), file.path(D, sprintf("province_limits_%d.csv", sh[1])), row.names = FALSE)
utils::write.csv(do.call(rbind, flow), file.path(D, sprintf("province_flow_%d.csv", sh[1])), row.names = FALSE)
cat("share", opt("share", "1/1"), "done:", length(wsgs), "groups\n")
