#!/usr/bin/env Rscript
# A copy of a review set with three values changed (link#694), for proof.R to
# fail on: the tiles stay as they were made from the real set.
#
#   Rscript data-raw/logs/review_tiles_694/altered.R <set dir> <copy dir>
#   Rscript data-raw/logs/review_tiles_694/proof.R <tiles dir> <copy dir> <out>
#
# One flag (habitat_default), one grade by 0.0002 and one no_grade, each on a
# segment and key of its own.
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L, !dir.exists(args[2]))
dir.create(args[2], recursive = TRUE)
stopifnot(file.copy(file.path(args[1], "keys.parquet"), args[2]))
duck <- DBI::dbConnect(duckdb::duckdb())
run <- function(...) invisible(DBI::dbExecute(duck, sprintf(...)))
run("SET enable_geoparquet_conversion = false")
run("CREATE TABLE s AS SELECT row_number() OVER () AS rn, * FROM read_parquet('%s')",
    file.path(args[1], "segments.parquet"))
one <- function(where) {
  DBI::dbGetQuery(duck, sprintf("SELECT min(rn)::INTEGER AS i FROM s WHERE %s",
                                where))$i
}
flag <- one("watershed_group_code = 'PINE' AND species_code = 'GR' AND stage = 'spawn' AND habitat_default")
grade <- one("watershed_group_code = 'SETN' AND species_code = 'CH' AND stage = 'rear' AND grade BETWEEN 0.5 AND 0.55")
why <- one("watershed_group_code = 'MORR' AND species_code = 'CO' AND stage = 'rear' AND no_grade = 'withheld'")
run("COPY (SELECT * EXCLUDE (rn) REPLACE (
             habitat_default AND rn <> %d AS habitat_default,
             CASE WHEN rn = %d THEN grade + 0.0002 ELSE grade END AS grade,
             CASE WHEN rn = %d THEN 'no_size' ELSE no_grade END AS no_grade)
             FROM s ORDER BY rn) TO '%s' (FORMAT parquet)", flag, grade, why,
    file.path(args[2], "segments.parquet"))
print(DBI::dbGetQuery(duck, sprintf(
  "SELECT watershed_group_code, species_code, stage FROM s WHERE rn IN (%d, %d, %d) ORDER BY ALL",
  flag, grade, why)))
DBI::dbDisconnect(duck, shutdown = TRUE)
