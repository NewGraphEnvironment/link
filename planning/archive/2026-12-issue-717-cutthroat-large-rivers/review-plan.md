# Plan review of #717, 2026-12-30

Blockers raised: 2
Owner forks: 0

A read of the plan against the issue, the write-up and the code, before the baseline. Each finding was probed or read at its source before it was taken.

| finding | verdict |
|---|---|
| Blocker: "up to about 2,100 km" is twice what the limit leaves out; the tuned builds already draw the lake lines | Reproduced (896.2 km in 14 groups, at most 145 in two more). Question, options, measurement script and findings corrected |
| Blocker: under (c) the fill script stops for the review bundle, since `--underpowered=WCT_rear` always adds the cell | Reproduced on a copy of `default`'s table. A script change and a test added to (c) |
| Gap: `research/habitat_discharge_models.md` still lists the maxima #690 opened | Confirmed. A checkbox under any option |
| Gap: manifest descriptions under (b), `default_mad`'s README under (c), each test that pins 40 | Confirmed for the manifests and README; named in the options' checkboxes |
| Gap: under (b) and (c) existing tuned builds are refused as sources | Confirmed in `barriers_seed.R` and the crossing layer. In option (b)'s text and the owed list |
| Assumption: the question hid that steelhead's limit was opened without meeting the bar, and the 693 visits to dammed rivers | Taken: both are in the question now |
| Assumption: which hashes (c) moves; the tiles' new `recipe_id` | Taken: ten bundles named; the owed step says it |
| Acceptance: (a) had no positive check, the segment contract's comment was held by nothing, the `keys.json` pattern was loose, the csv had no expected value, the committed-files test skips without a network | Taken: a check for each |
| Ordering: comparing hashes with `origin/main` fails once #712 merges | Taken: recorded at the merge base first |
| Fine as planned: who reads the 40, hashes under (a) and (b), tiles from the published set, contract version 1, the issue's sentences against the write-up | No change |

## Gap for the open decision, for the builder

(a) edits a README, a research file and a script comment, and no file a `config_hash` covers. (b) is one `open_cells` entry, the script run twice, two manifests, two READMEs and two test files. (c) moves the cell into `default`'s own table, which needs the script to skip a cell already open, and must follow #712.

## Files the plan names

inst/extdata/review_tiles_v1.yaml
inst/extdata/review_segment_v1.yaml
tests/testthat/test-lnk_review_tiles.R
tests/testthat/test-lnk_review_build.R
tests/testthat/test-lnk_config.R
tests/testthat/test-thresholds_knowledge_fill.R
data-raw/thresholds_knowledge_fill.R
inst/extdata/configs/default/parameters_habitat_thresholds.csv
inst/extdata/configs/default/config.yaml
inst/extdata/configs/default/README.md
inst/extdata/configs/default_mad/README.md
inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv
inst/extdata/configs/default_tuned/config.yaml
inst/extdata/configs/default_tuned/README.md
inst/extdata/configs/default_tuned_review/parameters_habitat_thresholds.csv
inst/extdata/configs/default_tuned_review/config.yaml
inst/extdata/configs/default_tuned_review/README.md
research/habitat_thresholds.md
research/habitat_discharge_models.md
RUNBOOK.md
NEWS.md
R/lnk_review_tiles.R
data-raw/habitat_review_tiles_publish.R
