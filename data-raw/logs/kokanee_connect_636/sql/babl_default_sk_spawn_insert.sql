INSERT INTO pg_temp.frs_qual_spawn_sk (id_segment)
       WITH rearing_segs AS (
       SELECT s2.wscode_ltree, s2.localcode_ltree,
              s2.blue_line_key, s2.downstream_route_measure
       FROM zz644w_babl_default.streams s2
       INNER JOIN zz644w_babl_default.streams_habitat hr ON hr.id_segment = s2.id_segment
       AND hr.watershed_group_code = s2.watershed_group_code
       AND hr.linear_feature_id = s2.linear_feature_id
       WHERE hr.species_code = 'SK' AND hr.rearing IS TRUE
     ),
     spawn_upstream AS (
       SELECT s3.id_segment, s3.geom
       FROM zz644w_babl_default.streams s3
       INNER JOIN zz644w_babl_default.streams_habitat hs ON hs.id_segment = s3.id_segment
       AND hs.watershed_group_code = s3.watershed_group_code
       AND hs.linear_feature_id = s3.linear_feature_id
       WHERE hs.species_code = 'SK' AND hs.spawning IS TRUE
         AND EXISTS (
           SELECT 1 FROM rearing_segs r
           WHERE fwa_upstream(r.wscode_ltree, r.localcode_ltree,
                              s3.wscode_ltree, s3.localcode_ltree)
             OR (r.blue_line_key = s3.blue_line_key
                 AND s3.downstream_route_measure >= r.downstream_route_measure))
     )
       SELECT id_segment FROM spawn_upstream
