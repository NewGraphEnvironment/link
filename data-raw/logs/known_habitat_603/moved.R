#!/usr/bin/env Rscript
# moved.R — every segment whose spawning or rearing flag differs between two builds of
# the same groups (link#608), keyed on line and start measure, with its length, and how
# much of it lies inside a known range of user_habitat_classification for its species
# (known_overlap_m_summed: summed over the rows with that life stage on its line, so it
# exceeds the union where rows overlap) and how it matches one.
# Usage: LNK_LOAD=loadall Rscript moved.R <schema_a> <schema_b> <config> <G1,G2,...> <out.csv>
args <- commandArgs(trailingOnly = TRUE)
stopifnot(length(args) == 5L)
a <- args[1]; b <- args[2]; config <- args[3]
groups <- toupper(strsplit(args[4], ",")[[1]]); out <- args[5]
suppressPackageStartupMessages({ pkgload::load_all(quiet = TRUE); library(DBI) })
conn <- lnk_db_conn(dbname = "fwapg", host = "localhost", port = 5432L,
                    user = "postgres", password = "postgres")
q <- function(sql) DBI::dbGetQuery(conn, sql)
k <- lnk_load_overrides(lnk_config(config))$user_habitat_classification
truthy <- function(v) tolower(trimws(as.character(v))) %in% c("1", "t", "true")
k <- data.frame(species_code = tolower(k$species_code), blue_line_key = k$blue_line_key,
                downstream_route_measure = k$downstream_route_measure,
                upstream_route_measure = k$upstream_route_measure,
                spawning = truthy(k$spawning), rearing = truthy(k$rearing))
DBI::dbWriteTable(conn, "zz608_known", k, temporary = TRUE, overwrite = TRUE)
tabs <- function(s) q(sprintf(
  "SELECT table_name FROM information_schema.tables WHERE table_schema = '%s'
     AND table_name LIKE 'streams_habitat\\_%%' AND table_type = 'BASE TABLE'", s))[[1]]
pred <- function(m) link:::.lnk_range_pred(m, seg = "x", src = "k")
res <- list()
for (t in sort(intersect(tabs(a), tabs(b)))) {
  sp <- sub("streams_habitat_", "", t)
  for (g in groups) for (stage in c("spawning", "rearing")) {
    r <- q(sprintf(
      "WITH x AS (
         SELECT s.blue_line_key, s.downstream_route_measure, s.upstream_route_measure,
                s.length_metre, ha.%5$s AS flag_a, hb.%5$s AS flag_b
         FROM %1$s.streams s
         JOIN %1$s.%3$s ha USING (id_segment, watershed_group_code)
         JOIN %2$s.streams sb ON sb.blue_line_key = s.blue_line_key
          AND sb.downstream_route_measure = s.downstream_route_measure
          AND sb.watershed_group_code = s.watershed_group_code
         JOIN %2$s.%3$s hb ON hb.id_segment = sb.id_segment
          AND hb.watershed_group_code = sb.watershed_group_code
         WHERE s.watershed_group_code = '%4$s'
           AND ha.%5$s IS DISTINCT FROM hb.%5$s)
       SELECT '%4$s' AS wsg, '%6$s' AS species, '%5$s' AS stage, x.*,
              (SELECT coalesce(sum(greatest(0, least(x.upstream_route_measure, k.upstream_route_measure) -
                                       greatest(x.downstream_route_measure, k.downstream_route_measure))), 0)
               FROM zz608_known k WHERE k.species_code = '%6$s' AND k.%5$s
                 AND k.blue_line_key = x.blue_line_key) AS known_overlap_m_summed,
              EXISTS (SELECT 1 FROM zz608_known k WHERE k.species_code = '%6$s' AND k.%5$s
                        AND k.blue_line_key = x.blue_line_key AND %7$s) AS m_contain,
              EXISTS (SELECT 1 FROM zz608_known k WHERE k.species_code = '%6$s' AND k.%5$s
                        AND k.blue_line_key = x.blue_line_key AND %8$s) AS m_round,
              EXISTS (SELECT 1 FROM zz608_known k WHERE k.species_code = '%6$s' AND k.%5$s
                        AND k.blue_line_key = x.blue_line_key AND %9$s) AS m_overlap
       FROM x", a, b, t, g, stage, sp, pred("contain"), pred("contain_round"), pred("overlap")))
    if (nrow(r)) res[[length(res) + 1L]] <- r
  }
}
res <- if (length(res)) do.call(rbind, res) else data.frame()
utils::write.csv(res, out, row.names = FALSE)
cat(sprintf("%s vs %s: %d segment-species-stages differ\n", a, b, nrow(res)))
DBI::dbDisconnect(conn)
