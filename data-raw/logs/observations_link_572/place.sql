-- place.sql — Little Glacier Creek (link#572): the line, its mouth and its first gradient barriers.
\pset pager off
\echo == the line
SELECT blue_line_key, watershed_group_code, count(*) segments, min(downstream_route_measure) mn, round(max(upstream_route_measure)::numeric) mx
  FROM whse_basemapping.fwa_stream_networks_sp WHERE gnis_name = 'Little Glacier Creek' GROUP BY 1,2;
\echo == the first segments (edge 1450 is a lake connector)
SELECT round(downstream_route_measure::numeric,1) ds, round(upstream_route_measure::numeric,1) us, edge_type, waterbody_key, round(gradient::numeric,3) gradient
  FROM whse_basemapping.fwa_stream_networks_sp WHERE blue_line_key = 356561251 ORDER BY 1 LIMIT 8;
\echo == fresh_default.barriers on the line, lowest five (copy from the 2026-11-03 default build)
SELECT id_barrier, round(downstream_route_measure::numeric) m, blocks_species FROM fresh_default.barriers WHERE blue_line_key = 356561251 ORDER BY downstream_route_measure LIMIT 5;
\echo == provincial records on the line
SELECT count(*) FROM bcfishobs.observations WHERE blue_line_key = 356561251;
\echo == the lake the 1450 connector sits in
SELECT waterbody_key, gnis_name_1, round(area_ha::numeric) area_ha FROM whse_basemapping.fwa_lakes_poly WHERE waterbody_key = 329120714;
