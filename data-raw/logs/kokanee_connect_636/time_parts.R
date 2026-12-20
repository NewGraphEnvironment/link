# Time each part of fresh v0.60.1's connected-waterbody spawning INSERT on
# its captured input (link#644, Phase 1).
#
# Reads the statement capture_entry.R kept (sql/<wsg>_<bundle>_<sp>_spawn_insert.sql)
# and points it at the entry snapshot (streams_habitat_pre_cwb_<sp>), then
# runs each part into a temp table under its own clock:
#   (a) rearing_segs and spawn_upstream, the statement's own CTE text;
#   (b) ST_ClusterDBSCAN(geom, 1, 1) OVER () over (a);
#   (c) ST_Collect per cluster, then the statement's own EXISTS per lake table.
# (b) and (c) run only where the statement has them (lake_adjacent TRUE).
# Part (0), the downstream trace, is timed in place by capture_entry.R.
# EXPLAIN (ANALYZE, BUFFERS) is kept for any part under 20 min. Row counts:
# spawning and rearing segments, spawn_upstream rows, clusters, the largest
# cluster's members and bbox area, and the lake polygons within 2 m of each
# cluster's bbox (at or above the statement's floor).
#
#   Rscript data-raw/logs/kokanee_connect_636/time_parts.R BABL default KO

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 3L)
wsg <- toupper(args[1]); bundle <- args[2]; sp <- toupper(args[3])
here <- "data-raw/logs/kokanee_connect_636"
source(file.path(here, "stamp.R"))
schema <- sprintf("zz644w_%s_%s", tolower(wsg), bundle)
snap <- sprintf("%s.streams_habitat_pre_cwb_%s", schema, tolower(sp))
sql_file <- file.path(here, "sql", sprintf("%s_%s_%s_spawn_insert.sql",
                                           tolower(wsg), bundle, tolower(sp)))
stopifnot(file.exists(sql_file))
sql <- paste(readLines(sql_file), collapse = "\n")
hab <- sprintf("%s.streams_habitat", schema)
n_hab <- lengths(regmatches(sql, gregexpr(paste0(hab, " h[rs]\\b"), sql)))
stopifnot(n_hab == 2L)
sql <- gsub(paste0(hab, " (h[rs])\\b"), paste0(snap, " \\1"), sql)

# The CTE head: from WITH up to the end of spawn_upstream.
i_with <- regexpr("WITH rearing_segs AS", sql, fixed = TRUE)
lake_adjacent <- grepl("ST_ClusterDBSCAN", sql, fixed = TRUE)
i_end <- if (lake_adjacent) regexpr(",\\s*clustered AS \\(", sql) else
  regexpr("\\)\\s*SELECT id_segment FROM spawn_upstream", sql) + 1L
stopifnot(i_with > 0, i_end > 0)
ctes <- substr(sql, i_with, i_end - 1L)
wb_exists <- NA_character_
if (lake_adjacent) {
  m <- regmatches(sql, regexec(
    "valid_clusters AS \\(\\s*SELECT cg.cluster_id FROM cluster_geoms cg\\s*WHERE (.*)\\)\\s*SELECT c.id_segment FROM clustered c",
    sql))[[1]]
  stopifnot(length(m) == 2L)
  wb_exists <- m[2]
}

conn <- kc_conn()
DBI::dbExecute(conn, "SET statement_timeout = '180min'")
out <- file.path(here, "time_parts.csv")
plans <- file.path(here, "plans"); dir.create(plans, showWarnings = FALSE)

part <- function(name, create_sql, select_sql) {
  st <- kc_stamp(conn)
  t0 <- Sys.time()
  r <- tryCatch({DBI::dbExecute(conn, create_sql); "ok"},
                error = function(e) gsub("\\s+", " ", conditionMessage(e)))
  min <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
  kc_append(cbind(data.frame(wsg = wsg, bundle = bundle, species = sp,
                             part = name, minutes = round(min, 3), status = r),
                  st), out)
  cat(sprintf("[time_parts] %s %s %s %s %.2f min (%s)\n", wsg, bundle, sp,
              name, min, r))
  if (identical(r, "ok") && min < 20) {
    p <- DBI::dbGetQuery(conn, paste("EXPLAIN (ANALYZE, BUFFERS)", select_sql))
    writeLines(p[[1]], file.path(plans, sprintf("%s_%s_%s_%s.txt",
      tolower(wsg), bundle, tolower(sp), name)))
  }
  r
}

sel_a <- paste(ctes, "SELECT id_segment, geom FROM spawn_upstream")
DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.kc_su")
ok <- part("a_spawn_upstream", paste("CREATE TEMP TABLE kc_su AS", sel_a), sel_a)

counts <- list(
  spawning = DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*) FILTER (WHERE spawning)::int n FROM %s", snap))$n,
  rearing = DBI::dbGetQuery(conn, sprintf(
    "SELECT count(*) FILTER (WHERE rearing)::int n FROM %s", snap))$n)
if (identical(ok, "ok")) {
  counts$spawn_upstream <- DBI::dbGetQuery(conn,
    "SELECT count(*)::int n FROM kc_su")$n
}

if (lake_adjacent && identical(ok, "ok")) {
  sel_b <- "SELECT id_segment, ST_ClusterDBSCAN(geom, 1, 1) OVER () AS cluster_id FROM kc_su"
  DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.kc_cl")
  ok <- part("b_cluster", paste("CREATE TEMP TABLE kc_cl AS", sel_b), sel_b)
  if (identical(ok, "ok")) {
    DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.kc_cg")
    DBI::dbExecute(conn, "CREATE TEMP TABLE kc_cg AS
      SELECT c.cluster_id, count(*)::int AS members, ST_Collect(su.geom) AS geom
      FROM kc_cl c INNER JOIN kc_su su ON c.id_segment = su.id_segment
      GROUP BY c.cluster_id")
    sel_c <- sprintf(
      "WITH cluster_geoms AS (
         SELECT cluster_id, ST_Collect(su.geom) AS geom
         FROM kc_cl c INNER JOIN kc_su su ON c.id_segment = su.id_segment
         GROUP BY cluster_id)
       SELECT cg.cluster_id FROM cluster_geoms cg WHERE %s", wb_exists)
    DBI::dbExecute(conn, "DROP TABLE IF EXISTS pg_temp.kc_vc")
    part("c_lake_test", paste("CREATE TEMP TABLE kc_vc AS", sel_c), sel_c)
    cs <- DBI::dbGetQuery(conn, "
      SELECT count(*)::int AS clusters,
             max(members)::int AS largest_members,
             (SELECT round((ST_Area(ST_Envelope(geom)) / 1e6)::numeric, 1)
                FROM kc_cg ORDER BY members DESC LIMIT 1) AS largest_bbox_km2,
             sum(ST_NPoints(geom))::bigint AS vertices
      FROM kc_cg")
    counts <- c(counts, as.list(cs))
    # Lake polygons each cluster's bbox (expanded 2 m) reaches, at or above
    # the floor the statement uses, per lake table it names.
    tabs <- unique(regmatches(wb_exists, gregexpr(
      "whse_basemapping\\.[a-z_]+", wb_exists))[[1]])
    floor <- regmatches(wb_exists, regexpr("area_ha >= [0-9.]+", wb_exists))
    cond <- if (length(floor)) paste(sub("area_ha", "lp.area_ha", floor), "AND") else ""
    for (t in tabs) {
      r <- DBI::dbGetQuery(conn, sprintf(
        "SELECT sum(n)::bigint AS pairs, max(n)::int AS max_per_cluster,
                sum(nv)::bigint AS lake_vertices
         FROM (SELECT cg.cluster_id, count(lp.*) AS n,
                      sum(ST_NPoints(lp.geom)) AS nv
               FROM kc_cg cg LEFT JOIN %s lp
                 ON %s lp.geom && ST_Expand(cg.geom, 2)
               GROUP BY cg.cluster_id) x", t, cond))
      nm <- sub("whse_basemapping\\.", "", t)
      counts[[paste0(nm, "_bbox_pairs")]] <- r$pairs
      counts[[paste0(nm, "_max_per_cluster")]] <- r$max_per_cluster
      counts[[paste0(nm, "_vertices")]] <- r$lake_vertices
    }
    counts$valid_clusters <- DBI::dbGetQuery(conn,
      "SELECT count(*)::int n FROM kc_vc")$n
  }
}
counts$floor <- if (lake_adjacent) {
  regmatches(wb_exists, regexpr("area_ha >= [0-9.]+", wb_exists))
} else NA_character_
cn <- data.frame(wsg = wsg, bundle = bundle, species = sp,
                 measure = names(counts),
                 value = vapply(counts, function(x) paste(x, collapse = ";"),
                                character(1)))
kc_append(cn, file.path(here, "time_parts_counts.csv"))
print(cn, row.names = FALSE)
DBI::dbDisconnect(conn)
