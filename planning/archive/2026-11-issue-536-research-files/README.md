## Outcome

Backlog move 24 (#536; #508, #509): the 22 research files the research check flagged now read as current verdicts. Three agents and the parent consolidated or re-verified them against code, bundle files and committed logs, one claim ledger per group (`ledger_*.md`), each file opening with `**Verified:**` that names what was not re-run. `habitat_thresholds.md` (15,515 words) split into seven topic files with a "Moved topics" table; `study_area_run.md` became the current runner with a runs table; `bcfishpass_comparison.md` and `bcfp_compare_mapping_code.md` describe how the comparisons are made today; `dimensions_audit.md`, `accessible_km_divergence.md`, `provincial_run_runbook.md` and two run records are historical; `study_areas.md` was regenerated and its generator now writes the date line. Corrections the check found: 241 modelable groups under `default`; intermittent streams excluded in neither bundle; wetland floor no longer on the 1050/1150 rule; pooling counts BT 167 / DV-into-BT 134; BT spawning-gradient figures in `habitat_thresholds.md` come from a first-pass evidence set, not the committed one. The branch review ran three rounds; each found real defects, one of them inside the previous round's fix, and the loop ended on an enumeration (77 places).

## Measurement

Research check: 21 of the 22 files OK (from 22 flagged); `provincial_parity_2026_05_11.md` stays flagged `sections` by decision (a historical record). No re-modelling or re-scoring was run.

## Evidence

`planning/archive/2026-11-issue-536-research-files/ledger_*.md`, `review-round*.md`.

## Owed

- The four config READMEs under `inst/extdata/configs/` still describe `bcfishpass_comparison.md` and `default_vs_bcfishpass.md` as holding a pipeline DAG and per-group results, and `default/config.yaml`, those READMEs and `data-raw/_targets.R` still call intermittent streams a departure; this move edits nothing under `inst/` or `R/`.
- `inst/extdata/configs/default_tuned/config.yaml` and `data-raw/habitat_variants_score.R` cite headings now in `habitat_discharge.md` and `habitat_scoring.md`, findable through `habitat_thresholds.md`'s Moved topics table.
- Two historical files cite line numbers of the rewritten `bcfishpass_methodology.md` (`provincial_parity_2026_05_11.md`, `parity_accessible_habitat_2026_07_03.md`).
- `bcfishpass_parity.md` is the 0.78.0 score at a tree now at 0.95.1: a re-score is owed.
- `research/upstream_input_provenance.md` ages past 60 days on 2026-12-12 and `access_columns.md`, `recompute_cost.md` after it: listed, not re-dated.
- The draft issue in `findings.md` (the research check ages historical records) awaits the owner's word to file in the skills repository.

Closed by: the pull request for branch 536-backlog-move-24-the-research-files
