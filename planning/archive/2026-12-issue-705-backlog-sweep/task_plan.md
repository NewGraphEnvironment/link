# Task: Backlog sweep 2026-12-29 (#705)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session reads the open issues and parks the report as its plan. The build then writes `planning/backlog.md`, files the two umbrella issues, and opens one pull request that closes this issue when it merges.

Sweep: 2 moves, 3 batches, 0 closures, 23/23 placed

## Decided at the gate

No plan gate ran in this session: drafted for the coordinator's plan gate, which passes a sweep plan whose `Sweep:` line counts 0 closures as it passes any clean plan. All of these are this session's mechanism calls (2026-12-29).

- #697 gets a move of its own (53), as grayling's and chinook's values did (move 33). It is the owner's yes or no on one number, and that question stays in move 53's own plan gate. This pass decides nothing about the value.
- Move 17 waits on move 53, as it waited on move 33. Its province-wide builds would otherwise be made at the old value and owed again. Move 17 is waiting on the operator's word anyway, so the wait holds nothing up today. Nothing but a merge ticks move 53, so batch 72 says what a no, or a wait for more reading, does to move 17's row. Whether the builds should wait through that reading is the owner's, asked in move 53's gate.
- #689 and #695 share a move (54): the second moves `CLAUDE.md`'s findings into `research/`, some of them into the file the first re-reads.
- Move 54 waits on nothing. It shares files with moves 17, 25 and 53, and a shared file is no wait: whichever merges second brings main in.
- Batch 25's text on the wet flow reload is corrected to the owner's decision of 2026-12-28 in #687's body: the old table is renamed aside and kept, not dropped.

## The report

**Read:** 23 open issues (the frozen set, `findings.md`). Three were placed nowhere: #697, #695 and #689, none with comments. #705 is this pass's own, named on the `**Verified:**` line. The other 19 are placed: moves 15, 17 and 25 with their umbrellas and members (#500, #491, #502, #490, #510, #687, #537, #678), the singles (#203, #224, #270, #366) and the tracks line (#377, #410, #411, #418, #466, #487, #577).

**Proposed closures:** none. No open issue is done, superseded or disproved.

**The moves:**

| move | batches | gate | model | why that model |
|---|---|---|---|---|
| 53: bull trout's rearing gradient in `default` from the literature | 72 (#697) | the owner's yes to 15 %, a no, or a wait for the knowledge repository's read of seven more sources, and whether move 17's builds wait too | opus | a measured build and a judgement of evidence that reads both ways |
| 54: `research/recompute_cost.md` re-read, and `CLAUDE.md` cut to its working rules | 73 (#689), 74 (#695) | none | opus | 118 sections, each checked against where its content is recorded before it goes |

Move 53 is free to start as soon as this pass merges, and so is move 54.

**Ranked top three:** move 53 (#697), since move 17's four owed builds and the knowledge repository's next retune both read its value; #418 on the speed track (a rehearsal before those builds); move 54, since every session loads `CLAUDE.md`. One issue records its failure again since it was filed: #487, the stalled near-river walk, on 2026-11-18, 2026-11-24 and 2026-12-07. By the recurrence rule it goes above all three. Its next step is a plan captured from a stalling run, so it stays on the speed track, and the builds of moves 53 and 17 are where one can be caught (corrected in review round 3).

**What #697 does, tried on a copy:** no output token moves, and both tuned bundles' files stay byte for byte as they are. Of six test files run, only `tests/testthat/test-lnk_config.R` fails: one test for the departures table, and four until the checksum in `config.yaml` is rewritten. The PARS vignette's own check fails too, so the move rebuilds its cached data and the README figure. Its evidence has merged in the knowledge repository since it was filed, and the batch cites that commit. link's own held-out test stops at 13.49 %, short of the 15 % asked for; the batch puts that beside the question. So does the published evidence against 15 % (review round 1).

**What #695 needs that it does not say:** 68 paragraphs and 8 list items of the text it cuts open with "Owed", and some of those steps are still open, so each has to land in an issue or a batch first.

**The waits:** move 15 on crate's table snapshot contract, still open (since 2026-11-22); move 17 on the operator's word (since 2026-11-22), and now on move 53; move 25 on the habitat review map (since 2026-12-25), whose data has all landed and whose map, in another repository, is still open. None is met, and none names a count to run. #366 still waits on fwapg's decision about the default downstream walk. #203 is read again when link's fresh pin reaches v0.64.0; it is v0.62.0.

**Existing text the pass corrects:** move 25's state cell and batch 34 (the habitat layer they call "to come" has landed); batch 25 (the flow reload, and the clause on #332, which has merged); the publish track's line; four closed track issues get their lines (#332, #690, #694, #700).

**Members a plan dropped:** none flagged (5 members of open moves read). **Claimed branches:** no open move is claimed.

**Lanes the pass makes:** four clashes. Three are batch 74's, which edits across `research/`: with moves 17, 25 and 53. The fourth is moves 25 and 53, on `RUNBOOK.md`. None is a dependency, so none is a wait.

**Documents several moves add to:** none. `RUNBOOK.md` is named by moves 25, 53 and 54, each editing its own places in it.

**Open pull requests no move owns:** none at the go. #702 (the weekly CSV sync's workflow), open and in conflict with main at the park, merged on 2026-12-29 (0.126.0), so the sentences about it left the draft.

**Research check:** two files flagged. The 2026-05-11 parity record (sections) is a dated historical record, left as every pass has left it. `research/recompute_cost.md` (age) is #689. No research issue is filed.

**Umbrellas:** titles and heads in `findings.md`; their batch sections are written from the file by script.

**Placed count:** 23 frozen; 19 placed before this pass, three placed here, #705 the pass's own. None was left open in a ticked batch.

**Public repo:** the file and the umbrella bodies will be scanned before writing.

## Phase 1: write the pass, file the umbrellas, open the PR

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [x] `/backlog-sweep` step 5 with `SWEEP_ISSUE=705`: the re-read makes the draft with `planning/active/backlog_edits.py` over origin's file. Apply each line it prints, correct any clause of the `**Verified:**` block that has moved (PR #702's state above all, there and in batch 74), then the draft becomes `planning/backlog.md`. Run the coverage check
- [x] Step 6: draft the two umbrella bodies (`UMBRELLAS=2`), each its head from `findings.md` and then the script's output for that move; run the scan
- [x] Step 7: file the two umbrellas after a duplicate search, write their numbers over #90001 and #90002 in the file, and run the tick check, `lanes` and the model check. No closure is posted
- [x] Also in step 7: the umbrella block with `MOVES="17 25 53 54"`; `findings.md` lists the `UMBRELLA-LOST` lines read at the plan, none of which has to be carried. Then the hand edits `findings.md` lists (the heads of #502 and #537, and one line each in #697, #695 and #689). Run the umbrella block again after any later edit to `planning/backlog.md`
- [x] Step 8 on this branch, never the default branch
- [x] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge `origin/main` and run step 8's re-read with `MODE=round`, applying each new line before the round reads
- [ ] Step 8's re-read with `MODE=push` before each push
- [x] `/planning-archive`
- [ ] `/gh-pr-push`, after the push re-read over the archived `findings.md` (`FROZEN=`), the PR body carrying `Closes #705` outside any code span: it follows this archive's commit

## Validation

- [x] Tests pass (no code changes; the tick check and coverage check stand in)
- [x] `/code-check` ended by enumeration: four rounds (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Proof: the coverage check reads every frozen issue placed; the tick check ticks every open move on a copy; `lanes` prints only the four clashes named above and no `UNKNOWN`; the scan reads clean. Coverage, ticks and lanes were run on the draft in this session and read so.
