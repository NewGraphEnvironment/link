#!/usr/bin/env Rscript
# Prove built review tiles (link#694) against the review set they are of.
#
#   Rscript data-raw/logs/review_tiles_694/proof.R <tiles dir> <set dir> <out dir>
#
# Uses none of the builder's code, and loads no link: it decodes the top zoom
# with tippecanoe-decode and compares every segment and column with
# segments.parquet, and keys.json with keys.parquet. The columns are written out
# here, not read from the contract. Writes verdict.csv and groups.csv, and exits
# 1 on any failure.
#
# Numbers are parsed by duckdb. R's own as.numeric() is off in the last bit for
# about one upstream_route_measure in eight here, and a few of the key's, which
# reads as tiles that lost digits.
#
# To see it fail: altered.R makes a copy of the set with three values changed.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 3L)
tiles <- file.path(args[1], "review.pmtiles")
set <- file.path(args[2], "segments.parquet")
out <- args[3]
dir.create(out, recursive = TRUE, showWarnings = FALSE)

verdict <- list()
check <- function(what, ok, found) {
  ok <- isTRUE(ok)
  verdict[[length(verdict) + 1L]] <<- data.frame(
    check = what, result = if (ok) "PASS" else "FAIL", found = found)
  cat(if (ok) "PASS" else "FAIL", " ", what, ": ", found, "\n", sep = "")
}

duck <- DBI::dbConnect(duckdb::duckdb())
q <- function(...) DBI::dbGetQuery(duck, sprintf(...))
run <- function(...) invisible(DBI::dbExecute(duck, sprintf(...)))
run("SET threads = 4")
run("SET enable_geoparquet_conversion = false")
run("CREATE VIEW seg AS SELECT * FROM read_parquet('%s')", set)
key <- q("SELECT species_code AS sp, stage, count(grade) AS g,
                 count(no_grade) AS n, count(stream_branch) AS b
            FROM seg GROUP BY ALL ORDER BY ALL")
species <- unique(key$sp)
types <- c(habitat_tuned = "INTEGER", habitat_default = "INTEGER",
           stream_branch = "INTEGER", grade = "DOUBLE", grade_class = "VARCHAR",
           no_grade = "VARCHAR")
seg_types <- c(blue_line_key = "INTEGER", downstream_route_measure = "DOUBLE",
               upstream_route_measure = "DOUBLE",
               watershed_group_code = "VARCHAR", stream_order = "INTEGER",
               edge_type = "INTEGER")

# ---- decode ------------------------------------------------------------------
raw <- tempfile(fileext = ".json")
rc <- system2("tippecanoe-decode", c("-c", "-Z", 14, "-z", 14, shQuote(tiles)),
              stdout = raw)
stopifnot(rc == 0L)
run("CREATE TABLE piece AS SELECT l FROM read_csv('%s', columns = {'l': 'VARCHAR'},
       header = false, delim = '\\x01', quote = '', escape = '',
       auto_detect = false, max_line_size = 20000000)
      WHERE contains(l, '\"blue_line_key\"')", raw)
unlink(raw)
prefix <- tolower(paste(key$sp, key$stage, sep = "_"))
cols <- c(seg_types,
          stats::setNames(rep("INTEGER", length(species)),
                          paste0(tolower(species), "_access")),
          unlist(lapply(prefix, function(p) {
            stats::setNames(types, paste(p, names(types), sep = "_"))
          })))
# a value blank in the whole set has no column in the tiles
want <- setdiff(names(cols), unlist(lapply(seq_along(prefix), function(i) {
  paste(prefix[i], c(if (key$g[i] == 0) c("grade", "grade_class"),
                     if (key$n[i] == 0) "no_grade",
                     if (key$b[i] == 0) "stream_branch"), sep = "_")
})))
run("CREATE TABLE prop AS
     SELECT regexp_extract(l, '\"properties\": *\\{([^{}]*)\\}', 1) AS p,
            regexp_extract(l, '\"coordinates\": *(.*)$', 1) AS xy FROM piece")
held <- q("SELECT DISTINCT unnest(regexp_extract_all(p, '\"([a-z_]+)\": ', 1)) AS n
             FROM prop")$n
check("the tiles hold these columns and no others", setequal(held, want),
      sprintf("%d columns, %d not expected, %d missing", length(held),
              length(setdiff(held, want)), length(setdiff(want, held))))
run("CREATE TABLE tile AS SELECT DISTINCT %s FROM prop", paste(sprintf(
  "nullif(regexp_extract(p, '\"%s\": \"?([^\",]*[^\", ])', 1), '')::%s AS %s",
  names(cols), cols, names(cols)), collapse = ",\n  "))

# ---- segments ----------------------------------------------------------------
n <- q("SELECT (SELECT count(*) FROM prop) AS pieces, count(*) AS rows,
               count(DISTINCT (blue_line_key, downstream_route_measure)) AS seg
          FROM tile")
check("a segment's pieces in different tiles hold the same values",
      n$rows == n$seg, sprintf("%.0f pieces of %.0f segments", n$pieces, n$seg))
run("CREATE TABLE s AS SELECT DISTINCT %s FROM seg",
    paste(names(seg_types), collapse = ", "))
on <- "ON t.blue_line_key = s.blue_line_key AND
          t.downstream_route_measure = s.downstream_route_measure"
n <- q("SELECT count(s.blue_line_key) AS s, count(t.blue_line_key) AS t,
               count(*) FILTER (WHERE t.blue_line_key IS NULL) AS lost,
               count(*) FILTER (WHERE s.blue_line_key IS NULL) AS made
          FROM s FULL JOIN tile t %s", on)
check("every segment of the set is in the tiles, and no other is",
      n$lost == 0 && n$made == 0 && n$s > 0,
      sprintf("%.0f in the set, %.0f in the tiles, %.0f lost, %.0f made", n$s,
              n$t, n$lost, n$made))
for (c in names(seg_types)[-(1:2)]) {
  d <- q("SELECT count(*) AS n FROM s LEFT JOIN tile t %s
           WHERE t.%s IS DISTINCT FROM s.%s", on, c, c)$n
  check(paste(c, "is the set's, exactly"), d == 0, sprintf("%.0f differ", d))
}

# ---- each species and stage, by group ----------------------------------------
# Every segment is compared for every key: where the set has no row for it, the
# species is not modelled there and the tiles must hold nothing.
per <- list()
gap <- 0
for (i in seq_len(nrow(key))) {
  cmp <- c(stats::setNames(paste(prefix[i], names(types), sep = "_"),
                           names(types)),
           access = paste0(tolower(key$sp[i]), "_access"))
  for (c in names(cmp)) {
    # 4 decimals: half of the last, and a hair for the doubles on either side
    differ <- if (c == "grade") {
      sprintf("(t.%1$s IS NULL) <> (r.grade IS NULL) OR
               coalesce(abs(t.%1$s - r.grade) > 5e-5 + 1e-9, false)", cmp[[c]])
    } else {
      sprintf("t.%s IS DISTINCT FROM r.%s%s", cmp[[c]], c,
              if (c %in% names(types)[1:3]) "::INTEGER" else "")
    }
    x <- q("SELECT s.watershed_group_code, count(*)::INTEGER AS segments,
                   count(r.%s)::INTEGER AS with_value,
                   (count(*) FILTER (WHERE %s))::INTEGER AS differ
              FROM s LEFT JOIN tile t %s
              LEFT JOIN (SELECT * FROM seg WHERE species_code = '%s'
                                             AND stage = '%s') r
                ON r.blue_line_key = s.blue_line_key AND
                   r.downstream_route_measure = s.downstream_route_measure
             GROUP BY ALL ORDER BY ALL", c, differ, on, key$sp[i], key$stage[i])
    per[[length(per) + 1L]] <- cbind(species = key$sp[i], stage = key$stage[i],
                                     column = c, x)
  }
  gap <- max(gap, q("SELECT coalesce(max(abs(t.%s - r.grade)), 0) AS g
                       FROM tile t JOIN seg r USING (blue_line_key,
                                                     downstream_route_measure)
                      WHERE r.species_code = '%s' AND r.stage = '%s'",
                    cmp[["grade"]], key$sp[i], key$stage[i])$g)
}
per <- do.call(rbind, per)
write.csv(per, file.path(out, "groups.csv"), row.names = FALSE)
for (c in c(names(types), "access")) {
  p <- per[per$column == c, ]
  bad <- p[p$differ > 0, ]
  check(paste(c, "is the set's in each group, absent where it is blank"),
        nrow(bad) == 0, paste0(
          sprintf("%d values over %d keys and %d groups", sum(p$with_value),
                  nrow(key), length(unique(p$watershed_group_code))),
          if (c == "grade") sprintf(", at most %.2g apart", gap),
          if (nrow(bad)) paste0("; ", paste(sprintf(
            "%d in %s %s %s", bad$differ, bad$species, bad$stage,
            bad$watershed_group_code), collapse = ", "))))
}

# ---- the lines ---------------------------------------------------------------
# A sample's tile pieces against the set's own lines, in a web map's metres,
# both ways: no point of the tiles off the line, no vertex of the line far from
# the tiles. A tile unit at zoom 14 is 1/4096 of a tile.
set.seed(694)
grp <- q("SELECT blue_line_key AS b, downstream_route_measure AS d,
                 watershed_group_code AS w FROM s ORDER BY ALL")
pick <- grp[unlist(lapply(split(seq_len(nrow(grp)), grp$w), sample, 250)), ]
pick$j <- seq_len(nrow(pick))
duckdb::duckdb_register(duck, "pick", pick)
w <- q("SELECT j, any_value(geometry) AS g FROM pick JOIN seg
           ON b = blue_line_key AND d = downstream_route_measure
         GROUP BY j ORDER BY j")
line <- sf::st_transform(sf::st_as_sfc(structure(as.list(w$g), class = "WKB"),
                                       crs = 3005), 3857)
xy <- q("SELECT j, row_number() OVER () AS part, xy FROM pick JOIN (
           SELECT regexp_extract(p, '\"blue_line_key\": ([0-9]+)', 1)::INTEGER AS b,
                  regexp_extract(p, '\"downstream_route_measure\": ([-0-9.e+]+)',
                                 1)::DOUBLE AS d, xy FROM prop) USING (b, d)
         ORDER BY j")
piece <- lapply(xy$xy, function(z) {
  # one line, or several where a piece leaves the tile and comes back
  part <- strsplit(gsub(" ", "", z), "]],[[", fixed = TRUE)[[1]]
  lapply(part, function(a) {
    matrix(as.numeric(regmatches(a, gregexpr("-?[0-9]+\\.[0-9]+", a))[[1]]),
           ncol = 2L, byrow = TRUE)
  })
})
drawn <- lapply(split(piece, xy$j), function(p) unlist(p, recursive = FALSE))
off <- vapply(seq_len(nrow(pick)), function(j) {
  m <- sf::st_transform(sf::st_sfc(sf::st_multilinestring(drawn[[j]]),
                                   crs = 4326), 3857)
  point <- function(g) {
    v <- sf::st_coordinates(g)[, 1:2, drop = FALSE]
    sf::st_cast(sf::st_sfc(sf::st_multipoint(v), crs = 3857), "POINT")
  }
  c(max(as.numeric(sf::st_distance(point(m), line[j]))),
    max(as.numeric(sf::st_distance(point(line[j]), m))))
}, numeric(2))
unit <- 2 * pi * 6378137 / 2^14 / 4096
# a point can move a unit east and a unit north, and is printed to 6 decimals
# of a degree; tippecanoe also drops vertices within a unit of the line
edge <- sqrt(2) * (unit + 5e-7 * pi * 6378137 / 180)
check("a sample's points in the tiles are on the set's lines, within a tile unit each way",
      max(off[1, ]) <= edge, sprintf("%d segments, at most %.2f Web Mercator m off; a unit is %.2f",
                                     ncol(off), max(off[1, ]), unit))
check("and the set's lines are drawn whole, within a unit more",
      max(off[2, ]) <= edge + unit, sprintf("at most %.2f Web Mercator m from a vertex to the tiles",
                                            max(off[2, ])))

# ---- the words ---------------------------------------------------------------
j <- jsonlite::fromJSON(file.path(args[1], "keys.json"), simplifyVector = FALSE)
k <- q("SELECT * FROM read_parquet('%s') ORDER BY species_code, stage",
       file.path(args[2], "keys.parquet"))
words <- c("rule_id", "species_code", "stage", "status", "drawn",
           "rule_published", "rule_drawn", "difference", "grades", "reference")
bad <- sum(vapply(words, function(c) {
  got <- lapply(j$keys, function(e) if (is.null(e[[c]])) NA else e[[c]])
  !identical(unlist(got), k[[c]])
}, logical(1)))
gr <- vapply(j$keys, function(e) paste(unlist(e$groups), collapse = ";"), "")
check("keys.json is the key table, every key and value",
      bad == 0 && identical(gr, ifelse(is.na(k$groups), "", k$groups)),
      sprintf("%d keys, %d columns differ", length(j$keys), bad))
p <- unlist(lapply(j$keys, `[[`, "column_prefix"))
check("each key with groups has its columns under its prefix",
      setequal(p, paste0(prefix, "_")) &&
        all(paste0(p, "habitat_tuned") %in% held), sprintf("%d keys", length(p)))

DBI::dbDisconnect(duck, shutdown = TRUE)
v <- do.call(rbind, verdict)
write.csv(v, file.path(out, "verdict.csv"), row.names = FALSE)
cat(sum(v$result == "PASS"), "of", nrow(v), "checks pass\n")
if (any(v$result != "PASS")) quit(status = 1L, save = "no")
