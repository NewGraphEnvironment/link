# Task: Backlog sweep 2026-12-26 (#682)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session reads the open issues and parks the report as its plan. The build then writes `planning/backlog.md`, files the umbrella issue, and opens one pull request that closes this issue when it merges.

Sweep: 1 moves, 3 batches, 0 closures, 23/23 placed

## Decided at the gate

- No plan gate in this pane: drafted for the coordinator's plan gate, which passes a sweep plan whose `Sweep:` line counts 0 closures as it passes any clean plan.
- #676, #677 and #681 make one move, 52. No open move touches their code. #676 and #677 are each too small for a move, and the three share one run of the live suite. A run meant to be offline still reaching a database, which #676 also reports, is left as it is: with names made per run it can no longer break another run.
- #681 is built first: its proof reads `fresh_default_tuned`, which is due to be dropped once the review map's grades are done.
- Move 17 gains no wait. Move 52 merges before that move's pre-run gate or after its runs, if it edits `R/lnk_discharge.R`.
- Move 25 stays waiting. Its target-group build has landed, but the owner's condition is the review map, which is not out.
- Batch 34 is rewritten for #678, which replaced #201 and #83 after the last pass. Its Touches line named one file; #678's phases reach about twenty-five.
- #332 moves from the singles to the publish track's line, where the knowledge repository already lists it, waiting on the review map's grades.
- Model: `opus` for move 52 (an export change that must be proved identical, and a helper used across seventeen test files).

## The report

**Read:** 23 open issues (the frozen set, `findings.md`). Three were placed nowhere: #676, #677 and #681. #678 was filed after the last pass and is in batch 34, written in by hand. All four were read in full (no comments). #682 is this pass's own issue, named on the `**Verified:**` line. The other 18 are placed: moves 15, 17 and 25 with their umbrellas and members (#500, #491, #502, #490, #510, #537), the singles (#203, #224, #270, #366) and the tracks line (#332, #377, #410, #411, #418, #466, #487, #577).

**Proposed closures:** none. No open issue is done, superseded or disproved.

**Premises against `origin/main` (97c007d5, link 0.117.0):** #676, #677 and #681 all hold (`findings.md`, "The checks on the issues' claims"). #676's table of fixed names is short by six files, and one more writes fixed tables into `working`.

**The move and its batches:**

| move | batches | state | lane | waits on | model |
|---|---|---|---|---|---|
| 52 | 69: the export reads filled discharge once per group (#681); 70: live tests name their schemas per run (#676); 71: `state_clean.sh` reads a remote drop from what it prints (#677) | open | C | — | opus |

No batch has a gate; headless `likely` for all three. Touches, done-when and why here are in `planning/active/backlog.patch`.

**Ranked top three:** move 52 (the only free move, and its first batch reads a build due to be dropped); #418 on the speed track (a rehearsal before the province-wide runs of move 17); #577 on the publish track (the export it waited on is published; a lifecycle exclusion for its tiles and the owner's word are left). No issue records a failure seen again since it was filed.

**The waits:** move 15 on crate's table snapshot contract, still open (waiting since 2026-11-22); move 17 on the operator's word (since 2026-11-22), every move it waits on now ticked; move 25 on the review map (since 2026-12-25). None is met and none names a count to run. #366 still waits on fwapg's decision about the default downstream walk.

**Members a plan dropped:** #201 and #83 were flagged in batch 34, since the umbrella no longer lists them. Both closed on 2026-12-25 as replaced by #678, so they leave the batch and go under `## Closed and transferred`.

**Claimed branches:** no open move is claimed.

**Lanes the pass makes:** three pairs, none a wait. 17 with 52, on `CLAUDE.md`. 17 with 25, on `CLAUDE.md`, and 25 with 52, on `CLAUDE.md`, `RUNBOOK.md` and two test files; both come from batch 34's fuller Touches line. No older line is narrowed.

**Open pull requests no move owns:** none is open.

**Research check:** one file flagged, the 2026-05-11 parity record (sections), a dated historical record left as every pass since move 24 has left it. No research issue is filed.

**For the owner to know, asking nothing:** `fresh_default_tuned` is on the list to drop once the review map's grades are done, and #681's proof reads it, so hold that drop until batch 69 is built. fresh is at v0.66.0 and link pins v0.62.0. No open issue asks for that pin; if it is wanted in the province-wide builds, it goes in before move 17's runs.

**Placed count:** 23 frozen; 19 placed before this pass (#678 among them), #676, #677 and #681 batched here, #682 the pass's own. None was left open in a ticked batch.

**Public repo:** the file and the umbrella body will be scanned before writing.

**The umbrella, as it will be filed,** title and body: `findings.md`, "The umbrella, as it will be filed".

## Phase 1: write the pass, file the umbrella, open the PR

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [ ] `/backlog-sweep` step 5: merge `origin/main` first, then re-list against the frozen set, and correct any clause of the `**Verified:**` block that has moved. Then apply `planning/active/backlog.patch` with `git apply --3way`, and run the coverage check with `SWEEP_ISSUE=682`
- [ ] Step 6: draft the umbrella body from `findings.md` to `$GD/umbrella_52.md`, `UMBRELLAS=1`, and the scan
- [ ] Step 7: file the umbrella, write its number in place of `#990` in all seven lines (`grep -c '#990' planning/backlog.md` then prints 0), then the tick check, `lanes` and the model check; no closures to comment
- [ ] Also in step 7, edit the bodies of #502, #537, #577 and #332 as `findings.md` gives them, each old string checked to occur once in the live body first
- [ ] Step 8 on this branch, never the default branch
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #682` outside any code span

## Validation

- [ ] Tests pass (no code changes; the tick check and coverage check stand in)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Proof: step 5's coverage check reads every frozen issue placed; step 7's tick check ticks every open move on a copy; `lanes` prints the three pairs above and no `UNKNOWN`; step 6's scan reads clean. Coverage, ticks and lanes were run on the draft in this session with a stand-in umbrella number, and read so.
