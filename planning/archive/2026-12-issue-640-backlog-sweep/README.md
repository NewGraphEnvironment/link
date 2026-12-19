## Outcome

The backlog sweep of 2026-12-18 placed the two open issues `planning/backlog.md` did not: #636 with #616 as move
45 (#644, batch 60: the kokanee spawning step in fresh's connected-waterbody statement that stops a provincial
`default` run; #616 leaves the speed track, one timed rebuild answering both), and #635 as move 46 (#645, batch 61:
tests that need the source checkout run in CI). Move 17 now waits on move 45. No closures. Planned and parked for
the coordinator's plan gate, built on the resume instruction. At the go #626 and #637 had closed with move 43's
merge (PR #642) and were recorded as closed; #641, filed after the report, is left for the next pass. What was
learned: a count summarising a population, written once in the provenance paragraph and again in the batch and its
umbrella, drifts when only one copy is corrected. The review found the cause list of the 380 source-tree skips short
twice, once in each copy, so a fix to a summarised fact is applied to every copy found by grep, the filed issue body
included.

## Measurement

32 issues frozen: 6 move umbrellas, 12 batched (3 this pass), 5 singles, 8 on tracks, and #640 itself; coverage
placed all 32. Lanes: `CLASH 17 45` (ordered, `CLAUDE.md`) and `CLASH 44 45` (unordered, `RUNBOOK.md`,
`data-raw/pretest_inputs.csv`), no `UNKNOWN`. `main`'s CI run of 2026-12-18 skipped 618 tests: 380 for a source file
or the git checkout (360 `data-raw/`, 7 `scripts/`, 6 `R/`, 4 source `inst/`, 1 `research/`, 2 git checkout), 223
for a database, 7 on CI, 7 for tippecanoe, 1 for a locale. Review: four rounds, one defect inside a fix (round 4),
ended by enumeration (`review-enumeration.md`: 33 enumerating claims and 5 copies of the 380 fact).

Closed by: the pull request for branch 640-backlog-sweep-2026-12-18
