# Enumeration of every claim the fresh branch writes (diff 56b8f9b7...HEAD)

Population: every added line of prose (NEWS bullet, code comment, test comments, test names) and each copy of a changed fact elsewhere (fresh#382's body; link's findings.md). Sources: link `data-raw/logs/kokanee_connect_636/` (capture_entry.csv, equivalence_runs.csv, equivalence.csv, final_check.csv, time_parts.csv, plans/).

| # | where | claim | source | verdict |
|---|---|---|---|---|
| 1 | NEWS | sockeye and kokanee take the test | only SK and KO carry a spawn `requires_connected` with L rearing (fresh rules; link's bundles; round 4) | holds |
| 2 | NEWS | in `frs_habitat_connect()`, when `lake_adjacent` is TRUE | R/frs_habitat.R: the `if (lake_adjacent)` branch, called only from `frs_habitat_connect()` | holds |
| 3 | NEWS | computes its kept clusters once | `valid_clusters AS MATERIALIZED` (PG 12+) | holds |
| 4 | NEWS | re-run once per spawning segment upstream of rearing | inner side of the nested loop over `clustered`, whose rows are `spawn_upstream`'s (plans/) | holds (reworded from "per spawning segment") |
| 5 | NEWS | 22 to 91 min on the large-lake inputs measured | spawn_insert 25.9 to 90.6 (capture_entry.csv); old arm 22.0 to 30.7 (equivalence_runs.csv) | holds |
| 6 | NEWS | the test itself takes seconds | c_lake_test 0.03 to 0.07 min (time_parts.csv) | holds |
| 7 | NEWS, comment | output (rows) does not change | equivalence.csv 3 of 3, final_check.csv 4 of 4 identical | holds (BABL default and BABL bcfishpass old arms pending) |
| 8 | comment | inlined, the planner can put it inside a nested loop over `clustered` and re-run it per row | EXPLAIN of the BABL kokanee statement (findings.md) | holds |
| 9 | comment | it does when it estimates spawn_upstream at one row, from the join on its keys | plans/*_a_spawn_upstream.txt: rows=1 on the three-key join | holds (reworded from "two keys") |
| 10 | comment, test comment | KOTL kokanee 28 min, parts seconds | 28.5 captured, 28.4 re-run; parts 3 s, 0.3 s, 2 s | holds (test comment reworded from "hours") |
| 11 | test comment | cluster = segments within 1 m; kept within 2 m of a polygon at or above the floor; every member kept | ST_ClusterDBSCAN(geom, 1, 1); ST_DWithin(.., 2); `area_ha >=`; `IN (valid_clusters)` | holds |
| 12 | test comment | fixture coordinates and distances (1 m, 0 m, 5 m; 300, 100, 300 ha; x ranges) | .bkt_seg(drm, len 1000) and ST_MakeEnvelope in the test | holds |
| 13 | test comment | all on wscode 100, so every segment is upstream of rearing | .bkt_seg default wscode "100"; fwa_upstream(a,a,b,b) TRUE when b <@ a, equality included (test-frs_connectivity_wsg.R header) | holds |
| 14 | test names | "runs once", "keeps a cluster within 2 m ... every member", "every spawning segment upstream of rearing is kept" | as 3, 11, the FALSE branch | holds |
| 15 | fresh#382 body | "tens of minutes to hours"; BABL "hours (measuring)"; "on linear_feature_id and id_segment" | as 5, 9 | stale copy: to be edited once BABL's runs finish |
| 16 | link findings.md | the join's keys | as 9 | fixed to three keys |
