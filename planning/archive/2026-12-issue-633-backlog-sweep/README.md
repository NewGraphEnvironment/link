## Outcome

The backlog sweep of 2026-12-17 placed the three open issues `planning/backlog.md` did not: #626 as move 43
(#637, batch 57: upper-case codes in `lnk_presence(groups =)`), and #630 and #631 as move 44 (#638, batches 58
and 59: a crossing-rule scenario drawn on the tiles, and a roll-up table beside them), one move because one
trial publish and read-back proves both and batch 59's access classes read batch 58's new column. No closures.
The plan was parked for the owner's go and built on the resume instruction; #635 and #636, filed after the
report, are left for the next pass. What was learned: a batch's **Touches** line drawn from the files the change
edits directly misses what reads them. The `/code-check` rounds found the pre-run gate's map
(`data-raw/pretest_inputs.csv`, which must list every `R/` and `inst/extdata` file), a test fixture pinned to
the tiles contract version (`test-lnk_publish.R`), and the Rd files roxygen regenerates for every member of an
`@family` when one is added. A regex edit to Touches lines also changed an earlier pass's ticked batch, so a
pass edits only its own lines.

## Measurement

28 issues frozen: 4 move umbrellas, 9 batched (3 this pass), 5 singles, 9 on tracks, and #633 itself; coverage
placed all 28. Lanes: moves 43 and 44 `FREE` with each other and with open moves 15, 17, 25 and 42. Review: four
rounds, one defect inside a fix (round 2), ended by enumerating each new batch's reach (`review-round3.md`,
closed in `review-round4.md`).

Closed by: the pull request for branch 633-backlog-sweep-2026-12-17
