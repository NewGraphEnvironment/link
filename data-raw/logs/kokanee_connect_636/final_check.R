# The habitat after a whole connect, fresh v0.60.1 against the fix (link#644,
# Phase 2's second check). Restores <schema>.streams_habitat from
# streams_habitat_classified in place (keeping classify's indexes), runs
# lnk_pipeline_connect() with whichever fresh R_LIBS holds, copies the result
# to streams_habitat_connected_fix and compares it, every column and row,
# with streams_habitat_connected_v0601 (capture_entry.R's result). Appends
# to final_check.csv.
#
#   R_LIBS=<fix lib> FRESH_GIT_SHA=<fix sha> Rscript \
#     data-raw/logs/kokanee_connect_636/final_check.R BABL default

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L)
wsg <- toupper(args[1]); bundle <- args[2]
here <- "data-raw/logs/kokanee_connect_636"
source(file.path(here, "stamp.R"))
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
schema <- sprintf("zz644w_%s_%s", tolower(wsg), bundle)
conn <- kc_conn()
DBI::dbExecute(conn, "SET statement_timeout = '180min'")
cfg <- lnk_config(bundle)
cfg$pipeline$schema <- "zz644_pre_unused"
loaded <- lnk_load_overrides(cfg)

DBI::dbExecute(conn, sprintf("TRUNCATE %s.streams_habitat", schema))
DBI::dbExecute(conn, sprintf(
  "INSERT INTO %1$s.streams_habitat SELECT * FROM %1$s.streams_habitat_classified",
  schema))
DBI::dbExecute(conn, sprintf("ANALYZE %s.streams_habitat", schema))
st <- kc_stamp(conn)
t0 <- Sys.time()
lnk_pipeline_connect(conn, aoi = wsg, cfg = cfg, loaded = loaded, schema = schema)
min <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
DBI::dbExecute(conn, sprintf(
  "DROP TABLE IF EXISTS %s.streams_habitat_connected_fix", schema))
DBI::dbExecute(conn, sprintf(
  "CREATE TABLE %1$s.streams_habitat_connected_fix AS TABLE %1$s.streams_habitat",
  schema))
d <- DBI::dbGetQuery(conn, sprintf(
  "SELECT (SELECT count(*) FROM %1$s.streams_habitat_connected_v0601)::int AS v0601_rows,
          (SELECT count(*) FROM %1$s.streams_habitat_connected_fix)::int AS fix_rows,
          (SELECT count(*) FROM (TABLE %1$s.streams_habitat_connected_v0601 EXCEPT ALL
                                 TABLE %1$s.streams_habitat_connected_fix) x)::int AS v0601_only,
          (SELECT count(*) FROM (TABLE %1$s.streams_habitat_connected_fix EXCEPT ALL
                                 TABLE %1$s.streams_habitat_connected_v0601) x)::int AS fix_only",
  schema))
sp <- DBI::dbGetQuery(conn, sprintf(
  "SELECT species_code, count(*) FILTER (WHERE spawning)::int AS spawning
   FROM %s.streams_habitat_connected_fix GROUP BY 1 ORDER BY 1", schema))
d <- cbind(data.frame(wsg = wsg, bundle = bundle,
                      connect_minutes_fix = round(min, 3)), d,
           identical = d$v0601_only == 0L && d$fix_only == 0L,
           spawning_after = paste(sprintf("%s=%d", sp$species_code, sp$spawning),
                                  collapse = " "), st)
kc_append(d, file.path(here, "final_check.csv"))
print(d[, 1:8], row.names = FALSE)
DBI::dbDisconnect(conn)
