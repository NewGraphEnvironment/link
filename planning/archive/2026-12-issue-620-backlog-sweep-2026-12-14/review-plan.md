# Plan review for #620 (backlog sweep 2026-12-14)

Blockers raised: 0
Owner forks: 0

A Plan agent read the plan, its notes, `planning/backlog.md`, the sweep skill and the code the batch names, read-only, on 2026-12-14 (spawned 17:18 UTC). Each finding below was probed before it was folded or declined.

## Findings and verdicts

1. **Gap: Touches missed a reader of `is_present`.** `.lnk_presence_fn()` (`R/lnk_pipeline_mapping_code.R:269-279`) returns `presence$is_present`, and its named-logical branch already folds case (#351), with `tests/testthat/test-lnk_pipeline_mapping_code.R:77` holding the two forms equal. A refusal would edit both. Probed: confirmed. Folded: batch 55's Touches gains both files, the text names #351's fold, and "the three callers" now names mapping code too. `lanes` re-run: move 41 still free.
2. **Acceptance: the research issue's word count.** 1,344 was raw `wc -w`; the check counts 1,027 prose words. Folded.
3. **Gap: no duplicate search recorded for the research issue.** Probed: `repo:NewGraphEnvironment/link is:issue upstream_input_provenance` finds none. Folded into findings.md.
4. **Assumption: column-name case.** `present` is the table's names as written, lower case only because the bundled tables are. Folded as wording ("lower case in every bundled table") and a note in findings.md for move 41's plan; no sweep change.
5. **Acceptance: Done-when should name the `@return` bullet** (`R/lnk_presence.R:47-48`). Folded.
6. **#616 on the speed track: correct; `link#616` must keep its repo prefix in `umbrella.sh attach`.** The attach precedes the PR's merge and is not undone by closing it. Folded as a sentence in the report, so the owner's yes covers it.
7. **Acceptance: "None was left open in a ticked batch" read too wide** (#83, #201, #270 sit in ticked batches, placed elsewhere by earlier passes). Folded as a reworded line.
8. **Ordering: move 41's row after move 40, ranked above it.** Probed: the file orders rows to take them. Folded: the row sits between moves 38 and 40.
9. **Ordering: `/code-check` after the umbrella is filed.** Folded: a `/code-check` of the staged file and drafted bodies ends Phase 2, before anything is filed; `/code-check branch` stays in Phase 5.
10. **Gap: the research issue body is not scanned.** Folded: Phase 2 scans it with `public_leak_scan` from a file not named `umbrella_*.md`.
11. **Gap: the commit message.** Folded: Phase 4 names the subject and the `Co-Authored-By` trailer.
12. **Assumption: Phase 1 overwrites the frozen-set file.** Declined as written: findings.md is the authority, and the overwrite is what the skill's mismatch refusal asks for.
13. **Gap: no `### Resume` block yet.** Declined: the park's step 10 appends it to progress.md in the same run, before the baseline commit.
14. **No other repository's issue number in the notes.** Confirmed by grep.

## Files the plan names

```
planning/backlog.md
planning/active/task_plan.md
planning/active/findings.md
planning/active/progress.md
planning/archive/
R/lnk_presence.R
tests/testthat/test-lnk_presence.R
man/lnk_presence.Rd
R/lnk_pipeline_mapping_code.R
tests/testthat/test-lnk_pipeline_mapping_code.R
R/lnk_pipeline_access.R
data-raw/logs/kokanee_return_516/README.md
research/upstream_input_provenance.md
research/provincial_parity_2026_05_11.md
R/lnk_log.R
R/lnk_artifact.R
data-raw/snapshot_bcfp.sh
```
