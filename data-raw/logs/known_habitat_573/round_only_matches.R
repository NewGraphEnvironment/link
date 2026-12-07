# round_only_matches.R — link#584 evidence; run from the branch tree with LNK_LOAD=loadall and R_LIBS holding fresh 0.60.1; prints round_only_matches.txt
suppressPackageStartupMessages({pkgload::load_all(quiet=TRUE); library(DBI)})
conn <- lnk_db_conn(dbname="fwapg", host="localhost", port=5432L, user="postgres", password="postgres")
k <- lnk_load_overrides(lnk_config("bcfishpass"))$user_habitat_classification
truthy <- function(v) tolower(trimws(as.character(v))) %in% c("1","t","true")
k <- k[toupper(k$species_code) %in% c("BT","CH","CO","ST","WCT") & truthy(k$spawning), c("blue_line_key","downstream_route_measure","upstream_route_measure","species_code")]
dbWriteTable(conn, "zz_k", as.data.frame(k), temporary=TRUE, overwrite=TRUE)
p <- function(m) link:::.lnk_range_pred(m)
print(dbGetQuery(conn, sprintf("
 SELECT s.watershed_group_code AS wsg, k.species_code,
   count(DISTINCT s.id_segment) FILTER (WHERE %s)::int AS n_contain,
   count(DISTINCT s.id_segment) FILTER (WHERE %s)::int AS n_round,
   count(DISTINCT s.id_segment) FILTER (WHERE %s AND NOT (%s))::int AS n_round_only
 FROM zz584_bcfp_after.streams s JOIN zz_k k ON k.blue_line_key = s.blue_line_key
 WHERE s.watershed_group_code IN ('BULK','ADMS','ELKR','MORR','BABL')
 GROUP BY 1,2 ORDER BY 1,2", p("contain"), p("contain_round"), p("contain_round"), p("contain"))))
