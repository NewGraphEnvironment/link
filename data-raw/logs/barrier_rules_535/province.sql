-- province.sql — what the province's PSCIS assessment result reads, and what
-- outlet drop and slope times length would do in its place (link#341, #535).
--
-- Reads whse_fish.pscis_assessment_svw (one row per assessment) on the local
-- fwapg. Read-only. Usage:
--   psql -h localhost -U postgres -d fwapg -f province.sql > province.out
-- The "barrier set" here is the province's current result as published: BARRIER
-- or POTENTIAL. default's one rule reads the same status after its correction
-- file (user_pscis_barrier_status.csv), which takes 34 assessed crossings out and
-- puts 243 in; that file is not applied here.

\echo '== 0. The PSCIS load this reads'
SELECT host, n_rows, loaded_at, content_md5, notes
  FROM provenance.source_artifact
 WHERE table_name = 'whse_fish.pscis_assessment_svw'
 ORDER BY recorded_at DESC LIMIT 1;
SELECT count(*) AS assessments, count(DISTINCT stream_crossing_id) AS crossings
  FROM whse_fish.pscis_assessment_svw;

\echo '== 1. Original and current result, by structure, with the final score range'
SELECT barrier_result_code AS original, current_barrier_result_code AS current,
       CASE WHEN crossing_type_code = 'CBS' THEN 'CBS'
            WHEN crossing_type_code = 'OBS' THEN 'OBS' ELSE 'OTHER' END AS type,
       count(*) AS n,
       count(final_score) AS n_scored,
       min(final_score) AS score_min, max(final_score) AS score_max
  FROM whse_fish.pscis_assessment_svw
 GROUP BY 1, 2, 3 ORDER BY n DESC;

\echo '== 2. Scored assessments whose original result is outside its score class'
-- The protocol's classes: 0-14 PASSABLE, 15-19 POTENTIAL, 20 or more BARRIER.
SELECT barrier_result_code, final_score, current_barrier_result_code, count(*)
  FROM whse_fish.pscis_assessment_svw
 WHERE final_score IS NOT NULL
   AND barrier_result_code IS DISTINCT FROM
       CASE WHEN final_score >= 20 THEN 'BARRIER'
            WHEN final_score >= 15 THEN 'POTENTIAL' ELSE 'PASSABLE' END
 GROUP BY 1, 2, 3;

\echo '== 3. Which measurements are present'
SELECT count(*) FILTER (WHERE outlet_drop IS NOT NULL) AS outlet_drop,
       count(*) FILTER (WHERE culvert_slope IS NOT NULL) AS culvert_slope,
       count(*) FILTER (WHERE length_or_width IS NOT NULL) AS length,
       count(*) FILTER (WHERE stream_width_ratio IS NOT NULL) AS width_ratio,
       count(*) FILTER (WHERE outlet_drop IS NULL
                          AND (culvert_slope IS NULL OR length_or_width IS NULL))
         AS neither,
       count(*) FILTER (WHERE outlet_drop IS NULL
                          AND (culvert_slope IS NULL OR length_or_width IS NULL)
                          AND current_barrier_result_code IN ('BARRIER', 'POTENTIAL'))
         AS neither_in_set
  FROM whse_fish.pscis_assessment_svw;

\echo '== 4. Remediated or re-assessed: current result differs from original'
SELECT count(*) FILTER (WHERE barrier_result_code IS DISTINCT FROM current_barrier_result_code)
         AS differs,
       count(*) FILTER (WHERE final_score >= 15 AND current_barrier_result_code = 'PASSABLE')
         AS scored_15_plus_now_passable
  FROM whse_fish.pscis_assessment_svw;

\echo '== 5. Decision 2 rule sets against today''s set (current BARRIER or POTENTIAL)'
WITH a AS (
  SELECT current_barrier_result_code IN ('BARRIER', 'POTENTIAL') AS today,
         current_barrier_result_code AS cur,
         final_score,
         (outlet_drop > 0.6 OR culvert_slope * length_or_width > 120) AS measured,
         (outlet_drop IS NULL AND (culvert_slope IS NULL OR length_or_width IS NULL))
           AS neither
    FROM whse_fish.pscis_assessment_svw)
SELECT 'today' AS rule_set,
       count(*) FILTER (WHERE today) AS in_set, 0 AS leave, 0 AS join_
  FROM a
UNION ALL
-- (b) an assessed crossing counts only at final score 20 or more
SELECT '(b) score >= 20',
       count(*) FILTER (WHERE today AND coalesce(final_score >= 20, cur = 'BARRIER')),
       count(*) FILTER (WHERE today AND NOT coalesce(final_score >= 20, cur = 'BARRIER')),
       0
  FROM a
UNION ALL
-- (c) the two measurements in place of the result; neither present keeps it
SELECT '(c) measured in place',
       count(*) FILTER (WHERE CASE WHEN neither THEN today ELSE coalesce(measured, false) END),
       count(*) FILTER (WHERE today AND NOT CASE WHEN neither THEN today ELSE coalesce(measured, false) END),
       count(*) FILTER (WHERE NOT today AND CASE WHEN neither THEN today ELSE coalesce(measured, false) END)
  FROM a
UNION ALL
-- (d) the two measurements added to the result
SELECT '(d) measured added',
       count(*) FILTER (WHERE today OR coalesce(measured, false)),
       0,
       count(*) FILTER (WHERE NOT today AND coalesce(measured, false))
  FROM a
UNION ALL
-- (c) split by today's class: how many of the leavers are BARRIER, POTENTIAL
SELECT '(c) leave: ' || cur, count(*), 0, 0
  FROM a
 WHERE today AND NOT CASE WHEN neither THEN today ELSE coalesce(measured, false) END
 GROUP BY cur;
