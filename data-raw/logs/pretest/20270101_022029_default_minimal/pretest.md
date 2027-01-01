# Pre-run gate (link#372)

- config `default_minimal` (chain: default_minimal < default), history in `fresh_default_minimal.log` under `default_minimal`
- link `193cb8aa4013..2b93094ccab7`; fresh `v0.52.0..v0.68.1`
- per input 2 groups; bound 3 x last minutes (`fresh_default_minimal.log`, or `data-raw/logs/build_minutes.csv` where newer, scaled to m4 at speed 1.18; 60 min where neither has the group), floor 5 min; statement bound <= 30 min

## Changed files (171)

| repo | file | inputs |
|---|---|---|
| fresh | `inst/extdata/byman_ailport_aoi.gpkg` | none |
| fresh | `inst/extdata/byman_ailport_habitat.rds` | none |
| fresh | `inst/extdata/byman_ailport_subbasins_no_aoi.rds` | none |
| fresh | `inst/extdata/byman_ailport_subbasins.rds` | none |
| fresh | `inst/extdata/byman_ailport.rds` | none |
| fresh | `inst/extdata/fwa_network_query.rds` | none |
| fresh | `inst/extdata/parameters_fresh.csv` | none |
| fresh | `inst/extdata/parameters_habitat_rules.yaml` | none |
| fresh | `inst/extdata/subbasin_data.rds` | none |
| fresh | `R/frs_aggregate.R` | none |
| fresh | `R/frs_barriers_minimal.R` | gradient |
| fresh | `R/frs_break.R` | segments |
| fresh | `R/frs_channel_width.R` | none |
| fresh | `R/frs_cluster.R` | segments |
| fresh | `R/frs_col_join.R` | any |
| fresh | `R/frs_db_conn.R` | any, none |
| fresh | `R/frs_db_query.R` | any |
| fresh | `R/frs_feature_find.R` | none |
| fresh | `R/frs_feature_index.R` | none |
| fresh | `R/frs_habitat_classify.R` | near_river_conn, segments |
| fresh | `R/frs_habitat_overlay.R` | segments |
| fresh | `R/frs_habitat_predicates.R` | near_river_conn, segments |
| fresh | `R/frs_habitat.R` | lake_vertices, segments |
| fresh | `R/frs_lake_fetch.R` | none |
| fresh | `R/frs_near_river.R` | near_river_conn |
| fresh | `R/frs_network_features.R` | obs_upstream, segments |
| fresh | `R/frs_network_segment.R` | none |
| fresh | `R/frs_network.R` | none |
| fresh | `R/frs_order_child.R` | segments |
| fresh | `R/frs_params.R` | segments |
| fresh | `R/frs_stream_fetch.R` | none |
| fresh | `R/frs_watershed_at_measure.R` | none |
| fresh | `R/frs_wetland_fetch.R` | none |
| fresh | `R/utils.R` | any |
| link | `data-raw/schema_consolidate.R` | unexercised |
| link | `data-raw/study_area_run.sh` | unexercised |
| link | `data-raw/wsg_recompute_one.R` | unexercised |
| link | `data-raw/wsg_run_one.R` | any |
| link | `data-raw/wsg_stall_sample.R` | any |
| link | `DESCRIPTION` | none |
| link | `inst/extdata/configs/default_minimal/README.md` | none |
| link | `inst/extdata/configs/default/config.yaml` | any, dams, observations, segments |
| link | `inst/extdata/configs/default/dimensions.csv` | lake_vertices, near_river_conn, segments |
| link | `inst/extdata/configs/default/overrides/cabd_additions.csv` | dams |
| link | `inst/extdata/configs/default/overrides/crossing_assessments_link.csv` | crossings |
| link | `inst/extdata/configs/default/overrides/observation_exclusions_link.csv` | gradient, observations |
| link | `inst/extdata/configs/default/overrides/observations_link.csv` | gradient, obs_upstream, observations, segments |
| link | `inst/extdata/configs/default/overrides/README.md` | none |
| link | `inst/extdata/configs/default/overrides/user_crossings_misc.csv` | crossings, none |
| link | `inst/extdata/configs/default/overrides/user_modelled_crossing_fixes.csv` | crossings |
| link | `inst/extdata/configs/default/overrides/wsg_species_presence_overlay.csv` | gradient, obs_upstream, observations, segments |
| link | `inst/extdata/configs/default/overrides/wsg_species_presence.csv` | gradient, obs_upstream, observations, segments |
| link | `inst/extdata/configs/default/parameters_barrier_lifts.csv` | observations |
| link | `inst/extdata/configs/default/parameters_barrier_rules.csv` | crossings, dams |
| link | `inst/extdata/configs/default/parameters_fresh.csv` | gradient, obs_upstream, observations, segments |
| link | `inst/extdata/configs/default/parameters_habitat_thresholds.csv` | lake_vertices, near_river_conn, segments |
| link | `inst/extdata/configs/default/parameters_mapping_code_rules.csv` | segments |
| link | `inst/extdata/configs/default/presence_groups.csv` | gradient, segments |
| link | `inst/extdata/configs/default/README.md` | none |
| link | `inst/extdata/configs/default/species_modelled.csv` | gradient, segments |
| link | `inst/extdata/configs/default/species_pooling.csv` | gradient, obs_upstream, observations, segments |
| link | `inst/extdata/configs/default/wsg_species_presence_review.csv` | none |
| link | `inst/extdata/configs/dictionary_crossing_assessments_link.csv` | none |
| link | `inst/extdata/configs/dictionary_dimensions.csv` | none |
| link | `inst/extdata/configs/dictionary_observations_link.csv` | none |
| link | `inst/extdata/configs/dictionary_parameters_barrier_lifts.csv` | none |
| link | `inst/extdata/configs/dictionary_parameters_barrier_rules.csv` | none |
| link | `inst/extdata/configs/dictionary_parameters_fresh.csv` | none |
| link | `inst/extdata/configs/dictionary_parameters_mapping_code_rules.csv` | none |
| link | `inst/extdata/configs/dictionary_presence_groups.csv` | none |
| link | `inst/extdata/configs/dictionary_species_groups.csv` | none |
| link | `inst/extdata/configs/dictionary_species_modelled.csv` | none |
| link | `inst/extdata/configs/dictionary_species_pooling.csv` | none |
| link | `inst/extdata/configs/dictionary_wsg_species_presence_review.csv` | none |
| link | `inst/extdata/configs/README.md` | none |
| link | `inst/extdata/crossing_layer_v1.yaml` | none |
| link | `inst/extdata/epsg_3005.projjson` | none |
| link | `inst/extdata/parameters_habitat_dimensions.csv` | none |
| link | `inst/extdata/parameters_habitat_rules.yaml` | none |
| link | `inst/extdata/parameters_mapping_code_rules.csv` | none |
| link | `inst/extdata/review_segment_v1.yaml` | none |
| link | `inst/extdata/review_tiles_v1.yaml` | none |
| link | `inst/extdata/rollup_habitat_v1.yaml` | none |
| link | `inst/extdata/schemas/habitat_fwa_v1_segment.yaml` | none |
| link | `inst/extdata/thresholds_default.csv` | none |
| link | `inst/extdata/tiles_habitat_diff_v1.yaml` | none |
| link | `inst/extdata/tiles_habitat_v1.yaml` | none |
| link | `inst/extdata/tiles_habitat_v2.yaml` | none |
| link | `inst/extdata/vocabulary.csv` | any |
| link | `R/lnk_access.R` | unexercised |
| link | `R/lnk_aggregate.R` | none |
| link | `R/lnk_artifact.R` | any |
| link | `R/lnk_barrier_overrides.R` | observations |
| link | `R/lnk_barrier_rules.R` | crossings, dams |
| link | `R/lnk_barriers_emit.R` | dams, gradient |
| link | `R/lnk_barriers_unify.R` | dams, gradient |
| link | `R/lnk_barriers_views.R` | segments |
| link | `R/lnk_baseline_current.R` | none |
| link | `R/lnk_bucket_get.R` | none |
| link | `R/lnk_bucket_log.R` | none |
| link | `R/lnk_catalog.R` | none |
| link | `R/lnk_compare_mapping_code.R` | none |
| link | `R/lnk_compare_rollup.R` | none |
| link | `R/lnk_compare_run.R` | none |
| link | `R/lnk_config.R` | any |
| link | `R/lnk_crossing_layer.R` | none |
| link | `R/lnk_crossings_apply_overrides.R` | crossings |
| link | `R/lnk_crossings_union.R` | crossings |
| link | `R/lnk_csv_sync.R` | none |
| link | `R/lnk_db_conn.R` | any |
| link | `R/lnk_db_load.R` | none |
| link | `R/lnk_dictionary_readme.R` | none |
| link | `R/lnk_discharge.R` | segments |
| link | `R/lnk_downstream.R` | none |
| link | `R/lnk_export_groups.R` | none |
| link | `R/lnk_export_inputs.R` | none |
| link | `R/lnk_gradient_parent.R` | any |
| link | `R/lnk_habitat_gate.R` | segments, unexercised |
| link | `R/lnk_habitat_validate.R` | none |
| link | `R/lnk_lift_rules.R` | observations |
| link | `R/lnk_load_overrides.R` | any |
| link | `R/lnk_load.R` | none |
| link | `R/lnk_log.R` | any |
| link | `R/lnk_mapping_code_rules.R` | segments |
| link | `R/lnk_mapping_code.R` | segments |
| link | `R/lnk_observation_records.R` | gradient, obs_upstream, observations, segments |
| link | `R/lnk_parity_annotate.R` | none |
| link | `R/lnk_persist_init.R` | segments |
| link | `R/lnk_persist_write.R` | segments |
| link | `R/lnk_pipeline_access.R` | obs_upstream, segments |
| link | `R/lnk_pipeline_break.R` | observations, segments |
| link | `R/lnk_pipeline_classify.R` | near_river_conn, segments |
| link | `R/lnk_pipeline_connect.R` | lake_vertices, segments |
| link | `R/lnk_pipeline_crossings.R` | crossings |
| link | `R/lnk_pipeline_load.R` | crossings |
| link | `R/lnk_pipeline_mapping_code.R` | segments |
| link | `R/lnk_pipeline_prepare.R` | dams, gradient, obs_upstream, observations, segments |
| link | `R/lnk_pipeline_pscis_build.R` | crossings |
| link | `R/lnk_pipeline_run.R` | any |
| link | `R/lnk_pipeline_species.R` | any |
| link | `R/lnk_points_snap.R` | crossings |
| link | `R/lnk_preflight_discharge.R` | any |
| link | `R/lnk_preflight_fresh.R` | none |
| link | `R/lnk_preflight_stamp.R` | none |
| link | `R/lnk_preflight_vintage.R` | none |
| link | `R/lnk_presence_check.R` | none |
| link | `R/lnk_presence_measures.R` | none |
| link | `R/lnk_presence.R` | any |
| link | `R/lnk_publish.R` | none |
| link | `R/lnk_review_build.R` | none |
| link | `R/lnk_review_tiles.R` | none |
| link | `R/lnk_rollup_wsg.R` | none |
| link | `R/lnk_rules_build.R` | none |
| link | `R/lnk_scenario_export.R` | none |
| link | `R/lnk_scenario_rollup.R` | none |
| link | `R/lnk_score.R` | none |
| link | `R/lnk_segment_lines.R` | none |
| link | `R/lnk_source.R` | none |
| link | `R/lnk_species_pooling.R` | any, gradient, obs_upstream, observations, segments |
| link | `R/lnk_stall.R` | any |
| link | `R/lnk_stamp.R` | any |
| link | `R/lnk_streams_parent.R` | none |
| link | `R/lnk_thresholds.R` | none |
| link | `R/lnk_tiles_build.R` | none |
| link | `R/lnk_tiles_diff.R` | none |
| link | `R/lnk_vocabulary.R` | any |
| link | `R/lnk_working_schemas.R` | any |
| link | `R/lnk_wsg_deps.R` | none |
| link | `R/lnk_wsg_downstream_check.R` | dams |
| link | `R/lnk_wsg_resolve.R` | dams |
| link | `R/utils.R` | any |

**Changed and unexercised by the gate** (on the run's path, not on the modelled one):

- `link data-raw/schema_consolidate.R`
- `link data-raw/study_area_run.sh`
- `link data-raw/wsg_recompute_one.R`
- `link R/lnk_access.R`
- `link R/lnk_habitat_gate.R`

## Inputs

### crossings (`data-raw/pretest/crossings.sql`)

Top five among groups the config models: BULK 1,780; HORS 1,156; MCGR 1,081; ELKR 792; PARS 773.

### dams (`data-raw/pretest/dams.sql`)

Top five among groups the config models: OKAN 235; SAJR 109; VICT 106; STHM 95; MFRA 75.

### gradient (`data-raw/pretest/gradient.sql`)

Top five among groups the config models: SETN 41,783; TOAD 32,051; OWIK 28,138; FINL 20,536; TOBA 20,354.

### lake_vertices (`data-raw/pretest/lake_vertices.sql`)

Top five among groups the config models: UNRS 64,906; CLRH 58,089; BABL 54,652; STUL 50,456; ATLL 50,006.

### near_river_conn (`data-raw/pretest/near_river_conn.sql`)

Top five among groups the config models: QUES 63,347; TAKL 32,346; CHIR 25,003; PCEA 19,000; LEUT 15,448.

### obs_upstream (`data-raw/pretest/obs_upstream.sql`)

Top five among groups the config models: LFRA 126,143; HARR 102,474; FRCN 87,488; LARL 58,912; SETN 43,683.

### observations (`data-raw/pretest/observations.sql`)

Top five among groups the config models: LFRA 29,180; UPCE 18,022; OKAN 15,352; LARL 12,180; SQAM 10,849.

### segments (`data-raw/pretest/segments.sql`)

Top five among groups the config models: SETN 66,083; TOAD 60,416; LIAR 53,476; OWIK 49,093; MORK 43,086.

## Picks

| group | inputs | last minutes (here) | measured on | from | bound (min) | statement bound (min) |
|---|---|---|---|---|---|---|
| QUES | near_river_conn | 16.1 | cypher-job3 | log | 48.4 | 30 |
| BULK | crossings | 8.3 | cypher-job1 | log | 24.8 | 25 |
| SETN | gradient,segments | 6.7 | m4 | log | 20.0 | 21 |
| TOAD | gradient,segments | 4.4 | cypher-job3 | log | 13.2 | 14 |
| LFRA | obs_upstream,observations | 4.3 | cypher-job2 | log | 13.0 | 13 |
| TAKL | near_river_conn | 4.0 | m1 | log | 12.0 | 12 |
| HARR | obs_upstream | 2.9 | m1 | log | 8.8 | 9 |
| OKAN | dams | 2.8 | m4 | log | 8.4 | 9 |
| CLRH | lake_vertices | 2.4 | m1 | log | 7.1 | 8 |
| UPCE | observations | 1.7 | m4 | log | 5.1 | 6 |
| UNRS | lake_vertices | 1.7 | cypher-job2 | log | 5.0 | 5 |
| HORS | crossings | 1.5 | m1 | log | 5.0 | 5 |
| SAJR | dams | 1.1 | cypher-job2 | log | 5.0 | 5 |

Estimated modelling: 57.8 min (sum of last minutes).

## Verdict

| group | inputs | last minutes | bound | this run | exit | other sessions | verdict |
|---|---|---|---|---|---|---|---|
| QUES | near_river_conn | 16.1 | 48.4 | 15.0 | 0 | 0 | pass |
| BULK | crossings | 8.3 | 24.8 | 7.2 | 0 | 0 | pass |
| SETN | gradient,segments | 6.7 | 20.0 | 11.0 | 0 | 0 | pass |
| TOAD | gradient,segments | 4.4 | 13.2 | 5.7 | 0 | 0 | pass |
| LFRA | obs_upstream,observations | 4.3 | 13.0 | 4.0 | 0 | 0 | pass |
| TAKL | near_river_conn | 4.0 | 12.0 | 4.2 | 0 | 0 | pass |
| HARR | obs_upstream | 2.9 | 8.8 | 4.0 | 0 | 0 | pass |
| OKAN | dams | 2.8 | 8.4 | 3.8 | 0 | 0 | pass |
| CLRH | lake_vertices | 2.4 | 7.1 | 4.4 | 0 | 0 | pass |
| UPCE | observations | 1.7 | 5.1 | 4.8 | 0 | 0 | pass |
| UNRS | lake_vertices | 1.7 | 5.0 | 3.2 | 0 | 0 | pass |
| HORS | crossings | 1.5 | 5.0 | 2.8 | 0 | 0 | pass |
| SAJR | dams | 1.1 | 5.0 | 2.0 | 0 | 0 | pass |

**Gate: PASS.**

