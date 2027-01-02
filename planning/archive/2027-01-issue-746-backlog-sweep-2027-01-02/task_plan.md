# Task: Backlog sweep 2027-01-02 (#746)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work. Its plan session reads the open issues and parks the report as its plan. The build then writes `planning/backlog.md`, files two umbrella issues and one research issue, and opens one pull request that closes this issue when it merges.

Sweep: 2 moves, 3 batches, 0 closures, 26/26 placed

## Decided at the gate

No plan gate ran in this session: drafted for the coordinator's plan gate. The Plan review raised blockers, since folded in, so the plan goes to the owner, whose yes is the go. All of these are this session's mechanism calls (2027-01-02).

- #744, #741 and #740 share one move (57), in that order. #741 asks to be taken with the pin, #740 would stop 19 groups before it, and both void the pre-run gate's record, so the gate runs once.
- #743 is a move of its own (58). It edits the driver and the cloud prep, which move 57 leaves alone.
- Both wait on move 17. Its remaining runs are to stay on one fresh, and its branch takes `main` again for #745; #743's copy has to be timed on the database those runs keep busy, and #745 changes the same driver files.
- #745 is a single. Another session has claimed it and parked its plan, and its own pull request closes it.
- Nothing joins an open move. Move 17 is being built, and moves 15 and 25 wait on work in other repositories.
- New `cut` tokens go with the pin, by the rule `RUNBOOK.md` already states. #744 does not mention it.
- #744's last box, the rebuild, becomes an issue of its own, filed by move 57's build. How much is built again, and when, stays the owner's: that issue asks.
- The proof for #743 builds one group new in scratch schemas, so it overwrites no stored build, needs no old copy of the source data, and does not depend on move 57.

## The report

**Read:** 26 open issues (the frozen set, `findings.md`). Six were placed nowhere: #740, #741, #743, #744, #745, and #746, this pass's own. The other 20 are placed: moves 15, 17 and 25 with their members, the singles (#203, #224, #270, #366, #735) and the tracks line (#377, #410, #411, #418, #466, #487, #577).

**Proposed closures:** none. No open issue is done, superseded or disproved.

**The moves:**

| move | batches | waits on | gate | model | why that model |
|---|---|---|---|---|---|
| 57: fresh 0.69.0 and a check on the reduced barriers | 81 (#744, #741), 82 (#740) | 17 | none | opus | several files with real choices: which tokens follow, which groups prove it, how the check asks its question |
| 58: cloud machines in a province-wide build under a parent bundle | 83 (#743) | 17 | whether one cloud machine is rented, about 6 dollars for a day | opus | a change across the driver, the cloud prep and the copy between machines |

The gate is asked when move 58 is planned, not by this pass. Batch 83 holds its two answers.

**No move is free until move 17 merges.** Move 15 and move 25 wait on other repositories, and the two new ones wait on move 17. What can go on meanwhile is #745, already planned.

**Ranked top three:** #745, since move 17's later runs wait for it and the stall it answers came back on 2027-01-01 (LNTH) and 2027-01-02 (STUL). Then move 17 (#502), already being built. Then move 57, so that the next province-wide rebuild starts from the fixed fresh and stops by itself if a barrier is lost again.

**What the issues leave out:**

- #744 does not say that the pin needs new output tokens. With them, a group built again under a parent bundle is refused until both its networks are built at the new tokens, in any group. Builds already stored stand, and the rebuild #744 owes stays the 19 groups.
- #743 lists the minimal network's `streams` among what a cloud machine needs. The code reads that network's log rows alone, so about 9 GB less has to travel.
- #743 does not say that the driver refuses cloud machines unless the source data is loaded again, which is what a parent build cannot take. Batch 83 makes that the hard part.
- Most rows of the dictionary #741 corrects, its two among them, point at lines of code, fresh's and link's own, that no longer hold what they cite.

**The waits:** move 15 on crate's table snapshot contract, still open (since 2026-11-22). Move 25 on the map that reads the review set, in another repository, still to come (since 2026-12-29). Neither names a count to run. #366 still waits on fwapg's decision about the default downstream walk, #270 on the next Freshwater Atlas reload, and #735 on a book.

**Singles whose condition is met:** none. #203 is to be read before the provincial builds that follow move 17's; its line now says which batch files the issue for the next of them, and that its one live join is mended.

**Members a plan dropped:** none. Each open move's members match its umbrella's table.

**Claimed branches:** move 17's holds its plan files and run records, and edits no file of the two new moves. #745's holds its plan alone. That plan names the driver, its libraries and `RUNBOOK.md`.

**Lanes the pass makes:** four clashes, none of them a wait, since neither side needs the other's work. (Review round 1 added a fifth, `research/minimal_network.md` between moves 17 and 58, which 58's wait on 17 already orders.) Moves 25 and 57 share `R/lnk_pipeline_prepare.R`, `inst/extdata/configs/README.md`, `tests/testthat/test-lnk_vocabulary.R` and `RUNBOOK.md`. Moves 25 and 58 share `RUNBOOK.md`, moves 15 and 58 share `data-raw/snapshot_bcfp.sh`, and moves 57 and 58 share it and `inst/extdata/configs/default_parent/README.md`. Batch 83 names two files in words, which the lane check cannot read: no other open move edits them.

**Documents several moves add to:** none. Moves 25, 57 and 58 each edit their own places in `RUNBOOK.md`, as moves 57 and 58 do in `inst/extdata/configs/default_parent/README.md`, and the configs' README is generated.

**Open pull requests no move owns:** none is open.

**Orders outside the moves:** #745 comes before move 58 on the driver's files, which waiting on move 17 gives, since move 17's later runs wait for #745. #418, on the speed track, edits the driver too; nobody has started it, and either order works.

**Research check:** two files flagged. The 2026-05-11 parity record (sections) is a dated historical record, left as every pass has left it. `research/species_paused.md` (age: 2026-11-02) gets one issue, filed by the build and placed by the next pass. Its title and body are in `findings.md`.

**Umbrellas:** their titles and heads are in `findings.md`, each over the script's output for its move.

**Placed count:** 26 frozen; 20 placed before this pass, four batched here, one single, and #746 the pass's own. None was left open in a ticked batch.

**Public repo:** the file, the umbrella bodies, the research issue's body and the edited bodies will be scanned before writing.

## Phase 1: write the pass, file the issues, open the PR

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty. The record stays in `findings.md`, where the go reads it
- [x] `/backlog-sweep` step 5 with `SWEEP_ISSUE=746`: the re-read makes the draft with `planning/active/backlog_edits.py` over origin's file. Apply each line it prints, and correct what has moved since, above all what #745 and move 17 have done: in the `**Verified:**` block, in the single for #745, in batch 81's (1) and in batch 83's (1). Then the draft becomes `planning/backlog.md`. Run the coverage check
- [x] Step 6: draft the two umbrella bodies (each head from `findings.md`, then the script's output for moves 57 and 58) and the research issue's body; run the scan
- [x] Step 7: after a duplicate search, file the two umbrellas and write their numbers over #90001 and #90002, then file the research issue. Run the tick check, `lanes` and the model check. No closure is posted
- [x] The hand edits `findings.md` lists: the bodies of #744 and #743. Then step 7's umbrella block with `MOVES="57 58"`, and again after any later edit to `planning/backlog.md`
- [x] Step 8 on this branch, never the default branch
- [x] `/code-check branch` after the last edit to `planning/backlog.md`: before each round, merge `origin/main` and run step 8's re-read with `MODE=round`, applying each new line before the round reads
- [ ] Step 8's re-read with `MODE=push` before each push
- [x] `/planning-archive`
- [ ] `/gh-pr-push`, after the push re-read over the archived `findings.md` (`FROZEN=`), the PR body carrying `Closes #746` outside any code span

## Validation

- [x] Tests pass (no code changes; the tick check and coverage check stand in)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Proof: the coverage check reads every frozen issue placed; the tick check ticks every open move on a copy; `lanes` prints only the five new clashes named above and no `UNKNOWN`; the scan reads clean.
