# Findings — Backlog sweep 2026-12-19 (#647)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## Frozen set

#83
#201
#203
#224
#270
#332
#366
#377
#410
#411
#418
#466
#487
#490
#491
#500
#502
#510
#537
#540
#577
#616
#630
#631
#635
#636
#638
#641
#644
#645
#647

## Draft

The draft `planning/backlog.md` the report describes was written to the git dir (`backlog_draft.md`) and read by `lanes`: 21 pairs, move 47 FREE against all six open moves.

## Errors Encountered

| Error | Resolution |
|-------|------------|
| The plan probed move 44 as a parked plan; it had built, published and opened PR #648 by the build (round 1) | Read the sibling move's branch and PR at the build, not only `origin/main`; wait reversed, #650's body edited |
| The named word cut sat in `config.yaml`, not the research file (round 1) | Batch 62 says the cut comes from the config comment |
