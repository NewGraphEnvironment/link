## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (all fourteen, evidence blocks and table rows skipped). No heading under "Rules that stand alone", Security or Spreadsheets names a tool or shape this diff uses.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading read; the diff is Markdown planning text and GitHub issue text only, and no index line in them names a tool, shape or pattern it uses.

The mechanism behind round 1's defect is code-check.md "One fact derived twice" (and "Written data outlives the fix" for issue bodies): one fact (who waits on whom, where an issue is placed, which issues a track carries) written in several places, with only some of them updated. For the facts this pass changed, these are the places it reaches, each checked:

| fact | places checked | result |
|---|---|---|
| move 30 exists and waits on 27 | Moves row 30; Order row 39; batch 39 prose; #565 body; batch 36 prose; #551 body | agree |
| move 17 waits on 30 | Moves row 17; batch 39 prose; #565 body; #502 body; batch 25 prose (names no waits) | agree |
| move 28 carries batch 40 (#557), 2 issues | Moves row 28; Order row 40; batch 40 section; #552 title and body; batch 37 prose; #553, #500, #480 bodies (dependents of 28 unchanged) | agree |
| #557 is placed | backlog file (batch 40, Order row 40, Verified line) against #557's own body | **stale: see finding** |
| #554, #555 placed in batch 39 | batch 39; Order row 39; #565; #554 and #555 bodies (no placement claim) | agree |
| #335 closed, #566 owes the PUBLISH | Singles (removed); Closed and transferred; tracks line; Verified line; #566 body; #548 body | agree |
| track membership | tracks line against open labels: `track:publish` 332 480 490 540 548 566; `track:wedzin-webmap` 480 490 548 566 | agree |
| version and code premises | `v0.101.0`/`v0.101.1` tags; `f0b02ad7` is origin/main at 0.101.1; `.lnk_barrier_rule_sources` at `R/lnk_barrier_rules.R:107`; 0 comments on #554, #555, #557; 52 open = 49 frozen + #564, #565, #566 | agree |

`backlog_moves.sh`: `next` prints `/planning-init #551`; `lanes` adds only CLASH 17 30 and CLASH 27 30 (both named), no UNKNOWN or REFUSE; `unplaced` against today's open issues prints #564 (accepted) and #561 (the pass's own). origin/main has not moved since the branch point. task_plan.md and progress.md: every ticked item matches what GitHub and the file show; the unticked ones are pending by design. No private host, port, address or private repository named in the file, the PWF files or the two new issue bodies.

## Findings

- **[severity: bug]** GitHub issue #557 body, line 3 — "Split from move 23 (#535), which settled what `default` runs on the sources that exist (#341). Placed in no move." This pass placed #557 in batch 40 of move 28 (`planning/backlog.md:156` Order row 40, `:687-701` batch 40, Moves row 28, and #552's body), and edited the umbrellas but not the member issue whose body states its placement. A reader who opens #557 (as `/planning-init #552` will) is told it is in no move, while the file and #552 say it is in move 28; it is the same fact recorded in two places with one updated, the shape round 1 found in batch 36. Fix: edit #557's body to "Placed in move 28 (#552), batch 40, by the 2026-12-02 backlog pass (#561)." (`gh issue view 557 --json body -q .body` into a file, revise, `gh issue edit 557 --body-file`). No other open issue body carries "Placed in no move" (searched).
  - **Rule:** code-check.md "Written data outlives the fix" (when a derived value changes, enumerate every artifact quoting it, issue bodies included); same mechanism as "One fact derived twice"

index, diff and changed files read from file
