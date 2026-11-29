# Plan review for #533 (backlog move 21, fresh 0.57.0), 2026-11-29

Blockers raised: 1
Owner forks: 1

Reviewer: Plan agent, synchronous, against #511, #533, the code and fresh v0.56.0..v0.57.0. Each finding probed or checked against the code before folding.

## Findings and verdicts

- **B1 Blocker: the installed fresh is not the tag.** `a6ef2e89` against `cc56d676`; code identical. Probed (git log). Folded: no stamped build on the shared library; Phase 2 measures from scratch libraries at the tag; reinstalling the shared library is owed.
- **G1 Gap: the gate's fresh range is v0.52.0..v0.57.0.** Folded into "Decided at the gate"; `pretest_inputs.csv` not edited (an edit voids every record); `test-pretest.R`'s `none` re-check named.
- **G2 Gap: the locale test would miss the silent case.** Probed: `default_rearbreaks` loads with 0 species under C. Folded: test every bundled config and the tokens, a temp-file fixture, a source scan.
- **G3 Gap: helper placement and data-raw scope.** Folded: `.lnk_yaml_read()` in `R/utils.R`; `data-raw/pretest.R:85` stays out, with the measured reason.
- **G4 Gap: CLAUDE.md facts go stale (:872, :976).** Folded into Phase 3 as Superseded marks.
- **G5 Gap: per-test comparison is possible; 1,492 is stale.** Folded: main on fresh 0.56.0 scratch library against the branch; a scratch-library run of the floor refusal.
- **G6 Gap: the 200 ha change sits in `.frs_run_connectivity()`; stricter validation.** Folded: a check over every rules file, the floor assumption recorded.
- **A1 Acceptance: rollups do not read `lake_rearing`.** Folded: an expected-set compare (digests without `lake_rearing`, every change on a reservoir, gate counts allowed, hectares from `lnk_compare_rollup()`'s query).
- **A2 Acceptance: group choice.** Folded: NARC (236 ha, SK's floor) and CHWK under `default`, NARC under `bcfishpass`; not OKAN.
- **A3: reuse `fresh_pin_507`'s scripts.** Folded.
- **O1 Ordering: the full gate inside this move.** Decided (mechanism, #507 precedent): `--pick-only` here after the last code-check fix; the full gate owed to move 17's launch.
- **O2: NEWS has no development heading.** Folded.
- **Token recommendation's reason.** Folded: the vocabulary does not settle a fresh code change; the alternative is a habitat axis, not an `acc` row. Left as the one owner fork under `## Open decisions`.
- **Discharge ALTER.** Review agrees it stays. No change.
- **Review's other "owner" items** (gate timing, shared library, #507's digests, data-raw scope) decided in the plan as mechanism or left owed without changing host state; named under "Decided at the gate".

## Files the plan names

DESCRIPTION
NEWS.md
CLAUDE.md
RUNBOOK.md
R/utils.R
R/lnk_config.R
R/lnk_scenario_export.R
R/lnk_parity_annotate.R
R/lnk_discharge.R
R/lnk_rollup_wsg.R
R/lnk_preflight_fresh.R
R/lnk_vocabulary.R
R/lnk_habitat_gate.R
R/lnk_compare_rollup.R
R/lnk_pipeline_prepare.R
data-raw/pretest.R
data-raw/pretest_run.sh
data-raw/pretest_inputs.csv
data-raw/logs/fresh_pin_507/run.sh
data-raw/logs/fresh_pin_507/digest.R
data-raw/logs/fresh_pin_507/compare.R
data-raw/logs/fresh_pin_511/
tests/testthat/test-lnk_pipeline_prepare.R
tests/testthat/test-lnk_preflight_fresh.R
tests/testthat/test-pretest.R
tests/testthat/test-lnk_presence.R
research/output_vocabulary.md
inst/extdata/vocabulary.csv
