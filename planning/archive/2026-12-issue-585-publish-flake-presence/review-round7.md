## Checklist read

no checklist files read; narrow review of merge 5aa0edf8

## Clean

- **NEWS.md resolution.** No conflict markers. The file opens `# link (development version)` with the one #575 bullet, then main's `# link 0.106.1` with its #566 bullet, then `# link 0.106.0` onward. Against `5aa0edf8^2` (main) the only difference is the added development section (4 lines). Against `5aa0edf8^1` (the branch) the only difference is the added 0.106.1 section (4 lines). Nothing is lost or duplicated.
- **Differences from main outside planning/** are exactly the branch's eight files: CLAUDE.md, NEWS.md, R/lnk_publish.R, data-raw/logs/presence_range_515/README.md, data-raw/wsg_species_presence_map.R, research/README.md, research/species_presence.md, tests/testthat/test-lnk_publish.R. In CLAUDE.md, the diff against main is only the branch's two citation edits, both now reading "The decisions in force", a heading that exists (research/species_presence.md:92). The diff against the branch is main's #566 status block, kept whole.
- **Interaction with #566.** Main brought only CITATION.cff, CLAUDE.md, DESCRIPTION, NEWS.md, RUNBOOK.md and data-raw/logs/tiles_trial_566/. No R/ code and no change to data-raw/habitat_publish.R. `.lnk_free_port()` has one caller (`R/lnk_publish.R:156`), and `.lnk_publish_run()`'s callers are unchanged from round 6. The other cluster in data-raw/ (`habitat_variants_build.R:1110`) predates the branch and is not touched by the merge.
- **Tests.** `NOT_CRAN=true` `test_file("tests/testthat/test-lnk_publish.R")` at 5aa0edf8 (R_LIBS with fresh 0.58.0): 111 expectations, 0 failed, no error, 0 skipped.
