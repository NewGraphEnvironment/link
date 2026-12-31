#!/usr/bin/env Rscript
# wet_part.R — the wet release link pins loads one small published part of the
# current flow data, `area_source` included (#730, for #687's reload).
#
# Usage: R_LIBS=<library holding wet 0.4.7 alone> Rscript wet_part.R
# Writes only the schema wet_pin_scratch, which it makes and drops.
stopifnot(as.character(utils::packageVersion("wet")) == "0.4.7")
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg", host = "localhost",
                       port = 5432L, user = "postgres", password = "postgres")
q <- function(s) DBI::dbGetQuery(conn, s)
if (q("SELECT count(*)::int n FROM pg_namespace WHERE nspname = 'wet_pin_scratch'")$n) {
  stop("wet_pin_scratch exists and this run did not make it", call. = FALSE)
}
before <- q("SELECT obj_description('discharge.fwa_v1_segment_monthly'::regclass) c,
                    pg_relation_size('discharge.fwa_v1_segment_monthly')::float8 b")
cat0 <- wet::wet_catalog()
i <- which(cat0$dataset == "discharge/fwa/v1/segment_monthly" & cat0$scenario == "historical" &
             cat0$source == "wet_balance" & cat0$code == "945")
stopifnot(length(i) == 1L)
part <- cat0[i, ]
at <- attributes(cat0)
for (a in setdiff(names(at), c("names", "row.names", "class"))) attr(part, a) <- at[[a]]
part$dataset <- "wet_pin_scratch/fwa/v1/segment_monthly"
cache <- tempfile("wet_cache_")
res <- tryCatch({
  n <- wet::wet_db_load(conn, part, dataset = part$dataset, cache_dir = cache)
  list(n = n$rows, cols = DBI::dbListFields(conn, DBI::Id(schema = "wet_pin_scratch",
                                                          table = "fwa_v1_segment_monthly")),
       filled = q("SELECT area_source, count(*)::int n FROM wet_pin_scratch.fwa_v1_segment_monthly
                    GROUP BY 1 ORDER BY 1"))
}, finally = DBI::dbExecute(conn, "DROP SCHEMA IF EXISTS wet_pin_scratch CASCADE"))
after <- q("SELECT obj_description('discharge.fwa_v1_segment_monthly'::regclass) c,
                   pg_relation_size('discharge.fwa_v1_segment_monthly')::float8 b")
have <- DBI::dbListFields(conn, DBI::Id(schema = "discharge", table = "fwa_v1_segment_monthly"))
DBI::dbDisconnect(conn)
stopifnot("area_source" %in% res$cols, res$n == part$rows, identical(before, after))
cat("manifest built:", at$built, "\n")
cat("part:", part$key, "rows", res$n, "\n")
cat("columns:", paste(res$cols, collapse = ", "), "\n")
cat("columns the table held now lacks:", paste(setdiff(res$cols, have), collapse = ", "), "\n")
print(res$filled, row.names = FALSE)
