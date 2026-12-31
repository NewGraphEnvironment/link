# Backlog move 54: `research/recompute_cost.md` re-read, and `CLAUDE.md` cut to its working rules (#713)

## Outcome

`research/recompute_cost.md` was re-read against the code and rewritten around what was done, with the minutes of four later
provincial runs (#689). `CLAUDE.md` above the conventions marker went from 119 dated status sections and the package's rules to
the rules alone, with a rule on where each part of a release's record goes, so the sections do not come back (#695).
`claude_md_ledger.md` in this folder says where each of the 1,103 facts went; 38 rows are facts this work moved, mostly into
`RUNBOOK.md`. What was learned: a cut this size is safe only when someone other than its author reads the parts left behind. The
script proved that every quotation was where its row said, and still nine needed facts had no living home until fresh readers looked
for them; and shortening a rule changes it more easily than it seems (six conditions or meanings had been lost; one "ask first" had become
"say so first"). Most errors the review found were new sentences that stated for every file or bundle what was true of one.

## Measurement

- `CLAUDE.md` above the marker: 339,830 bytes before, 26,139 after. Below it, byte for byte `origin/main`'s.
- The ledger: 982 facts in the 119 status sections, 116 in the others and 5 in the section move 53 added while the pull request was open, 1,732 rows, every quotation found in its file by script.
- Fresh readers: 48 sections in two random samples (637 rows), then all 211 facts whose only record was an archive or a dated log.
- `/code-check branch`: six rounds, 7, 3, 7, 4, 1 and 2 findings; round 3 gave a verdict on each of the 632 sentences, table rows and
  lines the branch wrote or changed. It ended by an enumeration (`review-verdict.md`).
  Two merges of `main` resolved by hand were reviewed after that: move 53's (`review-round7.md` and `review-round8.md`) and #717's (`review-round9.md`, clean).
- The four later provincial recomputes summed 128.5, 181.2, 166.0 and 219.7 minutes (`research/recompute_cost.md`). The rise is not explained.
- The suite, run again after #717 was merged in: 118 files, 2,008 tests, 0 failed.

## Evidence

`data-raw/logs/recompute_cost_689/`; `claude_md_ledger.md`, `findings.md` and `review-round*.md` in this folder.

## Owed

- The owner's word on each unfiled draft and each note to another repository the pull request lists

Closed by: the pull request for branch 713-backlog-move-54-research-recompute-cost
