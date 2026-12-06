# Plan review of #589 (backlog sweep 2026-12-06), at the park

Blockers raised: 0
Owner forks: 1

A `Plan` agent read `task_plan.md`, `findings.md` and `progress.md` against #588, #580, #583, #553 and #516, the
backlog file, the sweep procedure and the code, 2026-12-06 (spawned 05:44 UTC, about 7 min). Each finding below
was probed before it was folded or declined.

## Checked and correct (the reviewer's checks, not re-run here unless said)

- Every group in `default`'s method table is `cw` (188 rows); `default_mad`'s 246 are `mad`; `default_mad`,
  `default_minimal` and `default_parent` extend `default` with no thresholds file of their own; fresh picks its
  size column by model, so a `cw` group never reads `rear_mad_min`; `default_tuned`'s CH 0.75 is a fitted cell
  and `keep_cells` holds only BT's spawning gradient.
- The diff applied cleanly against ea11aec8 and matched the plan; the placed count 46/46 and its breakdown hold;
  `members_check.sh --list` on the #583 draft prints `#580 43` and `#588 43`.
- The three knowledge commits are the merge commits named; between #588's branch commit and the merge only
  archive files and one research file changed, and CH's value is 0.5 at both.
- The fold into batch 43 is required, not optional: two batches never fight over one file.

## Findings and verdicts

- **G1 (Gap): batch 43's Touches misses `inst/extdata/configs/default_mad/README.md`.** Probed: its line 14 says
  CH and the other salmon carry bcfishpass's floors and GR spawning is converted from 4 m. Folded: added to the
  Touches line in the draft, the report and the #583 draft, with a sentence in batch 43.
- **G2 (Gap/Scope): `research/habitat_thresholds.md` is 2,977 of 3,000 prose words.** Probed with soul's research
  check. Folded as a question for move 33's own gate (where each value's basis and standing is recorded, or a
  trim); not a decision this sweep makes.
- **G3 (Gap): the plan said the kokanee review settles #516's four questions.** Probed: the review's
  `research/kokanee_sockeye.md` (at 16d874fb) says two choices are link's, not the literature's. Folded: the
  batch 38 text, the report and the #553 draft now say it informs the questions; 1b, 4 and the 11 undecided
  groups stay the owner's; counts are at link 0.95.1.
- **G4 (Gap): #583's and #553's titles go stale.** Folded: step 7 edits titles with bodies; new titles in the plan.
- **G5 (Gap): the diff in `findings.md` carried other repositories' issue numbers in its context and removed
  lines.** Folded: the pass is written as seven edits, checked by script to reproduce the draft exactly, and the
  notes now name no other repository's issue.
- **G6 (Gap): `progress.md` points at a `### Resume` block that did not exist yet.** Declined: the park's last
  step appends it.
- **G7 (Gap, minor): the #583 draft called GR's 0.0549 a copy from `default` (it is a fitted cell); the #553
  gate draft dropped the note on when moves 31 and 32 were added.** Folded, both.
- **A1 (Assumption): #588 alone leaves `default_tuned`'s file byte-identical.** Folded: the fold's reason is now
  the one-file rule; the fill re-run is #580's.
- **A2 (Assumption, owner): opening move 29.** Nothing else outside blocks it, but the knowledge repository has
  not yet written its rule into #516's body, and its kokanee library work is open. Written under
  `## Open decisions` in `task_plan.md`, with opening now recommended.
- **A3 (Assumption, minor): dates are UTC, the local date is 2026-12-05.** Kept: stored artifacts are UTC; said
  in the plan.
- **S1 (Scope): link's own use rate counts against loosening GR's rearing gradient (367 km added, 0 found, 48
  expected).** Probed in `research/habitat_thresholds.md` line 72. Folded into batch 43's gate.

## Files the plan names

planning/backlog.md
inst/extdata/configs/default/parameters_habitat_thresholds.csv
inst/extdata/configs/default_mad/README.md
research/habitat_thresholds.md
tests/testthat/test-lnk_config.R
