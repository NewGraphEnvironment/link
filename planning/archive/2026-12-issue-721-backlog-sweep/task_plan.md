# Task: Backlog sweep 2026-12-30 (#721)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session reads the open issues and parks the report as its plan. The build then writes `planning/backlog.md`, files one umbrella issue and one research issue, and opens one pull request that closes this issue when it merges.

Sweep: 1 moves, 3 batches, 0 closures, 31/31 placed

## Decided at the gate

No plan gate ran in this session: drafted for the coordinator's plan gate, which passes a sweep plan whose `Sweep:` line counts 0 closures as it passes any clean plan. All of these are this session's mechanism calls (2026-12-30).

- The five small issues share one move (55): #720, #707, #715, #718 and #719. Each is too small for a pull request of its own, and none leaves the owner a question.
- None of the five joins an open move. Moves 53 and 54 are claimed with their plans written, so they take no new member. Move 17 is the province-wide runs, and move 25 waits on the review map.
- Move 55 waits on nothing, and nothing waits on it. Its one line in `R/lnk_log.R` has a time to merge, before move 17's pre-run gate or after its runs. Batches 25 and 75 both say so. If the gate has run, that line is held back and the rest goes ahead, so neither move holds up the other.
- Move 17's state is written `open`, with move 53 in `waits on`. It said "waiting on move 53", and the file keeps `waiting` for something outside it. The operator's word for the runs was given on 2026-12-30.
- #717 stays on the publish track, on its own branch. If its answer opens the flow limit in `default` too, it changes what move 17 builds, so batch 25 says to merge it first, and to get its answer before the gate if it is still open.

## The report

**Read:** 31 open issues (the frozen set, `findings.md`). Seven were placed nowhere: #720, #719, #718, #717, #715, #707, and #721, this pass's own. Only #717 and #721 have a comment, each its claim. The other 24 are placed: moves 15, 17, 25, 53 and 54 with their members, the singles (#203, #224, #270, #366) and the tracks line (#377, #410, #411, #418, #466, #487, #577).

**Proposed closures:** none. No open issue is done, superseded or disproved.

**The move:**

| move | batches | gate | model | why that model |
|---|---|---|---|---|
| 55: published files at their new address, two tests that depend on the machine, two lines of documentation | 75 (#720), 76 (#707, #715), 77 (#718, #719) | none | sonnet | small, well-specified changes with tests in place |

Move 55 is free to start as soon as this pass merges.

**Ranked top three:** move 53 (#712), since the province-wide runs wait on it alone; it needs the owner's answer on bull trout's gradient. Then move 17 (#502), the runs themselves. Then move 55, since #707's failure has come back since it was first seen in October, and a red test suite that means nothing slows every other move. #487, the stalled near-river walk, has also recurred; its next step is a plan captured from a stalling run, so it stays on the speed track.

**What the issues leave out:**

- #720 lists four places that hold the old address. There is a fifth, `data-raw/sync_bcfishpass_csvs_verify.py`, which checks what the weekly sync hands over. Its question about the logged address is answered: the package compares it nowhere, but two proof scripts do, so batch 75 adds a sentence to `RUNBOOK.md` (corrected in code-check round 1).
- #715 offers two ways. Only the stand-in is open today, because the fallback can go only once every database has fwapg's fix. The stand-in was tried and works.
- #719 asks for a line beside what `CLAUDE.md` says about `Remotes:`. Only dated sections and the shared conventions mention it, so the line goes under "Working Conventions".

**The waits:** move 15 on crate's table snapshot contract, still open (since 2026-11-22). Move 25 on the map that reads the review set, in another repository, still to come (since 2026-12-25). Neither names a count to run. #366 still waits on fwapg's decision about the default downstream walk. #203 is read again when link's fresh pin reaches v0.64.0; it is v0.62.0. #270 waits on the next Freshwater Atlas reload.

**Existing text the pass corrects:** move 17's row and batch 25's gate (the operator's word is given), batch 25's two new merge orders, and the publish track's line. #711 closed on 2026-12-30 and gets its closed line.

**Members a plan dropped:** none. Each open move's members match its umbrella's table.

**Claimed branches:** moves 53 and 54, and #717, hold plan files only. None of the five issues is named in the diff or plan of move 53 or 54.

**Lanes the pass makes:** three clashes, all move 55's: with move 25 on `tests/testthat/test-lnk_barriers_unify.R` and `RUNBOOK.md`, and with moves 53 and 54 on `RUNBOOK.md`. None is a dependency, so none is a wait.

**Documents several moves add to:** none. `RUNBOOK.md` is named by moves 25, 53, 54 and 55, each editing its own places in it.

**Open pull requests no move owns:** none is open.

**Orders outside the moves:** #717 before move 17's pre-run gate, if its answer opens the limit in `default`. Two track items also edit `RUNBOOK.md`, in other sections than move 55 (§6b and §6d): #418 (§8d), and #717 (§7, if its decision 1 is answered (b) or (c)). Either order works. (Corrected in code-check round 3.)

**Research check:** three files flagged. The 2026-05-11 parity record (sections) is a dated historical record, left as every pass has left it. `research/recompute_cost.md` (age) is #689, in move 54. `research/observation_breaks.md` (age) gets one issue, drafted in `findings.md`; the next pass places it.

**Umbrella:** its title and head are in `findings.md`; its batch sections are written from the file by script.

**Placed count:** 31 frozen; 24 placed before this pass, five batched here, #717 on its track, #721 the pass's own. None was left open in a ticked batch.

**Public repo:** the file, the umbrella body and the research issue's body will be scanned before writing.

## Phase 1: write the pass, file the umbrella, open the PR

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty. The record stays in `findings.md`, where the go reads it
- [x] `/backlog-sweep` step 5 with `SWEEP_ISSUE=721`: the re-read makes the draft with `planning/active/backlog_edits.py` over origin's file. Apply each line it prints, correct what has moved since, above all what moves 53 and 54 and #717 have done: in the `**Verified:**` block, in batch 25's new paragraphs, in the tracks line (#717 closed takes `closed by PR #M`) and in move 17's row, then the draft becomes `planning/backlog.md`. Run the coverage check
- [x] Step 6: draft the umbrella body (its head from `findings.md`, then the script's output for move 55) and the research issue's body; run the scan
- [x] Step 7: file both after a duplicate search, write the umbrella's number over #90001 in the file, and run the tick check, `lanes` and the model check. No closure is posted
- [x] Also in step 7: step 7's umbrella block with `MOVES="17 55"`. It stops once on move 17's `UMBRELLA-LOST` lines and prints a key; `findings.md` says what they are, so if they are those and no others, run it again with `READ="17:<key>"`. Then the hand edits `findings.md` lists. Run the umbrella block again after any later edit to `planning/backlog.md`
- [x] Step 8 on this branch, never the default branch
- [x] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge `origin/main` and run step 8's re-read with `MODE=round`, applying each new line before the round reads
- [ ] Step 8's re-read with `MODE=push` before each push
- [x] `/planning-archive`
- [ ] `/gh-pr-push`, after the push re-read over the archived `findings.md` (`FROZEN=`), the PR body carrying `Closes #721` outside any code span: it follows this archive's commit

## Validation

- [x] Tests pass (no code changes; the tick check and coverage check stand in)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Proof: the coverage check reads every frozen issue placed; the tick check ticks every open move on a copy; `lanes` prints only the three new clashes named above and no `UNKNOWN`; the scan reads clean. Coverage, ticks and lanes were run on the draft in this session and read so.
