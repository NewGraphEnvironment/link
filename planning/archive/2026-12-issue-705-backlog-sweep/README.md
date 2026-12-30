# Backlog sweep of 2026-12-29 (#705)

`planning/backlog.md` places the 22 other issues that were open at the freeze in a move, a batch, a single or a track. The pass adds two moves and three batches, and closes nothing.

- **Move 53, #712:** bull trout's rearing gradient in `default`, 10.49 % against 15 % (batch 72, #697). Move 17's province-wide builds now wait on it.
- **Move 54, #713:** `research/recompute_cost.md` re-read (batch 73, #689), then `CLAUDE.md` cut to its working rules (batch 74, #695).
- **Corrected:** batches 25 and 34, the row of move 25 and the publish track, for work that had landed and for the owner's decision on the old flow table (#687).

## Outcome

The plan was parked at link 0.122.0 and built at 0.126.0. The re-read at the go found PR #702 merged, so what the draft said of it was taken out. #707 and #711 were filed after the freeze and wait for the next pass.

The first three review rounds found twelve defects, eight of them in batch 72. Four were in text an earlier round had rewritten. Most were a sentence shorter than its source, with a limit dropped or a cause added. So the third round checked every sentence the pass wrote against its source, and two passages were cut (`findings.md`, "Cut in the review"). A fourth round read 104 statements again and found nothing in the committed files.

## Measurement

- `CLAUDE.md` above the conventions marker, at 0.126.0: 337,747 bytes in 2,251 lines, 292,122 of them in 118 dated Status sections; 68 paragraphs and 8 list items open with "Owed". Batch 74 plans from these.
- Bull trout's gradient at 0.15, tried on a copy: 5 of 54 tests fail in `test-lnk_config.R` while the checksum in `config.yaml` is stale, 1 of 54 once it is rewritten; both tuned bundles' files stay byte for byte as they are.

Closed by: the pull request for branch 705-backlog-sweep-2026-12-29
