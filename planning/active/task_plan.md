# Task: Backlog sweep 2026-12-03 (#570)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep run as planned work: this plan session ran `/backlog-sweep` steps 0 to 4 and parks the report as its plan. The owner's yes to the report is the go. The build writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment.

## Decided at the gate

- No plan gate in this pane (2026-12-03): a running coordinator dispatched this park, so its plan gate holds the plan for the owner, and the owner's yes to the report below is the go. The coordinator's plan gate never passes a sweep plan on its own.
- Mechanism, decided in the plan (one line of why each):
  - Move 31 pins fresh v0.58.0, falling back to v0.57.3 if a persisted digest moves: nothing 0.58.0 changed reaches a link call (the Plan review traced every `fresh::` call and the four internals), and `lnk_agg_pts` already makes fresh 0.57.2's segment pick, so no per-crossing row should move; the move measures it.
  - Move 32 waits on move 31 as well as on the owner: both edit `RUNBOOK.md` and `CLAUDE.md`, and the pin move is the one ready now.
  - Move 17's Touches line is narrowed from `data-raw/logs/` to the paths its runs write: the directory claimed every evidence folder and made both new moves clash with a move that waits on the operator. The build edits #502's body to match, since its plan session reads the body.
  - #548 is recorded under "Closed and transferred" as deleted: it vanished (HTTP 410) between this pass's two listings, and the tracks line no longer names it.
  - No research issue for `research/provincial_parity_2026_05_11.md` (flagged on sections): a historical record, left as it is by move 24 and by the last three passes.
- The first message carried no launch context block.

## The report

Sweep: 2 moves, 2 batches, 0 closures, 44/44 placed

Read: the two open issues the file did not place, #564 and #542 (left open by move 28's merge for its first row), with their comments (none). 45 open at the first listing, 44 at the re-list: #548 was deleted in between. Premises checked against `origin/main` at 143ab167 (link 0.103.0).

### Proposed closures

None. #542's one open ask (the first row) waits on the owner; #564's ask (drop the restriction) is ready now that fresh has released the fix it waits on.

### Moves and batches

**Move 31 (new, open: start here), batch 41: fresh 0.58.0, and the aggregate's own segment pick.** Member #564. Model: `opus` (the default: a pin bump measured by before-and-after digests on a few groups in a scratch library, as every earlier pin move was). Why here: one fresh pin, and the pin carries the fix #564 waits on. fresh v0.57.2 (2026-12-02) makes `frs_aggregate()` place each point on one segment, by the pick `lnk_agg_pts` already makes (highest start, then lowest id), so dropping link's restriction should move no per-crossing row; a moved row is a defect to find. v0.57.3 is documentation only; v0.58.0 (2026-12-03) returns 2D geometry from fresh's readers, makes the scratch schema settable (`options(fresh.schema_working)`, default `working`) and adds `frs_db_query(params)`; none of it reaches a link call. The pre-run gate is owed after the merge, before the next provincial run. Gate: `—`. Headless: `likely`.

**Move 32 (new, waiting on the owner's date, place, observer and method for the Duncan cutthroat sighting), batch 42: the first link-owned observation.** Member #542. Model: `sonnet` (well-specified: one reviewed row in a table whose shape PR #569 settled, its checksums re-recorded with `data-raw/regen_provenance.R`, `data-raw/observations_link_check.R` run on it, then the presence check into a new `data-raw/logs/presence_check_542/` so the dated record in `presence_check_402/` stays, and DUNC CT's tracker story edited by hand, since the check leaves decided rows alone). Why here: one row and one presence check, once the owner gives the sighting's details. The row moves the whole `default` family's `config_hash`, so move 17 waits on it (an open decision below). Waits on move 31 too. Gate: `—` (the owner's details are the waiting condition). Headless: `likely`.

### Ranked top three

1. Move 31: the only open move, and move 17's provincial builds should run at the pinned fresh.
2. Move 32, once the owner gives the details: one row, which the provincial run should read.
3. Move 17, on the operator's word: it pays every re-model owed since 0.82.0, after moves 31 and 32.

### Lanes the pass makes

- `CLASH 31 29` (`RUNBOOK.md`) and `CLASH 32 29` (`config.yaml`, the review tracker, `research/species_presence.md`, `RUNBOOK.md`): move 29 waits on moves 31 and 32. This changes a row the owner already has; move 29 waits on the knowledge repository's kokanee review anyway, so nothing it could start is held.
- `CLASH 31 32` (`RUNBOOK.md`, `CLAUDE.md`): move 32 waits on move 31.
- `CLASH 17 31` and `CLASH 17 32` (`CLAUDE.md`): move 17's `waits on` gains 31 (the pin before the provincial builds, as moves 18 and 21 were) and 32 (the row before the run that reads it; open decision 1).
- Move 17's Touches line, narrowed: `research/study_area_run.md`, `data-raw/logs/study_area_run/`, `data-raw/logs/host_speeds.tsv`, `data-raw/logs/build_minutes.csv`, `data-raw/logs/host_speeds_history.tsv`, `data-raw/logs/pretest/`, a new `data-raw/logs/hosts_ready_510/`, a new `data-raw/logs/default_run_502/`, a new `data-raw/logs/streams_parent_502/`, `CLAUDE.md`.
- After these, `lanes` over the draft prints six clashes, each between two moves one of which already waits on the other.

### Research issues

None proposed (see "Decided at the gate").

### Umbrella drafts

**Move 31.** Title: `Backlog move 31: fresh 0.58.0, and lnk_aggregate() without its own segment pick`. Label: `umbrella`. Body:

```markdown
**If we do it:** link runs at fresh's latest release, whose `frs_aggregate()` places each point on one segment itself, so `lnk_aggregate()` drops its own fix for the double count, and move 17's provincial builds run at the pinned fresh. **If we never do:** link stays on fresh 0.57.0, `lnk_aggregate()` keeps a restriction fresh now makes redundant, and the next fresh pin carries a larger jump.

Backlog move 31 in `planning/backlog.md`. Run `/planning-init <this issue>`: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 31.

## Batch 41: fresh 0.58.0, and the aggregate's own segment pick

**Why here:** one fresh pin, and the pin carries the fix #564 waits on. fresh v0.57.2 makes `frs_aggregate()` place each point on one segment, with the pick `lnk_aggregate()` already makes (the highest start, then the lowest id), so dropping link's restriction should move no per-crossing row. v0.57.3 changes documentation only; v0.58.0 returns 2D geometry from fresh's readers, makes the scratch schema settable through `options(fresh.schema_working)` and adds `frs_db_query(params)`; none of it reaches a link call.
**Touches:** `DESCRIPTION`, `R/lnk_aggregate.R`, `tests/testthat/test-lnk_aggregate.R`, `R/lnk_preflight_fresh.R`, `tests/testthat/test-lnk_preflight_fresh.R`, `RUNBOOK.md`, `CLAUDE.md`, `NEWS.md`, a new `data-raw/logs/fresh_pin_564/`
**Decided at the gate:** pin v0.58.0 unless a persisted digest moves, then v0.57.3; a per-crossing row that moves is a defect to find. Keep the overlap test as the guard on fresh's resolution. The pre-run gate is owed after the merge, before the next provincial run. Moves 17, 29 and 32 wait on this move.

| issue | title |
|---|---|
| #564 | Drop lnk_aggregate()'s ref_lfid restriction once fresh resolves the point's segment |
```

**Move 32.** Title: `Backlog move 32: The first link-owned observation, the Duncan cutthroat (waiting)`. Label: `umbrella`. Body:

```markdown
**If we do it:** the Duncan's cutthroat cell rests on a dated record a run reads, the first row of `default`'s own observations table. **If we never do:** the cell is marked present on a sighting written only into the presence tracker's story, which nothing reads.

Backlog move 32 in `planning/backlog.md`, **waiting** on the owner's date, place, observer and method for the Duncan cutthroat sighting. Run `/planning-init <this issue>` once they are in this body: one phase per batch, one PR. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 32.

## Batch 42: The first link-owned observation

**Why here:** one reviewed row of `default`'s `overrides/observations_link.csv` (the owner's snorkel survey, about 15 years ago), placed by line and measure as RUNBOOK §7 "The record rule" says; its checksums re-recorded in `config.yaml` (`data-raw/regen_provenance.R`); `data-raw/observations_link_check.R` run on it; then `data-raw/wsg_species_presence_check.R --out=data-raw/logs/presence_check_542`, and DUNC CT's tracker story edited by hand (the check leaves decided rows alone). PR #569 settled the table's shape, what it feeds and how a source is cited.
**Touches:** `inst/extdata/configs/default/overrides/observations_link.csv`, `inst/extdata/configs/default/config.yaml`, `inst/extdata/configs/default/wsg_species_presence_review.csv`, `research/species_presence.md`, `RUNBOOK.md`, `CLAUDE.md`, a new `data-raw/logs/presence_check_542/`
**Decided at the gate:** nothing beyond the owner's details. The row moves the whole `default` family's `config_hash`, so move 17 waits on this move and the provincial builds read the row. Waits on move 31 (`RUNBOOK.md`, `CLAUDE.md`); move 29, which shares its files, waits on this move.

| issue | title |
|---|---|
| #542 | A link-owned table of fish observations: our surveys, colleagues' data and the literature |
```

### Placed count

44 frozen: 15 batched (#564 and #542 placed this pass, #542 one a ticked batch left open), 15 singles, 8 on tracks, 5 move umbrellas, 0 closed, and #570, this pass's own issue, named on the `**Verified:**` line. No `GO-` difference yet.

public repo: the file and the umbrella bodies will be scanned before writing.

### Backlog draft (what the build writes into `planning/backlog.md`)

The full draft sits at `$GD/backlog_draft.md` in the planning worktree; a build elsewhere writes these edits into the file on `main`:

1. A new `**Verified:**` paragraph after the 2026-12-02 one: "2026-12-03 against 44 open issues · a read of the two open issues the file did not place (#564, and #542, left open by move 28's merge for its first row) and their comments (none carried any); each premise against `origin/main` (143ab167, link 0.103.0): `R/lnk_aggregate.R` still restricts `ref` to `p.ref_lfid`, the pin is fresh v0.57.0 while fresh v0.57.2 (2026-12-02) resolves each point to one segment and v0.58.0 (2026-12-03) is the latest, and nothing 0.58.0 changed reaches a link call; `overrides/observations_link.csv` ships header only; #548 was deleted between this pass's two listings; the research check (1 file flagged: the 2026-05-11 parity record on sections, a historical file move 24 left as it is) · the pass's own issue, #570 · two umbrellas filed for moves 31 and 32". The file may name fresh's issue as the earlier paragraphs name peer issues.
2. Moves rows before move 29: `| - [ ] 31 | #<u31> | 41: fresh 0.58.0, and `lnk_aggregate()` without its own segment pick (1 issue) | open: start here | I | — | opus |` and `| - [ ] 32 | #<u32> | 42: the first row of link's own observations, the Duncan cutthroat (1 issue) | **waiting** on the owner's date, place, observer and method for the Duncan cutthroat sighting | E | 31 | sonnet |`.
3. Move 29's `waits on`: `12, 23, 26, 27, 28, 31, 32`. Move 17's: `3, 13, 14, 16, 18, 19, 21, 22, 23, 24, 26, 27, 30, 31, 32` (or without 32, by open decision 1).
4. Order rows 41 (`#<u31> | fresh 0.58.0 and the aggregate's segment pick: #564 | 1 | — | likely | one fresh pin and one pre-run gate; the pin carries the fix #564 waits on`) and 42 (`#<u32> | the first link-owned observation: #542 | 1 | — | likely | one reviewed row and one presence check, once the owner gives the sighting's details`).
5. Batch sections `### 41.` and `### 42.` before `## Singles`, each with its carry line, the Touches line of its umbrella, and its umbrella's batch text.
6. Batch 25's Touches line narrowed as under "Lanes".
7. The tracks line drops #548 (both mentions); `## Closed and transferred` gains "#548: deleted between this pass's two listings (2026-12-03); it was the public read of `habitat/` for published builds, on the publish track."

## Open decisions

1. **Does the provincial run (move 17) wait on the Duncan row (move 32)?** The row moves the whole `default` family's `config_hash`, so a provincial build made before it reads as another bundle once it lands, until re-modelled. (a, recommended, drafted) Yes: move 17 waits on move 32, and the owner gives the sighting's date, place, observer and method before or with the word for the provincial runs. (b) No: move 17 can go first, and the row lands after it with the `default` builds reading as another bundle until the next re-model. On (b) the build drops 32 from move 17's `waits on` and swaps the clash the other way (move 32 waits on move 17).
2. **#548 was deleted (HTTP 410) during this pass.** It asked for the public read of `habitat/` for published builds, and `CLAUDE.md`'s tiles status still says the lifecycle exclusion for `tiles/` comes "before #548 opens `habitat/`". (a, recommended) That work lives elsewhere now or is dropped: the build records the deletion only, as drafted. (b) It is still link's: the build files a fresh issue for it and places it on the publish track.

## Build (after the owner's yes)

- [ ] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s frozen set to `$GD/backlog_frozen.txt` when that file is absent
- [ ] `/backlog-sweep` step 5 (re-list against the frozen set, apply each `GO-` difference, write the edits above into `planning/backlog.md` with stand-in umbrella numbers, coverage check with `SWEEP_ISSUE=570`), then step 6 (draft both umbrella bodies after the go stamp, `UMBRELLAS=2`, scan)
- [ ] Step 7: file the two umbrellas (label `umbrella`; move 32's title carries `(waiting)`) with open decision 1's answer applied, write their numbers into the file, tick check, `lanes`, model check; edit #502's body so its batch 25 Touches line matches the narrowed one; no closures to comment
- [ ] Step 8 on this branch, never the default branch
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #570` outside any code span

## Validation

- [ ] Coverage: all 44 frozen issues placed (#570 exempt)
- [ ] Every open move ticks cleanly on a copy
- [ ] The public scan reads `planning/backlog.md` and both umbrella bodies clean
- [ ] `/code-check` clean
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
