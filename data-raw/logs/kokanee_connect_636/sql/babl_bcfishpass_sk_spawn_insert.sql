INSERT INTO pg_temp.frs_qual_spawn_sk (id_segment)
       WITH rearing_segs AS (
       SELECT s2.wscode_ltree, s2.localcode_ltree,
              s2.blue_line_key, s2.downstream_route_measure
       FROM zz644w_babl_bcfishpass.streams s2
       INNER JOIN zz644w_babl_bcfishpass.streams_habitat hr ON hr.id_segment = s2.id_segment
       AND hr.watershed_group_code = s2.watershed_group_code
       AND hr.linear_feature_id = s2.linear_feature_id
       WHERE hr.species_code = 'SK' AND hr.rearing IS TRUE
     ),
     spawn_upstream AS (
       SELECT s3.id_segment, s3.geom
       FROM zz644w_babl_bcfishpass.streams s3
       INNER JOIN zz644w_babl_bcfishpass.streams_habitat hs ON hs.id_segment = s3.id_segment
       AND hs.watershed_group_code = s3.watershed_group_code
       AND hs.linear_feature_id = s3.linear_feature_id
       WHERE hs.species_code = 'SK' AND hs.spawning IS TRUE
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
