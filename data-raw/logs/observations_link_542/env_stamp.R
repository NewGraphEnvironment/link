#!/usr/bin/env Rscript
# env_stamp.R — the environment the link#552 proof builds ran in, read from
# each scratch persist schema's own log rows (one per group and build), and
# the provincial records' row count at the time this script runs.
#
# Usage: Rscript data-raw/logs/observations_link_542/env_stamp.R <out csv>
out <- commandArgs(trailingOnly = TRUE)[[1]]
conn <- DBI::dbConnect(RPostgres::Postgres(), dbname = "fwapg",
                       host = "localhost", port = 5432L, user = "postgres",
                       password = "postgres")
q <- function(sql) DBI::dbGetQuery(conn, sql)
schemas <- q("SELECT table_schema FROM information_schema.tables
               WHERE table_schema LIKE 'zz552\\_%' AND table_name = 'log'
               ORDER BY 1")$table_schema
rows <- do.call(rbind, lapply(schemas, function(s) q(sprintf(
  "SELECT '%1$s' AS schema_persist, watershed_group_code, config_name,
          link_version, link_sha, link_dirty, fresh_version, fresh_sha,
          token_cut, token_acc, date_start AT TIME ZONE 'UTC' AS start_utc,
          date_end AT TIME ZONE 'UTC' AS end_utc
     FROM %1$s.log WHERE date_end IS NOT NULL ORDER BY date_start", s))))
rows$bcfishobs_rows_now <- q("SELECT count(*)::int AS n FROM bcfishobs.observations")$n
write.csv(rows, out, row.names = FALSE)
DBI::dbDisconnect(conn)
