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
