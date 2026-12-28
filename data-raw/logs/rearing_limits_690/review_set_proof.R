#!/usr/bin/env Rscript
# review_set_proof.R — #690: prove the rebuilt habitat review set from its
# inputs, not its builder, and against the set it replaces. A copy of
# data-raw/logs/review_segment_332/proof.R with two changes: the tuned km are
# held to proof.R's habitat.csv beside this file, not #540's table, and the
# last check compares the set with the one it replaces.
#
#   Rscript data-raw/logs/rearing_limits_690/review_set_proof.R <set dir> <out dir> \
#     <the replaced set's segments.parquet> [<habitat manifest> <grades manifest>]
#
# Reads the written segments.parquet, the published parts and grade files
# themselves, and the Freshwater Atlas. It never reads the set's receipt or a
# number the builder printed. Writes verdict.csv and exits 1 on any failure.
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) >= 3L, file.exists(args[3]))
dir <- args[1]
out <- args[2]
habitat <- if (length(args) > 3L) args[4] else
  "s3://fresh-bc/habitat/fwa/v1/manifest.json"
grades <- if (length(args) > 4L) args[5] else
  "s3://fresh-bc/habitat/review_grade/manifest.json"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
f <- file.path(dir, "segments.parquet")
groups <- c("BULK", "MORR", "PINE", "SETN")

verdict <- list()
check <- function(what, ok, found) {
  ok <- isTRUE(ok)
  verdict[[length(verdict) + 1L]] <<- data.frame(
    check = what, result = if (ok) "PASS" else "FAIL",
    found = paste(found, collapse = "; "))
  cat(if (ok) "PASS" else "FAIL", " ", what, ": ", paste(found, collapse = "; "),
      "\n", sep = "")
}

duck <- DBI::dbConnect(duckdb::duckdb())
q <- function(...) DBI::dbGetQuery(duck, sprintf(...))
DBI::dbExecute(duck, "SET enable_geoparquet_conversion = false")
cache <- tools::R_user_dir("link", "cache")

# ---- the grade files, as they are published ----------------------------------
m <- jsonlite::fromJSON(.lnk_fetch_text(grades), simplifyVector = FALSE)
base <- dirname(grades)
gfiles <- vapply(m$files[[1]]$parts, function(p) {
  d <- file.path(cache, "review_grade", p$path)
  if (!file.exists(d)) .lnk_fetch_file(paste(base, p$path, sep = "/"), d)
  stopifnot(digest::digest(d, algo = "sha256", file = TRUE) == p$sha256)
  d
}, character(1))
sql_list <- function(x) paste(sprintf("'%s'", x), collapse = ", ")
run <- function(...) DBI::dbExecute(duck, sprintf(...))
run("CREATE VIEW seg AS SELECT * FROM read_parquet('%s')", f)
run("CREATE VIEW gr AS SELECT * FROM read_parquet([%s], hive_partitioning = false)",
  sql_list(gfiles))

n <- q("SELECT count(*) AS n,
               count(*) FILTER (WHERE grade IS NOT NULL OR no_grade IS NOT NULL) AS g,
               count(DISTINCT (blue_line_key, downstream_route_measure)) AS s,
               count(DISTINCT (blue_line_key, downstream_route_measure,
                               species_code, stage)) AS k
          FROM seg")
check("rows", n$n == 1711228, n$n)
check("no row repeats a segment, species and stage", n$k == n$n, n$k)
check("rows with a grade row", n$g == 902391, n$g)

# both ways, whole rows: a grade on the wrong segment is found, not only a count
cols <- paste("species_code, stage, blue_line_key, downstream_route_measure,",
              "upstream_route_measure, watershed_group_code, linear_feature_id,",
              "accessible, stream_branch, grade, grade_class, no_grade, rule_id")
d <- q("SELECT (SELECT count(*) FROM (SELECT %1$s FROM gr EXCEPT ALL
                  SELECT %1$s FROM seg)) AS lost,
               (SELECT count(*) FROM (SELECT %1$s FROM seg
                  WHERE grade IS NOT NULL OR no_grade IS NOT NULL
                 EXCEPT ALL SELECT %1$s FROM gr)) AS made", cols)
check("every grade row is on its segment, and no other is", d$lost == 0 && d$made == 0,
      sprintf("%s lost, %s made", d$lost, d$made))
cnt <- "SELECT species_code, stage, no_grade, grade_class, count(*) AS n FROM %s
         WHERE grade IS NOT NULL OR no_grade IS NOT NULL GROUP BY ALL ORDER BY ALL"
a <- q(cnt, "seg")
check("rows per no_grade and grade_class are the grade files'",
      identical(a, q(cnt, "gr")), sprintf("%d classes", nrow(a)))
write.csv(a, file.path(out, "grade_counts.csv"), row.names = FALSE)

# the key table, by the sha256 the grades' manifest gives it
kf <- m$files[[2]]
kloc <- file.path(cache, "review_grade", kf$path)
if (!file.exists(kloc)) .lnk_fetch_file(paste(base, kf$path, sep = "/"), kloc)
stopifnot(kf$table == "keys",
          digest::digest(kloc, algo = "sha256", file = TRUE) == kf$sha256)
check("keys.parquet is the grades' key table, byte for byte",
      digest::digest(file.path(dir, "keys.parquet"), algo = "sha256",
                     file = TRUE) == kf$sha256, kf$sha256)
kc <- paste("species_code, stage, rule_id, status, drawn, rule_published,",
            "rule_drawn, difference, grades")
said <- q("SELECT %s FROM read_parquet('%s') WHERE groups IS NOT NULL
            ORDER BY species_code, stage", kc, kloc)
got <- q("SELECT DISTINCT %s FROM seg ORDER BY species_code, stage", kc)
check("each key's rule and status are the key table's, one set per key",
      nrow(said) == 12L && identical(got, said), sprintf("%d keys", nrow(got)))

# ---- the two configs' parts --------------------------------------------------
cat_h <- lnk_catalog(habitat)
stages <- c(rear = "rearing", spawn = "spawning")
km <- list()
for (side in c("default_tuned_parent", "default")) {
  col <- if (side == "default") "habitat_default" else "habitat_tuned"
  p <- cat_h[cat_h$config == side & cat_h$species %in%
               c("BT", "CH", "CO", "GR", "SK", "ST"), ]
  p <- p[vapply(strsplit(p$wsgs, ","), function(w) any(w %in% groups),
                logical(1)), ]
  local <- vapply(seq_len(nrow(p)), function(i) .lnk_part_fetch(p[i, ], cache),
                  character(1))
  long <- paste(unlist(lapply(seq_len(nrow(p)), function(i) {
    sprintf("SELECT '%s' AS species_code, '%s' AS stage, blue_line_key,
                    downstream_route_measure, upstream_route_measure,
                    watershed_group_code, linear_feature_id, stream_order,
                    edge_type, accessible, access, %s AS flag, length_metre
               FROM read_parquet('%s', hive_partitioning = false)
              WHERE watershed_group_code IN (%s)", p$species[i], names(stages),
            stages, local[i], sql_list(groups))
  })), collapse = " UNION ALL ")
  run("CREATE TABLE part_%s AS %s", col, long)
  k <- paste("species_code, stage, blue_line_key, downstream_route_measure,",
             "upstream_route_measure, watershed_group_code, linear_feature_id,",
             "stream_order, edge_type, accessible, access")
  d <- q("SELECT (SELECT count(*) FROM (SELECT %1$s, flag FROM part_%2$s
                    EXCEPT ALL SELECT %1$s, %2$s FROM seg)) AS lost,
                 (SELECT count(*) FROM (SELECT %1$s, %2$s FROM seg
                    EXCEPT ALL SELECT %1$s, flag FROM part_%2$s)) AS made", k, col)
  check(paste(col, "and the position are the parts', row for row"),
        d$lost == 0 && d$made == 0, sprintf("%s lost, %s made", d$lost, d$made))
  mine <- q("SELECT species_code, stage,
                    sum(length_metre) FILTER (WHERE %s) / 1000 AS km
               FROM seg GROUP BY ALL ORDER BY ALL", col)
  theirs <- q("SELECT species_code, stage,
                      sum(length_metre) FILTER (WHERE flag) / 1000 AS km
                 FROM part_%s GROUP BY ALL ORDER BY ALL", col)
  off <- max(abs(mine$km - theirs$km))
  check(paste(col, "km are the parts' sums"),
        identical(mine[1:2], theirs[1:2]) && off < 1e-6,
        sprintf("12 keys, at most %.1e km apart", off))
  km[[col]] <- mine
}
km <- merge(km$habitat_tuned, km$habitat_default,
            by = c("species_code", "stage"), suffixes = c("_tuned", "_default"))
write.csv(km, file.path(out, "km.csv"), row.names = FALSE)

# the tuned build's own evidence, which proof.R read from the database
hb <- utils::read.csv("data-raw/logs/rearing_limits_690/default_tuned_parent/habitat.csv")
hb <- hb[hb$flag %in% stages & toupper(hb$species) %in% km$species_code, ]
hb$key <- paste(toupper(hb$species), names(stages)[match(hb$flag, stages)])
said <- tapply(hb$km_after, hb$key, sum)
got <- stats::setNames(km$km_tuned, paste(km$species_code, km$stage))
check("tuned km are the build's own, from proof.R", length(got) == 12L && all(names(got) %in% names(said)) &&
        max(abs(got - said[names(got)])) < 0.01, sprintf("%s %.1f", names(got), got))

# ---- the set it replaces -----------------------------------------------------
run("CREATE VIEW was AS SELECT * FROM read_parquet('%s')", args[3])
# habitat_tuned, and what a key says of its rule, are what a new build may move
all_cols <- q("SELECT column_name FROM (DESCRIBE SELECT * FROM was)")$column_name
check("the columns are the replaced set's",
      identical(all_cols, q("SELECT column_name FROM (DESCRIBE SELECT * FROM seg)")$column_name), length(all_cols))
may <- c("habitat_tuned", "drawn", "rule_drawn", "difference")
stopifnot(all(may %in% all_cols))
fixed <- paste(setdiff(all_cols, may), collapse = ", ")
d <- q("SELECT (SELECT count(*) FROM (SELECT %1$s FROM was EXCEPT ALL SELECT %1$s FROM seg)) AS lost,
               (SELECT count(*) FROM (SELECT %1$s FROM seg EXCEPT ALL SELECT %1$s FROM was)) AS made", fixed)
check("every other column is the replaced set's, row for row", d$lost == 0 && d$made == 0,
      sprintf("%s lost, %s made; not compared: %s", d$lost, d$made, paste(may, collapse = ", ")))
d <- q("SELECT s.species_code, s.stage, sum(s.length_metre) FILTER (WHERE s.habitat_tuned AND NOT w.habitat_tuned) / 1000 AS gained,
               sum(s.length_metre) FILTER (WHERE w.habitat_tuned AND NOT s.habitat_tuned) / 1000 AS lost,
               count(*) FILTER (WHERE s.drawn IS DISTINCT FROM w.drawn OR s.rule_drawn IS DISTINCT FROM w.rule_drawn
                                   OR s.difference IS DISTINCT FROM w.difference) AS words,
               any_value(w.drawn) AS drawn_was, any_value(s.drawn) AS drawn_now, any_value(s.difference) AS difference_now
          FROM seg s JOIN was w USING (blue_line_key, downstream_route_measure, species_code, stage)
         GROUP BY ALL ORDER BY ALL")
d$gained[is.na(d$gained)] <- 0
d$lost[is.na(d$lost)] <- 0
write.csv(d, file.path(out, "replaced.csv"), row.names = FALSE)
opened <- c("CH rear", "CO rear", "ST rear")
key <- paste(d$species_code, d$stage)
g <- tapply(hb$km_gained, hb$key, sum)
check("only chinook, coho and steelhead rearing moved, by the build's own km",
      nrow(d) == 12L && identical(key[d$gained > 0 | d$lost > 0], opened) && all(d$lost == 0) &&
        max(abs(d$gained - g[key])) < 0.01, sprintf("%s +%.1f km", key, d$gained)[d$gained > 0])
check("those three keys now draw the published rule, and no other key's words moved",
      identical(key[d$words > 0], opened) && all(d$drawn_now[key %in% opened] == "published") &&
        all(is.na(d$difference_now[key %in% opened]) | !nzchar(d$difference_now[key %in% opened])),
      sprintf("%s: %s, was %s", key, d$drawn_now, d$drawn_was)[key %in% opened])

# ---- the lines ---------------------------------------------------------------
one <- q("SELECT count(*) AS n FROM (SELECT 1 FROM seg
           GROUP BY blue_line_key, downstream_route_measure
          HAVING count(DISTINCT geometry) > 1 OR count(DISTINCT bbox) > 1)")$n
check("a segment has one line in all its rows", one == 0, one)
s <- q("SELECT DISTINCT ON (blue_line_key, downstream_route_measure)
               blue_line_key, downstream_route_measure, upstream_route_measure,
               linear_feature_id, watershed_group_code, length_metre, geometry,
               bbox.xmin AS xmin, bbox.ymin AS ymin, bbox.xmax AS xmax,
               bbox.ymax AS ymax
          FROM seg ORDER BY ALL")
geo <- sf::st_as_sfc(structure(s$geometry, class = "WKB"), crs = 3005)
check("every line is a 2D LineString",
      all(vapply(geo, function(g) inherits(g, "LINESTRING") && ncol(g) == 2L,
                 logical(1))), length(geo))
off <- max(abs(as.numeric(sf::st_length(geo)) - s$length_metre))
check("a line's own length is its length_metre within 1 mm", off < 1e-3,
      sprintf("at most %.1e m", off))
xy <- lapply(geo, unclass)
box <- t(vapply(xy, function(g) c(min(g[, 1]), min(g[, 2]), max(g[, 1]),
                                  max(g[, 2])), numeric(4)))
check("each bbox is its line's", identical(unname(box), unname(as.matrix(
  s[c("xmin", "ymin", "xmax", "ymax")]))), nrow(box))

# Each end, put back on the atlas feature: how far off the feature it is, and
# the measure the feature has there. Not the builder's way (it cut between
# measures); this projects the file's points.
ends <- data.frame(
  i = seq_along(xy), blue_line_key = s$blue_line_key,
  linear_feature_id = s$linear_feature_id, wsg = s$watershed_group_code,
  d = s$downstream_route_measure, u = s$upstream_route_measure,
  x0 = vapply(xy, function(g) g[1, 1], 0), y0 = vapply(xy, function(g) g[1, 2], 0),
  x1 = vapply(xy, function(g) g[nrow(g), 1], 0),
  y1 = vapply(xy, function(g) g[nrow(g), 2], 0))
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
DBI::dbWriteTable(conn, "zz_review_ends", ends, temporary = TRUE)
r <- DBI::dbGetQuery(conn, "
  SELECT count(*)::int AS n,
         count(*) FILTER (WHERE f.linear_feature_id IS NULL)::int AS none,
         count(*) FILTER (WHERE f.blue_line_key <> e.blue_line_key
                             OR f.watershed_group_code <> e.wsg)::int AS other,
         max(greatest(ST_Distance(f.geom, p0), ST_Distance(f.geom, p1))) AS off,
         max(greatest(abs(ST_InterpolatePoint(f.geom, p0) - e.d),
                      abs(ST_InterpolatePoint(f.geom, p1) - e.u))) AS measure
    FROM zz_review_ends e
    LEFT JOIN whse_basemapping.fwa_stream_networks_sp f USING (linear_feature_id)
    CROSS JOIN LATERAL (SELECT ST_SetSRID(ST_MakePoint(x0, y0), 3005) AS p0,
                               ST_SetSRID(ST_MakePoint(x1, y1), 3005) AS p1) p")
check("each segment's feature is on its own stream and group",
      r$n == nrow(s) && r$none == 0 && r$other == 0,
      sprintf("%d segments, %d without, %d elsewhere", r$n, r$none, r$other))
check("each line starts and ends on its feature, at its two measures",
      r$off < 1e-3 && r$measure < 1e-3,
      sprintf("at most %.1e m off the feature, %.1e m in measure", r$off,
              r$measure))

# ---- another reader ----------------------------------------------------------
g <- system2("ogrinfo", c("-ro", "-so", shQuote(f), "segments"), stdout = TRUE,
             stderr = TRUE)
has <- function(x) any(grepl(x, g, fixed = TRUE))
check("GDAL opens it", has("Feature Count: 1711228") && has("Geometry: Line String") &&
        has('ID["EPSG",3005]'),
      c(grep("^(Feature Count|Geometry):", g, value = TRUE),
        if (has('ID["EPSG",3005]')) "EPSG:3005"))

# ---- a look at it ------------------------------------------------------------
# One stream per group, its atlas features in grey and its segments beside them
# in turn: an illustration, not a check.
png(file.path(out, "lines.png"), width = 1600, height = 1600, res = 200)
op <- par(mfrow = c(2, 2), mar = c(1, 1, 2.5, 1))
for (w in groups) {
  tb <- table(s$blue_line_key[s$watershed_group_code == w])
  b <- as.integer(names(tb)[which(tb >= 6L & tb <= 9L)[1]])
  at <- DBI::dbGetQuery(conn, "
    SELECT ST_AsBinary(ST_Force2D(geom)) AS g
      FROM whse_basemapping.fwa_stream_networks_sp
     WHERE blue_line_key = $1 AND watershed_group_code = $2", params = list(b, w))
  at <- sf::st_as_sfc(structure(unclass(at$g), class = "WKB"), crs = 3005)
  mine <- geo[s$blue_line_key == b & s$watershed_group_code == w]
  plot(at, col = "grey75", lwd = 7, main = sprintf(
    "%s, stream %d: %d atlas features, %d segments", w, b, length(at),
    length(mine)), cex.main = 0.75)
  plot(mine, col = c("#d95f02", "#1b9e77"), lwd = 2, add = TRUE)
}
par(op)
invisible(dev.off())
DBI::dbDisconnect(conn)
DBI::dbDisconnect(duck, shutdown = TRUE)

v <- do.call(rbind, verdict)
write.csv(v, file.path(out, "verdict.csv"), row.names = FALSE)
cat(sum(v$result == "PASS"), "of", nrow(v), "checks pass\n")
if (any(v$result != "PASS")) quit(status = 1L, save = "no")
