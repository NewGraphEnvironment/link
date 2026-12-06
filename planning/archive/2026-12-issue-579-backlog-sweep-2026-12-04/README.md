## Outcome

The 2026-12-04 backlog pass. Planned and parked on 2026-12-04 for the owner's go, built on 2026-12-05 from the owner's answers in #579's body. It writes three moves and four batches into `planning/backlog.md`, with no closures. Move 33 (#583) carries grayling's `default` thresholds (#580) and is the next move. Move 34 (#584) carries known habitat in classify and connect at a new fresh pin (#573, #132). Move 35 (#585, on `opus` by the owner's choice) carries the publish test's flake (#575) and a consolidation of `research/species_presence.md` (#582, filed by the pass). Move 17 waits on moves 33 and 34, and move 29 on moves 33 to 35.

Move 12 (#480, PR #586) merged during the code-check. The branch merged `origin/main`, kept main's ticked row 12, and placed the three issues move 12 left open as singles: #343 and #322, which wait on a knowledge issue filed on the owner's word, and #389, whose last item is the province-wide `default_mad` run beside move 17's provincial runs.

What was learned: four review rounds found claims written from a stand-in, not read from the source they name. The stand-ins were an earlier listing (fresh "latest"), an earlier state (move 12 in flight), intuition about the code (which bundles' `config_hash` moves), the previous file's wording (a track label), and a different counter (`wc -w` in place of `research_check.sh`'s prose words). Each fix re-read only the source the reviewer named, so the loop ended only once every claim the pass added had been enumerated against its source (`review-round3.md`, `review-round4.md`, `review-verdict.md`).

## Measurement

- Coverage: 45 of 45 frozen issues placed at the go (46 open, #579 exempt). After the merge with move 12, `backlog_moves.sh unplaced` fed the 45 open issues prints only #579.
- `lanes` prints four clashes (33/34, 33/29, 34/29, 35/29), each settled by a `waits on`. Every open move ticks cleanly on a copy, and `next` names #583.
- `research/species_presence.md` is 3,093 prose words against `research_check.sh`'s 3,000. The report first said 3,867, which is `wc -w` and counts tables, so batch 46 is about 93 words over the limit, not 867.

Closed by: the pull request for branch 579-backlog-sweep-2026-12-04
