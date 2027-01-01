# #510: lnk_persist_init() on `fresh`, the bcfishpass bundle's persist schema,
# so its near-river table carries linear_feature_id. Lists what holds a lock on
# the schema first and stops if anything does.
pkgload::load_all(".", quiet = TRUE)
conn <- lnk_db_conn(host = "localhost", port = 5432, dbname = "fwapg",
                    user = "postgres", password = "postgres")
q <- function(x) DBI::dbGetQuery(conn, x)
locks <- "SELECT l.pid, c.relname, l.mode FROM pg_locks l JOIN pg_class c ON c.oid = l.relation
  JOIN pg_namespace n ON n.oid = c.relnamespace
  WHERE n.nspname = 'fresh' AND l.pid <> pg_backend_pid()
    AND c.relname NOT IN ('modelled_stream_crossings', 'crossings_vw_bcfp', 'streams_vw_bcfp')"
held <- q(locks)
print(held)
stopifnot(nrow(held) == 0)
has <- "SELECT count(*)::int AS n FROM information_schema.columns WHERE table_schema = 'fresh'
  AND table_name = 'streams_near_river' AND column_name = 'linear_feature_id'"
cat("linear_feature_id before:", q(has)$n, "\n")
DBI::dbExecute(conn, "SET lock_timeout = '20s'")
cfg <- lnk_config("bcfishpass")
stopifnot(identical(cfg$pipeline$schema, "fresh"))
lnk_persist_init(conn, cfg = cfg, species = cfg$species)
cat("linear_feature_id after:", q(has)$n, "\n")
print(q("SELECT count(*)::int AS rows, count(*) FILTER (WHERE linear_feature_id IS NULL)::int AS blank FROM fresh.streams_near_river"))
