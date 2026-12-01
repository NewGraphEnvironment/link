# Load the published root's `default` config into a scratch table this work
# owns (zz335.fwa_v1_segment) on the local fwapg. The user's
# habitat.fwa_v1_segment is left as it is. Run from the repo root.
pkgload::load_all(quiet = TRUE)
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
cat <- lnk_catalog("s3://fresh-bc/habitat/fwa/v1/manifest.json")
t0 <- Sys.time()
res <- lnk_db_load(conn, cat, configs = "default",
                   table = "zz335.fwa_v1_segment")
message("loaded ", sum(res$rows), " rows from ", nrow(res), " parts in ",
        round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), " min")
DBI::dbDisconnect(conn)
