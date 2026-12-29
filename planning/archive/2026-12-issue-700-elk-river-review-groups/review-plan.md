# Plan review for #700

Blockers raised: 1
Owner forks: 1

A read-only review of the plan against the issue and the code, 2026-12-28. Each finding was tested before it was folded in; all ten held.

1. **Blocker (acceptance): the check on gained WCT rearing could not fail.** It accepted any gain within 10 km of a newly admitted segment, and in the Elk that is everywhere. Tested on a sample of 3,000 segments that fail the rule: the farthest is 5.6 km from one it admits. Folded: a gain must pass the tuned limits itself, or touch a newly admitted segment through rearing segments.
2. **Gap: the review build needs the four groups' minimal builds,** and #690's notes list that schema as one to drop. Tested: both schemas' newest runs are the ones the parent table names today. Folded as a precondition and a warning.
3. **Gap: the copy step named a table that holds none of the 27 groups, and left out the load record.** Tested: evidence rows exist for the four groups alone; overrides for 25 of the 27. Folded.
4. **Gap: which knowledge checkout.** Tested: one holds the curves, grade tables and last set; the other has no last set and is 554 commits behind. Folded, with the restore.
5. **Acceptance: the segment count is known,** 38,402 in the published `default`, not 38,525. Tested in the live manifest and part. Folded as expected totals.
6. **Scope: option (b) of the open decision read better than it is.** Tested against the key table's words and the steps that follow a build. Folded into the question, with a line for the builder. It stays the owner's.
7. **Gap: link's 20 % access limit hides most ground between 20 and 25 %.** Tested: 828 km blocked, 11 open. Folded into the map's limits.
8. **Gap: WCT and large rivers.** Tested: 85.2 km above 40 m³/s, 10.8 above the 59.15 spawning maximum, all of it drawn by `default`. Folded into the map's limits and the look at the page.
9. **Gap (small): places that will fail or read wrong with a new bundle, key and group.** Tested in the vocabulary test, the runbook's token table and the set's proof. Folded.
10. **Assumption (small): seven groups are held already, not six.** Tested. Folded.

Checked by the review and found right: a bundle four deep loads and hashes; the two cells take effect with the inherited rules; the 15 groups; the seed and the parent join accept the new bundle; both sides read the same inputs; the row formulas; the two refusals in the grading code; the order of Phases 3 to 5; the check page needs no edit.

## Files the plan names

inst/extdata/configs/default_tuned/README.md
inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv
inst/extdata/configs/default_tuned_parent/config.yaml
inst/extdata/review_segment_v1.yaml
inst/extdata/review_tiles_v1.yaml
R/lnk_review_build.R
R/lnk_review_tiles.R
R/lnk_gradient_parent.R
R/lnk_downstream.R
data-raw/habitat_review_publish.R
data-raw/habitat_review_tiles_publish.R
data-raw/habitat_publish.R
data-raw/thresholds_knowledge_fill.R
data-raw/barriers_seed.R
data-raw/streams_parent_build.R
data-raw/study_area_run.sh
data-raw/study_area_verify.sql
data-raw/logs/rearing_limits_690
data-raw/logs/tuned_parent_540
data-raw/logs/review_tiles_694
tests/testthat/test-lnk_config.R
tests/testthat/test-lnk_vocabulary.R
tests/testthat/test-lnk_gradient_parent.R
tests/testthat/test-lnk_review_tiles.R
tests/testthat/test-thresholds_knowledge_fill.R
research/minimal_network.md
research/habitat_thresholds.md
RUNBOOK.md
CLAUDE.md
