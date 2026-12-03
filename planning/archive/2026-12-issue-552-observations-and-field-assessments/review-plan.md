# Plan review of #552, backlog move 28 (2026-12-02, before the baseline)

Blockers raised: 0
Owner forks: 3

A Plan subagent read `task_plan.md` against the three issue bodies and the code at `db120891`. It raised ten findings and no blocker. Each was probed before it was folded in or declined; the probe is named with the verdict. The three owner forks are the three questions of finding 1.

## Findings

1. **Gap: three questions the issues give to the gate were decided by the plan.** Bundle file or loaded dataset; the assessments' own file or the observations table widened; how a crossing row is told from the province's once published. The first has a standing cost the plan did not state: every row edit moves `config_hash` for four bundles, the reason `RUNBOOK.md` (§5, the presence check) gives for not declaring the review tracker. Probe: the RUNBOOK passage reads as cited. **Folded:** the first is open decision 2 with the cost stated; the other two are written into open decision 5.
2. **Assumption: the point through `.lnk_sql_locate()`.** The helper returns a 2D point; the source column is `geometry(PointZ, 3005)`, which a `LIKE` table enforces, and the presence measures read its Z. Probe: the helper's `ST_Force2D` and the column's type, both as cited. **Folded:** `ST_Force3DZ` of `FWA_LocateAlong()`'s own point, and the staging writes only the columns the source table holds.
3. **Gap: a provincial key set in a row was not checked against the provincial table,** so a typo or an older load would count the record nowhere. **Folded:** the source relation refuses it, with a test.
4. **Gap: where the table refusals fire.** As drafted they fired in prepare and load, after the log opens, in every group. Probe: `lnk_pipeline_run()` resolves the vocabulary before anything writes, and the record rule already routes the lift rules' refusals that way. **Folded:** both no-database readers are called from the record rule and `.lnk_barrier_rules()`; a test that every shipped bundle's files pass; the check script runs the database refusals.
5. **Acceptance: seven gaps.** `bcfishpass` missing from batch 40's empty-table proof; no re-run of the digests after a `/code-check` fix to `R/`; no test for "a row moves no token"; `devtools::check()` missing from the release bar; proof builds naming no groups, schema or stamp; the fixture testing one direction only and never `barriers_pscis`; no re-run of the presence check with the real Duncan row. **Folded,** each where it belongs (ADMS, which holds dams, and BULK for batch 40; DUNC and ADMS for batch 37).
6. **Ordering: reading the owner's answers sat in Phase 1 though two decisions govern Phase 2, and `lanes` was conditional and last** though the recommended answers already change the Touches lines. Probe: `backlog_moves.sh lanes` exists in soul's published tree. **Folded:** a Phase 0 holds both, before the first edit.
7. **Assumption: the crossing join.** A row carrying both ids would rule two crossings; a published crossing changes source only where the PSCIS build matches it to the modelled one; the `is_null` row's column was unnamed; the third join path needs a `pscis` table the fixture lacks; a second per-source special case would sit at three sites. **Folded:** `stream_crossing_id` alone is the key where set (open decision 5), the unmatched case is stated and listed by the check script, `barrier_result_code` is required and is the column `is_null` reads, the fixture gains `pscis`, and a source's table is a function in the registry.
8. **Gap: four registrations and documents missed** against every mention of `observation_exclusions_link.csv`: RUNBOOK's "What gets no token" and "Copies and overlays", the `overrides/` row of the bundle's README in Phase 1, and the hand list of stems in `test-dictionaries.R`, without which a new dictionary is not held to its file. Probe: all four read as cited. **Folded.**
9. **Assumption: "the highest start" for a row in an overlap.** The one precedent on the modelling path takes the lower segment (gradient positions, #367). Probe: the prepare comment and its `ORDER BY`. **Folded:** the lower segment.
10. **Scope: the token question is a mechanism the settled rule already answers** (RUNBOOK §6b: records and the exclusion files are data), and the "key the source table holds" refusal is unreachable given the key form. Probe: the RUNBOOK paragraph, and the specs read fixed keys with no digest over `loaded`. **Folded:** the token question moved from the open decisions to the plan's decisions, as a correction of #542's assumption, with a unit test; the refusal is kept and named a cheap guard.

## Checked and held

- The single build point: the table build is called only from prepare; the breaks, code 2 and the lifts read its two tables; the recompute passes no observations.
- The `UNION ALL` relation works as the `observations` argument: identifier validation is on the table name, and `LIKE` keeps the ltree types the indexes need.
- `wscode` and `localcode` are the segment's: 375,364 of 375,959 provincial records equal their segment's, and all sit in their segment's group and half-open interval.
- No test pins the set of `files:` keys; `config_hash` covers every declared path; the weekly sync and the export need nothing for a link-owned file.
- The staged assessment table survives from load to the rules; `<schema>.pscis` holds both ids when the rules are applied; three rule ids give the stated precedence.
- The Duncan holds one cutthroat record, a 1913 release, and its cell is marked present.

## Files the plan names

planning/backlog.md
R/lnk_observation_records.R
R/lnk_pipeline_prepare.R
R/lnk_pipeline_break.R
R/lnk_pipeline_access.R
R/lnk_pipeline_run.R
R/lnk_vocabulary.R
R/lnk_barrier_overrides.R
R/lnk_barriers_unify.R
R/lnk_presence_check.R
R/lnk_presence_measures.R
R/lnk_pipeline_load.R
R/lnk_barrier_rules.R
R/lnk_pipeline_crossings.R
R/lnk_pipeline_pscis_build.R
R/lnk_crossings_union.R
R/lnk_barriers_emit.R
tests/testthat/test-lnk_observation_records.R
tests/testthat/test-lnk_presence_check.R
tests/testthat/test-lnk_presence_measures.R
tests/testthat/test-lnk_barrier_rules.R
tests/testthat/test-lnk_pipeline_load.R
tests/testthat/test-dictionaries.R
inst/extdata/configs/default/config.yaml
inst/extdata/configs/default/README.md
inst/extdata/configs/default/overrides/README.md
inst/extdata/configs/default/overrides/observations_link.csv
inst/extdata/configs/default/overrides/crossing_assessments_link.csv
inst/extdata/configs/default/parameters_barrier_rules.csv
inst/extdata/configs/bcfishpass/parameters_barrier_rules.csv
inst/extdata/configs/dictionary_observations_link.csv
inst/extdata/configs/dictionary_crossing_assessments_link.csv
inst/extdata/configs/dictionary_parameters_barrier_rules.csv
inst/extdata/configs/README.md
data-raw/dictionary_readme_build.R
data-raw/regen_provenance.R
data-raw/pretest_inputs.csv
data-raw/wsg_species_presence_check.R
data-raw/wsg_run_one.R
data-raw/observations_link_check.R
data-raw/crossing_assessments_link_check.R
data-raw/logs/observations_link_542/README.md
data-raw/logs/field_assessments_557/README.md
RUNBOOK.md
research/species_presence.md
research/barrier_rules.md
research/README.md
NEWS.md
CLAUDE.md
