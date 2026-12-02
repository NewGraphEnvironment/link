## Checklist read

- code-check-python.md: in full (no Python in this diff).
- code-check.md: the prose of every H3 under `## Mechanisms` skimmed; read closely "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice" (a CSV ledger and a release-tool-parsed NEWS are the shapes this merge touches). The `## Rules that stand alone` and Security sections were not read (no heading names a tool or shape in this diff).
- code-check-r.md: headings read by index line only; no section read in full. None names a tool or shape this merge resolution uses (no R code changed by the resolution; the CSV readers were checked directly).
- code-check-shell.md: no section read (no shell changed by the resolution).
- code-check-spatial.md: no section read (no spatial code in the diff).

## What was checked

- `git show --remerge-diff d4fb144e`: the NEWS.md resolution only removes the conflict markers and turns the `=======` line into a blank line, keeping the branch's `# link (development version)` section whole above main's `# link 0.101.1`. The branch's dev section is byte-identical to its parent's (diff empty), and everything from `# link 0.101.1` down is byte-identical to `f0b02ad7:NEWS.md`. The dev heading is first, as the release step expects.
- `data-raw/logs/bcfp_baselines.csv`: both rows kept, 2026-12-01 (branch) before 2026-12-02 (main), ascending by `run_started_pdt` like the rest; all 38 lines have 8 fields; no row lost or duplicated. `lnk_baseline_current()` orders host rows by `run_started_pdt`, so order would not matter for it anyway.
- No conflict markers remain anywhere in the tree at `d4fb144e`.
- `DESCRIPTION`, `CITATION.cff` and `inst/extdata/vocabulary.csv` at the merge equal main's (`git diff f0b02ad7 d4fb144e` empty for them); the branch adds no `next` vocabulary row, so nothing collides with main's 0.101.1 fill change.
- Auto-merged CLAUDE.md (main's #550 status block and the convention sentence), RUNBOOK.md (one clause on the fill script) and planning/backlog.md (move 26 ticked, section 35 ticked) land in places the branch did not edit; move 27's row stays open and move 28's dependency list is unchanged. No semantic clash: main's csv-sync edits to `inst/extdata/configs/{bcfishpass,default}/` and its vocabulary-fill change touch no file the branch changed.

## Clean
No issues found.

index, diff and changed files read from file
