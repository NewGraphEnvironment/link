# Plan review — #690

Blockers raised: 3
Owner forks: 0

By a Plan agent on 2026-12-28, read-only, at 9739112a. It ran no build. Each blocker was checked against the code or the database before it was folded.

## Findings

| | finding | verdict |
|---|---|---|
| Blocker 1 | The minimal run stops: `fresh_default_minimal_mad` does not exist, and the driver records `--pretest-note` before it creates a schema | Confirmed (the schema is absent; `study_area_run.sh:1935`). Folded: `run.sh init` first |
| Blocker 2 | The grading script refuses a schema whose logs hold a group twice or two runs, and the parent schema keeps the last run's rows | Confirmed (its build check; 4 rows of the last run in each log today). Folded: a schema of views on the new run, nothing deleted. Not run, so the plan names a fallback |
| Blocker 3 | The review set's proof wants the km of #540's table | Confirmed (`review_segment_332/proof.R:146-154`). Folded: a copy with that check moved |
| Gap 1 | A fill test compares CO's whole row with `default`'s | Folded |
| Gap 2 | Parent rows carry each build's own ids and times | Folded: compared by position on four columns |
| Gap 3 | `streams_parent` is in one schema only | Confirmed, folded |
| Gap 4 | `keep` checks the minimal schema; the scripts name `zz540_minimal` | Confirmed, folded |
| Gap 5 | Two proofs at once write the same files | Folded: a subfolder each |
| Gap 6 | A grading run empties the last set | Folded: copied aside first |
| Gap 7 | Two untracked logs block the switch to main in the grading checkout | Confirmed, same bytes as main's. Folded |
| Ordering 1 | A refused export upload also stops the grading | Folded |
| Ordering 2 | Fetch the last review set before it is replaced | Folded |
| Assumption 1 | The limit acts at classify only | Holds |
| Assumption 2 | An empty cell would also read as open | Correct; the reason for 9999 is reworded |
| Assumption 3 | Joining clusters could lose rearing | None in the review's simulation, which approximated. The proof still stops, and prints the cluster |
| Assumptions 4 to 8 | The km, no schema migration, the downstream checks, the export's regression check, the three keys turning to `published` | Hold by reading; the build shows them |
| Scope 1 | `build_rules.R` rewrites four files in place | Folded |
| Scope 2 | #694's tests count three limits in two places, and its proof does not exist yet | Folded |
| Acceptance 1 | The run verifier reads `fresh` unless told | Folded |

Three points the review marked for the owner, none left open:

- **Deleting old log rows** is avoided by the views.
- **Steelhead on large rivers.** The knowledge repository's first count found none on 179 unregulated visits above the limit, against coho on 97 of 226 and chinook on 63 of 174. That count was written before the owner's decision of the same day, which names steelhead. It goes in the report, and Phase 5 words the map's sentence from whatever has been published by then.
- **The Fraser and the Bridge in Seton** are drawn too. The decision covers all four groups. It goes in the report.

## Files the plan names

data-raw/thresholds_knowledge_fill.R
data-raw/study_area_run.sh
data-raw/study_area_verify.sql
data-raw/pretest_override.sql
data-raw/host_vintage.R
data-raw/streams_parent.R
data-raw/streams_parent_build.R
data-raw/habitat_publish.R
data-raw/habitat_review_publish.R
data-raw/logs/tuned_parent_540
data-raw/logs/review_segment_332
data-raw/logs/rearing_limits_690
R/lnk_rules_build.R
R/lnk_gradient_parent.R
R/lnk_streams_parent.R
R/lnk_scenario_export.R
R/lnk_publish.R
R/lnk_review_build.R
R/lnk_pipeline_classify.R
R/lnk_pipeline_connect.R
inst/extdata/configs/default/parameters_habitat_thresholds.csv
inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv
inst/extdata/configs/default_tuned/config.yaml
inst/extdata/configs/default_tuned/README.md
inst/extdata/configs/default_tuned/rules.yaml
inst/extdata/configs/default_tuned_parent/config.yaml
inst/extdata/review_segment_v1.yaml
inst/extdata/review_tiles_v1.yaml
tests/testthat/test-thresholds_knowledge_fill.R
tests/testthat/test-lnk_config.R
tests/testthat/test-lnk_vocabulary.R
tests/testthat/test-lnk_review_tiles.R
research/habitat_thresholds.md
research/minimal_network.md
RUNBOOK.md
CLAUDE.md
