# Code-check round 5: backlog sweep build (#612)

## Checklist read

- code-check-python.md: in full (it applies to `planning/active/issue_body_edits.py`).
- code-check.md: the prose of every H3 under `## Mechanisms` (14 of 14): "A guard that fails toward pass", "A fixture that cannot reach the failure mode", "A proxy is not the property", "Verification that reads its own output", "A guard's scope, escape hatches, and remedies", "A fix lands in one of two callers that share a harness", "Restore the bug and prove the guard fires", "A shared working tree, and what generators leave in it", "A wrapper's exit is not the work", "Zero-length, empty, and unset are three different things", "The probe is broken before the world is", "Written data outlives the fix", "Serialization loses meaning silently", "One fact derived twice". Standalone rules, Security, Spreadsheets and PDFs: headings from the index.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: headings from the index (no R, shell or spatial code in the diff).

index, diff and changed files read from file

## What was checked against the world (read-only)

- Branch HEAD `c69ede53` equals `origin/612-backlog-sweep-2026-12-13`; tree clean; `origin/main` still `81f790bb` (the merge-base).
- `backlog_moves.sh` (newest published copy) on the branch's file: `free` and `next` name #601 only; `prwaits` empty; `lanes` prints five CLASH pairs (17/40, 25/40, 37/38, 37/40, 38/40), each answered by a `waits on` (17 and 25 on 40; 38 on 37; 40 on 37 and 38); `unplaced` fed the 31 open issues prints #615 and #616 only, as designed (34 frozen − 6 closed + #615, #616, #617 = 31).
- #617 (filed): batch 54's prose and Touches line byte-equal to the file's (script); "four declare, four inherit", the waits on 37 and 38, and moves 29 and 39 merged all agree with the Moves row 40 and Order row 54.
- #608: Why-here and Touches byte-equal to batch 51 (script), both "where it can" replaced, the new text matching Order row 51 and batch 51 ("which wait on it through move 40 (owner, #612, 2026-12-13)").
- #502: the pass paragraph's #612 sentence agrees with row 17 (waits on 40), batch 25's prose (move 38 lands before it through move 40) and the Verified block; "and is not a wait" gone.
- #537: the new wait on move 40 (#617) agrees with row 25 and batch 34's prose.
- `issue_body_edits.py`: each old text is refused unless it occurs once; the `#U` substitution touches only the new text; parses on the system python; no regex, no f-string line break.
- #615 and #616 created 02:38:25Z/02:38:26Z, after PR 613's merge (02:31:54Z): the Verified block, the commit message and Phase 4's PR box all name them as left for the next pass.
- No host, port, private repository or upstream `owner/repo#N` in the file, #617 or the three edited bodies.

## Findings

- **[severity: fragile]** `planning/active/progress.md:14-22` (the "Build, 2026-12-14" entry) against `planning/active/task_plan.md:138-155` — the progress record ends at code-check round 3 and "#615 and #616 ... left for the next pass"; it has no entry for round 4 (`986d811a`), the filing of move 40's umbrella (#617), the three body edits (#502, #537, #608) or step 8's commit (`c69ede53`), while task_plan.md ticks Phase 2's code-check box and all four Phase 3 boxes. `/planning-archive` builds the archive README from these files, so as written the record of what this pass published outside the repo (one issue filed, three public bodies rewritten) is in the plan's ticks only. Fix: add a Phase 3 entry to progress.md naming #617, the three edited bodies with their edit time, round 4 and the commits.
  - **Rule:** none

- **[severity: fragile]** `planning/active/task_plan.md:145-146` — the ticked Phase 3 box says the body edits were made with `issue_body_edits.py` "(drafted after round 4, reviewed in round 5)", but the three bodies were rewritten at 02:59:27–02:59:32Z (their `updated_at`), 24–29 s after the script was committed (`986d811a`, 02:59:03Z) and before this round ran. Round 4's fix asked for the text to be drafted and checked before Phase 3; it was drafted and then published unreviewed, and the tick records a review that had not happened when it was ticked. The bodies check out in this round (above), so nothing needs re-editing; the record should say the edits went out before round 5 and that round 5 then found them consistent, rather than implying review preceded publication.
  - **Rule:** none

Checked and holding: the file's Moves rows 17/25/37/38/39/40, Order rows 25/34/51/54, batches 25, 34, 51 and 54, the 2026-12-13 Verified block, the Closed rows for #516, #553, #590, #604, #605 and #609; #617 and the three edited bodies against them; Phase 4's two unticked boxes (round 5 with the bodies and the umbrella; archive and PR body with `Closes #612` and #615/#616) match what remains to do.
