# Old statement against new on the step's captured input (link#644, Phase 2).
#
# The SELECT of the spawning INSERT capture_entry.R kept, pointed at the
# entry snapshot, is run as captured ("old", fresh v0.60.1's text) and with
# `valid_clusters AS MATERIALIZED` ("new", the fix's text; for a statement
# without the lake gate the two texts are the same and the new run is
# skipped), each into a table of its own under its own clock, then compared
# as sets of id_segment both ways. Appends to equivalence.csv.
#
#   Rscript data-raw/logs/kokanee_connect_636/equivalence.R BABL default KO old
#   Rscript data-raw/logs/kokanee_connect_636/equivalence.R BABL default KO new
#   Rscript data-raw/logs/kokanee_connect_636/equivalence.R BABL default KO compare

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 4L, args[4] %in% c("old", "new", "compare"))
wsg <- toupper(args[1]); bundle <- args[2]; sp <- toupper(args[3]); arm <- args[4]
here <- "data-raw/logs/kokanee_connect_636"
source(file.path(here, "stamp.R"))
schema <- sprintf("zz644w_%s_%s", tolower(wsg), bundle)
snap <- sprintf("%s.streams_habitat_pre_cwb_%s", schema, tolower(sp))
sql <- paste(readLines(file.path(here, "sql", sprintf(
  "%s_%s_%s_spawn_insert.sql", tolower(wsg), bundle, tolower(sp)))), collapse = "\n")
hab <- sprintf("%s.streams_habitat", schema)
stopifnot(lengths(regmatches(sql, gregexpr(paste0(hab, " h[rs]\\b"), sql))) == 2L)
sql <- gsub(paste0(hab, " (h[rs])\\b"), paste0(snap, " \\1"), sql)
sel <- sub("^\\s*INSERT INTO pg_temp\\.frs_qual_spawn_[a-z]+ \\(id_segment\\)\\s*", "", sql)
stopifnot(grepl("^WITH rearing_segs AS", sel))
gate <- grepl("valid_clusters AS (", sel, fixed = TRUE)
out <- function(a) sprintf("%s.seg_%s_%s", schema, a, tolower(sp))

conn <- kc_conn()
DBI::dbExecute(conn, "SET statement_timeout = '180min'")
if (arm %in% c("old", "new")) {
  if (arm == "new") {
    if (!gate) {
      cat("[equivalence] no lake gate: the new text is the old one\n")
      quit(status = 0)
    }
    sel <- sub("valid_clusters AS (", "valid_clusters AS MATERIALIZED (", sel,
               fixed = TRUE)
    stopifnot(grepl("valid_clusters AS MATERIALIZED (", sel, fixed = TRUE))
  }
  DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", out(arm)))
  st <- kc_stamp(conn)
  t0 <- Sys.time()
  DBI::dbExecute(conn, sprintf("CREATE TABLE %s AS %s", out(arm), sel))
  min <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
  n <- DBI::dbGetQuery(conn, sprintf("SELECT count(*)::int n FROM %s", out(arm)))$n
  kc_append(cbind(data.frame(wsg = wsg, bundle = bundle, species = sp,
                             arm = arm, lake_gate = gate,
                             minutes = round(min, 3), rows = n), st),
            file.path(here, "equivalence_runs.csv"))
  cat(sprintf("[equivalence] %s %s %s %s %.2f min, %d rows\n", wsg, bundle, sp,
              arm, min, n))
} else {
  new <- if (gate) out("new") else out("old")
  d <- DBI::dbGetQuery(conn, sprintf(
    "SELECT (SELECT count(*) FROM %1$s)::int AS old_rows,
            (SELECT count(*) FROM %2$s)::int AS new_rows,
            (SELECT count(*) FROM (SELECT id_segment FROM %1$s EXCEPT
                                   SELECT id_segment FROM %2$s) x)::int AS old_only,
            (SELECT count(*) FROM (SELECT id_segment FROM %2$s EXCEPT
                                   SELECT id_segment FROM %1$s) x)::int AS new_only",
    out("old"), new))
  d <- cbind(data.frame(wsg = wsg, bundle = bundle, species = sp,
                        lake_gate = gate), d,
             identical = d$old_only == 0L && d$new_only == 0L &&
               d$old_rows == d$new_rows)
  kc_append(d, file.path(here, "equivalence.csv"))
  print(d, row.names = FALSE)
}
DBI::dbDisconnect(conn)
