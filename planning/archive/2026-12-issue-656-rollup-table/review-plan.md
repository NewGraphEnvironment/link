# Plan review for #656, 2026-12-23

Blockers raised: 1
Owner forks: 0

One Plan agent, read-only, against the issue, #631 and the code. The findings that change the plan were checked in the code before folding; every one held.

1. **Blocker, folded.** A build whose bundle has changed since has a null prefix and no files in `bundles[]`, so finding the rules file there refuses it though the root may hold its copy. Seen in the code and in an earlier trial's manifest. Now found in `files[]` by the run's `config_hash`.
2. **Gap, folded.** `default_extrabreaks` and `default_rearbreaks` declare no rules file and run the built-in rule `status`; "exactly one match" refused them. The value's definition (unique ids, sorted, joined with `;`) is now stated.
3. **Acceptance, folded.** The check compared totals only, so a wrong access, token, waterbody or scenario passed. Split metrics, the scenario strings and one failing copy per column added.
4. **Acceptance, folded.** The #630 README holds no `default` habitat, rounds to 0.1 km and leaves blocked habitat out. `measure/tokens_km.csv` is used instead, and what it is independent for is stated.
5. **Ordering, folded.** `--rollup` alone verified the tree with its own old entry in it, so a lost table blocked its rebuild.
6. **Gap, folded.** Reading parts in duckdb drops `lnk_db_load()`'s checks on columns, row counts and duplicate keys; added, with a config or group missing from the catalog.
7. **Gap, folded.** What BUILD skips without `--configs`, and the flags that must stop it.
8. **Gap, folded.** `local_export_tree()` cannot hold the tests' trees; extending it is now an item.
9. **Gap, folded.** Four places missed: the driver's header, BUILD's closing line, `.lnk_publish_refusals()`'s documentation, `lnk_scenario_export()`'s. The drop refusal names `BUILD --rollup`.
10. **Gap, folded.** `.lnk_tiles_barrier_check()` reads a PostgreSQL table; the rule is shared, not the function, and `R/lnk_tiles_build.R` is named.
11. **Gap, folded in part.** The trial's schemas are named; its root's path on one machine stays out of a public plan, and the plan points at the record and the published prefix.
12. **Acceptance, folded.** The open decision said 27 files are uploaded again; the dependency map makes 28. The undo now puts the earlier index back.
13. **Assumption, folded.** The fingerprint covers both queries.
14. **Ordering, folded.** The pre-run gate constraint is under Owed.
15. **Scope, folded.** Seven man pages, not six; `accessible_km` cannot be checked and the contract says so.

Checked and left as planned: dropping the table on any export, `config_hash` on every run, the zero row, and the trial's PUBLISH being accepted.

## Files the plan names

R/lnk_scenario_rollup.R
R/lnk_scenario_export.R
R/lnk_publish.R
R/lnk_catalog.R
R/lnk_db_load.R
R/lnk_rollup_wsg.R
R/lnk_tiles_build.R
R/lnk_tiles_diff.R
R/lnk_barrier_rules.R
inst/extdata/rollup_habitat_v1.yaml
NAMESPACE
man/lnk_scenario_rollup.Rd
man/lnk_catalog.Rd
man/lnk_db_load.Rd
man/lnk_downstream_files.Rd
man/lnk_downstream_load.Rd
man/lnk_scenario_export.Rd
man/lnk_tiles_build.Rd
man/lnk_tiles_diff_build.Rd
tests/testthat/helper-export.R
tests/testthat/test-lnk_scenario_rollup.R
tests/testthat/test-lnk_scenario_export.R
tests/testthat/test-lnk_catalog.R
tests/testthat/test-lnk_publish.R
data-raw/habitat_publish.R
data-raw/pretest_inputs.csv
data-raw/study_area_finish.sh
data-raw/logs/tiles_rollup_631/check.R
data-raw/logs/crossing_rule_630/README.md
data-raw/logs/crossing_rule_630/measure/tokens_km.csv
RUNBOOK.md
CLAUDE.md
