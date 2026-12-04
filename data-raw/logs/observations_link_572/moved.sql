-- moved.sql — what the Duncan WCT row moved, DUNC under default, branch vs main (link#572).
-- Segments are matched on (blue_line_key, downstream_route_measure to the mm); id_segment
-- is renumbered by the one extra cut, so it is never a join key. The cut is the one
-- branch segment with no main partner.
\pset pager off
\echo == the cut: segments with no partner on the other side
SELECT 'branch only' side, blue_line_key, round(downstream_route_measure::numeric,3) ds, round(upstream_route_measure::numeric,3) us
  FROM zz572_default_branch.streams b WHERE NOT EXISTS (SELECT 1 FROM zz572_default_main.streams m WHERE m.blue_line_key=b.blue_line_key AND round(m.downstream_route_measure::numeric,3)=round(b.downstream_route_measure::numeric,3))
UNION ALL
SELECT 'main only', blue_line_key, round(downstream_route_measure::numeric,3), round(upstream_route_measure::numeric,3)
  FROM zz572_default_main.streams m WHERE NOT EXISTS (SELECT 1 FROM zz572_default_branch.streams b WHERE m.blue_line_key=b.blue_line_key AND round(m.downstream_route_measure::numeric,3)=round(b.downstream_route_measure::numeric,3));
CREATE TEMP TABLE pair AS
SELECT b.blue_line_key, round(b.downstream_route_measure::numeric,3) ds, b.length_metre len, b.id_segment ib, m.id_segment im
  FROM zz572_default_branch.streams b JOIN zz572_default_main.streams m
    ON m.blue_line_key=b.blue_line_key AND round(m.downstream_route_measure::numeric,3)=round(b.downstream_route_measure::numeric,3);
\echo == segments matched
SELECT count(*) FROM pair;
\echo == differing columns per table over matched segments (count, km)
DO $$
DECLARE t text; r record;
BEGIN
  FOREACH t IN ARRAY ARRAY['streams','streams_access','streams_habitat_bt','streams_habitat_rb','streams_habitat_wct','streams_mapping_code'] LOOP
    FOR r IN EXECUTE format($f$
      SELECT e.key k, count(*) n, round((sum(p.len)/1000)::numeric,3) km
        FROM pair p JOIN zz572_default_branch.%1$I b ON b.id_segment=p.ib
        JOIN zz572_default_main.%1$I m ON m.id_segment=p.im, jsonb_each(to_jsonb(b)) e(key,val)
       WHERE e.key NOT IN ('id_segment','geom') AND (to_jsonb(b)->>e.key) IS DISTINCT FROM (to_jsonb(m)->>e.key)
         AND (e.key NOT IN ('downstream_route_measure','upstream_route_measure','length_metre') OR p.ds IS NOT NULL)
       GROUP BY 1 ORDER BY 1$f$, t) LOOP
      RAISE NOTICE '% | % | % segments | % km', t, r.k, r.n, r.km;
    END LOOP;
  END LOOP;
END $$;
