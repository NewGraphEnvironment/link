-- link#583: every habitat flag that differs between a before and an after
-- bundle on the same base, per segment, classed by the cell that should move
-- it. cw: default_before -> default; mad: default_mad_before -> default_mad.
-- GR rearing: gradient in (0.0349, 0.0549]; GR spawning: modelled channel
-- width in [3, 4) (cw only; mad reads no width); CH rearing: mad_m3s in
-- [0.28, 0.5) (mad only; read from the focal group's working network, which
-- the mad passes joined wet's filled discharge onto). Anything else is
-- 'other': listed per segment by the \copy below.
DO $$ DECLARE sp text; fl text; pr text[]; w text; BEGIN
CREATE TEMP TABLE diffs (model text, sp text, flag text, wsg text, id_segment integer,
  before boolean, after boolean, gradient double precision, channel_width double precision,
  mad_m3s double precision, length_metre double precision, edge_type integer, blue_line_key integer,
  downstream_route_measure double precision);
FOREACH sp IN ARRAY ARRAY['bt','ch','co','gr','rb','st','wct','sk','ko','pk','cm'] LOOP
 FOREACH fl IN ARRAY ARRAY['accessible','spawning','rearing','lake_rearing','wetland_rearing'] LOOP
  FOR pr IN SELECT * FROM (VALUES (ARRAY['cw','score583_default_before','score583_default']),
                                  (ARRAY['mad','score583_default_mad_before','score583_default_mad'])) v LOOP
   IF to_regclass(format('%I.streams_habitat_%s', pr[2], sp)) IS NULL THEN CONTINUE; END IF;
   EXECUTE format($q$INSERT INTO diffs SELECT %L, %L, %L, b.watershed_group_code, b.id_segment,
       b.%I, a.%I, s.gradient, s.channel_width, NULL, s.length_metre, s.edge_type, s.blue_line_key,
       s.downstream_route_measure
     FROM %I.streams_habitat_%s b JOIN %I.streams_habitat_%s a USING (id_segment, watershed_group_code)
     JOIN %I.streams s USING (id_segment, watershed_group_code)
     WHERE b.%I IS DISTINCT FROM a.%I$q$,
     pr[1], upper(sp), fl, fl, fl, pr[2], sp, pr[3], sp, pr[3], fl, fl);
  END LOOP;
 END LOOP;
END LOOP;
FOR w IN SELECT DISTINCT wsg FROM diffs LOOP
  IF to_regclass(format('working_score583_%s.streams', lower(w))) IS NOT NULL THEN
    EXECUTE format('UPDATE diffs d SET mad_m3s = ws.mad_m3s FROM %I.streams ws
      WHERE d.wsg = %L AND ws.id_segment = d.id_segment', 'working_score583_' || lower(w), w);
  END IF;
END LOOP;
ALTER TABLE diffs ADD COLUMN cls text;
UPDATE diffs d SET cls = CASE
  WHEN d.sp='GR' AND d.flag='rearing' AND gradient > 0.0349 AND gradient <= 0.0549 THEN 'gradient (0.0349, 0.0549]'
  WHEN d.sp='GR' AND d.flag='spawning' AND model='cw' AND channel_width >= 3 AND channel_width < 4 THEN 'width [3, 4)'
  WHEN d.sp='CH' AND d.flag='rearing' AND model='mad' AND mad_m3s >= 0.28 AND mad_m3s < 0.5 THEN 'mad [0.28, 0.5)'
  ELSE 'other' END;
END $$;
\copy (SELECT model, sp, flag, cls, before::text, after::text, count(*) AS n, round((sum(length_metre)/1000)::numeric,2) AS km FROM diffs GROUP BY 1,2,3,4,5,6 ORDER BY 1,2,3,4,5,6) TO 'trace.csv' CSV HEADER
\copy (SELECT model, sp, flag, wsg, id_segment, before, after, round(gradient::numeric,4) AS gradient, channel_width, round(mad_m3s::numeric,4) AS mad_m3s, round(length_metre::numeric,1) AS length_metre, edge_type, blue_line_key, round(downstream_route_measure::numeric,1) AS downstream_route_measure FROM diffs WHERE cls = 'other' ORDER BY 1,2,3,4,13,14) TO 'trace_other.csv' CSV HEADER
\copy (SELECT model, sp, flag, wsg, cls, before::text, after::text, count(*) AS n, round((sum(length_metre)/1000)::numeric,2) AS km FROM diffs GROUP BY 1,2,3,4,5,6,7 ORDER BY 1,2,3,4,5,6,7) TO 'trace_wsg.csv' CSV HEADER
