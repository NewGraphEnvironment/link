-- link#712 (#697): every habitat flag that differs between default_before
-- (BT rearing to 0.1049) and default (0.1349) on the same base, per segment,
-- classed by why. In the band: gradient in (0.1049, 0.1349]. Outside it, on a
-- segment whose own tests do not change: a lake, reservoir or wetland line
-- (edge type 1050 to 1475 but the river's 1250), a gain at 0.1049 or under
-- (joined to spawning through a newly rearing reach), or a loss (its cluster
-- merged with another). 'unclassed' is anything else, and stops the script.
\set ON_ERROR_STOP on
DO $$ DECLARE sp text; fl text; p text; BEGIN
CREATE TEMP TABLE diffs (sp text, flag text, wsg text, id_segment integer,
  before boolean, after boolean, gradient double precision,
  channel_width double precision, length_metre double precision,
  edge_type integer, blue_line_key integer, downstream_route_measure double precision);
FOREACH p IN ARRAY ARRAY['score712p_','score712c_'] LOOP
 FOR sp IN SELECT substr(table_name, 17) FROM information_schema.tables
   WHERE table_schema = p || 'default' AND table_name ~ '^streams_habitat_[a-z]{2,3}$' LOOP
  FOREACH fl IN ARRAY ARRAY['accessible','spawning','rearing','lake_rearing','wetland_rearing'] LOOP
   EXECUTE format($q$INSERT INTO diffs SELECT %L, %L, b.watershed_group_code, b.id_segment,
       b.%I, a.%I, s.gradient, s.channel_width, s.length_metre, s.edge_type,
       s.blue_line_key, s.downstream_route_measure
     FROM %I.streams_habitat_%s b
     JOIN %I.streams_habitat_%s a USING (id_segment, watershed_group_code)
     JOIN %I.streams s USING (id_segment, watershed_group_code)
     WHERE b.%I IS DISTINCT FROM a.%I$q$,
     upper(sp), fl, fl, fl, p || 'default_before', sp, p || 'default', sp,
     p || 'default', fl, fl);
  END LOOP;
 END LOOP;
END LOOP;
ALTER TABLE diffs ADD COLUMN cls text;
UPDATE diffs d SET cls = CASE
  WHEN d.sp <> 'BT' OR flag NOT IN ('rearing', 'lake_rearing', 'wetland_rearing') THEN 'unclassed'
  WHEN after AND flag = 'rearing' AND gradient > 0.1049 AND gradient <= 0.1349
    THEN 'in the band (0.1049, 0.1349]'
  WHEN edge_type IN (1050, 1100, 1150, 1200, 1300, 1350, 1400, 1450, 1475) OR flag <> 'rearing'
    THEN 'lake, reservoir or wetland line'
  WHEN after AND gradient <= 0.1049 THEN 'joined to spawning by the change'
  WHEN before AND NOT after THEN 'dropped where clusters merged'
  ELSE 'unclassed' END;
END $$;
\copy (SELECT sp, flag, wsg, cls, before::text, after::text, count(*) AS n, round((sum(length_metre)/1000)::numeric,2) AS km FROM diffs GROUP BY 1,2,3,4,5,6 ORDER BY 1,2,3,4,5,6) TO 'data-raw/logs/bull_trout_default_697/trace.csv' CSV HEADER
\copy (SELECT sp, flag, wsg, cls, id_segment, before, after, round(gradient::numeric,4) AS gradient, channel_width, round(length_metre::numeric,1) AS length_metre, edge_type, blue_line_key, round(downstream_route_measure::numeric,1) AS downstream_route_measure FROM diffs WHERE cls <> 'in the band (0.1049, 0.1349]' ORDER BY 1,2,3,4,12,13) TO 'data-raw/logs/bull_trout_default_697/trace_other.csv' CSV HEADER
SELECT sp, flag, cls, before, after, count(*) AS n, round((sum(length_metre)/1000)::numeric,2) AS km FROM diffs GROUP BY 1,2,3,4,5 ORDER BY 1,2,3,4,5;
DO $$ BEGIN IF EXISTS (SELECT 1 FROM diffs WHERE cls = 'unclassed') THEN
  RAISE EXCEPTION 'unclassed changes'; END IF; END $$;
