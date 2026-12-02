# Task: Backlog sweep 2026-12-02 (#561)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep run as planned work: this plan is the sweep's report (`/backlog-sweep` steps 0 to 4). The owner's yes to it is the go; the build then writes the file, files the umbrella, edits the umbrellas whose batches or waits change, and opens one pull request.

Sweep: 1 moves, 2 batches, 0 closures, 49/49 placed

## Decided at the gate

Nothing yet: parked without a plan gate in this pane, for the coordinator's plan gate, which puts this report to the owner. The Plan review ran before the baseline (`review-plan.md`); what it changed is folded in below. Two choices are under `## Open decisions`.

## The report

### What the pass read

- 49 open issues (frozen 2026-12-02); three the file does not place: #557, #555, #554, each read in full with its comments (none carried any). #561 is this pass's own issue, named on the `**Verified:**` line.
- Premises against `origin/main` (`f0b02ad7`, link 0.101.1): `.lnk_barrier_rule_sources` (`R/lnk_barrier_rules.R`) holds two sources, the crossing row and the province's PSCIS assessment, and the barrier-rules dictionary refuses any other; no field-assessment table exists (#557's premise holds). The research check flags `research/study_area_run.md` at 3,146 words and `research/accessible_km_divergence.md` at 3,004 (#554's and #555's premises hold).
- Move 27's open pull request (#562, its plan archived) grows `research/study_area_run.md` to 3,241 words without consolidating it, so #554 is not done there.
- Peers: the knowledge repository's flow-method decision and kokanee literature review, and crate's snapshot contract, are still open, so moves 12, 29 and 15 stay waiting. An open-issue and pull-request search in the knowledge, fresh and crate repositories for field assessments of crossings found nothing on #557's subject.
- #335 closed on 2026-12-01 by PR #559 (0.101.0); the file still names it as a single and on the tracks line. PRs merged since the last pass (#558, #559, #560, #563) close nothing still open.

### Proposed closures

None. Each of the three unplaced issues has an open ask. #335, already closed, moves to `## Closed and transferred`.

### The moves and their batches

**Move 30 (new), batch 39: two research files back under the limit** (#554, #555). Model `sonnet` (doc edits with a check in place). Gate: none. Headless: likely. Lane C, waits on 27. Why here: one research check and one pass. Neither open move that edits `research/study_area_run.md` fits #554: move 27's pull request is built and does not consolidate it (a fold would tick #554 undone), and move 17 waits on the operator's word. So it is a move of its own after move 27 merges (never beside its build, as #554 asks) and before move 17, whose rewrite after the provincial run starts from it. #554 recurs (move 24 cut it from 5,318 words, #531's section put it back over, move 27's branch grows it again), so it ranks first. #555's file is in no other open batch; it waits on move 27 only because it shares this pass.
Touches: `research/study_area_run.md`, `research/accessible_km_divergence.md`.

**Move 28 (existing, `fable then opus`) gains batch 40: a barrier rule reads our own field assessments** (#557). Gate: the table (its own bundle file, or batch 37's observations table widened) and its key to a crossing; how a row is told from the province's once published; where both have assessed a crossing, which the rules read. Headless: —. Why here: #557 was filed after the last pass, and move 28's batch 37 edits its files (`config.yaml`, `overrides/README.md`, `RUNBOOK.md`) and decides the shape of a link-owned record table, which is #557's first question: one gate settles both tables. Split from move 23, it joins a move other than that one. A `barrier` rule moves barrier-below marks, mapping codes and per-crossing totals, never access, so it moves no `acc` spec (`R/lnk_vocabulary.R` drops `barrier` rows) and move 17 need not wait on it. The model stays: the two tables are one design question.
Touches (for a bundle-file answer; another answer re-runs `lanes` at the plan): `R/lnk_barrier_rules.R`, `R/lnk_pipeline_crossings.R`, `R/lnk_pipeline_load.R`, `tests/testthat/test-lnk_barrier_rules.R`, `tests/testthat/test-lnk_pipeline_load.R`, `inst/extdata/configs/dictionary_parameters_barrier_rules.csv`, `inst/extdata/configs/default/parameters_barrier_rules.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/README.md`, `inst/extdata/configs/default/overrides/README.md`, a new `inst/extdata/configs/default/overrides/crossing_assessments_link.csv`, `data-raw/pretest_inputs.csv`, `data-raw/regen_provenance.R`, `RUNBOOK.md`, `research/barrier_rules.md`.

### Ranked top three

1. Move 30 (#554 recurs; cheap; must land between move 27's merge and move 17). Its row goes directly after move 27's, so `next` names it once 27 ticks.
2. Move 28 (#542, #557): moves 12, 15 and 29 wait on it.
3. Move 27's merge (PR #562, in flight): moves 12, 17, 28, 29 and 30 wait on it.

### The lanes the pass makes

`backlog_moves.sh lanes` on the draft (findings.md, "Lanes on the draft") prints two new clashes, both on `research/study_area_run.md`:

- 27 and 30: move 30 waits on 27.
- 17 and 30: **move 17's `waits on` gains 30** (an existing row), since the top three puts move 30 above it.

Batch 40's files make no new pair: move 28 already waits on or is waited on by every move they touch. No older batch's Touches line was narrowed; no `UNKNOWN`.

### Research files

No research issue proposed. `research/accessible_km_divergence.md` and `research/study_area_run.md` have theirs (#555, #554), placed in batch 39. `research/provincial_parity_2026_05_11.md` is flagged on `sections`: a dated historical record that move 24 left as it is, as the last pass recorded; not proposed again.

### Umbrella title and body, as step 7 will file it

**Title:** `Backlog move 30: Two research files back under the limit`, label `umbrella`.

```markdown
**If we do it:** `research/study_area_run.md` and `research/accessible_km_divergence.md` state what is known in under 3,000 words each, so move 17's rewrite after the next provincial run starts from a current statement and the research check stops flagging them. **If we never do:** both files are flagged on every pass, and `research/study_area_run.md` keeps growing with each run's record.

Backlog move 30 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 30.

## Batch 39: Two research files back under the limit

**Why here:** one research check and one pass over two files. `research/study_area_run.md` is 3,146 words on `main` and 3,241 on move 27's branch; move 24 cut it from 5,318 and later sections put it back over, so it recurs. Move 27's pull request does not consolidate it, and move 17 waits on the operator, so neither carries it.
**Touches:** `research/study_area_run.md`, `research/accessible_km_divergence.md`
**Decided at the gate:** nothing to decide. Revise each finding in place and delete what a later one superseded; git and the archive READMEs hold the history. Waits on move 27, whose pull request edits `research/study_area_run.md`; move 17 waits on this move.

| issue | title |
|---|---|
| #554 | Consolidate `research/study_area_run.md` |
| #555 | Consolidate `research/accessible_km_divergence.md` |
```

### Edits to existing umbrellas

- **#552 (move 28):** the title gains the batch (`Backlog move 28: A link-owned table of fish observations, and a barrier rule that reads our own field assessments`); the body gains, after batch 37:

  ```markdown
  ## Batch 40: A barrier rule reads our own field assessments

  **Why here:** batch 37 decides the shape of a link-owned record table, which is #557's first question, and both edit the bundle's override files; one gate settles both tables. Split from move 23, so it joins a move other than that one.
  **Touches:** `R/lnk_barrier_rules.R`, `R/lnk_pipeline_crossings.R`, `R/lnk_pipeline_load.R`, `tests/testthat/test-lnk_barrier_rules.R`, `tests/testthat/test-lnk_pipeline_load.R`, `inst/extdata/configs/dictionary_parameters_barrier_rules.csv`, `inst/extdata/configs/default/parameters_barrier_rules.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/README.md`, `inst/extdata/configs/default/overrides/README.md`, a new `inst/extdata/configs/default/overrides/crossing_assessments_link.csv`, `data-raw/pretest_inputs.csv`, `data-raw/regen_provenance.R`, `RUNBOOK.md`, `research/barrier_rules.md` (for a bundle-file answer; another answer re-runs `lanes` at the plan)
  **Decided at the gate:** the table (its own bundle file, or batch 37's table widened) and its key to a crossing (`stream_crossing_id` where one exists, else a modelled crossing id or a position); how a row is told from the province's once it is published; where both have assessed a crossing, which the rules read. A `barrier` rule moves barrier-below marks, mapping codes and per-crossing totals, never access, so it moves no `acc` spec.

  | issue | title |
  |---|---|
  | #557 | A barrier rule can read our own field assessments of a crossing |
  ```

- **#502 (move 17):** its dependents line gains move 30 (it waits on move 30, which consolidates `research/study_area_run.md` before its rewrite).
- **#551 (move 27):** its "Moves ... wait on this move" line gains 30. Prose only; its members table stays.

### Placed count

49 frozen: 3 batched this pass (#554, #555 in batch 39; #557 in batch 40); the other 45 already placed in moves, singles and track lines; #561 is this pass's own issue on the `**Verified:**` line. None left open in a ticked batch. Closed this pass: none. #335 (closed) moves from `## Singles` to `## Closed and transferred`.

public repo: the file and the umbrella body will be scanned before writing.

## Open decisions

1. **#557's place.** Recommended: batch 40 inside move 28, as drafted, so one gate settles both tables. Alternative: a move 31 of its own, waiting on move 28 (and move 29 then waits on 31, since both edit `config.yaml` and `RUNBOOK.md`); smaller PRs, two gates.
2. **Publishing #335's tiles.** PR #559 owes a PUBLISH of the tiles on the operator's word, and #335 is closed, so no open issue tracks it (#548 covers only the public read). Recommended: file one issue for it on the publish track at step 7 and name it on the tracks line. Alternative: leave it on `CLAUDE.md`'s #335 status, carried by the next PUBLISH.

## Build phases (after the owner's go)

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s frozen set to `$GD/backlog_frozen.txt` when that file is absent
- [ ] If PR #562 (move 27) has merged: `git merge origin/main`, keeping move 27's tick (its row is not one this pass edits)
- [ ] `/backlog-sweep` step 5 (re-list; the draft in `findings.md` with the go's and the open decisions' changes; coverage check), then step 6 (the scan; one umbrella draft, or two with a move 31)
- [ ] Step 7: file move 30's umbrella with the `umbrella` label (and move 31's, or the tiles issue, if the owner chose them); write its number into the Moves table and batch 39; edit #552, #502 and #551 as above; no closure comments (none agreed)
- [ ] Step 7's tick check on a copy, `lanes` again (a clash the report did not name goes to the owner), and the model check
- [ ] `/code-check` on the diff to `planning/backlog.md`, before step 8 deletes the frozen set
- [ ] Step 8 on this branch, never the default branch
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #561` outside any code span

## Validation

- [ ] Tests pass (no code changes: the backlog checks of steps 5 and 7 stand in)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: step 5's coverage check (`backlog_moves.sh unplaced` against the frozen set) prints only #561 (it does on the draft); step 7's tick check passes on a copy for every open move; `lanes` prints no `UNKNOWN`; step 6's scan is clean.
