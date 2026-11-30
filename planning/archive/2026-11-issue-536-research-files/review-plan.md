# Plan review of #536 (backlog move 24: the research files)

Blockers raised: 3
Owner forks: 4

One Plan agent, 2026-11-29, read-only, on the first draft of `task_plan.md` at link 67e164ae.
"Probed" means the planning session reproduced the claim before folding it.

## Findings

| id | finding | verdict |
|---|---|---|
| B1 | A three-way split of `habitat_thresholds.md` cannot meet 3,000 words (buckets of about 4,560, 7,860 and 3,100) | probed per section, held. Folded: a seven-file map with source word counts (Phase 2) |
| B2 | Regenerating `study_areas.md` would run the installed link (0.78.1) against a 0.95.1 tree | probed, held. Folded: rule 0 and the full `LNK_LOAD=loadall` command (Phase 4) |
| B3 | Rewriting `bcfishpass_comparison.md` would delete what the bundle READMEs, which cannot be edited, cite it for (DEAD control test, DAG, per-WSG results) | probed, held. Folded: Phase 3 keeps them |
| G1 | Numbered-section citations (§4, §6, a dangling §9) escape the citation scan | probed, held. Folded: Phase 1 grep, Phase 3 |
| G2 | The cited-content table missed ten citers, and the Phase 1 grep missed `data-raw` READMEs | partly probed (the CSV, bundle and RUNBOOK ones held). Folded: findings table, Phase 1, Phase 2 |
| G3 | `study_area_run.md`: cited per-run headings and bold bullets would vanish | probed, held. Folded: "Moved topics" rows named (Phase 4). The `#377` runs row `CLAUDE.md` cites is already absent from the file |
| G4 | The generator's own prose is stale, and a generated `Verified` line would re-date it unread | probed, held. Folded: Phase 4 |
| G5 | `$T` was never defined | held. Folded: rule 0 |
| G6 | Two files open above their H1 | probed, held. Folded: rule 1 |
| G7 | `rule_flexibility.md` publishes the destructive demo command; its target is the `fresh` schema | probed (`default/config.yaml` `schema: fresh`), held. Folded: Phase 4 |
| O1 | "Every file OK" would fail on files outside the plan as they age | dates probed, held. Folded: Phase 5 acceptance; open decision 2 |
| O2 | The citation scan lacked the new and several old files | held. Folded: Phase 1 |
| A1 | "Both pre-registrations as one statement" would rewrite them | held (the script takes `--floor=found` or `expected`). Folded: Phase 2 |
| A2 | Marking files historical may contradict #509's "subject no longer exists" | held. Folded: rule 6, Phase 4 |
| A3 | No rule for claims that cannot be checked | held. Folded: rule 2 |
| AC1 | The expected `study_areas.md` diff was unreachable | held with G4. Folded: Phase 4 |
| AC2 | No test exercises the generator; `test-lnk_parity_annotate.R` reads a research file | probed, held. Folded: Phase 4, Validation |
| AC3 | The checks pass with the goal unmet (headers, ledgers, anchors, pre-edit scan) | held. Folded: Phase 5 |
| AC4 | Public-repo hygiene had no check and did not cover `planning/` | held. Folded: rule 5 |
| OF1 | One PR or split | owner. `task_plan.md`, open decision 1 |
| OF2 | Which flags may remain at the end | owner. Open decision 2 |
| OF3 | Publishing facts re-checked from sources outside the repo | owner. Open decision 3 |
| OF4 | Filing the drafted checker issue | owner. Open decision 4 |

Not checked by the review: it ran no regeneration, test or database query beyond a readiness check, and
verified no claim inside the research files against code or data.

## Files the plan names

```
research/README.md
research/habitat_thresholds.md
research/habitat_scoring.md
research/habitat_discharge.md
research/habitat_discharge_scoring.md
research/habitat_discharge_models.md
research/habitat_rearing_rules.md
research/habitat_rearing_km.md
research/habitat_validation.md
research/species_pooling.md
research/species_presence.md
research/bcfishpass_parity.md
research/bcfp_segmentation_parity.md
research/bcfishpass_comparison.md
research/bcfp_compare_mapping_code.md
research/bcfishpass_methodology.md
research/bcfp_table_map.md
research/bcfp_view_column_coding.md
research/default_vs_bcfishpass.md
research/accessible_km_divergence.md
research/dimensions_audit.md
research/study_area_run.md
research/provincial_run_runbook.md
research/study_area_scope_and_funders.md
research/study_areas.md
research/rule_flexibility.md
research/rule_flexibility_data.rds
research/post_compact_provincial_handoff.md
research/run_record_2026_08_31_cypher_pilots.md
research/provincial_parity_2026_05_11.md
research/upstream_input_provenance.md
research/access_columns.md
research/recompute_cost.md
research/bcfp_divergence_taxonomy.yml
data-raw/study_area_buckets.R
data-raw/study_area_packing.R
data-raw/rule_flexibility_demo.R
data-raw/rule_flexibility_render.R
data-raw/habitat_score/README.md
data-raw/habitat_variants_score.R
data-raw/query_habitat_thresholds_obs.R
data-raw/wsg_pipeline_run.R
data-raw/_targets.R
data-raw/parity_crosssection.R
data-raw/study_area_run.sh
data-raw/logs/
data-raw/README.md
R/lnk_habitat_validate.R
R/lnk_species_pooling.R
R/lnk_compare_rollup.R
R/lnk_compare_run.R
R/lnk_compare_mapping_code.R
R/lnk_crossings_union.R
R/lnk_pipeline_prepare.R
R/lnk_pipeline_break.R
R/lnk_rules_build.R
inst/extdata/configs/
tests/testthat/test-lnk_config.R
tests/testthat/test-dictionaries.R
tests/testthat/test-lnk_parity_annotate.R
tests/testthat/test-study_area_packing.R
CLAUDE.md
RUNBOOK.md
NEWS.md
```
