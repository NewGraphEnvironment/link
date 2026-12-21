# Build one group under one bundle up to classify, into a schema of its own
# (link#644, Phase 1). The phases are called as R/lnk_pipeline_run.R calls
# them (neither bundle uses `pipeline: gradient: source: parent`), then the
# classified habitat table is copied to `streams_habitat_classified`, the
# input every later step here restores from. Nothing is persisted.
#
# Run from the link worktree root, with fresh v0.60.1 alone in R_LIBS:
#   R_LIBS=<lib> FRESH_GIT_SHA=<sha> Rscript \
#     data-raw/logs/kokanee_connect_636/build_pre_connect.R BABL default
# Schema: zz644w_<wsg>_<bundle>; refused if it exists.

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L)
wsg <- toupper(args[1])
bundle <- args[2]
stopifnot(grepl("^[A-Z]{4}$", wsg), bundle %in% c("default", "bcfishpass"))
here <- "data-raw/logs/kokanee_connect_636"
stopifnot(file.exists(file.path(here, "stamp.R")))
source(file.path(here, "stamp.R"))
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))

schema <- sprintf("zz644w_%s_%s", tolower(wsg), bundle)
conn <- kc_conn()
if (nrow(DBI::dbGetQuery(conn, sprintf(
  "SELECT 1 FROM pg_namespace WHERE nspname = '%s'", schema))) > 0L) {
  stop("schema ", schema, " exists: drop it by hand first", call. = FALSE)
}
cfg <- lnk_config(bundle)
cfg$pipeline$schema <- "zz644_pre_unused"
loaded <- lnk_load_overrides(cfg)
species <- lnk_pipeline_species(cfg, loaded, wsg)
cat(sprintf("[build_pre_connect] %s %s species: %s\n", wsg, bundle,
            paste(species, collapse = " ")))

out <- file.path(here, "build_pre_connect.csv")
step <- function(name, expr) {
  st <- kc_stamp(conn)
  t0 <- Sys.time()
  force(expr)
  min <- as.numeric(difftime(Sys.time(), t0, units = "mins"))
  kc_append(cbind(data.frame(wsg = wsg, bundle = bundle, step = name,
                             minutes = round(min, 3)), st), out)
  cat(sprintf("[build_pre_connect] %s %s %s %.2f min\n", wsg, bundle, name, min))
}

t_all <- Sys.time()
step("setup", lnk_pipeline_setup(conn, schema, overwrite = FALSE))
step("load", lnk_pipeline_load(conn, aoi = wsg, cfg = cfg, loaded = loaded,
                               schema = schema))
step("prepare", lnk_pipeline_prepare(conn, aoi = wsg, cfg = cfg,
                                     loaded = loaded, schema = schema,
                                     conn_tunnel = conn))
step("crossings", lnk_pipeline_crossings(conn, aoi = wsg, cfg = cfg,
                                         loaded = loaded, schema = schema))
step("break", lnk_pipeline_break(conn, aoi = wsg, cfg = cfg, loaded = loaded,
                                 schema = schema))
step("classify", lnk_pipeline_classify(conn, aoi = wsg, cfg = cfg,
                                       loaded = loaded, schema = schema))
# One statement per call: RPostgres prepares each, and a prepared statement
# takes one command.
DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s.observations_province",
                             schema))
DBI::dbExecute(conn, sprintf(
  "CREATE TABLE %1$s.streams_habitat_classified AS TABLE %1$s.streams_habitat",
  schema))
n <- DBI::dbGetQuery(conn, sprintf(
  "SELECT species_code, count(*) FILTER (WHERE spawning)::int AS spawning,
          count(*) FILTER (WHERE rearing)::int AS rearing
   FROM %s.streams_habitat_classified GROUP BY 1 ORDER BY 1", schema))
print(n)
cat(sprintf("[build_pre_connect] %s %s done in %.2f min\n", wsg, bundle,
            as.numeric(difftime(Sys.time(), t_all, units = "mins"))))
DBI::dbDisconnect(conn)
