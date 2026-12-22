# Task: Backlog sweep 2026-12-22 (#655)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The build then writes `planning/backlog.md`, files the umbrella issues, and opens one pull request that closes this issue when it merges.

Sweep: 2 moves, 2 batches, 0 closures, 24/24 placed

## Decided at the gate

- No plan gate in this pane: drafted for the coordinator's plan gate, which passes a sweep plan whose `Sweep:` line counts 0 closures as it passes any clean plan.
- #631 gets a move of its own (move 48, batch 63). It was batch 59 of move 44, which merged without it: at that move's plan gate (2026-12-19) the owner made it a pull request of its own. It may not go back into move 44, and no open move (15, 17, 25) touches its files.
- #654 gets a move of its own (move 49, batch 64), `**waiting**` on the first fresh release after v0.61.3 that exports the three functions. A mechanism, decided here: folding it into move 48 would hold the roll-up on fresh's release.
- Move 17 waits on neither move 48 nor 49: nothing its runs build needs either. Each voids the pre-run gate's record (48 through `data-raw/pretest_inputs.csv`, 49 through the pin), so each merges before that gate or after the runs, which both batches say.
- The flagged research file `research/access_columns.md` (age) gets an issue, filed at step 7 and left for the next pass to place, as the sweep's rule has it. The 2026-05-11 parity record (sections) gets none: a dated historical record move 24 left as it is, as every pass since has recorded.
- Models: move 48 `opus` (multi-file code with design choices in the manifest and the publish), move 49 `sonnet` (well specified, tests in place).

## The report

**Read:** 24 open issues (the frozen set, `findings.md`). Two were placed nowhere: #631 and #654, both read in full with their comments (none). #655 is this pass's own issue, named on the `**Verified:**` line. The other 21 are placed: moves 15, 17 and 25 with their umbrellas and members (#500, #491, #502, #490, #510, #537, #201, #83), the singles (#203, #224, #270, #332, #366), and the tracks line (#377, #410, #411, #418, #466, #487, #540, #577).

**Proposed closures:** none. No open issue is done, superseded or disproved. The outside waits stand on 2026-12-22: crate's table snapshot contract (move 15), fwapg's decision on the default downstream walk (#366), fresh's move giving `id_segment` its identity at assignment (#203), the owner's read of the dam issue's draft (move 25).

**Premises against `origin/main` (c5acfc0f, link 0.114.1):**

- #631: nothing publishes a roll-up; `lnk_rollup_wsg()` and `lnk_compare_rollup()` compute one in a session. What it waited on is in: the parts carry `mapping_code_barrier` since 0.114.0. The three schemas (`zz638_default`, `zz638_default_tuned`, `zz638_default_tuned_xing`) and the trial root it is checked against still exist on the host that built them.
- #654: the three `getFromNamespace()` calls on fresh are where the issue says. fresh's exported forms are in an open pull request and in no release; v0.61.3, link's pin, is the latest. Its files beyond the issue's own list: `research/habitat_validation.md` and the RUNBOOK's validator and near-river passages name the internals, and `dictionary_species_modelled.csv` cites lines of `R/lnk_config.R` that a changed line count there moves. The pull request moves no line another dictionary cites correctly today; some fresh-side line references in the dictionaries were already stale and no test reads them, which is not #654's work.

**The moves and their batches:**

| move | batches | state | lane | waits on | model |
|---|---|---|---|---|---|
| 48 | 63: a roll-up table beside the tiles (#631) | open: start here | T | — | opus |
| 49 | 64: fresh's exports in place of the three internals (#654) | waiting on fresh's release | U | — | sonnet |

Batch 63's gate is the publish to the trial prefix, on the owner's word; headless `—`. Batch 64 has no gate; headless `likely`. Touches, done-when and why here are in the append (`findings.md`).

**Changed in existing text:** the tracks paragraph's words on #540: the two issues its body waits on (#480, #531) are closed. No existing row's `waits on` or model changes.

**Ranked top three:** move 48 (the only move free to start; the schemas and root it is checked against are scratch, droppable on the owner's word, so keep them until it merges); move 49 (minutes of work once fresh releases, and best before move 17's gate); move 17 (every move it waited on is merged, so it needs only the operator's word). No recurrence moves an issue up.

**Lanes the pass makes:** one new clash, `CLASH 48 49: RUNBOOK.md · UNORDERED`. Neither needs the other's merged code, so neither waits; the second to merge brings main in. No older Touches line is narrowed.

**Research issue, filed at step 7** (title ``Re-verify `research/access_columns.md` ``):

```markdown
**If we do it:** `research/access_columns.md` says which column answers "is this segment accessible" as the code and the persisted schemas stand, with a current `**Verified:**` date. **If we never do:** it keeps telling a reader that `fresh_default` is not settled and that a tolerance in fresh is coming, and every backlog pass flags it.

The research check flags it on `age`: its `**Verified:**` line reads 2026-10-20, more than 60 days ago (`research_check.sh`, 2026-12-22; 1,445 words). Stale at the read, against `origin/main` (c5acfc0f):

- "Which schemas are settled" lists `fresh_default` as not settled; it was rebuilt province-wide on 2026-10-23 and again on 2026-11-03, each run ending in a recompute.
- "A fresh-side tolerance" for the near-equal case points at an issue fresh closed on 2026-12-03 as not planned.
- The lift thresholds: it gives 5 records for grayling and kokanee; `default`'s `parameters_fresh.csv` holds 2 for both. Its conclusion that grayling's 1 to 3 records leave ELKR, BULL and TURN genuinely blocked needs a re-read at 2.

Re-read each section against `R/lnk_habitat_gate.R`, `R/lnk_barrier_overrides.R`, `R/lnk_pipeline_access.R` and RUNBOOK §3 and §5, keep the 2026-10 measurements as dated measurements, correct what moved, and date the line.
```

**Placed count:** 24 frozen; 21 placed before this pass, #631 and #654 batched here, #655 the pass's own. #631 is the one left open in a ticked batch (59).

**Public repo:** the file and the umbrella bodies are scanned before writing.

**The umbrellas, as step 7 files them.** Title `Backlog move 48: A roll-up table beside the tiles`:

```markdown
**If we do it:** a map page or report reads kilometres of spawning and rearing per species, by access, barrier token, config and barrier scenario, from one published file beside the tiles. **If we never do:** every page recomputes or copies them from a session, and two pages can disagree.

The batch and its order are in `planning/backlog.md`, move 48. Run `/planning-init <this issue>` to plan it: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 48, and places it nowhere in `planning/backlog.md`.

## Batch 63: A roll-up table beside the tiles

**Why here:** move 44's plan gate made #631 a pull request of its own, and what it waited on (`mapping_code_barrier` in the published parts) shipped in 0.114.0.

**Touches:** <batch 63's Touches line, as in `planning/backlog.md`>

**Decided at the gate:** the owner's three answers of 2026-12-19 are in #631's body (CSV; stream, lake and wetland km split, lake connection lines in rows of their own; a pull request of its own), with its plan. Left for this plan's gate: the publish to the trial prefix, on the owner's word.

**Before it:** the three schemas #630's trial was built in and the root it was published from are what the table is checked against (`data-raw/logs/crossing_rule_630/README.md` names the schemas and the published prefix, which holds the same files as that root), so none is dropped until this merges. Its `data-raw/pretest_inputs.csv` rows void the pre-run gate's record, so it merges before move 17's gate or after its runs; it is not a wait.

**Done when:** the file's sums equal `lnk_rollup_wsg()`'s unrounded `spawning_km`, `rearing_km` and `rearing_lake_connection_km` on each of the trial's three configs, its precision stated; the manifest lists it with its source parts' md5s, and `lnk_catalog()` lists it; an export of a config it covers drops it; PUBLISH refuses a stale or dirty one; it is read back from the trial prefix.

| issue | title |
|---|---|
| #631 | Publish a roll-up table beside the tiles: km of spawning and rearing per species, by access class, config and barrier scenario |
```

Title `Backlog move 49: fresh's exports in place of the three internals (waiting)`:

```markdown
**If we do it:** link calls fresh through its exported, documented functions alone. **If we never do:** link keeps taking three fresh internals with `getFromNamespace()`, held in place by a contract test in fresh and a list in link's preflight.

The batch and its order are in `planning/backlog.md`, move 49. **Waiting** on the first fresh release after v0.61.3 that exports `frs_habitat_models()`, `frs_near_river_specs()` and `frs_sql_num()`. Then run `/planning-init <this issue>` to plan it: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 49, and places it nowhere in `planning/backlog.md`.

## Batch 64: fresh's exports in place of the three internals

**Why here:** one pin bump and three call sites. fresh keeps the internals until link has moved, so nothing breaks while this waits, and fresh retires them once it merges.

**Touches:** <batch 64's Touches line, as in `planning/backlog.md`>

**Decided at the gate:** nothing to decide. No output moves from the exports: each returns the internal's own value; the plan reads that release's other changes under fresh's `R/` before saying so of the pin. The pin voids the pre-run gate's record, so this merges before move 17's gate or after its runs; it is not a wait.

**Done when:** no `getFromNamespace()` call on fresh is left in `R/`; the preflight passes with no internals listed and still fails on a fresh without the exports; the suite passes at the new pin.

| issue | title |
|---|---|
| #654 | Call fresh's exports in place of the three internals taken with getFromNamespace() |
```

## Phase 1: write the pass, file the umbrellas, open the PR

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is missing or empty
- [x] `/backlog-sweep` step 5 (re-list against the frozen set; read the fresh release list again, and where the exports are released write move 49 `open`, drop "(waiting)" from its umbrella's title, the "**Waiting** on" sentence and "while this waits" from its body, and correct the `**Verified:**` clause that says they are in no release; the append from `findings.md`: the `**Verified:**` block, the two Moves rows, the two `## Order` rows, the two batch sections before `## Singles`, the tracks edit; then the coverage check with `SWEEP_ISSUE=655`), then step 6 (`UMBRELLAS=2`, the scan)
- [x] Step 7: file the two umbrellas and the research issue (titles and bodies above, each Touches line copied in from the file), write the umbrella numbers into the Moves rows, the `## Order` rows and the carry lines, run the tick check, `lanes` and the model check; no closures to comment
- [x] Step 8 on this branch, never the default branch
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #655` outside any code span, and saying that the schemas and root #630's trial was built in stay until move 48 merges, and that nothing opens move 49 by itself: the next sweep, or a hand edit, does once fresh has released

## Validation

- [ ] Tests pass (no code changes; the tick check and coverage check stand in)
- [ ] `/code-check` clean (once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

Proof: step 5's coverage check reads every frozen issue placed; step 7's tick check ticks every open move on a copy; `lanes` prints only the `RUNBOOK.md` clash of moves 48 and 49; step 6's scan reads clean. All four were run on the draft in this session with stand-in umbrella numbers, and read so.
