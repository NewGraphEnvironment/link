# Code-check round 4: backlog sweep 2026-12-01 (#549), terminal enumeration

## Checklist read

- code-check.md: the 14 H3s under `## Mechanisms`, read in earlier rounds; this round reads none further (an enumeration round).
- code-check-shell.md, code-check-r.md, code-check-spatial.md: none read (no code in the diff).
- Diff read from file (`git diff origin/main...HEAD`, `planning/backlog.md` and `planning/active/`), at ed532751.

Checks run: `backlog_moves.sh lanes`, `free` (#550, #551), `next` (#550); bodies, state and labels of #535, #550 to #553, and #480, #500, #502 (the umbrellas of moves 12, 15, 17, whose waits this pass changed); state and labels of #335, #332, #490, #540, #548, #545, #546, #542, #516; the open lists of `track:publish`, `track:wedzin-webmap`, `in-flight`; PR #547; knowledge#304, #139, #301, crate#66; `git ls-remote origin` for the 335, 535 and 549 branches and the 335 branch's log; Touches lines compared byte for byte (trailing period stripped) between the backlog and each umbrella; added backlog lines and the five bodies grepped for host, tunnel, port, env-file, login and private-repo names.

## Findings

- **[severity: fragile]** planning/backlog.md, batch 36 ("Moves 12, 17 and 28 wait on it") and #551's body ("Moves 12, 17 and 28 wait on this move"): both omit move 29, which waits on 27 in the Moves table (row 29: `12, 23, 26, 27, 28`; round 3 added the wait through `RUNBOOK.md`, `lanes` prints `CLASH 27 29`). Round 3's fix added the wait to row 29, batch 38 and #553 but not to the waiter lists of the move it waits on, the shape round 3 found in #552. Batch 37 and #552 list every waiter, so a reader takes batch 36's list as complete.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** planning/backlog.md, batch 35: "move 23 waits on it" names one of move 26's four waiters, while #550's body, the other copy of the same batch, says "Moves 17, 23, 28 and 29 wait on this move" (which matches the Moves table). The two copies of move 26's waiters disagree.
  - **Rule:** code-check.md "One fact derived twice"

- **[severity: fragile]** issue bodies #500 (move 15), #502 (move 17) and #535 (move 23), not updated for waits this pass changed: #500 says it waits on crate#66 "and after move 14", with no move 28 (row 15: `14, 28`); #502 lists its waits ("moves 13, 14 and 16 ... also waits on moves 19, 21, 22 and 23 ... and 24", a list the 2026-11-29 pass kept current by editing the body), with no 26 or 27 (row 17 now ends `24, 26, 27`); #535's header, edited by this pass, says "It lands before move 17" while moves 12, 28 and 29 also wait on 23 (12's omission predates this pass; 28 and 29 are new). Each body is the copy its build session reads first.
  - **Rule:** code-check.md "Written data outlives the fix"

## Enumeration

### 1. Every CLASH from `lanes`, against `waits on`

| pair | file(s) | ordered by | verdict |
|---|---|---|---|
| 12 23 | vocabulary.csv | 12 waits 23 | ordered |
| 12 27 | habitat_variants_build.R | 12 waits 27 | ordered |
| 12 28 | vocabulary.csv | 12 waits 28 | ordered |
| 12 29 | vocabulary.csv | 29 waits 12 | ordered |
| 15 28 | snapshot_bcfp.sh | 15 waits 28 | ordered |
| 17 26 | CLAUDE.md | 17 waits 26 | ordered |
| 17 27 | research/study_area_run.md | 17 waits 27 | ordered |
| 23 26 | test-lnk_vocabulary.R | 23 waits 26 | ordered |
| 23 28 | vocabulary.csv, test | 28 waits 23 | ordered |
| 23 29 | vocabulary.csv, test | 29 waits 23 | ordered |
| 26 28 | test | 28 waits 26 | ordered |
| 26 29 | test | 29 waits 26 | ordered |
| 27 28 | RUNBOOK.md | 28 waits 27 | ordered |
| 27 29 | RUNBOOK.md | 29 waits 27 | ordered |
| 28 29 | six files | 29 waits 28 | ordered |

Cycle: none. Graph among the open moves: 26, 27, 25 wait on no open move; 23 → 26; 28 → 23, 26, 27; 12 → 23, 27, 28; 15 → 28; 17 → 23, 26, 27; 29 → 12, 23, 26, 27, 28. Nothing waits on 17, 25 or 29; 29 is not in 12's chain. `free` offers #550 and #551 only (23 held by 26), as task_plan.md says.

### 2. Waiters and waits per the Moves table, against each copy

| move | waiters (table) | waits (table) | copy | verdict |
|---|---|---|---|---|
| 26 | 17, 23, 28, 29 | — | #550 "Moves 17, 23, 28 and 29" | agrees |
| 26 | | | batch 35 "move 23 waits on it" | **finding 2** |
| 26 | | | #535 header "waits on ... move 26" | agrees |
| 27 | 12, 17, 28, 29 | — | batch 36, #551 "12, 17 and 28" | **finding 1** (29 missing) |
| 28 | 12, 15, 29 | 23, 26, 27 | batch 37, #552 | agree both ways |
| 29 | — | 12, 23, 26, 27, 28, knowledge#304 | batch 38, #553 | agree |
| 12 | 29 | …, 23, 27, 28 | batches 36, 37, 38; #553 | agree; #480 body lists no move waits (only knowledge#139): nothing to disagree |
| 15 | — | 14, 28 | batch 37, #552 name 15 as waiter | agree; #500 body lacks 28: **finding 3** |
| 17 | — | …, 23, 26, 27 | #550, #551 name 17 | agree; batch 35 omits it (finding 2); #502 lacks 26, 27: **finding 3** |
| 23 | 12, 17, 28, 29 | 22, 24, 26 | #535 header waits 22, 24, 26 | agrees; its "lands before move 17" lacks 12, 28, 29: **finding 3** |
| 23 | | | batch 37, #552 "Waits on move 23"; batch 38, #553 | agree |

### 3. Touches, backlog against umbrella

| batch | umbrella | verdict |
|---|---|---|
| 32 | #535 | identical (body adds a closing period) |
| 35 | #550 | identical |
| 36 | #551 | identical |
| 37 | #552 | identical |
| 38 | #553 | identical |

### 4. State words against GitHub now

| statement | GitHub | verdict |
|---|---|---|
| Move 23 `open`; "its build was under way" (batch 35, #550, #535) | #535 open, `in-flight`; origin `535-backlog-move-23-...` at 397e876c, no PR | holds |
| Move 26 `open: start here` | `next` = #550 | holds |
| Move 27 `open`, move 28 `open` | #551, #552 open, no label | holds |
| Move 29 **waiting** on knowledge#304; #553 title "(waiting)" | knowledge#304 open | holds |
| Move 12 waiting on knowledge#139 | open | holds |
| Move 15 waiting on crate#66 | open | holds |
| #540's wait on move 19 met (PR #547) | PR #547 merged | holds |
| #335 single: claimed on its own branch, plan parked at the plan gate | #335 open, `in-flight`; origin branch holds only `23699350 Initialize PWF baseline for #335 (parked)` | holds |
| Tracks: publish umbrella #540 in the knowledge repository (knowledge#301) | knowledge#301 open; #540 open, `track:publish` | holds |
| Tracks: #548 waits on the owner's word after the alerts | #548 open | holds |
| Tracks: #548, #335, #490 and move 12 carry `track:wedzin-webmap` | open list 548, 490, 480, 335 | holds |
| Tracks: publish's other members #332, #335, #480, #490 | open list 548, 540, 490, 480, 335, 332 | holds |
| `**Verified:**` line: six unplaced issues | #545, #546, #542, #516, #540, #548 all open | holds |
| task_plan.md: "Until move 26 merges, `free` no longer offers move 23" | `free` prints #550, #551 | holds |

### 5. Private references

Added backlog lines and the five bodies grepped for host names, tunnel, port, env file, login names, cloud-host names, ssh and private repository names: no host, tunnel, port, env file, personal name or private repository named. The tracks line says the `track:wedzin-webmap` umbrella "is in a private repository" without naming it; the label name itself is already on public issues (#335, #480, #490, #548). The "cloud host ... run 20261103" phrase on the same line predates this pass. "The owner" and "the Duncan cutthroat sighting" (a watershed group) name no person. No finding.
