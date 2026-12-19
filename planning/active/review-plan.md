# Plan review of #638, 2026-12-19

Blockers raised: 4
Owner forks: 2

Reviewed by a read-only Plan agent against #638, #630, #631 and the code at `60fd67d5`. Each finding
was probed before it was folded. No test or build was run.

## Findings

| id | kind | finding | probe | verdict |
|---|---|---|---|---|
| B1 | Ordering | The crate release must precede every export, seed and tiles test, not only link's merge | `.lnk_export_conform()` wants identical names; `.lnk_tiles_contract()` refuses a column the export lacks; `.lnk_export_spec_url()` refuses `.9000`; `barriers_seed.R` calls `lnk_scenario_export()` | folded: a gate in Phase 2, crate in the scratch library, decision 5 reworded to ask for the release |
| B2 | Ordering | No checkout loads on the fresh installed here, so the library step comes first | `load_all()`: "The package "fresh" (>= 0.60.1) is required" | folded: Phase 1 (not a Phase 0: phases number from 1) |
| B3 | Gap | The plan did not say whether the drop overrides the correction file, and "only removes barriers" was wrong | recounted on #593's `default_tuned` build: 880 leave and 2 join (3067, 197962, both corrected to `PASSABLE`). Also 10 small-drop crossings corrected to a barrier, which the review did not name | folded: decision 10, a `status_correction` source, the finding corrected |
| B4 | Gap | Tiles v2 does not sit beside v1 in this code | one contract path; `.lnk_manifest_tiles_set()` drops a config's earlier entries; an export unlinks `tiles/v*/`. The province prefix holds no tiles, the trial prefix holds v1 | folded: decision 6 reworded, both versions at once out of scope |
| G1 | Gap | The rules were named and never written as rows | operators and scopes read in `R/lnk_barrier_rules.R`; statuses counted: `ASSESSED`, `DESIGN`, `REMEDIATED` only | folded as a table, with the correction rows added, and a status check in Phase 3 |
| G2 | Gap | Phase 3 had no commands, and the driver refuses without a gate record or a note | the gate block of `study_area_run.sh`; #593's progress notes | folded |
| G3 | Gap | "Empty" would put `""` in the tiles | `lnk_pipeline_mapping_code()` returns `""`; `json_strip_nulls` removes NULL only | folded: `nullif(split_part(...), '')` |
| G4 | Gap | v2 tiles from an older tree would silently lack the token | the loader fills an absent column with NULL | folded: a refusal |
| G5 | Gap | The fingerprint tests assume v1 is current, and the change tiles share the pivot SQL | `test-lnk_tiles_build.R`; `R/lnk_tiles_diff.R` calls `.lnk_tiles_pivot_sql()` | folded |
| G6 | Gap | `barrier_scenario` read from `lnk_config()` is today's bundle, and an id hides its threshold | `R/lnk_scenario_export.R` writes `config/sha256-<hash>/`, with a null prefix where the bundle moved | folded |
| G7 | Gap | The roll-up's manifest work was under-specified | `verify_tree()` and the stale-delete list in `habitat_publish.R` | folded in Phase 5 |
| G8 | Gap | The gate map needs its rows in the phase that adds each file | `test-pretest.R` requires a row per file | folded |
| A1 | Acceptance | Spawning km include lake connection lines and rearing km do not | the default metrics of `lnk_rollup_wsg()` | folded: the exact equalities |
| A2 | Acceptance | "Crossings that changed" had no source | `crossings` is not persisted; `barriers` is | folded, with expected counts |
| A3 | Acceptance | The read-back must compare text | the new column is a string, absent where NULL | folded |
| S1 | Scope | More than one PR's work: split after batch 58 | the issue asks for a split in that case | folded as decision 11; the roll-up moved last, so it lifts out |

Checked and found right: the scenario resolves to `default_tuned`'s tokens (the `acc` digest leaves
out rules whose outcome is `barrier`; read, not run); the second token is present on every accessible
segment and no blocked one; the seed script refuses the scenario; the roll-up can equal
`lnk_rollup_wsg()` under A1.

Not verified: whether the live province manifest would pass a publish with the new column; that a
build places 3067 and 197962 in the barrier set if the drop decides (counted by query, not built).

## Files the plan names

```
inst/extdata/configs/default_tuned_outlet_drop
inst/extdata/configs/default/parameters_barrier_rules.csv
inst/extdata/configs/default/overrides/user_pscis_barrier_status.csv
inst/extdata/configs/default/overrides/crossing_assessments_link.csv
inst/extdata/configs/default_tuned/config.yaml
inst/extdata/configs/dictionary_parameters_barrier_rules.csv
inst/extdata/configs/README.md
inst/extdata/tiles_habitat_v1.yaml
inst/extdata/tiles_habitat_v2.yaml
inst/extdata/tiles_habitat_diff_v1.yaml
inst/extdata/vocabulary.csv
R/lnk_barrier_rules.R
R/lnk_crossings_apply_overrides.R
R/lnk_pipeline_load.R
R/lnk_pipeline_mapping_code.R
R/lnk_scenario_export.R
R/lnk_export_groups.R
R/lnk_tiles_build.R
R/lnk_tiles_diff.R
R/lnk_publish.R
R/lnk_catalog.R
R/lnk_db_load.R
R/lnk_rollup_wsg.R
R/lnk_scenario_rollup.R
man/lnk_scenario_export.Rd
man/lnk_tiles_build.Rd
man/lnk_tiles_diff_build.Rd
man/lnk_catalog.Rd
man/lnk_db_load.Rd
man/lnk_downstream_files.Rd
man/lnk_downstream_load.Rd
man/lnk_scenario_rollup.Rd
NAMESPACE
DESCRIPTION
data-raw/pretest_inputs.csv
data-raw/study_area_run.sh
data-raw/barriers_seed.R
data-raw/habitat_publish.R
data-raw/logs/tiles_tuned_593/check.R
data-raw/logs/crossing_rule_630
data-raw/logs/tiles_rollup_631
tests/testthat/helper-export.R
tests/testthat/test-lnk_barrier_rules.R
tests/testthat/test-lnk_config.R
tests/testthat/test-lnk_vocabulary.R
tests/testthat/test-lnk_scenario_export.R
tests/testthat/test-lnk_tiles_build.R
tests/testthat/test-lnk_tiles_diff.R
tests/testthat/test-lnk_publish.R
tests/testthat/test-lnk_scenario_rollup.R
tests/testthat/test-pretest.R
RUNBOOK.md
research/barrier_rules.md
```
