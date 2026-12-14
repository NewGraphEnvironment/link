# Code-check round 6: the merge of origin/main (v0.108.2) into 553 (6eb7de61)

## Checklist read

- code-check-python.md: in full (no Python in the merge).
- code-check.md: the prose of every H3 under `## Mechanisms` (opening paragraphs; table rows skipped); no other headings, as no other named tool or shape appears in a merge of prose and already-reviewed code.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no headings read; the merge resolution touches only NEWS.md and CLAUDE.md prose, and the auto-merged R and test files come unchanged from main's reviewed v0.108.2 with no file changed on both sides but CLAUDE.md, NEWS.md and RUNBOOK.md.

## What was checked

1. Hand resolutions.
   - NEWS.md: `# link (development version)` (the branch's six bullets, byte for byte as on the branch) sits first, a blank line, then main's `# link 0.108.2` section unchanged, then `# link 0.108.1`. `# link` heading count: merge 175 = each parent 174 + the one from the other side. Order is right for `/gh-pr-merge` promoting the development heading to 0.109.0.
   - CLAUDE.md: the branch's 2026-12-13 status block, a blank line, then main's 2026-12-12 block, then 2026-12-07. `## Status` count: merge 103 = each parent 102 + one. Main's other CLAUDE.md edits (the #584 Owed line dropping the #604 item, the #571 crossings.csv fact, Architecture, Data Sources, `lnk_pipeline_load` description, the pipeline steps) all landed; `git diff 6eb7de61^2 6eb7de61 -- CLAUDE.md` shows only the branch's block added.
   - No conflict markers in the tree (`git grep -nE '^(<<<<<<<|>>>>>>>|=======)( |$)' 6eb7de61`: none).
2. Auto-merged interactions.
   - Files changed on both sides since the merge base 5532336b: CLAUDE.md, NEWS.md, RUNBOOK.md only. RUNBOOK.md's hunks are disjoint (main's line 121 wording; the branch's §7 kokanee bullet, pausing paragraph and overlay example); the merge equals the branch plus main's one-line change.
   - DESCRIPTION: 0.108.2 (main's); the branch did not bump (base and branch both 0.108.1).
   - `inst/extdata/vocabulary.csv` (branch only): `acc-v9` retired `next`, `acc-v10` introduced `next`, intact; main did not touch the file.
   - Main's `data-raw/pretest_inputs.csv` and `test-pretest.R` changes cover the crossing override files and `R/lnk_override.R`; the branch adds no file under `inst/extdata`, `R/` or the gate's data-raw paths (its only added non-log file is `research/kokanee_presence.md`), so the mapping tests are unaffected.
   - The branch's tests and R changes reference no crossings table, `lnk_pipeline_load()`, `user_crossings_misc` or temp tables; its evidence scripts under `data-raw/logs/` call none of the pipeline functions main changed.
   - `planning/backlog.md` (main only): move 39 ticked, move 29 (#553) still open for this PR's merge to tick.

## Clean

No issues found.

index, diff and changed files read from file
