# Task: Backlog sweep 2026-12-15 (#625)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go.

Sweep: 1 moves, 1 batches, 0 closures, 30/30 placed

## Decided at the gate

No plan gate ran in this pane: a coordinator dispatched this `park review` after the owner's yes, so the
coordinator holds this plan for the owner, whose yes to the report below is the go (the owner's decision of
2026-11-18 on coordinator-dispatched parks). Decided while planning, as mechanism:

- #623 gets a move of its own (move 42, batch 56) and joins no open move: no open move touches either of its
  files (moves 17 and 40 edit other files under `research/`), and a re-read of one research file shares no
  build or proof with moves 38, 40 or 41. Its row goes below move 41's, with the free moves, above move 40,
  which waits on move 38.
- No research issue is proposed: of the two files the research check flags, `upstream_input_provenance.md`
  already has #623 (filed by the last pass), and the 2026-05-11 parity record is a historical file move 24
  left as it is, as every pass since has read it.

## The report

### Proposed closures

None. Every open issue outside #623 was placed by the 2026-12-14 pass a day ago; its outside waits were
re-read today and all still hold (crate's self-describing table snapshot contract for move 15; fwapg's
decision on the default downstream walk for #366; fresh's move giving `id_segment` its identity at
assignment for #203, all open).

### The moves and their batches

**Move 42, batch 56: `research/upstream_input_provenance.md` re-read against the code.** Members: #623.

- **Gate:** none. The file says what the code does; nothing in it decides a rule.
- **Why here:** the research check flags the file on age (`**Verified:**` 2026-10-13). Measured today
  against `origin/main` (98975d2b, link 0.111.0), seven statements are stale, each listed (a) to (g) in the
  batch section so the build corrects them and does not only re-date the file: the bcfishobs row
  (`R/lnk_stamp.R` sets `bcfishobs_sha` to `NA` since #451); the bcfishpass row (no `bcfp_date_completed`,
  0.82.0, #446); the snapshot-primitives row (`content_md5` is recorded for the `api` inputs, #465); the FWA
  row (#270's wrapper shipped in 0.82.0); the Related list (#273 shipped); a line about
  `R/lnk_pipeline_break.R` that no longer holds; and the fork table (each default branch level with its upstream, fwapg `main` 1 behind where the file says 5; fwapg's `newgraph`, the base of its pull requests, 313 ahead, and bcfishobs's `nge-setup` 4 ahead, against the file's "zero local commits").
- **Touches:** `research/upstream_input_provenance.md`, `research/README.md` (its row only if the file's
  scope moves). Read only: `R/lnk_stamp.R`, `R/lnk_log.R`, `R/lnk_artifact.R`, `R/lnk_preflight_vintage.R`,
  `data-raw/snapshot_bcfp.sh`, `data-raw/snapshot_bcfp_lib.sh`, `data-raw/artifact_record.R`,
  `data-raw/fwapg_load_capture.sh`.
- **Model:** `sonnet` (the rubric's "doc and convention edits": a well-specified re-read of one file).
- **Headless:** likely (gate `—`).
- **Other repos:** crate's receipt and snapshot-contract issues and an fwapg issue on dropping frozen
  tables from its loader (which could change the loader URL shapes the file tabulates) are open; none is a
  prerequisite for re-reading the file. Nothing open in bcfishobs or fresh on provenance.

### Ranked top three

No open issue names a failure that recurred since it was filed. Ranked by what each unblocks:

1. **Move 38** (#608, `default`'s known-habitat range rule): free now (moves 29 and 37 merged), and move
   40, then move 17's provincial runs, wait on it.
2. **Move 40** (#617, the misc crossings): next once move 38 merges; moves 17 and 25 wait on it.
3. **Move 41** (#622, upper-case species codes) and the new **move 42**: small, on lanes of their own
   (M and N), each runnable beside move 38.

### The lanes the pass makes

`backlog_moves.sh lanes` over the draft prints no new `CLASH` or `UNKNOWN`: move 42 is `FREE` with every
open or waiting move (15, 17, 25, 38, 40, 41), so it takes lane N with nothing in `waits on`, its row placed
below move 41's with the other free move. No existing row's `waits on` changes, and no older batch's Touches
line is narrowed.

### Research issues

None new (see "Decided at the gate").

### The umbrella, as step 7 files it

Title: `Backlog move 42: \`research/upstream_input_provenance.md\` re-read against the code`

Body:

```markdown
**If we do it:** `research/upstream_input_provenance.md` says what pins each upstream input as the code does today, with a current `**Verified:**` date, and the research check stops flagging it at every backlog pass. **If we never do:** the file keeps telling a reader that `bcfishobs_sha` pins the bcfishobs code, which 0.82.0 retired, and is flagged on age at every pass.

This is move 42 of `planning/backlog.md` (#625's pass). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 42, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 56: `research/upstream_input_provenance.md` re-read against the code

**Why here:** #623 (the research check flags the file on age: its `**Verified:**` line reads 2026-10-13). Re-read each section against `origin/main` and the code it describes, all read only: `R/lnk_stamp.R`, `R/lnk_log.R`, `R/lnk_artifact.R`, `R/lnk_preflight_vintage.R`, `data-raw/snapshot_bcfp.sh`, `data-raw/snapshot_bcfp_lib.sh` (`cabd_load()`), `data-raw/artifact_record.R` and `data-raw/fwapg_load_capture.sh`. Revise each statement in place (`research/README.md`'s row only if the file's scope moves), date the line per section, and read the new text for host names before it is committed (the file already names hosts in its provenance lines). Stale at the read (2026-12-15, against 98975d2b), each to be corrected and not only re-dated: (a) the bcfishobs row, since `R/lnk_stamp.R` sets `bcfishobs_sha` to `NA` (#451 retired it); (b) the bcfishpass row, which does not name `bcfp_date_completed` (0.82.0, #446); (c) the snapshot-primitives row, which gives the `api` inputs "load time and row count only" while `R/lnk_artifact.R` records a `content_md5` for them (#465) and runs copy it as `artifact_content_md5`; (d) the FWA row, since #270's wrapper `data-raw/fwapg_load_capture.sh` shipped in 0.82.0 and has not yet run against a real load; (e) the Related list, since #273's change detection shipped in `R/lnk_preflight_vintage.R`; (f) the line saying `R/lnk_pipeline_break.R` still carries `fwa_obstacles_sp`, which it no longer does; (g) the fork table and the two claims under it ("zero local commits", and `fwapg_sha` resolving upstream because the fork is 0-ahead): list each fork's branches and the base branch of its pull requests, and compare the branch link's builds check out as well as the default branch. At the read each default branch was level with its upstream (fwapg `main` 0 ahead and 1 behind, where the file says 5 behind; `gh api repos/smnorris/bcfishobs/compare/main...NewGraphEnvironment:bcfishobs:master` read identical), while fwapg's `newgraph`, the base branch of all 22 of its closed pull requests, read 313 ahead and 1 behind upstream `main`, and bcfishobs's `nge-setup` 4 ahead: so the two claims are re-tested against the checked-out branch, not re-dated. No gate: the file says what the code does, and nothing in it decides a rule. Done when (a) to (g) are each corrected and the research check reads the file `OK`. No open move touches either file (moves 17 and 40 edit other files under `research/`).

**Touches:** `research/upstream_input_provenance.md`, `research/README.md` (its row only if the file's scope moves)

**Decided at the gate:** nothing; the batch has no gate.

| issue | title |
|---|---|
| #623 | Re-verify `research/upstream_input_provenance.md` |
```

### The placed count

The frozen set is 30 open issues (`findings.md`, "Frozen set"): 6 move umbrellas (#500, #502, #537, #608,
#617, #622), 9 batched (#491, #490, #510, #201, #83, #603, #611, #615, and #623 this pass), 5 singles (#203,
#366, #224, #332, #270), 9 on tracks (speed: #377, #410, #411, #418, #487, #616; provenance: #466; publish:
#540, #577), none closed or transferred, and #625, this pass, named on its `**Verified:**` line (exempt by
number). None was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass (after the owner's go)

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to
  `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is
  missing or empty
- [x] `/backlog-sweep` step 5 (re-list against the frozen set; apply each `GO-CLOSED`, leave each
  `GO-NEW`), then apply `findings.md`'s "Edits to `planning/backlog.md`" with `#99901` replaced by the
  umbrella's number once step 7 files it, and the coverage check with `SWEEP_ISSUE=625`
- [x] `/backlog-sweep` step 6: draft `umbrella_42.md` from the body above, `UMBRELLAS=1`, and the scan of
  `planning/backlog.md` and the draft
- [x] Step 7: file the umbrella (title and body above, `--body-file`), write its number into the Moves
  row, the Order row and batch 56's carry line, run the tick check, the lanes and the model check; no
  closure to comment
- [x] Step 8 on this branch, never the default branch
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #625` outside any code span

## Validation

- [x] Coverage: every frozen issue placed but #625
- [x] Tick check: every open move ticks cleanly on a copy
- [x] Lanes: move 42 `FREE` with every open move; no new `CLASH`
- [x] Public scan clean on `planning/backlog.md` and the umbrella draft
- [ ] `/code-check` clean
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
