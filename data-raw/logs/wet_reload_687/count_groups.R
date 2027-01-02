#!/usr/bin/env Rscript
# count_groups.R — what the new flow changes in habitat on five groups
# (link#687): default_mad built before the reload (zz502_mad_flow_old) and
# after it (zz502_mad_flow_new), one commit and one load of every other input.
# Segments are keyed by line and both measures to the millimetre. Segments and
# access must be the same; anything else fails.
suppressPackageStartupMessages(library(DBI))
D <- "data-raw/logs/wet_reload_687"; A <- "zz502_mad_flow_old"; B <- "zz502_mad_flow_new"
conn <- dbConnect(RPostgres::Postgres(), host = "localhost", port = 5432L, dbname = "fwapg", user = "postgres", password = "postgres", bigint = "numeric")
q <- function(s, ...) dbGetQuery(conn, sprintf(s, ...))
lg <- rbind(q("SELECT 'old' side, * FROM (SELECT DISTINCT ON (watershed_group_code) watershed_group_code wsg, link_sha, link_dirty, fresh_sha, config_hash, token_flow, discharge_lines_no_flow, date_end FROM %s.log ORDER BY 1, date_start DESC) x", A),
            q("SELECT 'new' side, * FROM (SELECT DISTINCT ON (watershed_group_code) watershed_group_code wsg, link_sha, link_dirty, fresh_sha, config_hash, token_flow, discharge_lines_no_flow, date_end FROM %s.log ORDER BY 1, date_start DESC) x", B))
print(lg); stopifnot(nrow(lg) == 10L, length(unique(lg$link_sha)) == 1L, !any(lg$link_dirty), length(unique(lg$fresh_sha)) == 1L, length(unique(lg$config_hash)) == 1L, !anyNA(lg$date_end))
key <- "blue_line_key, round(downstream_route_measure::numeric, 3) d, round(upstream_route_measure::numeric, 3) u"
acc <- setdiff(q("SELECT column_name c FROM information_schema.columns WHERE table_schema = '%s' AND table_name = 'streams_access' ORDER BY ordinal_position", A)$c, c("id_segment", "watershed_group_code"))
hab <- q("SELECT table_name t FROM information_schema.tables WHERE table_schema = '%s' AND table_name ~ '^streams_habitat_[a-z]+$' ORDER BY 1", A)$t
res <- list()
for (w in sort(unique(lg$wsg))) {
  for (s in c("a", "b")) { sc <- if (s == "a") A else B
    dbExecute(conn, sprintf("DROP TABLE IF EXISTS pg_temp.%s", s))
    dbExecute(conn, sprintf("CREATE TEMP TABLE %s AS SELECT id_segment, length_metre / 1000 km, %s FROM %s.streams WHERE watershed_group_code = '%s'", s, key, sc, w)) }
  n <- q("SELECT (SELECT count(*) FROM a) na, (SELECT count(*) FROM b) nb, (SELECT count(*) FROM a JOIN b USING (blue_line_key, d, u)) m"); stopifnot(n$na == n$nb, n$m == n$na)
  nacc <- q("SELECT count(*) n FROM a JOIN b USING (blue_line_key, d, u) JOIN %1$s.streams_access x ON x.id_segment = a.id_segment AND x.watershed_group_code = '%3$s'
             JOIN %2$s.streams_access y ON y.id_segment = b.id_segment AND y.watershed_group_code = '%3$s' WHERE (%4$s) IS DISTINCT FROM (%5$s)", A, B, w,
             paste0("x.", acc, collapse = ", "), paste0("y.", acc, collapse = ", "))$n
  cat(w, n$na, "segments, access differs on", nacc, "\n"); stopifnot(nacc == 0)
  for (h in hab) res[[length(res) + 1L]] <- cbind(wsg = w, species = toupper(sub("streams_habitat_", "", h)), q(
    "SELECT count(*) n, count(*) FILTER (WHERE x.accessible IS DISTINCT FROM y.accessible) n_accessible,
            coalesce(sum(km) FILTER (WHERE x.spawning), 0) km_spawn_old, coalesce(sum(km) FILTER (WHERE y.spawning), 0) km_spawn_new,
            count(*) FILTER (WHERE x.spawning IS DISTINCT FROM y.spawning) n_spawn,
            coalesce(sum(km) FILTER (WHERE x.rearing), 0) km_rear_old, coalesce(sum(km) FILTER (WHERE y.rearing), 0) km_rear_new,
            count(*) FILTER (WHERE x.rearing IS DISTINCT FROM y.rearing) n_rear
       FROM (SELECT a.id_segment ia, b.id_segment ib, a.km FROM a JOIN b USING (blue_line_key, d, u)) k
       JOIN %1$s.%3$s x ON x.id_segment = ia AND x.watershed_group_code = '%4$s' JOIN %2$s.%3$s y ON y.id_segment = ib AND y.watershed_group_code = '%4$s'", A, B, h, w))
}
r <- do.call(rbind, res); r <- r[r$n > 0 & (r$km_spawn_old + r$km_spawn_new + r$km_rear_old + r$km_rear_new) > 0, ]
stopifnot(all(r$n_accessible == 0))
utils::write.csv(r, file.path(D, "groups_habitat.csv"), row.names = FALSE); print(r, row.names = FALSE, digits = 6); cat("PASS: same segments, same access\n")
