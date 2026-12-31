# Recompute minutes per group of the provincial runs in the published export (link#689).
#
#   aws s3 sync s3://fresh-bc/habitat/fwa/v1/provenance/ <dir>/provenance/ \
#     --exclude '*' --include 'recompute_id=*'
#   Rscript data-raw/logs/recompute_cost_689/minutes.R <dir>
#
# Reads each run's `log_recompute.parquet` records and writes minutes.csv (one row per run and
# group) and minutes_summary.csv (one row per run) beside this script. Stops unless every run holds
# 241 distinct groups, each finished once. No host is written.
run_ids <- c("20261114_171303-7d4d486c", "20261209_131519-291f2ca4",
             "20261225_090537-5117538f", "20261230_131328-1dc82bc1")

here <- dirname(sub("^--file=", "", grep("^--file=", commandArgs(FALSE), value = TRUE)[1]))
dir <- commandArgs(TRUE)[1]
files <- Sys.glob(file.path(dir, "provenance", "recompute_id=*", "log_recompute.parquet"))
if (length(files) == 0L) stop("no log_recompute.parquet under ", dir, "/provenance/", call. = FALSE)

conn <- DBI::dbConnect(duckdb::duckdb(shared_home = FALSE))
rc <- DBI::dbGetQuery(conn, sprintf(
  "SELECT run_uid, config_name, watershed_group_code, link_version, fresh_version, date_start, date_end,
          (epoch(date_end) - epoch(date_start)) / 60 AS minutes
   FROM read_parquet([%s], union_by_name = true, hive_partitioning = false)
   WHERE run_uid IN (%s) ORDER BY run_uid, watershed_group_code",
  paste0("'", files, "'", collapse = ", "), paste0("'", run_ids, "'", collapse = ", ")))
DBI::dbDisconnect(conn, shutdown = TRUE)

for (r in run_ids) {
  x <- rc[rc$run_uid == r, ]
  ok <- nrow(x) == 241L && length(unique(x$watershed_group_code)) == 241L &&
    !anyNA(x$date_end) && all(x$minutes > 0)
  if (!ok) {
    stop(r, ": want 241 distinct finished groups, got ", nrow(x), " rows, ",
         length(unique(x$watershed_group_code)), " groups, ", sum(is.na(x$date_end)),
         " unfinished", call. = FALSE)
  }
}

# Most recomputes running at one moment: +1 at each start, -1 at each end, an end first on a tie.
at_once <- function(x) {
  t <- c(as.numeric(x$date_start), as.numeric(x$date_end))
  d <- rep(c(1L, -1L), each = nrow(x))
  max(cumsum(d[order(t, d)]))
}
summary_row <- function(x) {
  top <- which.max(x$minutes)
  data.frame(
    run_uid = x$run_uid[1], config = x$config_name[1], link = x$link_version[1],
    fresh = x$fresh_version[1], groups = nrow(x), minutes_summed = round(sum(x$minutes), 1),
    minutes_median = round(stats::median(x$minutes), 2), longest = x$watershed_group_code[top],
    minutes_longest = round(x$minutes[top], 1), at_once = at_once(x),
    span_minutes = round(as.numeric(max(x$date_end) - min(x$date_start), units = "mins"), 1))
}
out <- do.call(rbind, lapply(run_ids, function(r) summary_row(rc[rc$run_uid == r, ])))
rc$minutes <- sprintf("%.4f", rc$minutes)
utils::write.csv(rc[c("run_uid", "config_name", "watershed_group_code", "minutes", "link_version", "fresh_version")],
                 file.path(here, "minutes.csv"), row.names = FALSE, quote = FALSE)
utils::write.csv(out, file.path(here, "minutes_summary.csv"), row.names = FALSE, quote = FALSE)
print(out)
