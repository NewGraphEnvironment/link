WITH rearing_segs AS (
       SELECT s2.wscode_ltree, s2.localcode_ltree,
              s2.blue_line_key, s2.downstream_route_measure
       FROM zz644w_babl_default.streams s2
       INNER JOIN zz644w_babl_default.streams_habitat_pre_cwb_ko hr ON hr.linear_feature_id = s2.linear_feature_id AND hr.id_segment = s2.id_segment
       WHERE hr.species_code = 'KO' AND hr.rearing IS TRUE
     ),
     spawn_upstream AS (
       SELECT s3.id_segment, s3.geom
       FROM zz644w_babl_default.streams s3
       INNER JOIN zz644w_babl_default.streams_habitat_pre_cwb_ko hs ON hs.linear_feature_id = s3.linear_feature_id AND hs.id_segment = s3.id_segment
       WHERE hs.species_code = 'KO' AND hs.spawning IS TRUE
         AND EXISTS (
           SELECT 1 FROM rearing_segs r
           WHERE fwa_upstream(r.wscode_ltree, r.localcode_ltree,
                              s3.wscode_ltree, s3.localcode_ltree)
             OR (r.blue_line_key = s3.blue_line_key
                 AND s3.downstream_route_measure >= r.downstream_route_measure))
     ),
       clustered AS (
         SELECT id_segment,
           ST_ClusterDBSCAN(geom, 1, 1) OVER () AS cluster_id
         FROM spawn_upstream
       ),
       cluster_geoms AS (
         SELECT cluster_id, ST_Collect(su.geom) AS geom
         FROM clustered c
         INNER JOIN spawn_upstream su ON c.id_segment = su.id_segment
         GROUP BY cluster_id
       ),
       valid_clusters AS (
         SELECT cg.cluster_id FROM cluster_geoms cg
         WHERE EXISTS (SELECT 1 FROM whse_basemapping.fwa_lakes_poly lp
         WHERE lp.area_ha >= 200 AND ST_DWithin(cg.geom, lp.geom, 2)) OR EXISTS (SELECT 1 FROM whse_basemapping.fwa_manmade_waterbodies_poly lp
         WHERE lp.area_ha >= 200 AND ST_DWithin(cg.geom, lp.geom, 2))
       )
       SELECT c.id_segment FROM clustered c
       WHERE c.cluster_id IN (SELECT cluster_id FROM valid_clusters)
