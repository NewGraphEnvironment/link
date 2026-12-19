# check_tiles.R — the #630 v2 tiles against the database rows they came from.
#
# As #593's check.R did for v1: reads each PMTiles file at zoom 14 (every
# segment's band is in), keeps one feature per segment, and compares every
# species column with the schema, segment by segment. The barrier token is
# text, and a cell the tile does not carry is NULL: NULL against NULL agrees,
# NULL against a value is a difference. Also: every segment with access 1 or 2
# carries a token and none with access 0 does, each entry's sources are the
# root's parts, and each file's md5 is its manifest entry's. Writes
# tiles_check.txt; exits 1 on any difference.
#
#   Rscript check_tiles.R <root> <out dir> <config>:<schema> ...

a <- commandArgs(trailingOnly = TRUE)
stopifnot(length(a) >= 3L, dir.exists(a[1]), dir.exists(a[2]))
root <- a[1]
pair <- strsplit(a[-(1:2)], ":", fixed = TRUE)
stopifnot(lengths(pair) == 2L)
schemas <- stats::setNames(vapply(pair, `[`, "", 2L), vapply(pair, `[`, "", 1L))
m <- jsonlite::fromJSON(file.path(root, "manifest.json"), simplifyVector = FALSE)
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L, user = "postgres",
                       password = "postgres")
on.exit(DBI::dbDisconnect(conn))

read_tiles <- function(path) {
  csv <- tempfile(fileext = ".csv")
  rc <- system2("ogr2ogr", c("-f", "CSV", shQuote(csv), shQuote(path),
                             "-oo", "ZOOM_LEVEL=14", "habitat"))
  stopifnot(rc == 0L)
  t <- utils::read.csv(csv, stringsAsFactors = FALSE, na.strings = "")
  t[!duplicated(paste(t$blue_line_key, t$downstream_route_measure)), ]
}
keyed <- function(d) paste(d$blue_line_key, sprintf("%.6f", d$downstream_route_measure))
src <- function(p) sort(vapply(p, function(x) paste(x$key, x$md5), ""), method = "radix")
cols <- c("access", "mapping_code_barrier", "spawning", "rearing",
          "lake_rearing", "wetland_rearing")
lines <- fail <- character(0)
stopifnot(setequal(vapply(m$tiles, function(x) x$config, ""), names(schemas)))
for (cf in names(schemas)) {
  e <- Filter(function(x) identical(x$config, cf), m$tiles)
  stopifnot(length(e) == 1L)
  e <- e[[1]]
  stopifnot(grepl("^tiles/v2/", e$key))
  f <- file.path(root, e$key)
  md5_ok <- identical(unname(tools::md5sum(f)), e$md5)
  src_ok <- identical(src(e$sources),
                      src(Filter(function(x) identical(x$config, cf), m$parts)))
  t <- read_tiles(f)
  t$k <- keyed(t)
  sp <- tolower(unlist(e$species))
  bad <- stats::setNames(integer(length(cols)), cols)
  seen <- stats::setNames(integer(length(cols)), cols)
  no_token <- token_blocked <- 0L
  for (x in sp) {
    d <- DBI::dbGetQuery(conn, sprintf(
      "SELECT s.blue_line_key::float8 AS blue_line_key,
              s.downstream_route_measure, a.access_%1$s AS access,
              nullif(split_part(c.mapping_code_%1$s, ';', 2), '') AS mapping_code_barrier,
              h.spawning::int AS spawning, h.rearing::int AS rearing,
              h.lake_rearing::int AS lake_rearing,
              h.wetland_rearing::int AS wetland_rearing
         FROM %2$s.streams s
         JOIN %2$s.streams_access a USING (id_segment, watershed_group_code)
         JOIN %2$s.streams_mapping_code c USING (id_segment, watershed_group_code)
         LEFT JOIN %2$s.streams_habitat_%1$s h USING (id_segment, watershed_group_code)
        WHERE s.watershed_group_code IN ('BULK','MORR')", x, schemas[[cf]]))
    i <- match(keyed(d), t$k)
    if (anyNA(i)) fail <- c(fail, sprintf("%s: %d segments not in the tiles", cf, sum(is.na(i))))
    if (nrow(d) != nrow(t) || nrow(d) != as.integer(e$features)) {
      fail <- c(fail, sprintf("%s %s: feature counts differ", cf, x))
    }
    for (cl in cols) {
      tc <- paste0(x, "_", cl)
      tv <- if (tc %in% names(t)) as.character(t[[tc]][i]) else rep(NA_character_, nrow(d))
      dv <- as.character(d[[cl]])
      bad[cl] <- bad[cl] + sum(is.na(tv) != is.na(dv) | (!is.na(tv) & !is.na(dv) & tv != dv))
      seen[cl] <- seen[cl] + sum(!is.na(tv))
    }
    acc <- t[[paste0(x, "_access")]]
    tk <- t[[paste0(x, "_mapping_code_barrier")]]
    # a column no tile carries is a token on no segment, not zero of them
    if (is.null(tk)) tk <- rep(NA_character_, nrow(t))
    no_token <- no_token + sum(acc %in% c(1L, 2L) & is.na(tk))
    token_blocked <- token_blocked + sum(acc %in% 0L & !is.na(tk))
  }
  lines <- c(lines, sprintf(
    "%s: %s, %s bytes, md5 equal %s, sources equal the root's parts %s; %d segments, species %s",
    cf, e$key, e$bytes, md5_ok, src_ok, nrow(t), paste(sp, collapse = ",")),
    sprintf("  %s: %d cells read, %d differ", cols, seen, bad),
    sprintf("  accessible with no token: %d; blocked with a token: %d", no_token, token_blocked))
  if (!md5_ok || !src_ok) fail <- c(fail, paste(cf, "md5 or sources"))
  if (sum(bad) + no_token + token_blocked > 0L) fail <- c(fail, paste(cf, "values"))
  # a column no tile carries would agree with NULLs only if the schema is empty
  if (any(seen[c("access", "mapping_code_barrier", "spawning")] == 0L)) fail <- c(fail, paste(cf, "a column is absent"))
}
writeLines(lines)
writeLines(lines, file.path(a[2], "tiles_check.txt"))
if (length(fail) > 0L) {
  message("check failed: ", paste(unique(fail), collapse = "; "))
  quit(status = 1L)
}
