# Run fresh's connect step on a pre-connect build and capture what the
# connected-waterbody spawning step reads (link#644, Phase 1).
#
# Restores <schema>.streams_habitat from streams_habitat_classified (in place,
# keeping its indexes, then ANALYZE), then
# calls lnk_pipeline_connect() (which calls fresh::frs_habitat_connect() as a
# build does) with two traces on fresh's namespace:
#   - .frs_connected_waterbody: on entry, copies the species' rows of the
#     habitat table to streams_habitat_pre_cwb_<sp> (its input, after the
#     rearing cluster) and stamps the time; on exit, stamps again.
#   - .frs_db_execute: while inside that step, times every statement and
#     keeps the SQL of the spawning INSERT (the one naming rearing_segs).
# Then copies the final habitat to streams_habitat_connected_v0601.
#
#   R_LIBS=<v0.60.1 lib> FRESH_GIT_SHA=<sha> Rscript \
#     data-raw/logs/kokanee_connect_636/capture_entry.R BABL default
# Statements are bounded at 180 min.

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L)
wsg <- toupper(args[1])
bundle <- args[2]
stopifnot(grepl("^[A-Z]{4}$", wsg), bundle %in% c("default", "bcfishpass"))
here <- "data-raw/logs/kokanee_connect_636"
source(file.path(here, "stamp.R"))
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))

schema <- sprintf("zz644w_%s_%s", tolower(wsg), bundle)
conn <- kc_conn()
DBI::dbExecute(conn, "SET statement_timeout = '180min'")
cfg <- lnk_config(bundle)
cfg$pipeline$schema <- "zz644_pre_unused"
loaded <- lnk_load_overrides(cfg)

# Restore in place (truncate and insert), so the table keeps the indexes
# classify built; a CREATE TABLE AS copy would drop them and change the plan.
# One statement per call (RPostgres prepares each).
DBI::dbExecute(conn, sprintf("TRUNCATE %s.streams_habitat", schema))
DBI::dbExecute(conn, sprintf(
  "INSERT INTO %1$s.streams_habitat SELECT * FROM %1$s.streams_habitat_classified",
  schema))
DBI::dbExecute(conn, sprintf("ANALYZE %s.streams_habitat", schema))
idx <- DBI::dbGetQuery(conn, sprintf(
  "SELECT indexdef FROM pg_indexes WHERE schemaname = '%s'
   AND tablename IN ('streams', 'streams_habitat') ORDER BY 1", schema))
cat(sprintf("[capture] %s %s indexes on streams and streams_habitat:\n%s\n",
            wsg, bundle, paste(idx$indexdef, collapse = "\n")))

kc <- new.env()
assign("kc", kc, envir = globalenv())
kc$in_cwb <- FALSE
kc$schema <- schema
kc$wsg <- wsg
kc$bundle <- bundle
kc$out <- file.path(here, "capture_entry.csv")
kc$sqldir <- file.path(here, "sql")
dir.create(kc$sqldir, showWarnings = FALSE)
kc$n <- 0L
kc$conn <- conn

trace(".frs_connected_waterbody", where = asNamespace("fresh"), print = FALSE,
  tracer = quote({
    kc$sp <- species
    kc$lake_adjacent <- lake_adjacent
    snap <- sprintf("%s.streams_habitat_pre_cwb_%s", kc$schema, tolower(species))
    DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", snap))
    DBI::dbExecute(conn, sprintf(
      "CREATE TABLE %s AS SELECT * FROM %s WHERE species_code = '%s'",
      snap, habitat, species))
    kc$st <- kc_stamp(kc$conn)
    kc$t_entry <- Sys.time()
    kc$in_cwb <- TRUE
  }),
  exit = quote({
    kc$in_cwb <- FALSE
    kc_append(cbind(data.frame(
      wsg = kc$wsg, bundle = kc$bundle, species = kc$sp,
      lake_adjacent = kc$lake_adjacent, statement = "step_whole",
      minutes = round(as.numeric(difftime(Sys.time(), kc$t_entry,
                                          units = "mins")), 3),
      sql_file = NA_character_), kc$st), kc$out)
    cat(sprintf("[capture] %s %s %s step %.2f min\n", kc$wsg, kc$bundle, kc$sp,
                as.numeric(difftime(Sys.time(), kc$t_entry, units = "mins"))))
  }))

trace(".frs_db_execute", where = asNamespace("fresh"), print = FALSE,
  tracer = quote(if (isTRUE(kc$in_cwb)) {
    kc$cur_sql <- sql
    kc$cur_st <- kc_stamp(kc$conn)
    kc$cur_t <- Sys.time()
  }),
  exit = quote(if (isTRUE(kc$in_cwb)) {
    s <- gsub("\\s+", " ", kc$cur_sql)
    label <- if (grepl("rearing_segs", s)) "spawn_insert" else
      if (grepl("^ ?INSERT INTO pg_temp.frs_trace_lfid", s)) "trace_downstream" else
      if (grepl("^ ?INSERT INTO pg_temp.frs_qual_spawn", s)) "trace_to_segments" else
      if (grepl("^ ?UPDATE .* SET spawning = FALSE", s)) "subtractive" else
      if (grepl("^ ?UPDATE", s)) "additive" else
      substr(trimws(s), 1, 40)
    f <- NA_character_
    if (label == "spawn_insert") {
      kc$n <- kc$n + 1L
      f <- file.path(kc$sqldir, sprintf("%s_%s_%s_spawn_insert.sql",
                                        tolower(kc$wsg), kc$bundle, tolower(kc$sp)))
      writeLines(kc$cur_sql, f)
    }
    kc_append(cbind(data.frame(
      wsg = kc$wsg, bundle = kc$bundle, species = kc$sp,
      lake_adjacent = kc$lake_adjacent, statement = label,
      minutes = round(as.numeric(difftime(Sys.time(), kc$cur_t,
                                          units = "mins")), 3),
      sql_file = f), kc$cur_st), kc$out)
  }))

t0 <- Sys.time()
lnk_pipeline_connect(conn, aoi = wsg, cfg = cfg, loaded = loaded,
                     schema = schema)
connect_min <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
cat(sprintf("[capture] %s %s connect done in %.2f min\n", wsg, bundle,
            connect_min))
# The whole connect step at v0.60.1, beside final_check.csv's under the fix.
# The five rows written on 2026-12-20 were copied from this line's output,
# before the script wrote them itself.
kc_append(data.frame(wsg = wsg, bundle = bundle,
                     connect_minutes_v0601 = round(connect_min, 2),
                     source = "capture_entry.R"),
          file.path(here, "capture_connect.csv"))
DBI::dbExecute(conn, sprintf(
  "DROP TABLE IF EXISTS %s.streams_habitat_connected_v0601", schema))
DBI::dbExecute(conn, sprintf(
  "CREATE TABLE %1$s.streams_habitat_connected_v0601 AS TABLE %1$s.streams_habitat",
  schema))
DBI::dbDisconnect(conn)
