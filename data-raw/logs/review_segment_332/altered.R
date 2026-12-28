#!/usr/bin/env Rscript
# Show proof.R fails: write copies of a built set with one thing changed in each
# (link#332), run it on every one, and record which checks failed.
#
#   Rscript data-raw/logs/review_segment_332/altered.R <set dir> <scratch> <out.csv>
args <- commandArgs(trailingOnly = TRUE)
src <- args[1]
scratch <- args[2]
duck <- DBI::dbConnect(duckdb::duckdb())
invisible(DBI::dbExecute(duck, "SET enable_geoparquet_conversion = false"))
at <- "blue_line_key = (SELECT min(blue_line_key) FROM t WHERE grade IS NOT NULL)"
# the copies keep the file's own geo metadata, so only the change can fail
geo <- DBI::dbGetQuery(duck, sprintf(
  "SELECT decode(value) AS v FROM parquet_kv_metadata('%s')
    WHERE decode(key) = 'geo'", file.path(src, "segments.parquet")))$v
stopifnot(length(geo) == 1L)
# what to select in place of the file's rows
alter <- c(
  flag = "* REPLACE (CASE WHEN %s THEN NOT habitat_default ELSE habitat_default END AS habitat_default)",
  grade = "* REPLACE (CASE WHEN %s THEN grade / 2 ELSE grade END AS grade)",
  status = "* REPLACE (CASE WHEN %s THEN 'underpowered' ELSE status END AS status)",
  line = "* REPLACE (CASE WHEN %s THEN lead(geometry, 40) OVER () ELSE geometry END AS geometry)")
for (n in names(alter)) {
  d <- file.path(scratch, n)
  dir.create(d, recursive = TRUE, showWarnings = FALSE)
  file.copy(file.path(src, "keys.parquet"), d, overwrite = TRUE)
  invisible(DBI::dbExecute(duck, sprintf(
    "COPY (WITH t AS (SELECT * FROM read_parquet('%s')) SELECT %s FROM t)
       TO '%s' (FORMAT parquet, COMPRESSION zstd, KV_METADATA {geo: '%s'})",
    file.path(src, "segments.parquet"), sprintf(alter[[n]], at),
    file.path(d, "segments.parquet"), gsub("'", "''", geo, fixed = TRUE))))
}
DBI::dbDisconnect(duck, shutdown = TRUE)
rows <- parallel::mclapply(names(alter), function(n) {
  st <- suppressWarnings(system2("Rscript", c(
    "data-raw/logs/review_segment_332/proof.R", shQuote(file.path(scratch, n)),
    shQuote(file.path(scratch, n, "out"))), stdout = FALSE, stderr = FALSE))
  v <- file.path(scratch, n, "out", "verdict.csv")
  v <- if (file.exists(v)) utils::read.csv(v) else NULL
  data.frame(altered = n, exit = st, checks = NROW(v),
             failed = paste(v$check[v$result != "PASS"], collapse = "; "))
}, mc.cores = 4L)
rows <- do.call(rbind, rows)
utils::write.csv(rows, args[3], row.names = FALSE)
print(rows)
stopifnot(rows$exit == 1L, nzchar(rows$failed))
