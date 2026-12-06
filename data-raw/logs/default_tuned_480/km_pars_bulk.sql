DO $$ DECLARE sp text; s text; BEGIN
CREATE TEMP TABLE kmres (schema text, wsg text, sp text, spawn_km numeric, rear_km numeric, rear_stream_km numeric);
FOREACH s IN ARRAY ARRAY['score480_default','score480_default_mad','score480_default_tuned'] LOOP
 FOREACH sp IN ARRAY ARRAY['bt','ch','co','gr','rb','st','wct','sk','ko','pk','cm'] LOOP
  EXECUTE format($q$INSERT INTO kmres SELECT %L, h.watershed_group_code, %L,
    round((sum(st.length_metre) FILTER (WHERE h.spawning)/1000)::numeric,2),
    round((sum(st.length_metre) FILTER (WHERE h.rearing)/1000)::numeric,2),
    round((sum(st.length_metre) FILTER (WHERE h.rearing AND st.waterbody_key IS NULL)/1000)::numeric,2)
    FROM %I.streams_habitat_%s h JOIN %I.streams st USING (id_segment, watershed_group_code)
    WHERE h.watershed_group_code IN ('PARS','BULK') GROUP BY 1,2,3$q$, s, upper(sp), s, sp, s);
 END LOOP; END LOOP; END $$;
SELECT a.wsg, a.sp, a.spawn_km d_sp, m.spawn_km m_sp, b.spawn_km t_sp, a.rear_km d_re, m.rear_km m_re, b.rear_km t_re
FROM kmres a JOIN kmres b ON b.wsg=a.wsg AND b.sp=a.sp AND b.schema='score480_default_tuned'
 JOIN kmres m ON m.wsg=a.wsg AND m.sp=a.sp AND m.schema='score480_default_mad'
WHERE a.schema='score480_default' ORDER BY 1,2;
