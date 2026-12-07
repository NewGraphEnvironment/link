# babl_sk_outside_babl.R — link#584 evidence; run from the branch tree with LNK_LOAD=loadall and R_LIBS holding fresh 0.60.1; prints babl_sk_outside_babl.txt
suppressPackageStartupMessages({pkgload::load_all(quiet=TRUE); library(DBI)})
conn <- lnk_db_conn(dbname="fwapg", host="localhost", port=5432L, user="postgres", password="postgres")
k <- lnk_load_overrides(lnk_config("default"))$user_habitat_classification
truthy <- function(v) tolower(trimws(as.character(v))) %in% c("1","t","true")
k <- unique(k[toupper(k$species_code)=="SK" & truthy(k$spawning), c("blue_line_key","downstream_route_measure","upstream_route_measure")])
dbWriteTable(conn, "zz_k", as.data.frame(k), temporary=TRUE, overwrite=TRUE)
print(dbGetQuery(conn, "
 WITH lines AS (SELECT DISTINCT blue_line_key FROM zz584_default_branch.streams WHERE watershed_group_code='BABL'),
 kk AS (SELECT k.* FROM zz_k k JOIN lines USING (blue_line_key))
 SELECT f.watershed_group_code, round(sum(greatest(0, least(f.upstream_route_measure, kk.upstream_route_measure) - greatest(f.downstream_route_measure, kk.downstream_route_measure)))::numeric/1000,3) AS km_rows
 FROM kk JOIN whse_basemapping.fwa_stream_networks_sp f ON f.blue_line_key = kk.blue_line_key
   AND f.upstream_route_measure > kk.downstream_route_measure AND f.downstream_route_measure < kk.upstream_route_measure
 GROUP BY 1 ORDER BY 2 DESC"))
