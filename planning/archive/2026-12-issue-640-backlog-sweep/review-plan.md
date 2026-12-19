# Plan review for #640 (backlog sweep 2026-12-18)

Blockers raised: 2
Owner forks: 0

Run by a Plan agent on 2026-12-18, before the baseline commit. Each finding was checked against the logs or the
source before it was folded in or declined.

| finding | verdict |
|---|---|
| **Blocker, B1.** "No one has timed" the clustering and lake-distance arm hides evidence already here: sockeye takes it under `bcfishpass`, where BABL took 70 to 73 min and SHUL's same statement ran at least 41 of 43.7 min | Reproduced from `data-raw/logs/known_habitat_573/` and `data-raw/logs/snap_tie_478/`. Folded: the `**Verified:**` block, batch 60, the report. |
| **Blocker, B2.** Merging the measurement without the fresh pin ticks move 45 and frees move 17 with the step still slow | True by how the tick works. Folded: the build stops and the move waits on the release. |
| **Acceptance, A1.** "Inside the 30 min bound" passes today for KOTL (24.7 min) | Reproduced. Folded: within twice the minutes before kokanee, on a quiet database. |
| **Acceptance, A2.** The proof misses sockeye under `bcfishpass` | Folded. |
| **Acceptance, A3.** #616's question needs the statement's share of KOTL's extra minutes | Folded. |
| **Acceptance, A4.** Only five dictionaries' `R/` references are tested | Confirmed in `tests/testthat/test-dictionaries.R`. Folded: the test uses `dictionary_presence_groups.csv`. |
| **Acceptance, A5.** Two clauses on skips conflict, and the minutes had no home | Confirmed (`tests/testthat/test-pretest.R` skips with no fresh checkout beside link). Folded. |
| **Gap, T1.** A fresh pin edits more files than batch 60 named | Confirmed (11 `R/frs_habitat.R` references in `dictionary_parameters_fresh.csv`). Folded; lanes re-run, three pairs. |
| **Gap, T2.** Batch 61 may edit tests not named yet | Folded as prose. |
| **Assumption, T3.** The CI job may need link installed | Plausible (`data-raw/wsg_run_one.R` loads the installed link by default), no test traced to it. Folded as a check for the plan. |
| **Gap.** Nothing updates move 17's own records | Confirmed. Folded: edit 7, and #502's body in step 7. |
| **Gap, F1.** fresh's function is also the same at v0.58.0 | Reproduced by hash. Folded. |
| **Assumption, F2, F3.** Two sentences wider than their evidence | Folded. |
| **Scope.** fresh's own merge gate applies, and its open move may edit the same function | Folded. |
| Text: "one workflow step" for a job | Folded. |
| Closures, placements, gates, the edit anchors and the placed count | No finding. |

After the folds, the seven edits were applied to a draft again: lanes, coverage, the tick of every open move and the
public scan all passed.

## Files the plan names

planning/backlog.md
.github/workflows/R-CMD-check.yaml
inst/extdata/configs/default/dimensions.csv
inst/extdata/configs/dictionary_parameters_fresh.csv
R/lnk_rules_build.R
R/lnk_preflight_fresh.R
tests/testthat/test-dictionaries.R
DESCRIPTION
