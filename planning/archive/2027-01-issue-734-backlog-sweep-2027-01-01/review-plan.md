# Plan review: backlog sweep 2027-01-01 (#734)

Blockers raised: 0
Owner forks: 0

One review, 2027-01-01, over the plan, the draft, the issues and move 17's branch, by reading alone. It compared the umbrella body with the drafted batches by script, and read the frozen set as GitHub had it. Each finding was read against its source before it was folded.

| finding | kind | verdict |
|---|---|---|
| Merging #731 lets the place the token is kept be changed, while move 17's branch still reads the old place | Ordering | held (the request that waits on #731 lists it first). Batch 78 states the order; #731 and that request get the line |
| Batch 80 said no shipped bundle declares the mapping-code rules; two do, neither with an overlay | Assumption | held. Corrected |
| "One join on `id_segment` alone" misses an old map helper with the same join, on a table link no longer writes | Assumption | held. Reworded; the helper is named and left |
| The gate's answer (b) leaves out that an older link refuses such an export, that move 17's publish will not hold it, that move 25 changes the table, and that dates have no Parquet mapping | Gap | held. Added to the gate |
| Answer (b) also edits `R/lnk_scenario_export.R` and `tests/testthat/helper-export.R` | Gap | held. Added to Touches |
| Three choices were left to the builder: the scoring floor, the other forms of variable file, and the `--minutes-exclude` example | Gap | held. All three are mechanism and are settled in the batches |
| The join mended in batch 80 had no closing condition | Acceptance | held. Added |
| The rule against loading move 17's machine covered the load proof and not the full suite | Gap | held. Widened |
| Batch 79 said `research/observation_breaks.md` was written before the alias rule; it states it since 2026-12-30, and only its measurements are older | Assumption | held. Reworded; #723's second bullet is marked done by the hand edit |
| Batch 79's list of stale passages left out the line on "the next provincial run" | Ordering | held. Added |
| The infrastructure repository has more than one open request on the credential | Gap | held. Reworded |
| The driver voids the gate's record too, not `R/lnk_config.R` alone | Gap | held. Added |
| Nobody is named to get the book | Scope | held. The split issue names the owner |
| The umbrella's member tables will hold the old titles of #723 and #725 | Acceptance | held. Phase 1 says to check them after the retitling |

It found the #725 split complete, all eight boxes placed, and nothing that the owner must decide before the go. The export question is asked when move 56 is planned.

## Files the plan names

planning/backlog.md
data-raw/study_area_run.sh
data-raw/study_area_hosts.sh
data-raw/recompute_parity.sh
data-raw/pretest_inputs.csv
data-raw/habitat_variants_score.R
data-raw/build_species_views.R
data-raw/habitat_publish.R
data-raw/vocabulary_version_fill.R
tests/testthat/test-recompute_parity.R
tests/testthat/test-study_area_hosts.R
R/lnk_config.R
R/lnk_mapping_code_rules.R
R/lnk_export_groups.R
R/lnk_downstream.R
R/lnk_scenario_export.R
research/observation_breaks.md
research/known_suspected_km.md
research/habitat_scoring.md
RUNBOOK.md
CLAUDE.md
