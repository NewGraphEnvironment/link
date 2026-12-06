-- link#583: spawning and rearing km per focal group and species under the four
-- bundles classified on one base (score583_*): default_before (main's
-- thresholds, cw), default (this branch, cw), default_mad_before (main's
-- thresholds, mad on wet with fill) and default_mad (this branch, mad).
DO $$ DECLARE sp text; s text; BEGIN
CREATE TEMP TABLE kmres (schema text, wsg text, sp text, spawn_km numeric, rear_km numeric);
FOREACH s IN ARRAY ARRAY['score583_default_before','score583_default','score583_default_mad_before','score583_default_mad'] LOOP
 FOREACH sp IN ARRAY ARRAY['bt','ch','co','gr','rb','st','wct','sk','ko','pk','cm'] LOOP
  IF to_regclass(format('%I.streams_habitat_%s', s, sp)) IS NOT NULL THEN
  EXECUTE format($q$INSERT INTO kmres SELECT %L, h.watershed_group_code, %L,
    round((coalesce(sum(st.length_metre) FILTER (WHERE h.spawning),0)/1000)::numeric,2),
    round((coalesce(sum(st.length_metre) FILTER (WHERE h.rearing),0)/1000)::numeric,2)
    FROM %I.streams_habitat_%s h JOIN %I.streams st USING (id_segment, watershed_group_code)
    WHERE h.watershed_group_code IN ('PARS','TESR','GLAR','SWIR','JENR','UJER') GROUP BY 1,2,3$q$, s, upper(sp), s, sp, s);
  END IF;
 END LOOP; END LOOP; END $$;
SELECT b.wsg, b.sp,
  b.spawn_km AS cw_before_spawn, a.spawn_km AS cw_after_spawn,
  mb.spawn_km AS mad_before_spawn, ma.spawn_km AS mad_after_spawn,
  b.rear_km AS cw_before_rear, a.rear_km AS cw_after_rear,
  mb.rear_km AS mad_before_rear, ma.rear_km AS mad_after_rear
FROM kmres b
JOIN kmres a  ON a.wsg=b.wsg AND a.sp=b.sp AND a.schema='score583_default'
JOIN kmres mb ON mb.wsg=b.wsg AND mb.sp=b.sp AND mb.schema='score583_default_mad_before'
JOIN kmres ma ON ma.wsg=b.wsg AND ma.sp=b.sp AND ma.schema='score583_default_mad'
WHERE b.schema='score583_default_before' AND (b.spawn_km + b.rear_km + a.spawn_km + a.rear_km + mb.rear_km + ma.rear_km) > 0
ORDER BY 1,2;
