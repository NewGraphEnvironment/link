# Task: Backlog sweep 2026-12-18 (#640)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session
runs the sweep's steps 0 to 4 and parks the report as its plan. The plan gate at the resume is the go.

Sweep: 2 moves, 2 batches, 0 closures, 32/32 placed

## Decided at the gate

No plan gate ran in this pane: a coordinator dispatched this `park review`, so the coordinator's plan gate
holds this plan. Decided while planning, as mechanism:

- **#636 and #616 go into one batch (move 45, batch 60).** #616 was on the speed track as KOTL's slow build with
  no cause. Its body now names the statement #636 names, and KOTL is one of the 13 groups that stopped in it, so one
  timed rebuild answers both. It keeps its `track:speed` label; the file's track line says batch 60 places it.
- **Move 17 waits on move 45.** A real dependency: the provincial `default` runs stop in that statement.
- **#635 gets a move of its own (move 46, batch 61).** It shares no file, build or proof with batch 60.
- **Neither joins an open move.** Moves 42, 43 and 44 are each claimed by a running session, and none touches
  these files but for `RUNBOOK.md` and `data-raw/pretest_inputs.csv` (move 44) and the configs `README.md` (move 43).
- **No research issue is proposed.** Of the two files the research check flags, `upstream_input_provenance.md` is
  batch 56's, and the 2026-05-11 parity record is a historical file move 24 left as it is.

## The report

### Proposed closures

None. Both unplaced issues hold on `origin/main` (3c1f97f5), and #616 is placed, not closed: its cause is
narrowed to one statement but not timed.

### The moves and their batches

**Move 45, batch 60: the kokanee spawning step that stops a provincial `default` run.** Members: #636, #616.

- **Gate:** only if the plan would change kokanee's rule instead of fresh's statement, since that moves output.
- **Why here:** one timed rebuild of BABL and KOTL answers both issues, and one fresh release and pin fixes both.
- **What the pass found:** the issue points at the test of each spawning segment against every rearing segment. In
  #608's BABL build kokanee holds 1,176 rearing segments and sockeye 1,276, and sockeye runs the same test in
  a group that built in minutes. Kokanee also runs a clustering and a lake-distance test that sockeye skips
  (`spawn_connected_lake_adjacent` is blank for kokanee, which fresh reads as yes, and `no` for sockeye). Under
  `bcfishpass` sockeye runs them too, and BABL took 70 to 73 min there. Strong evidence, not a timing, so the batch
  times each part before anything is rewritten, and proves the rewrite on sockeye as well.
- **Touches:** `DESCRIPTION`, `R/lnk_preflight_fresh.R`, `inst/extdata/configs/dictionary_parameters_fresh.csv`, `inst/extdata/configs/README.md`, `data-raw/pretest_inputs.csv`, `RUNBOOK.md`, `CLAUDE.md`, a new `data-raw/logs/kokanee_connect_636/`
- **Model:** `opus` (the rubric's default: a SQL rewrite across two repositories with a design choice in it).
- **Headless:** `—` (it has a gate).
- **Other repos:** the statement is fresh's and the same at v0.58.0, v0.60.1 (link's pin) and v0.61.2, so a newer pin
  fixes nothing yet. fresh has an open move on the same step, which may edit the same function.

**Move 46, batch 61: tests that need the source checkout run in CI.** Members: #635.

- **Gate:** none. Where the job lives (link's workflow or an input of the shared one) is a mechanism.
- **Why here:** one workflow job, proved by one wrong line number failing it. On `main`'s run of 2026-12-18, 380 of 618
  skips were for a source file the built package does not hold.
- **Touches:** `.github/workflows/R-CMD-check.yaml`
- **Model:** `sonnet` (the rubric's "well-specified work with tests in place").
- **Headless:** likely (gate `—`).
- **Other repos:** two open issues on the shared check workflow, on setup time and on skipping tests for
  article-only pushes; neither adds a checkout job.

### Ranked top three

1. **Move 45** (#636, #616): the one recurrence in the list. A slow build was seen in KOTL, then the step in BABL, then
   it stopped 13 groups of a provincial run, and move 17 cannot finish `default` until it is fixed.
2. **Move 46** (#635): a red `main` has already read green once; small, and likely headless.
3. **Move 44** (#638, already claimed): the crossing-rule scenario, whose plan gate holds the owner's decisions.

Move 17 still waits on the operator's word, and now on move 45; moves 15 and 25 on their outside checks.

### The lanes the pass makes

Three new pairs, from `backlog_moves.sh lanes` over the draft; no `UNKNOWN`:

- `CLASH 17 45: CLAUDE.md`, ordered (17 waits on 45).
- `CLASH 43 45: inst/extdata/configs/README.md`, `UNORDERED`.
- `CLASH 44 45: RUNBOOK.md data-raw/pretest_inputs.csv`, `UNORDERED`.

The last two are shared files only: both moves run, and whichever merges second brings `main` in.

Moves 45 and 46 take lanes Q and R. One existing row's `waits on` changes: move 17 gains 45. No older batch's
Touches line is narrowed.

### Research issues

None new.

### The umbrellas, as step 7 files them

Title: `Backlog move 45: The kokanee spawning step that stops a provincial default run`

Body:

```markdown
**If we do it:** the `default` bundle builds BABL, KOTL and the other kokanee groups in minutes again, and a provincial run of `default` finishes under its statement bound. **If we never do:** BABL takes about two hours, and a provincial run loses the groups that hit the bound (13 on 2026-12-16) and publishes nothing.

This is move 45 of `planning/backlog.md` (#640's pass). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 45, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 60: The kokanee spawning step that stops a provincial `default` run

**Why here:** #636 (BABL under `default` takes about two hours since kokanee returned with #553, against 5.7 to 6.9 min before, and a provincial run on 2026-12-16 with a 60 min statement bound lost 13 groups, each in `INSERT INTO pg_temp.frs_qual_spawn_ko`, in fresh's `.frs_connected_waterbody()`) and #616 (KOTL's build took about five times as long with kokanee, the cause not measured; KOTL is one of the 13). Time the step first, on a quiet database, on BABL, KOTL and one kokanee group that finished: each part of that statement on its own (the test of each spawning segment against every rearing segment, the clustering, and the distance from each cluster to every lake polygon), at kokanee's inputs and at sockeye's. Kokanee takes the last two parts and sockeye does not, because `default`'s `dimensions.csv` leaves `spawn_connected_lake_adjacent` blank for kokanee and fresh reads blank as yes. Sockeye takes them under `bcfishpass`, where BABL took 70 to 73 min and SHUL 44 to 46, against 5.7 to 6.9 for BABL under `default` before kokanee returned (`data-raw/logs/known_habitat_573/`, `data-raw/logs/snap_tie_478/`), so those parts are the likely cause and sockeye there is a second case to time. The bundles differ in other ways too, so it is not proof. The fix is fresh's, the statement rewritten to return the same segments, as a pull request there from a branch, with the timings, under fresh's own merge gate; then link pins the release that carries it, which moves the `R/frs_habitat.R` line references in `dictionary_parameters_fresh.csv` (no test reads them). fresh has an open move on the same step (`repo:NewGraphEnvironment/fresh is:open connected`), so read it before writing the pull request. Should fresh's release not be out when the rest is ready, the build stops with its work pushed and the move `**waiting** on` that release: merging without the pin would tick this move and free move 17 with the step still slow. Setting kokanee's cell to `no` would also skip the two parts, and would credit spawning above a lake that does not touch it, as `default` already does for sockeye, so it changes output and goes to the owner only if the plan would take it. Done when: each part's minutes are recorded for the three groups, with the statement's share of KOTL's extra minutes (#616's question); the rewritten statement gives the same spawning flags as the old one in each, and for sockeye in BABL and SHUL under `bcfishpass`; BABL and KOTL each build under `default`, alone on a quiet database, within twice their minutes before kokanee (BABL 5.7 to 6.9, KOTL 4.8); and the other 11 groups the 2026-12-16 run lost are built or named with their time. KOTL's whole build took 24.7 min in #553 and this one statement passed 60 in that run, so building inside the bound here would prove nothing. Move 17's provincial `default` runs wait on it.

**Touches:** `DESCRIPTION`, `R/lnk_preflight_fresh.R`, `inst/extdata/configs/dictionary_parameters_fresh.csv`, `inst/extdata/configs/README.md`, `data-raw/pretest_inputs.csv`, `RUNBOOK.md`, `CLAUDE.md`, a new `data-raw/logs/kokanee_connect_636/`

**Decided at the gate:** nothing, unless the plan would change kokanee's rule rather than fresh's statement. That changes output, so the plan asks the owner whether kokanee keeps the test that spawning above a rearing lake touches the lake, which `default` already dropped for sockeye.

| issue | title |
|---|---|
| #636 | BABL under `default` takes about two hours: the kokanee connected-waterbody spawning step |
| #616 | KOTL's default build took about five times longer with kokanee modelled; cause not measured |
```

Title: `Backlog move 46: Tests that need the source checkout run in CI`

Body:

```markdown
**If we do it:** a test that reads the source checkout fails in CI when it breaks, so `main` cannot be red without anyone seeing it. **If we never do:** those tests run only when someone runs the suite from a checkout, and a merge that breaks one reads green until then, as #622's did.

This is move 46 of `planning/backlog.md` (#640's pass). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 46, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 61: Tests that need the source checkout run in CI

**Why here:** #635 (a test that reads `R/`, `data-raw/` or the git history skips under `R CMD check`, which tests the built package, so #622's merge left `test-dictionaries.R` failing on `main` while CI read green). On `main`'s run of 2026-12-18, 380 of the 618 skips were for a missing source file. The change adds a job that runs the suite from the checkout (`devtools::test()`), with the live database tests still skipping, beside the shared check job in link's own workflow; an input of the shared workflow is the alternative, which every package calling it would carry, and a mechanism the plan decides and names. The checkout needs the whole git history, because the vocabulary's append-only test reads `origin/main`. The plan measures how long the job takes, and whether any of the 380 fails or still skips on the runner (they have run on our own machines only). A test that fails there is fixed or given a skip that says why, and the plan adds its file to the Touches line. Some start `Rscript` on a `data-raw/` script, which can load the installed link, so the plan checks whether the job must install it. Naming dictionary lines by function rather than number, the issue's other option, removes one failure and not the class, so it is not this batch. Done when: a wrong `R/` line number in `dictionary_presence_groups.csv`, put in and taken out again, fails CI on the pull request; the job's log shows no skip for a file this repository holds, and every other skip not for a database is listed with its reason; and the job's minutes are in the workflow's header comment.

**Touches:** `.github/workflows/R-CMD-check.yaml`

**Decided at the gate:** nothing; the batch has no gate.

| issue | title |
|---|---|
| #635 | Tests that need the source checkout never run in CI, so main can fail them unseen |
```

### The placed count

The frozen set is 32 open issues (`findings.md`, "Frozen set"): 6 move umbrellas (#500, #502, #537, #627, #637,
#638), 12 batched (#491, #490, #510, #201, #83, #623, #626, #630, #631, and #635, #636 and #616 this pass), 5
singles (#203, #366, #224, #332, #270), 8 on tracks (speed: #377, #410, #411, #418, #487; provenance: #466;
habitat map: #540, #577), none closed or transferred, and #640, this pass, named on its `**Verified:**` line
(exempt by number). None was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass (after the go)

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to
  `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is
  missing or empty
- [x] `/backlog-sweep` step 5 (re-list against the frozen set; apply each `GO-CLOSED`, leave each `GO-NEW`),
  then apply `findings.md`'s "Edits to `planning/backlog.md`", with `#9045` and `#9046` replaced by the
  umbrellas' numbers once step 7 files them, and the coverage check with `SWEEP_ISSUE=640`
- [x] `/backlog-sweep` step 6: draft `umbrella_45.md` and `umbrella_46.md` from the bodies above, `UMBRELLAS=2`,
  and the scan of `planning/backlog.md` and both drafts
- [x] Step 7: file the umbrellas (titles and bodies above, `--body-file`), write their numbers into the Moves
  rows, the Order rows and batches 60 and 61's carry lines, add move 45 to the waits in #502's body, run the tick check, the lanes and the model check;
  no closure to comment
- [x] Step 8 on this branch, never the default branch
- [x] `/code-check` after the last edit to `planning/backlog.md` (branch mode, 4 rounds, ended by enumeration)
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #640` outside any code span

## Validation

- [x] Coverage: every frozen issue placed but #640
- [x] Tick check: every open move ticks cleanly on a copy
- [x] Lanes: only the three `CLASH` pairs above are new, and no `UNKNOWN`
- [x] Public scan clean on `planning/backlog.md` and both umbrella drafts
- [x] `/code-check` clean (rounds 3 and 4 each fixed one skip-cause sentence; `review-verdict.md`)
- [x] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
