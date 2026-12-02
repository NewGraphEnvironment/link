## Checklist read

- code-check-python.md: in full.
- code-check-r.md: 0 of 136 headings read (the diff holds no R; every index line names an R function, package or file shape the diff does not use).
- code-check-shell.md: 0 of 76 headings read (the diff is Markdown; no index line names a tool, shape or pattern it uses).
- code-check-spatial.md: 0 of 100 headings read (no spatial code).
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (opening paragraphs, rule and remedy); the 25 other H3s not read beyond their index lines.

Index read from file; diff read with git (`git diff f0b02ad7...HEAD`).

## Findings

- **[severity: bug]** GitHub #554 body (its third paragraph, last sentence) — The body still says "Moves 17 (#502) and 27 (#551) edit this file: consolidate before them or inside one of them, never beside move 27's build." This pass placed #554 in move 30, which waits on move 27 (`planning/backlog.md:97`, Moves row `| - [ ] 30 | #565 | ... | 27 |`) and runs after move 27 merges: neither before both moves nor inside one. Batch 39's prose (`planning/backlog.md:680-684`) and #565's "Why here" explain the departure, but #554's own body was not edited this pass (its last edit is 2026-12-01T16:27Z), so a reader of the member issue is told to do what its placement rules out, and has no line naming its move (unlike #557, which round 3 gave "Placed in move 28 (#552), batch 40"). A session picking up #554 alone would consolidate before move 27 merges, beside move 27's open PR #562, which edits the same file. Fix: replace that sentence with the placement ("Placed in move 30 (#565), batch 39, by the 2026-12-02 backlog pass (#561): after move 27 merges, before move 17's rewrite"). #555's body says nothing that contradicts its placement; giving it the same placement line is optional.
  - **Rule:** none (the review's own "one fact recorded in several places, updated in only some"; closest checklist text is code-check.md "A fix lands in one of two callers that share a harness")

- **[severity: bug]** GitHub #552 body (its opening "**If we do it:** / **If we never do:**" paragraph) — This pass retitled #552 to "A link-owned table of fish observations, and a barrier rule that reads our own field assessments" and added batch 40 (#557), and the backlog Moves row names both (`planning/backlog.md:98`). The opening paragraph, which states what the move delivers and what is lost without it, still describes only batch 37 (fish records counting like bcfishobs records). #565's opening covers both its members; #552's states the move's outcome the old way. Fix: add a clause for batch 40 to both halves (a crossing our crews assessed can be ruled on that assessment / such a crossing is ruled on its modelled type until the province publishes it), from #557's own opening.
  - **Rule:** none

### Places each changed fact is recorded

| fact | place | verdict |
|---|---|---|
| move 30 exists, umbrella #565, batch 39 | Moves table row (`backlog.md:97`) | ok |
| | Order table row 39 (`backlog.md:155`) | ok |
| | batch 39 section checkbox "Carried by move 30, #565" (`backlog.md:673`) | ok |
| | Verified line (`backlog.md:50`) | ok |
| | #565 title, label `umbrella`, body | ok |
| | `backlog_moves.sh list` / `tick` shape | ok (list parses; 7 cells) |
| move 30 waits on 27 | Moves row waits-on `27` | ok |
| | batch 39 prose ("after move 27 merges") | ok |
| | Order row 39 "why here" | ok |
| | #565 body ("Waits on move 27") | ok |
| | batch 36 prose ("Moves 12, 17, 28, 29 and 30 wait on it", `backlog.md:642`) | ok (round 1 fix) |
| | #551 body (batch 36 "Decided at the gate" line) | ok |
| | `lanes`: CLASH 27 30 on `research/study_area_run.md` | ok |
| | #554 body ("consolidate before them or inside one of them") | **stale** (finding 1) |
| 17 waits on 30 | Moves row 17 waits-on list ends `30` | ok |
| | batch 39 prose ("before move 17") | ok |
| | Order row 39 | ok |
| | #565 body ("move 17 waits on this move") | ok |
| | #502 body (batch 25 paragraph, 2026-12-02 sentence) | ok |
| | batch 25 section in `backlog.md` | ok (states no waits list) |
| | `lanes`: CLASH 17 30 | ok |
| batch 40 / #557 in move 28 | Moves row 28 batches cell "37, 40 ... (2 issues)" | ok |
| | Order row 40 (`backlog.md:156`) | ok |
| | batch 40 section, "Carried by move 28, #552" | ok |
| | #552 title and batch 40 section | ok |
| | #552 opening "If we do it / never do" | **stale** (finding 2) |
| | #557 body placement line | ok (round 3 fix) |
| | batch 37 waits/waited-on (moves 12, 15, 29 wait on 28) | ok, unchanged by batch 40 (`lanes` diff against `f0b02ad7` adds no pair with 28) |
| | `unplaced` (stdin: all 52 open issues) | ok: prints #561 (own issue) and #564 (accepted) only |
| #335 closed | removed from Singles; added to Closed and transferred (`backlog.md:723`) | ok; GitHub: CLOSED 2026-12-01T23:01:41Z, closed by PR #559 (merged, in tag v0.101.0) |
| | tracks line no longer names #335 | ok |
| | Verified line ("#335 closed by PR #559") | ok |
| | `CLAUDE.md` / `RUNBOOK.md` mentions of #335 | ok (describe the shipped feature, not an open issue) |
| #566 on publish and wedzin-webmap tracks | tracks line ("#566 ... #548, #566, #490 and move 12 also carry `track:wedzin-webmap`") | ok; GitHub labels `track:publish`, `track:wedzin-webmap` |
| | Closed-and-transferred #335 line ("as #566 on the publish track") | ok (true, not exhaustive) |
| | Verified line ("on the publish track") | ok (true, not exhaustive) |
| | #566 body claims (`lnk_tiles_build()`, `--tiles` in `habitat_publish.R`, RUNBOOK §6d "The tiles") | ok against `origin/main` |
| #554, #555 in move 30 | Moves row "(2 issues)", Order row 39 members, batch 39 prose, #565 member table | ok |
| | #555 body | ok (no contradiction) |
| | #554 body | **stale** (finding 1) |
| other track members | `track:publish` open issues #332, #480, #490, #540, #548, #566; `track:wedzin-webmap` #480, #490, #548, #566 | ok, all named on the tracks line |
| private information | added lines in the diff; bodies of #565, #566, #557, #552, #502, #551 | none found (host names, paths, tunnels, logins) |
