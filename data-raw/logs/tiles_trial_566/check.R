# check.R — the trial tiles against the database rows they came from (#566).
#
# Reads the tiles at zoom 14 (every segment's band is in) with GDAL's PMTiles
# driver, keeps one feature per (blue_line_key, downstream_route_measure)
# (a line crossing tile edges is one feature per tile), and compares every
# species column with fresh_default's streams_access and streams_habitat_<sp>
# for the trial's groups, segment by segment.
#
#   Rscript data-raw/logs/tiles_trial_566/check.R <root> [<out dir>]

args <- commandArgs(trailingOnly = TRUE)
root <- args[1]
out <- if (length(args) > 1) args[2] else "data-raw/logs/tiles_trial_566"
stopifnot(!is.na(root), dir.exists(root))
tiles <- file.path(root, "tiles/v1/config=default.pmtiles")
stopifnot(file.exists(tiles))

m <- jsonlite::fromJSON(file.path(root, "manifest.json"), simplifyVector = FALSE)
stopifnot(length(m$tiles) == 1L)
e <- m$tiles[[1]]
wsgs <- c("BULK", "MORR")

csv <- tempfile(fileext = ".csv")
rc <- system2("ogr2ogr", c("-f", "CSV", shQuote(csv), shQuote(tiles),
                           "-oo", "ZOOM_LEVEL=14", "habitat"))
stopifnot(rc == 0L)
t <- utils::read.csv(csv, stringsAsFactors = FALSE)
key <- paste(t$blue_line_key, t$downstream_route_measure)
t <- t[!duplicated(key), ]

conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L, user = "postgres",
                       password = "postgres")
on.exit(DBI::dbDisconnect(conn))
in_wsgs <- paste(sprintf("'%s'", wsgs), collapse = ",")
s <- DBI::dbGetQuery(conn, sprintf(
  "SELECT id_segment, watershed_group_code, blue_line_key,
          downstream_route_measure, length_metre
     FROM fresh_default.streams WHERE watershed_group_code IN (%s)", in_wsgs))
s$blue_line_key <- as.numeric(s$blue_line_key)

sp <- tolower(unlist(e$species))
src_ok <- setequal(vapply(e$sources, function(p) paste(p$key, p$md5), ""),
                   vapply(m$parts, function(p) paste(p$key, p$md5), ""))
lines <- c(
  sprintf("tiles entry: key %s, %s bytes, md5 %s, %s features, species %s",
          e$key, e$bytes, e$md5, e$features, paste(sp, collapse = ",")),
  sprintf("build: link %s %s dirty %s, tippecanoe %s, contract v%s, features_md5 %s",
          e$build$link_version, e$build$link_sha, e$build$link_dirty,
          e$build$tippecanoe, e$build$contract_version,
          e$build$features_md5),
  sprintf("sources: %d of the root's %d parts, md5s equal: %s",
          length(e$sources), length(m$parts), src_ok),
  sprintf("segments in the database: %d; features read back at z14: %d",
          nrow(s), nrow(t)))

j <- merge(s, t, by = c("blue_line_key", "downstream_route_measure"),
           all.x = TRUE, suffixes = c("", ".tile"))
miss <- j[is.na(j$watershed_group_code.tile), ]
lines <- c(lines, sprintf(
  "segments missing from z14: %d, the longest %.3f m",
  nrow(miss), if (nrow(miss)) max(miss$length_metre) else 0))
extra <- nrow(t) - (nrow(s) - nrow(miss))
lines <- c(lines, sprintf("features read back that match no segment: %d", extra))

j <- j[!is.na(j$watershed_group_code.tile), ]
bad_total <- 0L
for (x in sp) {
  db <- DBI::dbGetQuery(conn, sprintf(
    "SELECT a.id_segment, a.watershed_group_code, a.access_%1$s AS access,
            h.spawning::int AS spawning, h.rearing::int AS rearing,
            h.lake_rearing::int AS lake_rearing,
            h.wetland_rearing::int AS wetland_rearing
       FROM fresh_default.streams_access a
       LEFT JOIN fresh_default.streams_habitat_%1$s h
         ON h.id_segment = a.id_segment
        AND h.watershed_group_code = a.watershed_group_code
      WHERE a.watershed_group_code IN (%2$s)", x, in_wsgs))
  k <- merge(j[, c("id_segment", "watershed_group_code",
                   grep(paste0("^", x, "_"), names(j), value = TRUE))],
             db, by = c("id_segment", "watershed_group_code"), all.x = TRUE)
  for (col in c("access", "spawning", "rearing", "lake_rearing",
                "wetland_rearing")) {
    tc <- paste0(x, "_", col)
    tv <- if (tc %in% names(k)) k[[tc]] else rep(NA, nrow(k))
    dv <- k[[col]]
    # a species the build did not model in a group has no habitat row
    # (NA in the database) and no value in the tiles
    bad <- sum(!(is.na(tv) & is.na(dv)) &
                 (is.na(tv) | is.na(dv) | tv != dv))
    bad_total <- bad_total + bad
    tab <- table(factor(tv, levels = 0:2), k$watershed_group_code,
                 useNA = "ifany")
    lines <- c(lines, sprintf("%-20s differs on %d segments; values by group: %s",
                              tc, bad,
                              paste(colnames(tab), apply(tab, 2, function(v)
                                paste(names(v), v, sep = "=", collapse = " ")),
                                sep = ": ", collapse = " | ")))
  }
}
lines <- c(lines, sprintf("differences in all: %d", bad_total))
writeLines(lines)
writeLines(lines, file.path(out, "check.txt"))
# every condition printed above fails the check, not only the value compare
fail <- c(values = bad_total > 0L, unmatched = extra != 0L,
          missing = nrow(miss) > 0L, sources = !src_ok,
          features = nrow(s) != as.integer(e$features))
if (any(fail)) {
  message("check failed: ", paste(names(fail)[fail], collapse = ", "))
  quit(status = 1L)
}
