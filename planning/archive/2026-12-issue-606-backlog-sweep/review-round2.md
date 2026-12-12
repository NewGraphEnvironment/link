## Checklist read

- code-check.md: the prose (not the table rows) of the first four H3s under `## Mechanisms` ("A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output"); the other ten Mechanisms H3s read by heading only. No other heading read: the diff is planning markdown only.
- code-check-python.md: not read (the diff carries no Python).
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read; the diff uses none of their tools, shapes or patterns.

What was run against HEAD and GitHub: `backlog_moves.sh unplaced` on the 33 numbers (prints nothing, rc 0), `list`, `next`, `free`, `lanes`; issue states and close times of #591, #596, #600, #603 to #606, #608, #609 and PR #607; the bodies of #608 and #609 (each `## Batch <n>: <name>` heading with an `issue | title` table matching the backlog's members); `## Order` rows 46 to 53 all nine fields; DESCRIPTION at 7887c429 (0.108.0) and origin/main (0.108.1); the `in-flight` label on #553; #606's "Answered at the plan gate, 2026-12-12" subsection; `data-raw/pretest_inputs.csv`'s crossing rows; the misc-crossings file's USKE and QUES rows; fresh's open issues for the overlay; a scan of the added lines for host, port, path and private-repo references (none).

## Findings

- **[severity: fragile]** planning/backlog.md:1010 (batch 52), the same words in #609's body (Batch 52) and planning/active/task_plan.md:46 — "the batch maps its gate row to `none`" / "`user_crossings_misc`'s gate row moves to `none`". The misc file has no gate row of its own: `data-raw/pretest_inputs.csv` line 129 is one regex row (`crossings`, "crossing corrections") covering `user_modelled_crossing_fixes*`, `user_pscis_barrier_status`, `pscis_modelledcrossings_streams_xref` and `user_crossings_misc` together. Read literally by move 39's session (a `sonnet` build with no gate), mapping that row to `none` takes the modelled fixes, the PSCIS status overrides and the xref out of the pre-run gate, though batch 52 itself says their staging tables stay and are what the union reads, so they still move output. The batch should say the row is split, the misc file alone going to `none`.
  - **Rule:** none

- **[severity: bug]** planning/active/task_plan.md:20 — "No issue filed after the last pass touches a file an open, unclaimed move's batches edit, so the three form two new moves." Move 37 (#601) is open and unclaimed (no `in-flight` label, no branch on origin), and the same report's lanes section (line 62, and `backlog_moves.sh lanes` on the written file) prints `CLASH 37 38` on `tests/testthat/test-lnk_config.R` and `RUNBOOK.md`, files #603's batch edits. The stated reason for making #603 a new move rather than joining move 37 is contradicted by the report itself and by the repo's own placement rule ("A new issue joins the open move whose batches touch its files"). The owner approved the moves, so the placement may stand, but the sentence goes into the archive as the recorded reason; it should name the clash and why #603 still forms its own move (its own gate, move 37's provincial run).
  - **Rule:** none

Nothing else found: the parser places all 33 (rc 0, no output), moves 38 and 39 read `open` with the right `waits on`, move 17 reads `waiting` with 39 added, `next` is still #553, batch 25's rewritten sentence reads correctly in its paragraph (its "as batch 38 does" holds: batch 38 says it lands before move 17 where it can), the three closures match GitHub (closed 2026-12-12T03:08 UTC by PR #607, v0.108.1), and the umbrella bodies match the backlog sections word for word apart from the carry lines.

The diff was read from its file; the changed files were read from the worktree (same content); the index was read as the copy loaded into this session's instructions, not from its file.

index, diff and changed files read from file
