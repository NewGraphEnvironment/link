# Round 4: the resolution of the merge of main (#722)

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 H3 sections under `## Mechanisms` (table rows skipped), and "Documentation Staleness". 24 of its 39 headings not read past the index line.
- `code-check-r.md`: "Two repos pinning the same remote at different tags is an unsolvable install" (the `CLAUDE.md` section on the `gq` tag). 141 of 142 not read.
- `code-check-shell.md`: "`git diff a..b` compares TIPS; a change on `a` shows up as the branch's", "Git plumbing calls whose default answers a different question", "A failed `git fetch` leaves the comparison you make next reading stale refs", "A verification command can be shadowed by a shell function or alias". 75 of 79 not read.
- `code-check-spatial.md`: none of 103; the resolution touches no spatial code.
- index, diff and changed files read from file

## Checked

- **Conflict markers:** none in any tracked file; the pattern was first shown to match a sample.
- **`NEWS.md`:** with its first four lines (the development block) removed, it is byte for byte main's file. The block is the branch's own, word for word, and the order is development, 0.129.1, 0.129.0.
- **Nothing lost, over all files:** the added and removed lines of `git diff 7075cdba HEAD` equal those of `git diff b4907017 e1f87b65` (23 files), and those of `git diff e1f87b65 HEAD` equal those of `git diff b4907017 7075cdba` (47 files).
- **`CLAUDE.md`:** the `gq` section is the last of "Working Conventions", above the conventions marker, and everything below the marker is main's. It is a working rule, which is what main's "Where a release's record goes" lets the file take. Main moved, rewrote or removed no text on the same subject. It does not contradict main's new `RUNBOOK.md` passage "Release fresh before the PR that pins it", which is about the fresh pin.
- **`RUNBOOK.md`:** neither of the branch's two passages sits in text main rewrote, and neither repeats a passage main added. Main's new advice to join the artifact record to `log_input` on table and URL is not affected by the new address: wet's flow table is not in the list that record is made from.
- **The old address:** outside archives and logs it is named only in the branch's `RUNBOOK.md` sentence about the two addresses. Main added no text or code that names it, so the change of address makes nothing main added false.
- **Line references and tests:** the branch's edits under `R/` keep every file's line count, main changed nothing under `R/`, and no test file was changed on both sides. No tests were run.
- **Private text:** the resolution adds no line of its own. The branch's added lines were searched for network addresses, home paths, passwords and ssh commands; none found.

The resolution and the two automatic merges are correct. The one finding below was on both sides before the merge.

## Findings

- **[severity: fragile]** RUNBOOK.md:2207 — "Nor yet: discharge from wet's `discharge.fwa_v1_segment_monthly` (#331)" lists as undone something that is done. #331 is closed, and the export already reads that table for a build that used it: `R/lnk_scenario_export.R:222` and `:1127` take the source each run logged, and `RUNBOOK.md` §7 ("Where discharge is read from is a bundle setting", lines 2751 to 2766) says the manifest names the source per group. A reader of §6d would take the published `default_tuned_parent` and `default_tuned_review` parts, whose flow is wet's, to hold fwapg's. **Not from the merge:** main (its line 2200) and the merge base say the same; the branch reworded the sentence and kept the claim. Dropping the sentence is enough.
  - **Rule:** code-check.md "Documentation Staleness"
