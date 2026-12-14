# measure.R: #598, what default_minimal_mad changes against default_minimal,
# read from the two scratch schemas run.sh builds (zz598_minimal,
# zz598_minimal_mad) on the local fwapg.
#   R_LIBS=<lib with fresh at link's floor> Rscript data-raw/logs/minimal_wet_598/measure.R
# Writes, beside this script:
#   segments.csv  per group: segments per arm and how many differ by line and measures
#   log.csv       each group's newest log row per arm (discharge and tokens)
#   wet_load.csv  the wet load each build read (log_input.table_comment)
#   tiers.csv     edge 1250 segments and km per mad_m3s_source tier, as the export joins it
#   km.csv        accessible, spawning and rearing km per species per arm
#   filled_km.csv spawning and rearing km on edge 1250 segments the fill valued, per arm
#   km_change.csv spawning and rearing change per species, beside #389's (from the CSVs only)
suppressMessages(pkgload::load_all(quiet = TRUE))
here <- "data-raw/logs/minimal_wet_598"
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
on.exit(DBI::dbDisconnect(conn), add = TRUE)
q <- function(sql) DBI::dbGetQuery(conn, sql)
arms <- c(default_minimal = "zz598_minimal", default_minimal_mad = "zz598_minimal_mad")
wsgs <- c("BULK", "PARS")
w_in <- paste0("'", wsgs, "'", collapse = ", ")

# 1. Segments: the cut reads no discharge, so every segment should match by
#    line and measures (never id_segment alone, though here it should match too).
seg <- q(sprintf("
  WITH a AS (SELECT watershed_group_code w, id_segment, linear_feature_id,
                    round(downstream_route_measure::numeric, 3) dm,
                    round(upstream_route_measure::numeric, 3) um
               FROM %s.streams WHERE watershed_group_code IN (%s)),
       b AS (SELECT watershed_group_code w, id_segment, linear_feature_id,
                    round(downstream_route_measure::numeric, 3) dm,
                    round(upstream_route_measure::numeric, 3) um
               FROM %s.streams WHERE watershed_group_code IN (%s))
  SELECT coalesce(a.w, b.w) AS wsg,
         count(a.id_segment) AS n_minimal, count(b.id_segment) AS n_minimal_mad,
         count(*) FILTER (WHERE a.id_segment IS NULL OR b.id_segment IS NULL)
           AS n_unmatched,
         count(*) FILTER (WHERE a.id_segment <> b.id_segment) AS n_id_differs
    FROM a FULL JOIN b
      ON a.w = b.w AND a.linear_feature_id = b.linear_feature_id
     AND a.dm = b.dm AND a.um = b.um
   GROUP BY 1 ORDER BY 1", arms[[1]], w_in, arms[[2]], w_in))
print(seg)
utils::write.csv(seg, file.path(here, "segments.csv"), row.names = FALSE)

# 2. Each group's newest log row per arm, and the wet load it read.
lg <- do.call(rbind, lapply(names(arms), function(b) {
  r <- q(sprintf("
    SELECT DISTINCT ON (watershed_group_code) '%s' AS bundle, watershed_group_code,
           run_id, link_sha, link_dirty, fresh_version, config_name,
           discharge_source, discharge_fill, discharge_lines,
           discharge_lines_no_flow, token_cut, token_acc, token_grad, token_flow
      FROM %s.log WHERE watershed_group_code IN (%s)
     ORDER BY watershed_group_code, date_start DESC", b, arms[[b]], w_in))
  r
}))
print(lg)
utils::write.csv(lg, file.path(here, "log.csv"), row.names = FALSE)
wl <- do.call(rbind, lapply(names(arms), function(b) {
  q(sprintf("
    SELECT '%s' AS bundle, l.watershed_group_code, i.table_name, i.table_comment
      FROM %s.log_input i JOIN %s.log l USING (run_id)
     WHERE i.table_name LIKE 'discharge.%%' AND l.run_id IN (%s)",
    b, arms[[b]], arms[[b]],
    paste0("'", lg$run_id[lg$bundle == b], "'", collapse = ", ")))
}))
print(wl)
utils::write.csv(wl, file.path(here, "wet_load.csv"), row.names = FALSE)

# 3. Edge 1250 segments per tier, from the discharge relation each run logged
#    (source and fill), joined by linear_feature_id as the export joins it
#    (mad_m3s is not persisted).
tiers <- do.call(rbind, lapply(names(arms), function(b) {
  do.call(rbind, lapply(wsgs, function(w) {
    row <- lg[lg$bundle == b & lg$watershed_group_code == w, ]
    rel <- .lnk_discharge_sql(w, fill = isTRUE(row$discharge_fill),
                              source = row$discharge_source)
    q(sprintf("
      SELECT '%s' AS bundle, s.watershed_group_code AS wsg,
             coalesce(d.mad_m3s_source, 'none') AS tier,
             count(*) AS n_segments, round(sum(s.length_metre)::numeric / 1000, 2) AS km
        FROM %s.streams s LEFT JOIN %s d USING (linear_feature_id)
       WHERE s.watershed_group_code = '%s' AND s.edge_type = 1250
       GROUP BY 1, 2, 3 ORDER BY 1, 2, 3", b, arms[[b]], rel, w))
  }))
}))
print(tiers)
utils::write.csv(tiers, file.path(here, "tiers.csv"), row.names = FALSE)

# 4. km per species per arm (lnk_rollup_wsg()'s defaults: rearing leaves lake
#    connection lines out, #319).
km <- do.call(rbind, lapply(names(arms), function(b) {
  cfg <- lnk_config(b)
  ld <- suppressWarnings(lnk_load_overrides(cfg))
  do.call(rbind, lapply(wsgs, function(w) {
    r <- lnk_rollup_wsg(conn, w, lnk_pipeline_species(cfg, ld, w),
                        schema = arms[[b]])
    r$bundle <- b
    r
  }))
}))
cols <- intersect(c("species", "wsg", "bundle", "accessible_km", "spawning_km",
                    "rearing_km"), names(km))
km <- km[order(km$species, km$wsg, match(km$bundle, names(arms))), cols]
print(km)
utils::write.csv(km, file.path(here, "km.csv"), row.names = FALSE)

# 5. Spawning and rearing km on the edge 1250 segments the fill valued (the
#    mad arm's filled tiers), in each arm: the fill reached classification
#    where the mad arm holds habitat there.
mad_row <- lg[lg$bundle == "default_minimal_mad", ]
fk <- list()
for (w in wsgs) {
  rel <- .lnk_discharge_sql(w, fill = TRUE, source = "wet")
  sp <- lnk_pipeline_species(lnk_config("default_minimal_mad"),
                             suppressWarnings(lnk_load_overrides(
                               lnk_config("default_minimal_mad"))), w)
  for (s in tolower(sp)) {
    for (b in names(arms)) {
      tbl <- sprintf("%s.streams_habitat_%s", arms[[b]], s)
      if (!DBI::dbExistsTable(conn, DBI::Id(schema = arms[[b]],
                                            table = paste0("streams_habitat_", s))))
        next
      fk[[length(fk) + 1L]] <- q(sprintf("
        SELECT '%s' AS bundle, '%s' AS wsg, '%s' AS species,
               count(*) AS n_filled_segments,
               round(coalesce(sum(st.length_metre) FILTER (WHERE h.spawning), 0)::numeric / 1000, 2) AS spawning_km,
               round(coalesce(sum(st.length_metre) FILTER (WHERE h.rearing), 0)::numeric / 1000, 2) AS rearing_km
          FROM %s.streams st
          JOIN %s d USING (linear_feature_id)
          JOIN %s h ON h.id_segment = st.id_segment
                   AND h.watershed_group_code = st.watershed_group_code
         WHERE st.watershed_group_code = '%s' AND st.edge_type = 1250
           AND d.mad_m3s_source LIKE 'fill_%%'",
        b, w, toupper(s), arms[[b]], rel, tbl, w))
    }
  }
}
fk <- do.call(rbind, fk)
print(fk)
utils::write.csv(fk, file.path(here, "filled_km.csv"), row.names = FALSE)

# 6. Spawning and rearing change per species, beside #389's default to
#    default_mad change on the full network (data-raw/logs/default_mad_389/
#    km.csv; CH and GR values moved since those builds, #583). Reads only CSVs.
km_change <- function(km, a, b) {
  x <- km[km$bundle == a, ]
  y <- km[km$bundle == b, ]
  m <- merge(x, y, by = c("species", "wsg"), suffixes = c(".a", ".b"))
  do.call(rbind, lapply(c("spawning_km", "rearing_km"), function(col) {
    va <- suppressWarnings(as.numeric(m[[paste0(col, ".a")]]))
    vb <- suppressWarnings(as.numeric(m[[paste0(col, ".b")]]))
    data.frame(species = m$species, wsg = m$wsg, metric = col,
               pct = ifelse(is.na(va) | is.na(vb) | va == 0, NA,
                            round(100 * (vb - va) / va, 1)))
  }))
}
new <- km_change(utils::read.csv(file.path(here, "km.csv")),
                 "default_minimal", "default_minimal_mad")
old <- km_change(utils::read.csv("data-raw/logs/default_mad_389/km.csv"),
                 "default", "default_mad")
kc <- merge(new, old, by = c("species", "wsg", "metric"), all.x = TRUE,
            suffixes = c("_minimal_mad_vs_minimal", "_default_mad_vs_default_389"))
kc <- kc[order(kc$species, kc$wsg, match(kc$metric, c("spawning_km", "rearing_km"))), ]
print(kc)
utils::write.csv(kc, file.path(here, "km_change.csv"), row.names = FALSE)
