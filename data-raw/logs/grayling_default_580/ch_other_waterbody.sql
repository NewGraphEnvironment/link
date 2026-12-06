-- link#583: the 14 CH rearing segments trace.sql classes 'other' under mad
-- (trace_other.csv), placed back on FWA by line and start measure, with the
-- polygon their waterbody_key names. Run after the score583_* schemas were
-- dropped, so it reads FWA, not the build.
WITH seg(wsg, id_segment, blue_line_key, drm) AS (VALUES ('GLAR',4125,360637673,0.0),('GLAR',10978,360855654,0.0),('TESR',49,360216147,0.0),('TESR',50,360216147,35.6),('TESR',51,360216147,856.9),('TESR',2062,360430440,0.0),('TESR',3395,360521527,0.0),('TESR',4299,360574266,0.0),('TESR',7071,360689027,0.0),('TESR',7334,360700378,0.0),('TESR',8593,360741352,0.0),('TESR',15669,360865899,0.0),('TESR',15670,360865899,387.3),('TESR',15671,360865899,497.3))
SELECT seg.wsg, seg.id_segment, s.edge_type, s.waterbody_key,
  CASE WHEN EXISTS (SELECT 1 FROM whse_basemapping.fwa_wetlands_poly w WHERE w.waterbody_key = s.waterbody_key) THEN 'wetland'
       WHEN EXISTS (SELECT 1 FROM whse_basemapping.fwa_lakes_poly l WHERE l.waterbody_key = s.waterbody_key) THEN 'lake'
       ELSE 'none' END AS polygon
FROM seg
JOIN LATERAL (SELECT f.edge_type, f.waterbody_key FROM whse_basemapping.fwa_stream_networks_sp f
  WHERE f.blue_line_key = seg.blue_line_key AND f.downstream_route_measure <= seg.drm + 0.001
  ORDER BY f.downstream_route_measure DESC LIMIT 1) s ON true
ORDER BY 1, 2;
