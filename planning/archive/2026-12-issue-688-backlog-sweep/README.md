## Outcome

The backlog pass of 2026-12-27. It read 21 open issues, placed the one that was in no move (#687, reload wet's published flow) in batch 25 of move 17 (#502), and proposed no closure and no new move. `planning/backlog.md` took seven edits, made by `backlog_edits.py`. #502's batch section was written from the file, #687's two asks were edited, the merge order was put on #332 as a comment, and the note to copy the old flow first was put on fresh#420 and knowledge#541. One research issue was filed: #689, for `research/recompute_cost.md`.

What was learned: a batch's prose is best kept to what its plan has to know. The first draft also said how to recover the old flow and how to make #687's count, and nine of the review's ten findings were in that passage, four of them inside fixes to it. After round 4 it was cut to checked facts, and move 17's plan defines both.

## Measurement

- 21 of 21 open issues placed; the three open moves tick on a copy; `lanes` prints no clash.
- `/code-check branch`: five rounds, with 2, 1, 2, 5 and 0 findings. It ended on an enumeration of 98 members, each with a source and a verdict (`review-round5.md`).

## Left for the next pass

- #689, filed by this pass after its listing.
- #690, filed by another session during the review: the upper flow limits in `default_tuned`.

Closed by: the pull request for branch 688-backlog-sweep-2026-12-28
