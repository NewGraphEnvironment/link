# Plan review — review map tiles (#694)

Blockers raised: 3
Owner forks: 0

One Plan review on 2026-12-28, before the baseline. Each claim marked "reproduced" was run or read again before it was folded.

1. **Blocker, folded (Phase 4).** The proof held grades within 5e-5, which correct tiles fail. Reproduced: the largest difference is 5.0000000000105516e-05, and 1,209 rows are over. Now 5e-5 plus 1e-9.
2. **Blocker, folded (Phase 1).** `keys.json` needs `reference`, which the fixtures' key table does not hold. Reproduced in `helper-review.R` and `.lnk_review_grade_cols`. The helper gains it, and the reader names the key columns it needs.
3. **Blocker, folded (above Phase 1).** link does not load without fresh 0.62.0, and the plan said so only in Phase 4. Reproduced: `load_all()` refuses with the shared library and loads with one that holds 0.62.0.
4. **Gap, folded (Phase 1).** `stream_branch` was not named and the columns were not listed.
5. **Gap, folded (Phases 1, 2).** The layer and the file's description were not given: `habitat_review` and "link habitat review".
6. **Gap, folded (Phase 1).** Coordinate digits: 7, as measured and as the other tiles.
7. **Gap, folded (Phase 2).** The receipt's fields are named. Reproduced: crate refuses `features_md5` directly in `context`, and takes it in `context$run`, with the sources' sha256s in `context$inputs`.
8. **Gap, folded (Phase 3).** PUBLISH had no way to find the live set: `--set`.
9. **Gap, folded (Phase 2).** The read-back's method. Reproduced: the header's byte 101 reads 14 for the whole file and 8 for the one that stopped.
10. **Gap, folded (Phase 1).** `.lnk_review_fetch()` caches every file under `review_grade/` and words its refusal for the grades. Reproduced in the code; both become arguments.
11. **Gap, folded (Phases 1, 2).** The layout of `keys.json` is written out and goes in the contract.
12. **Gap, folded (Phase 3).** Content types named.
13. **Ordering, folded (Phase 3).** Documentation, lintr and the full tests run before the build whose commit the receipt records.
14. **Ordering, folded (Phase 4).** Untracked planning files make the tree dirty. Reproduced: `.lnk_pkg_git_state("link")` says dirty with only them present.
15. **Assumption, folded (Phase 1).** 15,053 graded rows round to 0. Reproduced; the contract says what 0 means, and a test holds one.
16. **Assumption, folded in part (Phase 1).** The length of lines with no segment is for four groups. The sentence names them. The build does not refuse a set of other groups, since the sentence stays true.
17. **Acceptance, folded (Phase 4).** The altered set is compared with the same tiles, not tiled again.

The review also asked where the screenshots go, since the repository is public. They stay out of it, and the owner gets them from the session (Phase 5).

It found sound: a contract of its own, one wide layer, `keys.json`, the path, the 30-day rule covering it, the publish tests passing unedited, the gate rows and the CI skip.

## Files the plan names

```
inst/extdata/review_tiles_v1.yaml
inst/extdata/review_segment_v1.yaml
inst/extdata/tiles_habitat_v2.yaml
inst/extdata/tiles_habitat_diff_v1.yaml
R/lnk_review_tiles.R
R/lnk_review_build.R
R/lnk_tiles_build.R
R/lnk_publish.R
R/lnk_catalog.R
R/lnk_stamp.R
tests/testthat/test-lnk_review_tiles.R
tests/testthat/helper-review.R
tests/testthat/helper-publish.R
tests/testthat/test-lnk_review_build.R
tests/testthat/test-lnk_tiles_build.R
tests/testthat/test-pretest.R
data-raw/pretest_inputs.csv
data-raw/habitat_review_tiles_publish.R
data-raw/habitat_review_publish.R
data-raw/habitat_publish.R
data-raw/logs/review_segment_332
data-raw/logs/review_tiles_694
.github/workflows/R-CMD-check.yaml
DESCRIPTION
NAMESPACE
RUNBOOK.md
CLAUDE.md
```
