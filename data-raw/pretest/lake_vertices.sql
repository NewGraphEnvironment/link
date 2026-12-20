-- lake_vertices (link#644): vertices of the lake and reservoir polygons of
-- 200 ha or more per group. fresh's connected-waterbody spawning step
-- (.frs_connected_waterbody(), R/frs_habitat.R) tests each cluster of
-- spawning upstream of lake rearing for a polygon within 2 m, and that
-- distance test's cost follows the polygons' vertices; 200 ha is the floor
-- sockeye's and kokanee's lake rearing carries in every bundle. Its top
-- groups are the ones a provincial default run lost to that step on
-- 2026-12-16 (UNRS, CLRH, BABL, STUL, FRAN, FINA). FWA tables only, the same
-- for every bundle.
SELECT watershed_group_code, sum(ST_NPoints(geom))::double precision AS value
  FROM (SELECT watershed_group_code, geom
          FROM whse_basemapping.fwa_lakes_poly WHERE area_ha >= 200
        UNION ALL
        SELECT watershed_group_code, geom
          FROM whse_basemapping.fwa_manmade_waterbodies_poly WHERE area_ha >= 200) x
 GROUP BY watershed_group_code
