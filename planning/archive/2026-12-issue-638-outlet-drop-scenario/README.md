# Issue #638: an outlet-drop crossing rule as a scenario, and the barrier token in the export and tiles

## Outcome

Backlog move 44 lands batch 58 (#630). `default_tuned_xing` extends `default_tuned` with one change: an assessed PSCIS crossing is a human-made barrier where its outlet drop is 0.5 m or more and passable where it is less, whatever the province's result says. Our own assessments, a reviewer's correction (the new rule source `status_correction`) and a remediated crossing stand over the drop. The habitat export and the tiles now carry `mapping_code_barrier`, the mapping code's second token, so a map can show the difference; the tiles' contract moves to version 2 and the column is in crate 0.26.0. `default`, `default_tuned` and the scenario were built, exported and published as a trial. A re-model without mapping codes now clears the group's old ones, which the export would have read.

Batch 59 (#631, a roll-up table beside the tiles) is its own pull request by the owner's decision at the plan gate. Its plan is in its issue body, and Phase 5's unticked boxes here are that work.

What the review taught: the sentence "a crossing never blocks access" is false, because some user-definite barriers sit at a crossing's exact measure; "which crossings count as barriers never changes access" is true. Five rounds found the same mechanism in different places: a narrower set standing for the wider one a sentence names, checked over the same narrow set. The author's own reading of every sentence passed several that rounds 4 and 5 found wrong, so the last round had a fresh reader check all 172.

## Measurement

BULK and MORR, `default_tuned` against the scenario, built at one commit from the same inputs:

- 870 of 1,145 PSCIS barriers leave and none joins (BULK 1,051 to 260, MORR 94 to 15). 375 of the 870 have a measured drop of 0.
- Segments, access, spawning and rearing are equal; the token changes on 11 to 14 % of each species' accessible km.
- The scripts work out the barriers and the marks for themselves and differ from the builds on none (1,523 and 366 PSCIS barriers; 71,402 segments).
- The published tiles equal the database on every segment; 169 of 169 files match their manifest md5.

The finding is in `research/barrier_rules.md`, "Outlet drop alone, at 0.5 m".

Wrong turn kept: the first evidence table summed link's `rearing` flag, which includes lake connection lines, under the name rearing km. Round 3 caught it; the table now splits them.

## Evidence

`data-raw/logs/crossing_rule_630/` (its README indexes it). Review: `review-round1.md` to `review-round5.md`, `review-enumeration.md`.

## Owed

- Tell the Wedzin Kwa webmap the new keys and columns
- Run the pre-run gate before the next provincial run, since the configs and `R/` changed
- Drop the `zz638_*` schemas and the build worktrees, on the owner's word

Closed by: the pull request for branch 638-backlog-move-44-a-crossing-rule-scenario
