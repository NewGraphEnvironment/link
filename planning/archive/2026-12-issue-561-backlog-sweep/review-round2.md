## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of every H3 under `## Mechanisms` (table rows and evidence blocks skipped); no heading under "Rules that stand alone" or later names a tool or shape this diff uses.
- code-check-r.md, code-check-shell.md, code-check-spatial.md: no heading names a tool, shape or pattern this diff uses (Markdown planning text only); 0 headings read, all skipped.

What was checked, all read-only:

- Round 1's fix: batch 36 (planning/backlog.md:642) now reads "Moves 12, 17, 28, 29 and 30 wait on it", matching #551's body.
- Every other sentence restating a fact this pass changed, by grep over the file for #335, #554, #555, #557, #565, #566, "field assess", "tiles", "webmap", "move 28", "moves 12, 15", `research/study_area_run.md`, and counted moves or batches: the Verified line, Moves rows 17, 28 and 30, the tracks line, Order rows 39 and 40, batch sections 25, 36, 37, 38, 39 and 40, Singles and Closed and transferred all agree. Batch 37's "moves 12, 15 and 29 wait on it" still holds (batch 40 adds no waiter); batch 25's section names no waits list to update; batch 32's "field assessments as a source" is a ticked, historical batch.
- `backlog_moves.sh next` prints `/planning-init #551`; `lanes` prints CLASH only on pairs already ordered by `waits on` (17-30 and 27-30 on `research/study_area_run.md`; 28-25, 28-30, 28-17 FREE, so batch 40 makes no new pair); `list` parses rows 28 and 30 with 7 fields; `unplaced` against the 52 open issues prints only #561 and #564.
- GitHub: #335 closed 2026-12-01T23:01Z by PR #559 (merged, in v0.101.0); PR #562 still open; origin/main still f0b02ad7; #554, #555, #557 open with the titles given; #566 labelled `track:publish`, `track:wedzin-webmap`; #548, #490, #480 carry both track labels, as the tracks line says. The 95-word growth on move 27's branch (main to branch) matches 3,146 to 3,241.
- Umbrella bodies: #565 (batch 39, waits on 27, move 17 waits on it), #552 (title and batch 40), #502 (dependents line names move 30), #551 (moves 12, 17, 28, 29 and 30) and #566 (owed PUBLISH, waits on the operator, relates to #335 and #548; "#335's answer 4" matches #548's body) all agree with the file.
- Private text: no host, port, tunnel, address or private repository link added in the file or the edited bodies.

## Clean

No issues found.

index, diff and changed files read from file
