# A whole build as data-raw/wsg_run_one.R makes it, into a working schema of
# its own (link#644, Phase 4). Used for TAKL only: wsg_run_one.R writes
# working_<wsg>, and this host holds a working_takl this move did not make.
# Same calls: the downstream check in LNK_GUARD_DOWNSTREAM's mode with its
# note, then lnk_pipeline_run(mapping_code = TRUE, cleanup_working = FALSE,
# habitat_gate from LNK_HABITAT_GATE) into LNK_SCHEMA, then the working
# schema dropped. No stall sampler. Load the trace with R_PROFILE_USER.
#
#   LNK_SCHEMA=zz644_after LNK_RUN_LABEL=... LNK_GUARD_DOWNSTREAM=warn \
#   LNK_GUARD_DOWNSTREAM_NOTE=... Rscript \
#     data-raw/logs/kokanee_connect_636/build_whole.R TAKL default

args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 2L)
wsg <- toupper(args[1]); config <- args[2]
stopifnot(nzchar(Sys.getenv("LNK_SCHEMA")), nzchar(Sys.getenv("LNK_RUN_LABEL")))
suppressPackageStartupMessages(pkgload::load_all(quiet = TRUE))
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
cat(sprintf("[build_whole] %s statement_timeout=%s\n", wsg,
            DBI::dbGetQuery(conn, "SHOW statement_timeout")[[1]]))
cfg <- lnk_config(config)
cfg$pipeline$schema <- Sys.getenv("LNK_SCHEMA")
loaded <- lnk_load_overrides(cfg)
note <- Sys.getenv("LNK_GUARD_DOWNSTREAM_NOTE")
guard <- lnk_wsg_downstream_check(conn, aoi = wsg, cfg = cfg, loaded = loaded,
  on_fail = Sys.getenv("LNK_GUARD_DOWNSTREAM", "error"),
  override = if (nzchar(note)) note else NA_character_)
working <- sprintf("zz644k_%s", tolower(wsg))
t0 <- Sys.time()
lnk_pipeline_run(conn, aoi = wsg, cfg = cfg, loaded = loaded, schema = working,
                 mapping_code = TRUE, cleanup_working = FALSE,
                 habitat_gate = !identical(Sys.getenv("LNK_HABITAT_GATE", "1"), "0"),
                 notes = guard$note)
cat(sprintf("[build_whole] %s done in %.1f min (persist=%s)\n", wsg,
            as.numeric(difftime(Sys.time(), t0, units = "mins")), cfg$pipeline$schema))
DBI::dbExecute(conn, sprintf("DROP SCHEMA IF EXISTS %s CASCADE", working))
DBI::dbDisconnect(conn)
