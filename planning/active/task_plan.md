# Task: Backlog sweep 2026-12-28 (#688)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session reads the open issues and parks the report as its plan. The build then writes `planning/backlog.md` and opens one pull request that closes this issue when it merges.

Sweep: 0 moves, 0 batches, 0 closures, 21/21 placed

## Decided at the gate

No plan gate in this pane: drafted for the coordinator's plan gate, which passes a sweep plan whose `Sweep:` line counts 0 closures as it passes any clean plan. All of these are this session's mechanism calls (2026-12-27).

- #687 joins batch 25 of move 17, and makes no move of its own. It is a host step before a build that reads wet's flow, and move 17's `default_mad` run is the next one planned. That move is held by nobody, so it can take a fold.
- Move 17 stays waiting on the operator's word. Its plan will also ask whether the province-wide `default_minimal_mad` run rides the same runs: it has been owed since #601, and no open issue named it. This pass decides nothing about it.
- One research issue is filed, for `research/recompute_cost.md`. This pass does not place it; the next one does.
- No other row, wait, model or Touches line changes.

## The report

**Read:** 21 open issues (the frozen set, `findings.md`). One was placed nowhere: #687 (no comments). #688 is this pass's own, named on the `**Verified:**` line. The other 19 are placed: moves 15, 17 and 25 with their umbrellas and members (#500, #491, #502, #490, #510, #537, #678), the singles (#203, #224, #270, #366) and the tracks line (#332, #377, #410, #411, #418, #466, #487, #577).

**Proposed closures:** none. No open issue is done, superseded or disproved.

**The fold:** #687 into batch 25 (move 17). Five things the issue does not say, each checked (`findings.md`, "The checks") and written into the batch:

- A database can hold wet's full table (every month and source) rather than the annual pick. link's own load script restores the pick alone, so a drop followed by that script would remove rows other work reads.
- The script does not reload unasked, and with `--force` it stops on the old table until that is dropped by hand.
- The old flow has to be copied before the drop, since wet replaces its published parts in place and the bucket keeps the earlier ones for 30 days only; without the copy or those, the count the issue asks for cannot be made.
- After the reload, an export of a build that read the old load would put new flow beside old habitat flags.
- The December builds read a load from 2026-10-24, before wet's blended water balance as well. Comparing old with new mixes two changes unless the count separates them.

**Ranked top three:** #332 on the publish track (already claimed; the review map, and so move 25, waits on it); #418 on the speed track (a rehearsal before move 17's province-wide runs); move 17 itself, on the operator's word, since four owed builds and now the reload wait on it. No issue records a failure seen again since it was filed.

**No move is free to start.** All three open moves wait on something outside the file, before and after this pass.

**The waits:** move 15 on crate's table snapshot contract, still open (waiting since 2026-11-22); move 17 on the operator's word (since 2026-11-22), every move it waits on ticked; move 25 on the habitat review map (since 2026-12-25), whose habitat layer is #332. None is met and none names a count to run. #366 still waits on fwapg's decision about the default downstream walk. #203 is read again when link's fresh pin reaches v0.64.0; it is v0.62.0.

**Members a plan dropped:** none flagged (4 members of open moves read).

**Claimed branches:** no open move is claimed. #332 is, on the publish track, with its plan on its branch and no code yet. It plans rows in `data-raw/pretest_inputs.csv`, which voids a pre-run gate record, so batch 25 now says it merges before that gate or after the runs.

**Lanes the pass makes:** none. 17 with 25 is free: they share only `CLAUDE.md`, an index file.

**Open pull requests no move owns:** none is open.

**Research check:** two files flagged. The 2026-05-11 parity record (sections) is a dated historical record, left as every pass has left it. `research/recompute_cost.md` (age) gets an issue; title and body in `findings.md`.

**For the owner to know, asking nothing:** two other repositories have the same reload of wet's table open, and it is one table per database, so whichever session does it first does it for all, and should copy the old annual pick first. The reload can be done alone at any time, without waiting for move 17.

**Placed count:** 21 frozen; 19 placed before this pass, #687 placed here, #688 the pass's own. None was left open in a ticked batch.

**Public repo:** the file and each body written will be scanned before writing.

## Phase 1: write the pass, file the research issue, open the PR

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [x] `/backlog-sweep` step 5 with `SWEEP_ISSUE=688`: the re-read makes the draft with `planning/active/backlog_edits.py` over origin's file. Apply each line it prints, correct any clause of the `**Verified:**` block that has moved (#332's state above all), then the draft becomes `planning/backlog.md`. Run the coverage check
- [x] Step 6: no umbrella is filed, so `UMBRELLAS=0`; the scan reads the file
- [x] Step 7: no umbrella and no closure. File the research issue from `findings.md`, after a duplicate search. Run the tick check, `lanes` and the model check
- [x] Also in step 7: the umbrella block with `MOVES="17"` rewrites #502's batch section from the file. `findings.md` lists the `UMBRELLA-LOST` lines read at the plan, none of which has to be carried. Then the two hand edits there, #502's head and #687's body, by the rule `findings.md` gives, and the comment on #332. Run the umbrella block again after any later edit to `planning/backlog.md`
- [x] Step 8 on this branch, never the default branch
- [ ] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge `origin/main` and run step 8's re-read with `MODE=round`, applying each new line before the round reads
- [ ] Step 8's re-read with `MODE=push` before each push
- [ ] `/planning-archive`, then `/gh-pr-push`, with the push re-read between them over the archived `findings.md` (`FROZEN=`); the PR body carrying `Closes #688` outside any code span

## Validation

- [ ] Tests pass (no code changes; the tick check and coverage check stand in)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Proof: the coverage check reads every frozen issue placed; the tick check ticks every open move on a copy; `lanes` prints no `CLASH` and no `UNKNOWN`; the scan reads clean. Coverage, ticks and lanes were run on the draft in this session and read so.
