# Task: Backlog sweep 2026-12-11 (#606)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go.

Sweep: 2 moves, 3 batches, 0 closures, 34/34 placed

## Decided at the gate

- No plan gate in this pane: a coordinator dispatched this session, so the report below parks for the coordinator's plan gate, which never passes a sweep plan. The owner's yes to this report is the go (2026-12-11).
- #604's two options are a mechanism, decided in the plan: option 1, drop the read (no reader of the CSV-derived table exists). Batch 52 says what else goes with it.
- The flagged research file (the 2026-05-11 parity record, on sections) gets no issue: it is a dated historical record move 24 left as it is, as every pass since has recorded.
- Move 17 and move 38 (owner, #606's body, "Answered at the plan gate, 2026-12-12"): move 17 waits on move 39 only; move 38 lands before it where it can.

## The report

### What this pass read

34 open issues on `origin/main` at 7887c429 (link 0.108.0). Three were placed nowhere: #605, #604, #603, each filed 2026-12-11 from move 34's build (PR #599), none with comments. #606 is this pass. Moves 29 (#553) and 36 (#600) are in flight on their own branches, so nothing folds into them. #603's batch edits two files move 37 (#601, open and unclaimed) also edits, `tests/testthat/test-lnk_config.R` and `RUNBOOK.md`, yet takes a move of its own: it carries its own gate (the owner's choice of rule) and a measured build, and move 37 carries its own provincial run, so move 38 waits on move 37 instead of folding into it (the lanes, below). #604 and #605 touch no file an open move edits, so they form a second new move.

Premises, each checked against the tree:

- #605: `tests/testthat/test-lnk_wsg_deps.R` line 31 reads `pg_class` for `lnk_deps_%` with `relpersistence = 't'` and no `relnamespace` test. Holds.
- #604: `.lnk_pipeline_load_crossings()` (`R/lnk_pipeline_load.R`) reads fresh's `crossings.csv` into `<working>.crossings`; `.lnk_crossings_union()` drops and rebuilds that table. Holds, and is wider than the issue says: the misc-crossings append, the `UPDATE` in `.lnk_pipeline_apply_fixes()` and the `lnk_override()` call in `.lnk_pipeline_apply_pscis()` also write the table the union drops, while the staging tables they write beside it (`crossing_fixes`, `pscis_fixes`) are what the union and `.lnk_crossings_apply_overrides()` read and must stay. The misc crossings have no staging table and the union no misc branch, so their rows reach no output today and are read by nothing after the change. `data-raw/exp_gradient_extra_breaks.R` and three `\dontrun` examples run load, prepare and break with no crossings step, which would then fail. `tests/testthat/test-lnk_pipeline_load.R` matches the `UPDATE` SQL. `data-raw/pretest_inputs.csv` line 213 maps the CSV to `none`.
- #603: `default`'s `config.yaml` sets no `habitat_range_mode`; `tests/testthat/test-lnk_config.R` (lines 759 and 819-826), `test-lnk_habitat_gate.R`, `test-lnk_pipeline_classify.R` and `test-lnk_pipeline_connect.R` use `default` as the bundle with no key. `default_extrabreaks` and `default_rearbreaks` are `extends: ~` copies, with no vocabulary row. Holds.

Other repos: fresh has an open move whose overlay test (indicator matching) could change which known-habitat rows count (`repo:NewGraphEnvironment/fresh is:open range_mode`, `... known habitat`); nothing open in fresh or the knowledge repository on the crossings CSV. Named in batch 51 in words.

Research check: one file flagged, the 2026-05-11 parity record on sections; no issue (above).

Recurrence: #487 (a stalled near-river walk) recorded the same shape again on 2026-12-07 (the repo's `CLAUDE.md` status of that date). It is a speed-track member whose fix waits on a captured plan of the stalled statement, so it stays on the track; it heads the ranked list below as the recurrence rule asks.

### Proposed closures

None. No open issue's premise is disproved, superseded, or without consequence on today's read; the twelve the owner closed earlier today are already recorded.

### The moves and their batches

**Move 38, #(umbrella): `default`'s known-habitat range rule** · model `opus` (the default: a measured build whose reading decides a bundle key; the rule choice is the owner's) · lane E, waits on moves 29 and 37.

- **Batch 51**, #603. Gate: which rule `default` takes (`contain`, `contain_round`, `overlap`); whether `default_extrabreaks` and `default_rearbreaks` follow; whether MORR's and BULK's known reaches are measured first. Why here: one bundle key and one measured build; it moves `config_hash` for the `default` family, so it lands before move 17's provincial runs where it can. Touches: `default`'s `config.yaml` and `README.md`, the two standalone copies' `config.yaml`, four test files, `RUNBOOK.md`, a new `data-raw/logs/known_habitat_603/` (the exact line is in `findings.md`). Done when: the five tests that read `default` as keyless take another bundle and pin `default` to the chosen rule, every `default`-family bundle loads, and the rule's credited km are recorded.

**Move 39, #(umbrella): the crossings CSV read dropped, a temp-table test scoped to its session** · model `sonnet` (well-specified small fixes with tests in place; the proof is a digest compare on one group under each config) · lane L, free of every open move.

- **Batch 52**, #604. Gate: none (option 1 decided above). Why here: the load stops reading a file the union throws away, so the gate's `none` row holds by construction. With it go the misc append and the in-place updates (their staging tables stay); `user_crossings_misc` comes out of the gate's `crossings` row (line 129 of `data-raw/pretest_inputs.csv`, shared with the other three crossing override files, which stay on it) into a `none` row of its own, and the build files an issue for the union's missing misc branch (a parity change to output, outside this batch's digest-equal proof). The experimental script and the three examples that skip the crossings step gain it. Touches: sixteen paths in `R/`, `man/`, `tests/`, `data-raw/` and `research/` (the exact line is in `findings.md`). Proof: digests equal before and after under both configs on BULK (PSCIS overrides, modelled fixes) and USKE or QUES (misc rows). It changes `R/`, so the pre-run gate runs again before move 17.
- **Batch 53**, #605. Gate: none. Why here: one predicate, sharing batch 52's small review and test run. Touches: `tests/testthat/test-lnk_wsg_deps.R`.

`## Order` rows: 51 headless `—` (it has a gate); 52 and 53 headless `likely`.

### Ranked top three

1. #487 (speed track): recurred 2026-12-07; its next step is a captured plan of the stalled walk, not a move.
2. Move 39 (#604, #605): free now, in a lane of its own, and it lands before move 17's pre-run gate so the gate runs once.
3. Move 38 (#603): the owner's choice of rule, before move 17's provincial runs where it can; it waits on moves 29 and 37.

### The lanes the pass makes

- `CLASH 29 38` on `default`'s `config.yaml`, `tests/testthat/test-lnk_config.R`, `RUNBOOK.md`: move 38 waits on 29.
- `CLASH 37 38` on `tests/testthat/test-lnk_config.R`, `RUNBOOK.md`: move 38 waits on 37.
- Move 39 clashes with nothing.
- An existing row changes: move 17 (#502) adds 39 to its `waits on`, so its pre-run gate runs once after #604, and batch 25's prose says so. Move 38 lands before move 17 where it can, as batch 38 does: a wait on it would also hold the provincial runs on moves 29 (in flight) and 37 (which carries its own provincial run), which the review pointed out.
- No older batch's Touches line narrowed.

### Umbrella bodies, as step 7 files them

The two bodies are in `findings.md` under "Umbrella bodies".

### Placed count

34 frozen. Batched this pass: 3 (#603, #604, #605). Placed by earlier passes: 30 (6 open-move umbrellas, 10 batch members, 9 track members, 5 singles). Closed: 0. Transferred: 0. Left open in a ticked batch: none. #606 is this pass's own issue.

Public repo: the file and the umbrella bodies will be scanned before writing (a scan of the draft file is clean).

## Build phases (after the owner's go)

### Phase 1: Write the pass

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [x] `/backlog-sweep` step 5 (the re-list, the `GO-*` lines applied as facts), writing `planning/backlog.md` from `findings.md`'s "Draft additions to planning/backlog.md", with stand-in umbrellas #9038 and #9039; then step 5's coverage check with `SWEEP_ISSUE=606`
- [x] `/backlog-sweep` step 6: draft the two umbrella bodies to `$GD/umbrella_38.md` and `$GD/umbrella_39.md` after the go stamp, `UMBRELLAS=2`, then the scan

### Phase 2: File and finish

- [x] Step 7: wait for nothing (the Plan review ran before the park, `review-plan.md`); write the owner's answer on move 17 into the file first; file the two umbrellas; write their numbers in place of #9038 and #9039 in the Moves table, the `## Order` rows and the batch carry lines; the tick check on a copy; `lanes` again; the model check. No closures to comment.
- [x] Step 8 on this branch, never the default branch: open any move whose PR has merged (`prwaits`), commit `planning/backlog.md`; no push to `main`
- [x] `/code-check` after the last edit to `planning/backlog.md`
- [x] `/planning-archive` (this commit); `/gh-pr-push` follows it, the PR body carrying `Closes #606` outside any code span

## Validation

- [x] Step 5's coverage check passes (`SWEEP_ISSUE=606`)
- [x] Step 6's scan clean
- [x] Every open move ticks cleanly on a copy (step 7)
- [x] `/code-check` clean (once over the branch with `/code-check branch`)
- [x] PWF checkboxes match landed work
- [x] `/planning-archive` on completion

Verification: the coverage check and the tick check are `backlog_moves.sh`'s own; the lanes run on the written file must print the two `CLASH` pairs above and no other new one.
