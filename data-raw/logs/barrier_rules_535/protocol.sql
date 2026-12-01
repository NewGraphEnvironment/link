-- protocol.sql — recompute each PSCIS score from the measurements by the
-- province's protocol, and compare with the view's (link#341, #535).
--
-- Source: BC Ministry of Environment (2011), "Field assessment for determining
-- fish passage status of closed bottom structures", section 3.2.4 and Table 2
-- (Zotero `moe2011Fieldassessment`). Five scores, summed: 0-14 passable,
-- 15-19 potential barrier, 20 or more barrier (Table 3).
--   embedment: none or discontinuous 10; continuous, under 30 cm and under 20 %
--              of diameter 5; continuous, over 30 cm or over 20 % of diameter 0
--   outlet drop (cm):     < 15 = 0, 15-30 = 5, > 30 = 10
--   culvert slope (%):    < 1 = 0,  1-3 = 5,   > 3 = 10
--   stream width ratio:   < 1.0 = 0, 1.0-1.3 = 3, > 1.3 = 6
--   culvert length (m):   < 15 = 0, 15-30 = 3, > 30 = 6
-- The view stores outlet drop, embedment depth and diameter in metres.
-- Usage: psql -h localhost -U postgres -d fwapg -f protocol.sql > protocol.out

DROP TABLE IF EXISTS pg_temp.p;
CREATE TEMP TABLE p AS
SELECT stream_crossing_id, barrier_result_code, final_score,
       outlet_drop_score, culvert_slope_score, stream_width_ratio_score,
       culvert_length_score, embed_score,
       CASE WHEN outlet_drop IS NULL THEN NULL
            WHEN outlet_drop < 0.15 THEN 0 WHEN outlet_drop <= 0.30 THEN 5 ELSE 10 END AS od_r,
       CASE WHEN culvert_slope IS NULL THEN NULL
            WHEN culvert_slope < 1 THEN 0 WHEN culvert_slope <= 3 THEN 5 ELSE 10 END AS sl_r,
       CASE WHEN stream_width_ratio IS NULL THEN NULL
            WHEN stream_width_ratio < 1.0 THEN 0 WHEN stream_width_ratio <= 1.3 THEN 3
            ELSE 6 END AS swr_r,
       CASE WHEN length_or_width IS NULL THEN NULL
            WHEN length_or_width < 15 THEN 0 WHEN length_or_width <= 30 THEN 3
            ELSE 6 END AS len_r,
       CASE WHEN continuous_embeddedment_ind = 'N' THEN 10
            WHEN continuous_embeddedment_ind = 'Y'
             AND (average_depth_embededdment >= 0.30
                  OR average_depth_embededdment >= 0.20 * diameter_or_span) THEN 0
            WHEN continuous_embeddedment_ind = 'Y'
             AND average_depth_embededdment IS NOT NULL THEN 5
            ELSE NULL END AS emb_r
  FROM whse_fish.pscis_assessment_svw
 WHERE final_score IS NOT NULL;

\echo '== Scored assessments, and each component recomputed against the view'
SELECT count(*) AS scored,
       count(*) FILTER (WHERE od_r IS DISTINCT FROM outlet_drop_score) AS od_differs,
       count(*) FILTER (WHERE sl_r IS DISTINCT FROM culvert_slope_score) AS slope_differs,
       count(*) FILTER (WHERE swr_r IS DISTINCT FROM stream_width_ratio_score) AS swr_differs,
       count(*) FILTER (WHERE len_r IS DISTINCT FROM culvert_length_score) AS length_differs,
       count(*) FILTER (WHERE emb_r IS DISTINCT FROM embed_score) AS embed_differs
  FROM p;

\echo '== The final score: the view''s components summed, and the components recomputed'
SELECT count(*) FILTER (WHERE final_score = outlet_drop_score + culvert_slope_score
                          + stream_width_ratio_score + culvert_length_score + embed_score)
         AS final_is_sum_of_view_components,
       count(*) FILTER (WHERE outlet_drop_score IS NULL OR culvert_slope_score IS NULL
                          OR stream_width_ratio_score IS NULL OR culvert_length_score IS NULL
                          OR embed_score IS NULL) AS a_view_component_null,
       count(*) FILTER (WHERE final_score = od_r + sl_r + swr_r + len_r + emb_r)
         AS final_is_sum_recomputed,
       count(*) FILTER (WHERE od_r IS NULL OR sl_r IS NULL OR swr_r IS NULL
                          OR len_r IS NULL OR emb_r IS NULL) AS a_measurement_missing,
       count(*) FILTER (WHERE od_r IS NOT NULL AND sl_r IS NOT NULL AND swr_r IS NOT NULL
                          AND len_r IS NOT NULL AND emb_r IS NOT NULL
                          AND final_score <> od_r + sl_r + swr_r + len_r + emb_r)
         AS complete_but_final_differs,
       count(*) FILTER (WHERE barrier_result_code IS DISTINCT FROM
                          CASE WHEN final_score >= 20 THEN 'BARRIER'
                               WHEN final_score >= 15 THEN 'POTENTIAL' ELSE 'PASSABLE' END)
         AS result_outside_class
  FROM p;

\echo '== Where a component differs: the view''s value against the recomputed'
SELECT 'outlet_drop' AS score, outlet_drop_score AS view, od_r AS recomputed, count(*)
  FROM p WHERE od_r IS DISTINCT FROM outlet_drop_score GROUP BY 2, 3
UNION ALL
SELECT 'slope', culvert_slope_score, sl_r, count(*)
  FROM p WHERE sl_r IS DISTINCT FROM culvert_slope_score GROUP BY 2, 3
UNION ALL
SELECT 'swr', stream_width_ratio_score, swr_r, count(*)
  FROM p WHERE swr_r IS DISTINCT FROM stream_width_ratio_score GROUP BY 2, 3
UNION ALL
SELECT 'length', culvert_length_score, len_r, count(*)
  FROM p WHERE len_r IS DISTINCT FROM culvert_length_score GROUP BY 2, 3
UNION ALL
SELECT 'embed', embed_score, emb_r, count(*)
  FROM p WHERE emb_r IS DISTINCT FROM embed_score GROUP BY 2, 3
ORDER BY 1, 4 DESC;

\echo '== Would the result class change, recomputing every score we can (missing: the view''s)'
SELECT count(*) AS scored,
       count(*) FILTER (WHERE
         CASE WHEN s >= 20 THEN 'BARRIER' WHEN s >= 15 THEN 'POTENTIAL' ELSE 'PASSABLE' END
         IS DISTINCT FROM barrier_result_code) AS class_differs
  FROM (SELECT *, coalesce(od_r, outlet_drop_score, 0) + coalesce(sl_r, culvert_slope_score, 0)
                  + coalesce(swr_r, stream_width_ratio_score, 0)
                  + coalesce(len_r, culvert_length_score, 0)
                  + coalesce(emb_r, embed_score, 0) AS s
          FROM p) t;

\echo '== The view''s own reading: each bound goes to the higher class (3 % scores 10,'
\echo '== 30 cm 10, 1.3 scores 6, 30 m 6), and full embedment needs both 30 cm and 20 %'
DROP TABLE IF EXISTS pg_temp.v;
CREATE TEMP TABLE v AS
SELECT a.stream_crossing_id, a.barrier_result_code, a.final_score,
       a.outlet_drop_score, a.culvert_slope_score, a.stream_width_ratio_score,
       a.culvert_length_score, a.embed_score,
       CASE WHEN outlet_drop IS NULL THEN NULL
            WHEN outlet_drop < 0.15 THEN 0 WHEN outlet_drop < 0.30 THEN 5 ELSE 10 END AS od_r,
       CASE WHEN culvert_slope IS NULL THEN NULL
            WHEN culvert_slope < 1 THEN 0 WHEN culvert_slope < 3 THEN 5 ELSE 10 END AS sl_r,
       CASE WHEN stream_width_ratio IS NULL THEN NULL
            WHEN stream_width_ratio < 1.0 THEN 0 WHEN stream_width_ratio < 1.3 THEN 3
            ELSE 6 END AS swr_r,
       CASE WHEN length_or_width IS NULL THEN NULL
            WHEN length_or_width < 15 THEN 0 WHEN length_or_width < 30 THEN 3
            ELSE 6 END AS len_r,
       CASE WHEN continuous_embeddedment_ind = 'N' THEN 10
            WHEN continuous_embeddedment_ind = 'Y'
             AND average_depth_embededdment >= 0.30
             AND average_depth_embededdment >= 0.20 * diameter_or_span THEN 0
            WHEN continuous_embeddedment_ind = 'Y'
             AND average_depth_embededdment IS NOT NULL THEN 5
            ELSE NULL END AS emb_r
  FROM whse_fish.pscis_assessment_svw a
 WHERE final_score IS NOT NULL;
SELECT count(*) AS scored,
       count(*) FILTER (WHERE od_r IS DISTINCT FROM outlet_drop_score) AS od_differs,
       count(*) FILTER (WHERE sl_r IS DISTINCT FROM culvert_slope_score) AS slope_differs,
       count(*) FILTER (WHERE swr_r IS DISTINCT FROM stream_width_ratio_score) AS swr_differs,
       count(*) FILTER (WHERE len_r IS DISTINCT FROM culvert_length_score) AS length_differs,
       count(*) FILTER (WHERE emb_r IS DISTINCT FROM embed_score) AS embed_differs,
       count(*) FILTER (WHERE od_r IS NOT NULL AND sl_r IS NOT NULL AND swr_r IS NOT NULL
                          AND len_r IS NOT NULL AND emb_r IS NOT NULL
                          AND final_score <> od_r + sl_r + swr_r + len_r + emb_r)
         AS complete_but_final_differs,
       count(*) FILTER (WHERE od_r IS NOT NULL AND sl_r IS NOT NULL AND swr_r IS NOT NULL
                          AND len_r IS NOT NULL AND emb_r IS NOT NULL) AS complete
  FROM v;
SELECT 'differs, a component not null in both' AS what,
       count(*) FILTER (WHERE (od_r IS NOT NULL AND outlet_drop_score IS NOT NULL AND od_r <> outlet_drop_score)
                           OR (sl_r IS NOT NULL AND culvert_slope_score IS NOT NULL AND sl_r <> culvert_slope_score)
                           OR (swr_r IS NOT NULL AND stream_width_ratio_score IS NOT NULL AND swr_r <> stream_width_ratio_score)
                           OR (len_r IS NOT NULL AND culvert_length_score IS NOT NULL AND len_r <> culvert_length_score)
                           OR (emb_r IS NOT NULL AND embed_score IS NOT NULL AND emb_r <> embed_score)) AS n
  FROM v;
