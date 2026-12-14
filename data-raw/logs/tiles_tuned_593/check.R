# check.R — the #593 tiles against the database rows they came from.
#
# Reads each PMTiles file at zoom 14 (every segment's band is in) with GDAL's
# PMTiles driver and keeps one feature per (blue_line_key,
# downstream_route_measure), since a line crossing tile edges is one feature
# per tile. Then:
#   - each config's tiles against its schema's streams_access and
#     streams_habitat_<sp>, segment by segment, as #566's check did;
#   - the change tiles against the change computed here from the two schemas
#     (to minus from, per species, spawning and rearing; n_gained, n_lost);
#   - each entry's sources against the root's parts, and its feature count.
# Writes check.txt and change_km.csv (km gained and lost per species, stage
# and group) to the output directory; exits 1 on any difference.
#
#   Rscript data-raw/logs/tiles_tuned_593/check.R <root> [<out dir>]

args <- commandArgs(trailingOnly = TRUE)
root <- args[1]
out <- if (length(args) > 1) args[2] else "data-raw/logs/tiles_tuned_593"
stopifnot(!is.na(root), dir.exists(root), dir.exists(out))
schemas <- c(default = "zz593_default", default_tuned = "zz593_default_tuned")
from <- "default"
to <- "default_tuned"
wsgs <- c("BULK", "MORR")
in_wsgs <- paste(sprintf("'%s'", wsgs), collapse = ",")

m <- jsonlite::fromJSON(file.path(root, "manifest.json"), simplifyVector = FALSE)
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L, user = "postgres",
                       password = "postgres")
on.exit(DBI::dbDisconnect(conn))

read_tiles <- function(path, layer) {
  stopifnot(file.exists(path))
  csv <- tempfile(fileext = ".csv")
  rc <- system2("ogr2ogr", c("-f", "CSV", shQuote(csv), shQuote(path),
                             "-oo", "ZOOM_LEVEL=14", layer))
  stopifnot(rc == 0L)
  t <- utils::read.csv(csv, stringsAsFactors = FALSE)
  t[!duplicated(paste(t$blue_line_key, t$downstream_route_measure)), ]
}
parts_of <- function(cfs) {
  p <- Filter(function(x) x$config %in% cfs, m$parts)
  sort(vapply(p, function(x) paste(x$key, x$md5), ""), method = "radix")
}
srcs <- function(e) {
  sort(vapply(e$sources, function(x) paste(x$key, x$md5), ""),
       method = "radix")
}
# one row per segment and species of a schema, the flags as 0/1
habitat <- function(schema, x) {
  DBI::dbGetQuery(conn, sprintf(
    "SELECT s.blue_line_key::float8 AS blue_line_key,
            s.downstream_route_measure, s.watershed_group_code,
            s.length_metre, a.access_%1$s AS access,
            h.spawning::int AS spawning, h.rearing::int AS rearing,
            h.lake_rearing::int AS lake_rearing,
            h.wetland_rearing::int AS wetland_rearing
       FROM %2$s.streams s
       JOIN %2$s.streams_access a
         ON a.id_segment = s.id_segment
        AND a.watershed_group_code = s.watershed_group_code
       LEFT JOIN %2$s.streams_habitat_%1$s h
         ON h.id_segment = s.id_segment
        AND h.watershed_group_code = s.watershed_group_code
      WHERE s.watershed_group_code IN (%3$s)", x, schema, in_wsgs))
}
keyed <- function(d) paste(d$blue_line_key, sprintf("%.6f", d$downstream_route_measure))

lines <- character(0)
fail <- character(0)
db <- list()

# ---- each config's tiles ----------------------------------------------------
for (cf in names(schemas)) {
  e <- Filter(function(x) identical(x$config, cf), m$tiles)
  if (length(e) != 1L) stop("manifest lists ", length(e), " tiles for ", cf)
  e <- e[[1]]
  t <- read_tiles(file.path(root, e$key), "habitat")
  sp <- tolower(unlist(e$species))
  src_ok <- identical(srcs(e), parts_of(cf))
  lines <- c(lines, sprintf(
    "%s: key %s, %s bytes, md5 %s, %s features, species %s; link %s %s dirty %s; sources equal the root's parts: %s",
    cf, e$key, e$bytes, e$md5, e$features, paste(sp, collapse = ","),
    e$build$link_version, e$build$link_sha, e$build$link_dirty, src_ok))
  if (!src_ok) fail <- c(fail, paste(cf, "sources"))
  bad <- 0L
  for (x in sp) {
    d <- habitat(schemas[[cf]], x)
    db[[cf]][[x]] <- d
    k <- merge(transform(d, k = keyed(d)), transform(t, k = keyed(t)),
               by = "k", all.x = TRUE, suffixes = c("", ".tile"))
    if (any(is.na(k$watershed_group_code.tile))) {
      fail <- c(fail, sprintf("%s %s: %d segments missing at z14", cf, x,
                              sum(is.na(k$watershed_group_code.tile))))
    }
    for (col in c("access", "spawning", "rearing", "lake_rearing",
                  "wetland_rearing")) {
      tc <- paste0(x, "_", col)
      tv <- if (tc %in% names(k)) k[[tc]] else rep(NA, nrow(k))
      dv <- k[[col]]
      bad <- bad + sum(!(is.na(tv) & is.na(dv)) &
                         (is.na(tv) | is.na(dv) | tv != dv))
    }
  }
  n_db <- nrow(db[[cf]][[sp[1]]])
  lines <- c(lines, sprintf("%s: %d segments in the schema, %d read back, %d cells differ",
                            cf, n_db, nrow(t), bad))
  if (bad > 0L) fail <- c(fail, paste(cf, "values"))
  if (nrow(t) != n_db || as.integer(e$features) != n_db) {
    fail <- c(fail, paste(cf, "feature count"))
  }
}

# ---- the change tiles -------------------------------------------------------
d <- Filter(function(x) identical(x$from, from) && identical(x$to, to),
            m$tiles_diff)
if (length(d) != 1L) stop("manifest lists ", length(d), " change tiles")
d <- d[[1]]
t <- read_tiles(file.path(root, d$key), "habitat_change")
t$k <- keyed(t)
src_ok <- identical(srcs(d), parts_of(c(from, to)))
lines <- c(lines, sprintf(
  "change: key %s, %s bytes, md5 %s, %s features, %s changed, species %s; sources equal both configs' parts: %s",
  d$key, d$bytes, d$md5, d$features, d$segments_changed,
  paste(unlist(d$species), collapse = ","), src_ok))
if (!src_ok) fail <- c(fail, "change sources")
sp <- intersect(names(db[[from]]), names(db[[to]]))
gained <- lost <- setNames(rep(0L, nrow(t)), t$k)
km <- list()
bad <- 0L
for (x in sp) {
  a <- transform(db[[from]][[x]], k = keyed(db[[from]][[x]]))
  b <- transform(db[[to]][[x]], k = keyed(db[[to]][[x]]))
  j <- merge(a, b, by = "k", suffixes = c(".a", ".b"))
  if (nrow(j) != nrow(a) || nrow(j) != nrow(b)) fail <- c(fail, paste(x, "segment sets differ"))
  for (col in c("spawning", "rearing")) {
    va <- j[[paste0(col, ".a")]]
    vb <- j[[paste0(col, ".b")]]
    want <- ifelse(is.na(va) | is.na(vb), NA, vb - va)
    tc <- paste0(x, "_", col)
    tv <- t[[tc]][match(j$k, t$k)]
    if (is.null(t[[tc]])) tv <- rep(NA, nrow(j))
    bad <- bad + sum(!(is.na(tv) & is.na(want)) &
                       (is.na(tv) | is.na(want) | tv != want))
    g <- !is.na(want) & want == 1L
    l <- !is.na(want) & want == -1L
    gained[j$k[g]] <- gained[j$k[g]] + 1L
    lost[j$k[l]] <- lost[j$k[l]] + 1L
    for (w in wsgs) {
      inw <- j$watershed_group_code.a == w
      km[[length(km) + 1L]] <- data.frame(
        species = toupper(x), stage = col, watershed_group_code = w,
        km_from = round(sum(j$length_metre.a[inw & va %in% 1L]) / 1000, 3),
        km_to = round(sum(j$length_metre.a[inw & vb %in% 1L]) / 1000, 3),
        km_gained = round(sum(j$length_metre.a[inw & g]) / 1000, 3),
        km_lost = round(sum(j$length_metre.a[inw & l]) / 1000, 3),
        segments_gained = sum(inw & g), segments_lost = sum(inw & l))
    }
  }
}
cnt_bad <- sum(t$n_gained != gained[t$k] | t$n_lost != lost[t$k])
changed <- sum((gained + lost) > 0L)
lines <- c(lines, sprintf(
  "change: %d cells differ from the change computed from the schemas; %d segments' n_gained/n_lost differ; %d segments changed here, %s in the entry",
  bad, cnt_bad, changed, d$segments_changed))
if (bad > 0L || cnt_bad > 0L) fail <- c(fail, "change values")
if (changed != as.integer(d$segments_changed)) fail <- c(fail, "change count")
if (nrow(t) != as.integer(d$features)) fail <- c(fail, "change feature count")

km <- do.call(rbind, km)
utils::write.csv(km, file.path(out, "change_km.csv"), row.names = FALSE)
lines <- c(lines, "", "km gained and lost under default_tuned, by species and stage (both groups):",
           utils::capture.output(print(stats::aggregate(
             cbind(km_from, km_to, km_gained, km_lost) ~ species + stage,
             data = km, FUN = sum), row.names = FALSE)))
writeLines(lines)
writeLines(lines, file.path(out, "check.txt"))
if (length(fail) > 0L) {
  message("check failed: ", paste(fail, collapse = "; "))
  quit(status = 1L)
}
