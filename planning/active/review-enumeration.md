# Enumeration after round 2 (#612)

Round 2 found a defect inside round 1's fix (batch 54 still called moves 29 and 39 open, the sentence beside the
"parked" one round 1 fixed), so a quiet round no longer ends the loop.

**Mechanism:** text drafted against a state that changed under it. The report was read with moves 29 and 39 open
and the go before their merges; both merged after the go and before the build (PR 614 at 02:03Z, PR 613 at
02:31Z on 2026-12-14; the owner's answer was written into #612 at 23:41Z on 2026-12-13).

**Set, by construction:** every line `git diff origin/main -- planning/backlog.md` adds (57), and the umbrella
body (batch 54's prose and Touches line, synced from the file by script, plus the fixed template lines). Each was
read against the merged state:

- Verified block (18 lines): the code facts are stated as at `origin/main` 5532336b, the read; move 39 "in its
  build at the read", #611 filed by it, merged after the go (PR 614, 0.108.2); #611's body line 16 names move 39;
  closures after the go, before the build. Holds.
- Moves rows 17 (waits on gains 40), 25 (waits on 40), 40 (29, 37, 38, 39; 29 and 39 ticked, hold nothing): agree
  with batches 25, 34 and 54's prose. Holds.
- Order row 54: eight bundles carry the file (four declare, four inherit); move 39 has stopped the load staging
  it (`grep misc R/lnk_pipeline_load.R` empty). Holds.
- Batch 25's new sentence: waits on 40 named; "move 40 waits on moves 37 and 38" aligned with batch 54 in this
  commit. Batch 34: waits on 40, `R/lnk_barriers_unify.R` in both Touches lines. Holds.
- Batch 54 section (25 lines): no move called open, parked or in flight; upstream issue described by its subject.
  Holds.
- Closed rows (6): PRs, versions (0.109.0, 0.108.2) and dates (2026-12-14 UTC) from `gh pr view`. Holds.

Nothing in the set sits above its source. The plan files carry a line saying the written file supersedes the
report and the draft edits.

## Second enumeration, after round 3

Round 3 showed the first set was bounded to the diff: a changed fact also falsifies unchanged lines, issue bodies
and the plan files. **Set, by construction:** every line of `planning/backlog.md` naming move 17, 25, 29, 37, 38,
39 or 40, "where it can" or the misc file (`grep -n` over the whole file, 40 lines past the Verified blocks); the
bodies of the umbrellas whose order the answer or the merges change (#502, #537, #601, #608) and #611; every
section of `task_plan.md`, `findings.md` and `progress.md`.

- `planning/backlog.md`: Order row 51 and batch 51's "where it can" fixed (move 17 waits on move 38 through 40);
  the mentions in ticked batches (37, 38, 39's own 46, 49, 52, 53, and the history lines at 778, 845, 868, 949,
  981) are records of done moves and stay. Batch 54's Touches gains `tests/testthat/test-lnk_pipeline_load.R`
  (PR 614 pins the load's writes there); `lanes` unchanged. Move 37's clash reason corrected. Holds.
- #502: says move 38 lands "where it can, and is not a wait" and lists waits to move 39: edit (Phase 3).
- #608: "where it can" twice: edit (Phase 3). #537: gains a wait on move 40: edit (Phase 3).
- #601: "waits on moves 34 and 29": true (both ticked). #611: "Since backlog move 39 the load no longer stages
  the file": true since PR 614. Hold.
- `task_plan.md`: the two decision bullets that called moves 29 and 39 open now say "at the read"; the note at the
  top covers decisions and report. `findings.md`: a superseding note under "What the read measured".
  `progress.md`: the build's entry added. Hold.
- #615 and #616 (filed after the go): named in the Verified block as left for the next pass, as step 5 says.

## Third enumeration, after round 5

Round 4 found the outward text not yet drafted; round 5 read every artifact this pass published. **Set, by
construction:** every outward artifact the pass produced: `planning/backlog.md` (as pushed, c69ede53), #617's body
as filed, the bodies of #502, #537 and #608 as edited, and the PR body still to come (it names `Closes #612` and
#615 and #616 as left for the next pass, per Phase 4's box).

- #617: batch 54's prose and Touches byte-equal to the file (script). Holds.
- #608: batch 51's prose byte-equal to the file; both "where it can" phrases replaced. Holds.
- #502 and #537: agree with Moves rows 17 and 25 and batches 25 and 34. Holds.
- The file: `free`/`next` name #601, `prwaits` empty, five `lanes` clashes each answered, `unplaced` on the live
  31 open issues prints only #615 and #616 (left by design). Holds.
- The planning record: round 5's two findings (the progress entry, the timing of the body edits) fixed here.

Nothing in the set sits above its source.
