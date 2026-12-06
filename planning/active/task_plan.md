# Task: Backlog sweep 2026-12-06 (#589)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, edits the umbrella issues, and opens one pull request that closes this issue when it merges.

Sweep: 0 moves, 0 batches, 0 closures, 46/46 placed

## Decided at the gate

- No plan gate in this pane: dispatched by a coordinator under the owner's yes, parked for the coordinator's plan gate (2026-12-06). A sweep plan never passes that gate on its own: the owner's yes to this report is the go.
- Mechanism, decided in the plan: #588 is folded into batch 43 rather than given a batch 47 in move 33. The sweep's rule is that two batches never fight over one file, and both edit `default`'s thresholds file; they also move the same checksum in `default`'s `config.yaml` and the same `config_hash`, and need the same kind of measured build. (#588 alone leaves `default_tuned`'s file byte-identical, since its CH floor is a fitted cell the fill writes over `default`'s; the fill re-run is #580's.)
- Proposed, for the owner (below, under Open decisions): move 29's state goes from **waiting** to `open`, its `waits on` (moves 33, 34 and 35 still open) unchanged. Its one outside blocker, the knowledge repository's kokanee and sockeye literature review, merged on 2026-12-06 (merge commit 16d874fb).
- Folded from the Plan review at the park (`review-plan.md`): batch 43's Touches gains `inst/extdata/configs/default_mad/README.md`; batch 43 says where each value's basis is recorded (`research/habitat_thresholds.md` has 23 words of room) and shows link's own use rate against GR's gradient loosening; the kokanee review informs #516's questions and does not settle them; both umbrellas get new titles; the pass is written as an edit list, so these notes carry no other repository's issue number.
- Dates are UTC (the knowledge merges were 05:19 and 05:35 UTC on 2026-12-06).
- No research issue proposed: of the two files the research check flags, `research/species_presence.md` is already placed (batch 46, #582) and the 2026-05-11 parity record is a historical file every pass since move 24 has left as it is.

## The report

### Proposed closures

None. Every open issue's premise read this pass holds against `origin/main` (ea11aec8, link 0.106.0); the singles #343 and #322 stay open: they are marked done by hand once the knowledge issue move 12 drafted is filed, on the owner's word, and that issue is not filed yet (the two knowledge issues filed from move 12's plan are the flow retune on wet's discharge and the full-network tune, neither of which covers GR, RB, KO or WCT as the draft does).

### Moves and batches

No new move and no new batch. One issue joins an open move, and one waiting move opens.

- **Move 33 (#583), batch 43, now "Grayling's and chinook's `default` thresholds from the evidence" (2 issues: #580, #588).** #588 (filed 2026-12-05) changes `default`'s CH `rear_mad_min` from 0.28 to 0.5 m³/s, a floor from a stream-type population in place of an ocean-type California model, and records each of CH's six values with what it rests on and its standing; the other five values stay, and the `bcfishpass` bundle keeps bcfishpass's 0.28. Why here: it edits the same file as #580 (`inst/extdata/configs/default/parameters_habitat_thresholds.csv`), and two batches never share a file; it moves the same checksum in `default`'s `config.yaml` and the same `config_hash`, and lands before move 17's provincial runs for the same reason. What it reaches: every group in `default`'s method table is on `cw` (188 rows), so the floor moves nothing under `default`, `default_minimal` or `default_parent`; it reaches `default_mad`, which puts every group on `mad`. `default_tuned` keeps knowledge's fitted 0.75, which the fill copies over `default`'s. Gate additions: the owner's yes to 0.5; the evidence cited at the knowledge repository's merge commit (cd0208c4), not the branch commit the issue names; a before-and-after `default_mad` build of a few chinook groups; where each value's basis and standing is recorded, since `research/habitat_thresholds.md` is 2,977 of the research check's 3,000 prose words (the plan names the place, or trims that file); and, beside #580's evidence, link's own use rate against loosening GR's rearing gradient (`research/habitat_thresholds.md`: 367 km added in PARS, 0 locations found against 48 expected). Model: `opus`, unchanged (the rubric's default: values that move output, each with a measured build). Headless: `—` (the batch has a gate).
- **Batch 43's Touches line gains four paths**, found while reading #588 and true of #580 too: `inst/extdata/configs/default_mad/README.md` says CH carries bcfishpass's floor and GR spawning is converted from 4 m, both false after the batch; `research/habitat_thresholds.md` and `tests/testthat/test-lnk_config.R` both print `default`'s value beside `default_tuned`'s for every cell where they differ (CH `rear_mad_min` 0.28 against 0.75, GR `rear_gradient_max` 0.0349 against 0.0549; the GR row leaves the test's table once both bundles read 0.0549), and a new `data-raw/logs/chinook_default_588/`.
- **Move 29 (#553), batch 38: `open`**, still after moves 33, 34 and 35, which edit its files. The knowledge repository's `research/kokanee_sockeye.md` offers a kokanee presence rule in link's own fields that marks 126 of the 137 groups link's review left pending present (counted at link 0.95.1) and leaves 11 undecided. It informs batch 38's gate (#516's four questions) and does not settle it: it leaves two choices to link (sockeye records above a barrier, question 1b; introduced kokanee, question 4), and those and the 11 undecided groups stay the owner's at move 29's gate. That repository owes a note in #516's body with the rule and its counts, which batch 38's plan reads if it has landed.

### Ranked top three

1. Move 33 (#583): start here. It now carries both thresholds issues, and moves 17, 29 and 34 wait on it.
2. Move 35 (#585): cheap (a test flake and a research fold), runs in its own lane beside 33, and clears `research/species_presence.md` before move 29 adds kokanee's story to it.
3. Move 34 (#584): after 33, whose `config.yaml` and `tests/testthat/test-lnk_config.R` it shares; it sets the fresh pin move 17 runs at.

No recurrence was found to promote: nothing in an open issue has happened again since it was filed, as far as the bodies and comments say.

### Lanes the pass makes

`lanes` on the draft prints two `CLASH` lines that differ in wording from the current file's, not in pairs: move 33 against move 34 and against move 29, now over `inst/extdata/configs/default/config.yaml` and `tests/testthat/test-lnk_config.R` (the second path is batch 43's new Touches entry; the other new paths clash with nothing). Both pairs already run in order: moves 34 and 29 already wait on 33. No row's `waits on` changes, and no older Touches line needed narrowing. Free now: moves 33 and 35.

### Umbrella drafts (bodies to edit, none to file)

The build drafts each body to `umbrella_<n>.md` in the git dir after the go, scans it, and edits the issue with `gh issue edit <n> --body-file <file> --title <title>`. New titles: #583 "Backlog move 33: Grayling's and chinook's `default` thresholds from the evidence"; #553 "Backlog move 29: Kokanee back in `default`" (without "(waiting)").

**#583 (move 33)**, changed in its opening line, the batch heading, why here, touches, decided at the gate, and the members table:

```markdown
**If we do it:** `default`'s grayling rearing gradient and spawning width, and chinook's rearing discharge floor, rest on the evidence the knowledge repository gathered, each recorded with what it rests on, before the provincial runs read `default`. **If we never do:** they stay as set to get the work started: grayling rearing stops at 3.49 % where the grayling catch rate holds to 5.49 %, and chinook rearing keeps a 0.28 m³/s floor whose only source is a model of ocean-type chinook on the northern California coast.

Backlog move 33 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 33.

## Batch 43: Grayling's and chinook's `default` thresholds from the evidence

**Why here:** one thresholds edit, one fill re-run and one measured build pay for both, before move 17's provincial runs read `default`. The values reach `default`, `default_minimal`, `default_parent` and `default_mad`, which read `default`'s thresholds file. `default_tuned` carries its own copy, written by `data-raw/thresholds_knowledge_fill.R` from `default`'s file with knowledge's fitted cells on top (its GR rearing gradient 0.0549 and its CH rearing floor 0.75 are knowledge's fitted cells, its GR spawning width 4 is copied from `default`), so the move re-runs the fill and commits its file and checksum, or says why `default_tuned` keeps 4. `default_tuned` and `default_mad` put every group on `mad`, where GR spawning is sized by `spawn_mad_min` (0.2, converted from 4 m), so the width change reaches them only if that minimum is reconverted. Every group in `default`'s method table is on `cw`, so chinook's floor moves nothing under `default`, `default_minimal` or `default_parent`: it reaches `default_mad`. `config_hash` moves for every `default`-family bundle, since each hashes `default`'s `config.yaml`, which holds the thresholds file's checksum. No output token moves.
**Touches:** `inst/extdata/configs/default/parameters_habitat_thresholds.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/README.md`, `inst/extdata/configs/default_tuned/parameters_habitat_thresholds.csv`, `inst/extdata/configs/default_tuned/config.yaml`, `README.md`, `research/habitat_discharge.md`, `research/habitat_thresholds.md`, `tests/testthat/test-lnk_config.R`, `inst/extdata/configs/default_mad/README.md`, a new `data-raw/logs/grayling_default_580/`, a new `data-raw/logs/chinook_default_588/`
**Decided at the gate:** the owner's yes to the three values (GR's rearing gradient and spawning width, CH's rearing discharge floor); the evidence cited at the knowledge repository's merge commits (grayling d0dd22a0, chinook cd0208c4), not the branch commits the issues name; whether GR's `spawn_mad_min`, converted from the old 4 m width (#307), is reconverted from 3 m or kept as #580's placeholder. The move does not wait on that repository's open read of grayling's FISS workbook records (the owner, at the 2026-12-04 pass's go). `README.md` prints GR's values in force; the PARS vignette prints its cached run's, which move 12 rebuilt (PR #586). Where each value's basis and standing is recorded: `research/habitat_thresholds.md` is 23 prose words under the research check's limit, so the plan names the place or trims that file. Beside #580's evidence, link's own use rate against loosening GR's rearing gradient (`research/habitat_thresholds.md`: 367 km added in PARS, 0 locations found against 48 expected). Before-and-after builds of a few grayling groups and, under `default_mad`, a few chinook groups measure what moves. Move 17 waits on this move.

| issue | title |
|---|---|
| #580 | Grayling: adopt a proposed default from the evidence (rearing gradient 5.49 %, spawning width 3 m) |
| #588 | Chinook: adopt a rearing MAD floor of 0.5 m³/s from the literature |
```

**#553 (move 29)**, changed in its second paragraph and its gate line; the rest stays:

```markdown
Backlog move 29 in `planning/backlog.md`, open: the knowledge repository's literature review telling kokanee from sockeye records, which it waited on (owner, 2026-11-29, at move 22's gate), merged on 2026-12-06 (merge commit 16d874fb; its `research/kokanee_sockeye.md` offers a kokanee presence rule in link's own fields). It still waits on moves 33, 34 and 35, which edit its files. Run `/planning-init <this issue>` once they are done. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 29.
```

and the batch's gate line:

```markdown
**Decided at the gate:** the four questions in #516's body, informed by the review's rule (126 of the 137 pending groups present, 11 undecided, counted at link 0.95.1); the review leaves two choices to link (sockeye records above a barrier, question 1b; introduced kokanee, question 4), and those and the 11 undecided groups are the owner's. Waits on moves 12, 23, 26, 27, 28, 31, 32, 33, 34 and 35, which edit its files (31 and 32 added by the 2026-12-03 pass, #570; 33, 34 and 35 by the 2026-12-04 pass, #579); all but 33, 34 and 35 are done.
```

### Placed count

The frozen set holds 46 open issues (listed in `findings.md`, "Frozen set"), all placed by the draft: 12 batched in open or waiting moves (#580 and #588 in batch 43, #573 and #132 in 44, #575 in 45, #582 in 46, #491 in 23, #490 and #510 in 25, #201 and #83 in 34, #516 in 38), 7 move umbrellas (#583, #584, #585, #553, #537, #502, #500), 17 singles, 9 on tracks (#377, #410, #411, #418, #487, #466, #540, #566, #577), and this sweep's own issue, named on its `**Verified:**` line. None closed, none transferred, none left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Open decisions

1. **Move 29 opens now, or keeps waiting.** Recommended: open now (`open`, still after moves 33, 34 and 35): the literature review it waited on has merged, and the questions it leaves are the owner's at move 29's own gate either way. Alternatives: keep it **waiting** until the knowledge repository writes its rule and counts into #516's body (a task its pull request left unticked, so #516 still says it waits); or until that repository's kokanee and sockeye library work (duplicate items merged, seven unreadable scans OCRed) lands, which may add sources to the store the rule was read from.
2. **#588 joins move 33, whose plan is already parked without it.** Found at this session's capture, after the Plan review: move 33's plan was parked on its own branch (`583-backlog-move-33-grayling-s-default-thres`, baseline a8b4bd19, 2026-12-06) and covers #580 alone; its resume checks only files that moved on main, so editing #583's body does not reach it. Recommended: fold as planned, and the answer to move 33's plan gate (written into #583's body as `### Answered at the plan gate`, which its resume reads first) says to take #588 into batch 43's phase; this build also comments on #583 naming the fold. Alternative: give #588 its own batch 47 in a new move 36, waiting on move 33 (the same file, lane E), at the cost of a second measured build and a second `config_hash` move before move 17's provincial runs.

## Build (after the owner's yes)

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [ ] `/backlog-sweep` step 5 (re-list against the frozen set; apply `GO-CLOSED`, `GO-NEW`, `GO-MERGED` as facts), then write `planning/backlog.md` from the seven edits in `findings.md` ("The pass, edit by edit"; where `planning/backlog.md` has moved since, make the same edits against what is there), then the coverage check with `SWEEP_ISSUE=589`; then step 6, drafting the two revised bodies as `umbrella_583.md` and `umbrella_553.md` after the go stamp, `UMBRELLAS=2`, and the scan over `planning/backlog.md` and both drafts
- [ ] Step 7: wait on nothing (the Plan review ran at the park); on open decision 2's fold, comment on #583 that batch 43 gained #588 and that move 33's parked plan takes it in at its gate; edit #583 and #553 with `gh issue edit <n> --body-file <file> --title <title>`, each the body and title shown above with what the go changed; file no umbrella (none is new); the tick check on a copy, `lanes`, and the model read; no closure comments (none agreed)
- [ ] Step 8 on this branch, never the default branch: the `prwaits` read, the commit (`Backlog pass: 0 moves, 0 batches, 0 closures; #588 joins move 33, move 29 opens`), the push to this branch; the answer ledger, proposed authorizations and merge reach belong to the skills repository's own sweeps, so none here
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #589` outside any code span (no other closure)

## Validation

- [ ] Tests pass (no code changes; the backlog parser's checks in steps 5 to 8 are the tests)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Verification: step 5's coverage check prints `COVERAGE: all 46 frozen issues placed` (this issue exempt); step 7's tick check prints `TICK: every open move ticks cleanly on a copy`; `lanes` prints no pair this report did not name; step 6's scan prints `SCAN: clean`; `members_check.sh` on #583 lists #580 and #588 under batch 43 after the edit; `backlog_moves.sh next` names move 33.
