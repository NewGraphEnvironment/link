#!/usr/bin/env Rscript
# data-raw/wsg_vignette_data.R
#
# Generic — runs for any BC watershed group. Set `aoi` below; every output
# path is namespaced by `stub <- tolower(aoi)`, so re-pointing at another
# study area is a one-line edit (matches the flooded package's
# data-raw/wsg_vignette_data.R).
#
# Generates the cached artifacts that back vignettes/pars-habitat-connectivity.Rmd.
# Runs ONCE locally. pkgdown CI has no Postgres and no bcfp snapshot, so the
# vignette only *loads* these artifacts — it never touches a database at
# build time. This is the flooded data-gen pattern, not the .Rmd.orig
# pre-knit pattern (which breaks bookdown figure numbering).
#
# Produces (inst/vignette-data/):
#   <stub>.gpkg        layers: aoi (WSG boundary), streams_bt (the bcfishpass
#                      config's segments carrying a mapping_code_bt, from
#                      `fresh`), streams_gr (the default config's segments
#                      carrying a mapping_code_gr, from `fresh_default`),
#                      waterbodies (lakes + rivers + manmade), named_streams,
#                      plus the basemapping context layers reserves, parks,
#                      roads, railways
#   <stub>_parity.rds  tunnel-free per-species mapping_code parity
#                      (lnk_compare_mapping_code vs the local bcfp snapshot)
#   <stub>_overlap.rds km of the grayling network, of the bull-trout network,
#                      and of grayling network no bull-trout segment overlaps
#   <stub>_tuned.gpkg  bull trout under `default` and `default_tuned` in one
#                      sub-basin (`tuned_basin`): layers basin (its outline),
#                      streams (each segment's spawning and rearing flag under
#                      both bundles), waterbodies
#   <stub>_tuned.rds   bull-trout spawning and rearing km under both bundles,
#                      for the group and the sub-basin, with the build they
#                      came from
#
# The `default` / `default_tuned` comparison reads one build that classified
# both bundles on ONE segmentation (data-raw/habitat_variants_build.R, a
# bundle variant: `tuned_schemas` below), so its segments match one to one.
#
# Each config keeps its own segments (link#390): the two schemas break streams
# at different places once their configs differ, so nothing joins them on
# id_segment. The one cross-config number, the grayling km with no bull-trout
# classification, joins by measure overlap per blue_line_key, as
# data-raw/habitat_diff_segments.R does.
#
# TWO data sources (mirrors flooded / the Peace 2025 report appendix):
#   * MODEL STATE + FWA — local fwapg (localhost:5432). The #175 study-area
#     run persisted PARS to `fresh` (bcfishpass config) + `fresh_default`
#     (default config) DS-first (most-downstream WSG first) so cross-WSG
#     `;DAM` tokens are correct. READ it; do not recompute (a standalone
#     single-WSG re-run would diverge on those segments).
#   * CONTEXT BASEMAPPING — the db_newgraph full catalog via
#     lnk_db_conn() (PG_*_SHARE: the 63333 tunnel, dbname `bcfishpass`). reserves
#     (whse_admin_boundaries), parks (whse_tantalis), roads + railways
#     (whse_basemapping.transport_line / gba_railway_tracks_sp) are not in
#     the FWA-only local subset. These are the same `fetch_layer` queries
#     flooded uses. If the tunnel is down, the context layers already in
#     <stub>.gpkg are carried forward unchanged (and said so); with no gpkg
#     to carry from, they are skipped. Bring the tunnel up to refresh them
#     — see soul/skills/db-newgraph.
#
# Usage: LNK_LOAD=loadall Rscript data-raw/wsg_vignette_data.R

suppressPackageStartupMessages({
  if (identical(Sys.getenv("LNK_LOAD"), "loadall")) {
    pkgload::load_all(quiet = TRUE)
  } else {
    library(link)
  }
  library(DBI)
  library(RPostgres)
  library(sf)
})

aoi      <- "PARS"
stub     <- tolower(aoi)
out_dir  <- "inst/vignette-data"
gpkg     <- file.path(out_dir, paste0(stub, ".gpkg"))
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)

# local fwapg — model state (fresh / fresh_default) + FWA base layers
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")

cfg_bcfp <- lnk_config("bcfishpass")             # persists to `fresh`

# --- model-state guard — read the authoritative #175 persist, do not recompute
persisted <- function(schema) {
  q <- sprintf(
    "SELECT count(*)::int n FROM %s.streams_mapping_code WHERE watershed_group_code = %s",
    schema, DBI::dbQuoteLiteral(conn, aoi))
  DBI::dbGetQuery(conn, q)$n > 0L
}
if (!persisted("fresh") || !persisted("fresh_default")) {
  stop(aoi, " not persisted in `fresh` and/or `fresh_default`. Run the #175 ",
       "study-area pipeline DS-first before generating vignette data — a ",
       "standalone re-run here would miss cross-WSG `;DAM` tokens. The ",
       "modelling invocation, for reference:\n",
       "  loaded <- lnk_load_overrides(cfg_bcfp)\n",
       "  lnk_pipeline_run(conn, aoi = '", aoi, "', cfg = cfg_bcfp, loaded = loaded,\n",
       "                   schema = 'working_", stub, "', mapping_code = TRUE)\n",
       "  # and likewise for the default config into fresh_default",
       call. = FALSE)
}
message("[wsg_vignette_data] authoritative ", aoi, " state present in fresh + fresh_default")

# --- tunnel-free parity (BT is the only bcfp-config species in the Peace) -----
parity <- lnk_compare_mapping_code(conn, aoi = aoi, cfg = cfg_bcfp)
saveRDS(parity, file.path(out_dir, paste0(stub, "_parity.rds")))
message("[wsg_vignette_data] parity rows: ", nrow(parity),
        " (median match_pct = ", stats::median(parity$match_pct, na.rm = TRUE), ")")

# --- accessible / spawning / rearing km parity (BT, tunnel-free; link#226) ----
# link side = the #221 roll-up; bcfp side = the fresh.streams_vw_bcfp reference
# with the IN (1,2) predicate (bcfp codes access/spawn/rear 0/1/2/3, so a bare
# `= 1` under-counts). Same computation as the #223 proof
# (data-raw/parity_crosssection.R). accessible_km is the #223 target and matches
# exactly; spawning/rearing agree within habitat-methodology tolerance. Rearing
# leaves lake connection lines (edge 1450 in a lake/reservoir polygon) out on
# both sides, by the predicate lnk_rollup_wsg()'s default uses (link#317, #319).
metrics_km <- c("accessible_km", "spawning_km", "rearing_km")
acc_link <- lnk_rollup_wsg(conn, aoi = aoi, species = "BT", schema = "fresh")
acc_bcfp <- DBI::dbGetQuery(conn, sprintf(
  "SELECT
     round((coalesce(sum(length_metre) FILTER (WHERE access_bt   IN (1,2)),0)/1000)::numeric,2) AS accessible_km,
     round((coalesce(sum(length_metre) FILTER (WHERE spawning_bt IN (1,2)),0)/1000)::numeric,2) AS spawning_km,
     round((coalesce(sum(length_metre) FILTER (WHERE rearing_bt  IN (1,2) AND NOT %s),0)/1000)::numeric,2) AS rearing_km
   FROM fresh.streams_vw_bcfp s %s WHERE s.watershed_group_code = %s",
  link:::.lnk_sql_lake_connection(), link:::.lnk_sql_waterbody_join(),
  DBI::dbQuoteLiteral(conn, aoi)))
.link_v <- as.numeric(unlist(acc_link[1, metrics_km]))
.bcfp_v <- as.numeric(unlist(acc_bcfp[1, metrics_km]))
accessible <- data.frame(
  metric   = c("accessible", "spawning", "rearing"),
  link_km  = .link_v,
  bcfp_km  = .bcfp_v,
  diff_pct = ifelse(.bcfp_v == 0, NA_real_, round(100 * (.link_v - .bcfp_v) / .bcfp_v, 2)),
  stringsAsFactors = FALSE)
saveRDS(accessible, file.path(out_dir, paste0(stub, "_accessible.rds")))
message("[wsg_vignette_data] accessible km (link|bcfp|diff%): ",
        paste(sprintf("%s %.1f|%.1f|%+.2f", accessible$metric, accessible$link_km,
                      accessible$bcfp_km, accessible$diff_pct), collapse = "  "))

# --- bull trout under default and default_tuned, one segmentation ----------
# The variants build of link#480 (data-raw/logs/default_tuned_480/), where both
# were classified on one base's segments. `default_tuned` is that build's.
# `default` is `default_bt1349`, classified there later: `default` as that
# commit had it with bull trout's rearing gradient at 0.1349, the one bull
# trout cell that has moved since (link#697;
# data-raw/logs/bull_trout_default_697/pars_480/). The schemas are scratch;
# the rds records each side's build (config, link sha, schema) so the cache
# says where it came from.
tuned_schemas <- c(default = "score480_default_bt1349",
                   default_tuned = "score480_default_tuned")
tuned_configs <- c(default = "default_bt1349", default_tuned = "default_tuned")
tuned_basin   <- c(name = "Table River", wscode = "200.948755.936902.444931")
sp_tuned      <- "bt"

prov <- do.call(rbind, lapply(names(tuned_schemas), function(cf) {
  x <- DBI::dbGetQuery(conn, sprintf(
    "SELECT config_name, link_sha, link_version, date_end
       FROM %s.log WHERE watershed_group_code = %s AND date_end IS NOT NULL
      ORDER BY date_start DESC LIMIT 1", tuned_schemas[[cf]], DBI::dbQuoteLiteral(conn, aoi)))
  stopifnot(nrow(x) == 1L, identical(x$config_name, tuned_configs[[cf]]))
  cbind(schema = tuned_schemas[[cf]], x)
}))
# one segmentation: the variant's streams are the base's, segment for segment
n_seg <- vapply(tuned_schemas, function(sc) {
  DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*)::int n FROM %s.streams WHERE watershed_group_code = %s",
    sc, DBI::dbQuoteLiteral(conn, aoi)))$n
}, integer(1))
stopifnot(length(unique(n_seg)) == 1L)

q_tuned <- sprintf(
  "SELECT s.id_segment, s.wscode_ltree <@ %3$s::ltree AS in_basin, s.length_metre,
          a.spawning AS spawn_default, a.rearing AS rear_default,
          b.spawning AS spawn_tuned,   b.rearing AS rear_tuned, s.geom
     FROM %1$s.streams s
     JOIN %1$s.streams_habitat_%4$s a USING (id_segment, watershed_group_code)
     JOIN %2$s.streams_habitat_%4$s b USING (id_segment, watershed_group_code)
     JOIN %2$s.streams t USING (id_segment, watershed_group_code)
    WHERE s.watershed_group_code = %5$s
      AND t.blue_line_key = s.blue_line_key
      AND t.downstream_route_measure = s.downstream_route_measure",
  tuned_schemas[["default"]], tuned_schemas[["default_tuned"]],
  DBI::dbQuoteLiteral(conn, tuned_basin[["wscode"]]), sp_tuned,
  DBI::dbQuoteLiteral(conn, aoi))
tuned <- sf::st_read(conn, query = q_tuned, quiet = TRUE)
stopifnot(nrow(tuned) == n_seg[[1]])
km_of <- function(x) {
  data.frame(
    spawning_default = sum(x$length_metre[x$spawn_default]) / 1000,
    spawning_tuned   = sum(x$length_metre[x$spawn_tuned]) / 1000,
    rearing_default  = sum(x$length_metre[x$rear_default]) / 1000,
    rearing_tuned    = sum(x$length_metre[x$rear_tuned]) / 1000)
}
tuned_km <- rbind(cbind(area = aoi, km_of(tuned)),
                  cbind(area = tuned_basin[["name"]], km_of(tuned[tuned$in_basin, ])))
saveRDS(list(km = tuned_km, species = toupper(sp_tuned), basin = tuned_basin,
             builds = prov),
        file.path(out_dir, paste0(stub, "_tuned.rds")))
message("[wsg_vignette_data] ", toupper(sp_tuned), " km default | default_tuned: ",
        paste(sprintf("%s spawning %.1f|%.1f, rearing %.1f|%.1f", tuned_km$area,
                      tuned_km$spawning_default, tuned_km$spawning_tuned,
                      tuned_km$rearing_default, tuned_km$rearing_tuned), collapse = "; "))

basin_streams <- tuned[tuned$in_basin, c("id_segment", "spawn_default", "rear_default",
                                         "spawn_tuned", "rear_tuned")]
basin_streams <- sf::st_zm(basin_streams, drop = TRUE)
basin_streams <- sf::st_simplify(basin_streams, dTolerance = 5, preserveTopology = FALSE)
basin_streams <- basin_streams[!sf::st_is_empty(basin_streams), ]
basin <- sf::st_read(conn, query = sprintf(
  "SELECT %s::text AS name, ST_Union(geom) AS geom
     FROM whse_basemapping.fwa_watersheds_poly
    WHERE watershed_group_code = %s AND wscode_ltree <@ %s::ltree",
  DBI::dbQuoteLiteral(conn, tuned_basin[["name"]]), DBI::dbQuoteLiteral(conn, aoi),
  DBI::dbQuoteLiteral(conn, tuned_basin[["wscode"]])), quiet = TRUE)
basin <- sf::st_simplify(sf::st_zm(basin, drop = TRUE), dTolerance = 20)
basin_wb <- sf::st_read(conn, query = sprintf(
  "SELECT w.geom FROM whse_basemapping.fwa_lakes_poly w
    WHERE w.watershed_group_code = %1$s AND w.wscode_ltree <@ %2$s::ltree
   UNION ALL
   SELECT w.geom FROM whse_basemapping.fwa_rivers_poly w
    WHERE w.watershed_group_code = %1$s AND w.wscode_ltree <@ %2$s::ltree",
  DBI::dbQuoteLiteral(conn, aoi), DBI::dbQuoteLiteral(conn, tuned_basin[["wscode"]])),
  quiet = TRUE)
tuned_gpkg <- file.path(out_dir, paste0(stub, "_tuned.gpkg"))
if (file.exists(tuned_gpkg)) unlink(tuned_gpkg)
sf::st_write(basin, tuned_gpkg, layer = "basin", quiet = TRUE)
sf::st_write(basin_streams, tuned_gpkg, layer = "streams", quiet = TRUE, append = TRUE)
if (nrow(basin_wb) > 0L) {
  sf::st_write(sf::st_zm(basin_wb, drop = TRUE), tuned_gpkg, layer = "waterbodies",
               quiet = TRUE, append = TRUE)
}

# --- spatial layers -----------------------------------------------------------
aoi_lit <- DBI::dbQuoteLiteral(conn, aoi)

# WSG boundary
q_boundary <- sprintf(
  "SELECT watershed_group_code, watershed_group_name, geom
     FROM whse_basemapping.fwa_watershed_groups_poly
    WHERE watershed_group_code = %s", aoi_lit)
boundary <- sf::st_read(conn, query = q_boundary, quiet = TRUE)

# Streams, one layer per config, each on its own schema's segments: the
# bcfishpass config's bull-trout token (`fresh`) and the default config's
# grayling token (`fresh_default`). Only classified segments are kept.
streams_of <- function(schema, sp) {
  col <- paste0("mapping_code_", tolower(sp))
  q <- sprintf(
    "SELECT s.id_segment, s.blue_line_key, s.downstream_route_measure,
            s.length_metre, mc.%1$s, s.geom
       FROM %2$s.streams s
       JOIN %2$s.streams_mapping_code mc
         ON mc.id_segment = s.id_segment
        AND mc.watershed_group_code = s.watershed_group_code
      WHERE s.watershed_group_code = %3$s
        AND NULLIF(mc.%1$s, '') IS NOT NULL", col, schema, aoi_lit)
  x <- sf::st_read(conn, query = q, quiet = TRUE)
  # ship-small: drop Z/M, simplify centerlines (~15 m is invisible at WSG scale)
  x <- sf::st_zm(x, drop = TRUE)
  x <- sf::st_simplify(x, dTolerance = 15, preserveTopology = FALSE)
  x[!sf::st_is_empty(x), ]
}
streams_bt <- streams_of("fresh", "BT")
streams_gr <- streams_of("fresh_default", "GR")

# Grayling km that no bull-trout segment overlaps, by measure overlap per
# blue_line_key on the full (unsimplified) segments. A piece under 1 cm is
# dropped: within one schema a segment's top can overshoot the next one's
# start by a few millimetres (FWA), and the sliver would pair reaches across
# a break (data-raw/habitat_diff_segments.R).
overlap <- DBI::dbGetQuery(conn, sprintf(
  "WITH bt AS (
     SELECT s.blue_line_key, s.downstream_route_measure AS ds,
            s.downstream_route_measure + s.length_metre AS us
       FROM fresh.streams s
       JOIN fresh.streams_mapping_code mc
         ON mc.id_segment = s.id_segment
        AND mc.watershed_group_code = s.watershed_group_code
      WHERE s.watershed_group_code = %1$s
        AND NULLIF(mc.mapping_code_bt, '') IS NOT NULL),
   gr AS (
     SELECT s.id_segment, s.blue_line_key, s.downstream_route_measure AS ds,
            s.downstream_route_measure + s.length_metre AS us
       FROM fresh_default.streams s
       JOIN fresh_default.streams_mapping_code mc
         ON mc.id_segment = s.id_segment
        AND mc.watershed_group_code = s.watershed_group_code
      WHERE s.watershed_group_code = %1$s
        AND NULLIF(mc.mapping_code_gr, '') IS NOT NULL),
   ov AS (
     SELECT g.id_segment, sum(least(g.us, b.us) - greatest(g.ds, b.ds)) AS m
       FROM gr g JOIN bt b
         ON b.blue_line_key = g.blue_line_key
        AND least(g.us, b.us) - greatest(g.ds, b.ds) >= 0.01
      GROUP BY g.id_segment)
   SELECT (SELECT sum(us - ds) FROM gr) / 1000 AS gr_km,
          (SELECT sum(us - ds) FROM bt) / 1000 AS bt_km,
          (SELECT sum(greatest(g.us - g.ds - coalesce(ov.m, 0), 0))
             FROM gr g LEFT JOIN ov USING (id_segment)) / 1000 AS gr_only_km",
  aoi_lit))
stopifnot(nrow(overlap) == 1L, overlap$gr_only_km >= 0,
          overlap$gr_only_km <= overlap$gr_km)
saveRDS(overlap, file.path(out_dir, paste0(stub, "_overlap.rds")))
message(sprintf("[wsg_vignette_data] km: grayling %.1f, bull trout %.1f, grayling with no bull trout %.1f",
                overlap$gr_km, overlap$bt_km, overlap$gr_only_km))

# Waterbodies: lakes + rivers + manmade within the WSG, one layer
wb_one <- function(tbl) {
  q <- sprintf(
    "SELECT geom FROM whse_basemapping.%s WHERE watershed_group_code = %s",
    tbl, aoi_lit)
  x <- sf::st_read(conn, query = q, quiet = TRUE)
  if (nrow(x)) x$kind <- sub("^fwa_(.*)_poly$", "\\1", tbl)
  x
}
wb_tables <- c("fwa_lakes_poly", "fwa_rivers_poly", "fwa_manmade_waterbodies_poly")
wb_layers <- Filter(function(z) nrow(z) > 0, lapply(wb_tables, wb_one))

# Named streams (labels) — FWA, present in the local subset
q_named <- sprintf(
  "SELECT gnis_name, blue_line_key, stream_order, geom
     FROM whse_basemapping.fwa_named_streams
    WHERE watershed_group_code = %s", aoi_lit)
named_streams <- sf::st_read(conn, query = q_named, quiet = TRUE)
named_streams <- sf::st_zm(named_streams, drop = TRUE)

# --- context basemapping from the db_newgraph full catalog (63333) ------------
# reserves / parks / roads / railways are absent from the FWA-only local
# subset. Pull them the way flooded + the Peace report do. The PG_*_SHARE
# values are passed as arguments: lnk_db_conn() reads PG* before PG_*_SHARE
# (as fresh::frs_db_conn() does, #288), which on a machine with both set is the
# local fwapg, not the tunnel this needs (#286).
boundary_wkt <- sf::st_as_text(sf::st_union(sf::st_geometry(boundary)))
intersect_clause <- function(geom_col = "geom") {
  sprintf("ST_Intersects(%s, ST_GeomFromText('%s', 3005))", geom_col, boundary_wkt)
}

share <- Sys.getenv(c("PG_DB_SHARE", "PG_HOST_SHARE", "PG_PORT_SHARE",
                     "PG_USER_SHARE", "PG_PASS_SHARE"))
conn_ctx <- if (all(nzchar(share[1:4]))) {
  try(lnk_db_conn(dbname = share[[1]], host = share[[2]],
                  port = as.integer(share[[3]]), user = share[[4]],
                  password = share[[5]]), silent = TRUE)
} else {
  structure("PG_*_SHARE not set", class = "try-error")
}
context_layers <- list()
ctx_names <- c("reserves", "parks", "roads", "railways")
if (inherits(conn_ctx, "try-error") || is.null(conn_ctx)) {
  have <- if (file.exists(gpkg)) intersect(ctx_names, sf::st_layers(gpkg)$name) else character(0)
  for (nm in have) context_layers[[nm]] <- sf::st_read(gpkg, layer = nm, quiet = TRUE)
  message("[wsg_vignette_data] the PG_*_SHARE tunnel is unavailable — context layers ",
          if (length(have) > 0L) paste0("carried forward from ", gpkg, ": ",
                                        paste(have, collapse = ", "))
          else "(reserves/parks/roads/railways) skipped",
          ". Bring up the db_newgraph tunnel to refresh them (soul/skills/db-newgraph).")
} else {
  fetch_ctx <- function(query_sql, label) {
    x <- try(sf::st_read(conn_ctx, query = query_sql, quiet = TRUE), silent = TRUE)
    if (inherits(x, "try-error") || nrow(x) == 0L) {
      message(sprintf("  %s: 0 features (skipping)", label))
      return(NULL)
    }
    message(sprintf("  %s: %d features", label, nrow(x)))
    sf::st_zm(x, drop = TRUE)
  }
  message("[wsg_vignette_data] fetching context layers from db_newgraph ...")
  context_layers$reserves <- fetch_ctx(
    sprintf("SELECT english_name, band_name, geom
               FROM whse_admin_boundaries.adm_indian_reserves_bands_sp
              WHERE %s", intersect_clause()),
    "reserves")
  context_layers$parks <- fetch_ctx(
    sprintf("SELECT protected_lands_name, protected_lands_designation, geom
               FROM whse_tantalis.ta_park_ecores_pa_svw
              WHERE %s", intersect_clause()),
    "parks")
  # roads pre-filtered to resource roads (RR*) — the only class the map draws
  context_layers$roads <- fetch_ctx(
    sprintf("SELECT transport_line_id, structured_name_1, transport_line_type_code,
                    highway_route_1, geom
               FROM whse_basemapping.transport_line
              WHERE transport_line_type_code IN ('RRS', 'RRD', 'RRN')
                AND %s", intersect_clause()),
    "roads")
  context_layers$railways <- fetch_ctx(
    sprintf("SELECT track_name, geom
               FROM whse_basemapping.gba_railway_tracks_sp
              WHERE %s", intersect_clause()),
    "railways")
  DBI::dbDisconnect(conn_ctx)
}
context_layers <- Filter(Negate(is.null), context_layers)

# --- write (fresh file; layered) ----------------------------------------------
if (file.exists(gpkg)) unlink(gpkg)
sf::st_write(boundary,      gpkg, layer = "aoi",           quiet = TRUE)
sf::st_write(streams_bt,    gpkg, layer = "streams_bt",    quiet = TRUE, append = TRUE)
sf::st_write(streams_gr,    gpkg, layer = "streams_gr",    quiet = TRUE, append = TRUE)
if (nrow(named_streams) > 0L) {
  sf::st_write(named_streams, gpkg, layer = "named_streams", quiet = TRUE, append = TRUE)
}
if (length(wb_layers) > 0L) {
  waterbodies <- sf::st_zm(do.call(rbind, wb_layers), drop = TRUE)
  sf::st_write(waterbodies, gpkg, layer = "waterbodies", quiet = TRUE, append = TRUE)
} else {
  waterbodies <- boundary[0, ]
  message("[wsg_vignette_data] no waterbodies for ", aoi, " — layer skipped")
}
for (nm in names(context_layers)) {
  sf::st_write(context_layers[[nm]], gpkg, layer = nm, quiet = TRUE, append = TRUE)
}

# --- report -------------------------------------------------------------------
sizes <- file.info(list.files(out_dir, full.names = TRUE))["size"]
message("[wsg_vignette_data] wrote artifacts:")
for (f in rownames(sizes)) {
  message(sprintf("  %-40s %s", f, format(structure(sizes[f, ], class = "object_size"),
                                          units = "auto")))
}
message("[wsg_vignette_data] gpkg layers: ",
        paste(sf::st_layers(gpkg)$name, collapse = ", "))
message("[wsg_vignette_data] segments kept: bull trout ", nrow(streams_bt),
        ", grayling ", nrow(streams_gr),
        "; waterbodies: ", nrow(waterbodies),
        "; named_streams: ", nrow(named_streams))

DBI::dbDisconnect(conn)
