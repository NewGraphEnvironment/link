# Phase 2 spike (link#335): default's tiles from the scratch table, by
# tippecanoe. Usage, from the repo root after load_scratch.R:
#   Rscript data-raw/logs/tiles_335/spike.R <out_dir> [<WSG>,<WSG>...]
# No groups: the province. Writes <out_dir>/<label>.geojsonseq, .pmtiles and
# a timing line; the stats are read by stats.sh.
pkgload::load_all(quiet = TRUE)
args <- commandArgs(trailingOnly = TRUE)
out_dir <- args[1]
wsgs <- if (length(args) > 1) strsplit(args[2], ",")[[1]] else character(0)
label <- if (length(wsgs)) paste(tolower(wsgs), collapse = "_") else "province"
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
table <- "zz335.fwa_v1_segment"
if (length(wsgs)) {
  table <- paste0("zz335.seg_", label)
  DBI::dbExecute(conn, sprintf("DROP TABLE IF EXISTS %s", table))
  DBI::dbExecute(conn, sprintf(
    "CREATE TABLE %s AS SELECT * FROM zz335.fwa_v1_segment
      WHERE watershed_group_code IN (%s)", table,
    paste(DBI::dbQuoteLiteral(conn, wsgs), collapse = ", ")))
}
species <- DBI::dbGetQuery(conn, sprintf(
  "SELECT DISTINCT species FROM %s WHERE config = 'default' ORDER BY 1",
  table))$species
ct <- link:::.lnk_tiles_contract()
sql <- link:::.lnk_tiles_features_sql(conn, table, "default", species, ct)
seq_path <- file.path(out_dir, paste0(label, ".geojsonseq"))
t0 <- Sys.time()
n <- link:::.lnk_tiles_features_write(conn, sql, seq_path)
t1 <- Sys.time()
pm <- file.path(out_dir, paste0(label, ".pmtiles"))
# relative names, run in out_dir: tippecanoe writes its command line into
# the file's metadata, so paths would make bytes differ by where it ran
targs <- c("-o", basename(pm), "--force", "--read-parallel", "--no-progress-indicator",
           "-n", "habitat", "-N", "link habitat, config default",
           "-l", ct$layer, "-Z", ct$minzoom, "-z", ct$maxzoom,
           basename(seq_path))
rc <- withr::with_dir(out_dir, system2("tippecanoe", shQuote(targs)))
t2 <- Sys.time()
stopifnot(rc == 0)
cat(sprintf(
  "%s features=%d species=%s write_min=%.1f tippecanoe_min=%.1f geojsonseq_mb=%.0f pmtiles_mb=%.1f\n",
  label, n, paste(species, collapse = ","),
  as.numeric(difftime(t1, t0, units = "mins")),
  as.numeric(difftime(t2, t1, units = "mins")),
  file.size(seq_path) / 1e6, file.size(pm) / 1e6))
DBI::dbDisconnect(conn)
