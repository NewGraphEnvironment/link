-- lake_vertices (link#644): vertices of the lake and reservoir polygons of
-- 200 ha or more per group. fresh's connected-waterbody spawning step
-- (.frs_connected_waterbody(), R/frs_habitat.R) tests each cluster of
-- spawning upstream of rearing for such a polygon within 2 m (200 ha is the
-- floor of sockeye's and kokanee's lake rule in every bundle). The input
-- ranks groups by the outline of their own large lakes, as a measure of that
-- test's work; it was not shown that the step's time follows it (the test
-- also reads lakes coded to other groups). On default's history it picks
-- UNRS and CLRH, two of the 13 groups a provincial default run lost to the
-- step on 2026-12-16; twelve of the 13 rank in its top 25, and the
-- thirteenth, BULL, has no such lake. FWA tables only, the same for every
-- bundle.
SELECT watershed_group_code, sum(ST_NPoints(geom))::double precision AS value
  FROM (SELECT watershed_group_code, geom
          FROM whse_basemapping.fwa_lakes_poly WHERE area_ha >= 200
        UNION ALL
        SELECT watershed_group_code, geom
          FROM whse_basemapping.fwa_manmade_waterbodies_poly WHERE area_ha >= 200) x
 GROUP BY watershed_group_code
