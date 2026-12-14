# elkr_wct_changed.R — link#584 evidence; run from the branch tree with LNK_LOAD=loadall and R_LIBS holding fresh 0.60.1; prints elkr_wct_changed.txt
suppressPackageStartupMessages({pkgload::load_all(quiet=TRUE); library(DBI)})
conn <- lnk_db_conn(dbname="fwapg", host="localhost", port=5432L, user="postgres", password="postgres")
k <- lnk_load_overrides(lnk_config("bcfishpass"))$user_habitat_classification
k <- k[k$species_code == "WCT", c("blue_line_key","downstream_route_measure","upstream_route_measure","spawning")]
k$spawning <- as.integer(as.character(k$spawning))
dbWriteTable(conn, "zz_k", as.data.frame(k), temporary=TRUE, overwrite=TRUE)
print(dbGetQuery(conn, "
 WITH ch AS (SELECT s.blue_line_key, s.downstream_route_measure, s.upstream_route_measure, b.rearing AS r_before, a.rearing AS r_after
   FROM zz584_bcfp_after.streams s
   JOIN zz584_bcfp_after.streams_habitat_wct a USING (id_segment, watershed_group_code)
   JOIN zz584_bcfp_before.streams sb ON sb.blue_line_key = s.blue_line_key AND sb.downstream_route_measure = s.downstream_route_measure
   JOIN zz584_bcfp_before.streams_habitat_wct b ON b.id_segment = sb.id_segment AND b.watershed_group_code = sb.watershed_group_code
   WHERE s.watershed_group_code = 'ELKR' AND a.rearing IS DISTINCT FROM b.rearing)
 SELECT ch.blue_line_key, round(ch.downstream_route_measure) d, round(ch.upstream_route_measure) u, r_before, r_after,
   (SELECT string_agg(k.spawning::text || '@' || round(k.downstream_route_measure) || '-' || round(k.upstream_route_measure), ' ' ORDER BY k.downstream_route_measure)
      FROM zz_k k WHERE k.blue_line_key = ch.blue_line_key) AS known_rows_on_line
 FROM ch ORDER BY 1, 2"))
