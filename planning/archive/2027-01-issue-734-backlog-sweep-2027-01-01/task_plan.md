# Task: Backlog sweep 2027-01-01 (#734)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session reads the open issues and parks the report as its plan. The build then writes `planning/backlog.md`, files one umbrella issue and one issue split from #725, and opens one pull request that closes this issue when it merges.

Sweep: 1 moves, 3 batches, 0 closures, 24/24 placed

## Decided at the gate

No plan gate ran in this session: drafted for the coordinator's plan gate, which passes a sweep plan whose `Sweep:` line counts 0 closures as it passes any clean plan. All of these are this session's mechanism calls (2027-01-01).

- The four unplaced issues share one move (56): #731 and #732, #723, and #725. Each is too small for a pull request of its own, and they share one full run of the test suite.
- None joins an open move. Move 17 is being built on its own branch, and moves 15 and 25 wait on work in other repositories.
- Move 56 waits on no move. Move 17's runs start from its own branch, which takes nothing from `main` until the last run's checks pass. One order holds: once #731 merges, the place the token is kept can change, and that change waits until move 17's last cloud run has launched.
- The scoring script's default floor becomes `expected`, the floor of record since #302. Both readings are written either way.
- #725 is split. Its first two boxes wait for a book, so they would hold the issue open after the other six are done. They become one issue, a single.
- `research/known_suspected_km.md` gets no issue of its own. #723 already names two sentences of it, so #723's body is widened to the whole file.
- One live join that #203's audit finds on `id_segment` alone is mended in batch 80, while #203 itself stays a single.

## The report

**Read:** 24 open issues (the frozen set, `findings.md`). Five were placed nowhere: #723, #725, #731, #732, and #734, this pass's own. The four have no comments. The other 19 are placed: moves 15, 17 and 25 with their members, the singles (#203, #224, #270, #366) and the tracks line (#377, #410, #411, #418, #466, #487, #577).

**Proposed closures:** none. No open issue is done, superseded or disproved.

**The move:**

| move | batches | gate | model | why that model |
|---|---|---|---|---|
| 56: the driver's token check and a busy-machine test, two research files, six small steps | 78 (#731, #732), 79 (#723), 80 (#725) | batch 80: whether the habitat export carries the records behind each lifted barrier | opus | several files with real choices: how the stub tests wait, where the overlay is refused, what the export holds |

The gate is asked when move 56 is planned, not by this pass. Batch 80 holds its two answers.

**Ranked top three:** move 17 (#502), already being built, since most of what is owed waits on its runs. Then move 56, free to start as soon as this pass merges; its full test run goes on another machine, or between move 17's runs. Then #487 on the speed track: the stalled near-river walk came back six times in the builds of #730, and its next step is a plan captured from a stalling run.

**What the issues leave out:**

- #725 names three files that the model reads by path, so an overlay on them would be ignored. There is a fourth, the mapping-code rules.
- #725's release hook has its other half already: the merge procedure runs one where a repository declares it.
- #732 does not say which lines failed. Three things in the file rest on the clock, and batch 78 names them.
- #731 speaks of one form of OpenTofu's variable files. Batch 78 says what the check does where it meets another.

**The waits:** move 15 on crate's table snapshot contract, still open (since 2026-11-22). Move 25 on the map that reads the review set, in another repository, still to come (since 2026-12-29). Neither names a count to run. #366 still waits on fwapg's decision about the default downstream walk. #270 waits on the next Freshwater Atlas reload.

**A single whose condition is met:** #203 was to be read again once link's fresh pin reached v0.64.0. It is v0.68.1 since 2026-12-31. What is left is link's own choice, and it would owe a new province-wide build of every schema, so it stays a single, to read again before the provincial builds that follow move 17's.

**Existing text the pass corrects:** the publish track's line (#717 is closed), #203's line, and two closed lines (#717, #730). Batch 25's section still speaks of #717 as open. Move 17 is claimed and its umbrella already says otherwise, so the section is left to it.

**Members a plan dropped:** none. Each open move's members match its umbrella's table.

**Claimed branches:** move 17's holds its plan files and its run records. It names none of the four issues.

**Lanes the pass makes:** one clash, move 56 with move 25, on `RUNBOOK.md`, `tests/testthat/test-lnk_downstream.R` and `tests/testthat/test-lnk_export_groups.R`. Neither needs the other's work, so it is no wait. The two test files change only if batch 80's gate is answered yes.

**Documents several moves add to:** none. Moves 25 and 56 both name `RUNBOOK.md`, each editing its own places in it.

**Open pull requests no move owns:** none is open.

**Orders outside the moves:** #418, on the speed track, edits the driver and `RUNBOOK.md` §8d, as batches 78 and 80 do. Nobody has started it, and either order works.

**Research check:** three files flagged. The 2026-05-11 parity record (sections) is a dated historical record, left as every pass has left it. `research/observation_breaks.md` and `research/known_suspected_km.md` (age) are batch 79.

**Umbrella:** its title and head are in `findings.md`; its batch sections are written from the file by script.

**Placed count:** 24 frozen; 19 placed before this pass, four batched here, #734 the pass's own. None was left open in a ticked batch.

**Public repo:** the file, the umbrella body, the split issue's body and the edited bodies will be scanned before writing.

## Phase 1: write the pass, file the issues, open the PR

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty. The record stays in `findings.md`, where the go reads it
- [x] `/backlog-sweep` step 5 with `SWEEP_ISSUE=734`: the re-read makes the draft with `planning/active/backlog_edits.py` over origin's file. Apply each line it prints, and correct what has moved since, above all what move 17 has done: in the `**Verified:**` block and in batch 78's two paragraphs on move 17. Then the draft becomes `planning/backlog.md`. Run the coverage check
- [x] Step 6: draft the umbrella body (its head from `findings.md`, then the script's output for move 56) and the split issue's body; run the scan
- [x] Step 7: after a duplicate search, file the split issue first and write its number over #90002, then file the umbrella and write its number over #90001. Run the tick check, `lanes` and the model check. No closure is posted
- [x] The hand edits `findings.md` lists: the bodies of #723, #725, #203 and #731, and one line in the infrastructure repository. Then step 7's umbrella block with `MOVES="56"`, and again after any later edit to `planning/backlog.md`; its member tables read #723's and #725's new titles
- [x] Step 8 on this branch, never the default branch
- [x] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge `origin/main` and run step 8's re-read with `MODE=round`, applying each new line before the round reads
- [ ] Step 8's re-read with `MODE=push` before each push
- [x] `/planning-archive`
- [ ] `/gh-pr-push`, after the push re-read over the archived `findings.md` (`FROZEN=`), the PR body carrying `Closes #734` outside any code span

## Validation

- [x] Tests pass (no code changes; the tick check and coverage check stand in)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Proof: the coverage check reads every frozen issue placed; the tick check ticks every open move on a copy; `lanes` prints only the one new clash named above and no `UNKNOWN`; the scan reads clean. Coverage, ticks and lanes were run on the draft in this session and read so.
