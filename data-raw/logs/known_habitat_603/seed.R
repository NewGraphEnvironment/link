#!/usr/bin/env Rscript
# seed.R (copied from ../known_habitat_573/, link#584) — give a scratch persist schema the barrier and override rows of the
# groups its targets' access walks read (the line rule, R/lnk_wsg_deps.R),
# copied by SQL from one of this host's persisted builds, leaving out the schema's
# own targets, which its builds write (seeds.csv records the groups copied and their builds;
# data-raw/barriers_seed.R refuses here: the persisted builds predate their bundles'
# current config_hash).
#
# Usage: LNK_LOAD=loadall Rscript seed.R <config> <schema> <source_schema> <A,B,...>
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 4L)
config <- args[1]; schema <- args[2]; src <- args[3]
targets <- toupper(strsplit(args[4], ",")[[1]])
suppressPackageStartupMessages({ pkgload::load_all(quiet = TRUE); library(DBI) })
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
cfg <- lnk_config(config); cfg$pipeline$schema <- schema
lnk_persist_init(conn, cfg, species = cfg$species)
deps <- link:::.lnk_wsg_deps_line(conn)
need <- setdiff(unique(deps$dep[deps$wsg %in% targets]), targets)
cat(sprintf("seed %s from %s: %d groups: %s\n", schema, src, length(need),
            paste(sort(need), collapse = ",")))
cols <- function(s, t) DBI::dbGetQuery(conn, sprintf(
  "SELECT column_name FROM information_schema.columns WHERE table_schema = '%s' AND table_name = '%s' ORDER BY ordinal_position", s, t))[[1]]
in_list <- paste0("'", need, "'", collapse = ",")
for (t in c("barriers", "barrier_overrides")) {
  common <- intersect(cols(schema, t), cols(src, t))
  missing <- setdiff(cols(schema, t), common)
  DBI::dbExecute(conn, sprintf("DELETE FROM %s.%s WHERE watershed_group_code IN (%s)", schema, t, in_list))
  n <- DBI::dbExecute(conn, sprintf(
    "INSERT INTO %s.%s (%s) SELECT %s FROM %s.%s WHERE watershed_group_code IN (%s)",
    schema, t, paste(common, collapse = ","), paste(common, collapse = ","), src, t, in_list))
  cat(sprintf("  %s: %d rows; columns not in source: %s\n", t, n,
              if (length(missing)) paste(missing, collapse = ",") else "none"))
}
DBI::dbDisconnect(conn)
