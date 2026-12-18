# Task: Backlog sweep 2026-12-17 (#633)

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go.

Sweep: 2 moves, 3 batches, 0 closures, 28/28 placed

## Decided at the gate

No plan gate ran in this pane: a coordinator dispatched this `park review` after the owner's yes, so the
coordinator holds this plan for the owner, whose yes to the report below is the go (the owner's decision of
2026-11-18 on coordinator-dispatched parks). Decided while planning, as mechanism:

- #626 gets a move of its own (move 43, batch 57). It was split from move 41, which has merged, and no open
  move touches its files (`R/lnk_presence.R`, its test and its Rd); a one-function fix shares no build or
  proof with move 42's research re-read or with move 44.
- #630 and #631 go into one move (move 44, batches 58 then 59), not two: both are proved by one trial-prefix
  publish and read-back, both reach the manifest, and #631's access classes are the
  mapping-code column #630 adds to the export. They are placed as a move, not on the habitat-map track: they
  carry no track label, and neither the knowledge repository's habitat-map umbrella nor the Wedzin Kwa
  webmap's umbrella lists them, so as a move a session can start them.
- No research issue is proposed: of the two files the research check flags, `upstream_input_provenance.md`
  already has #623 (batch 56), and the 2026-05-11 parity record is a historical file move 24 left as it is,
  as every pass since has read it.

## The report

### Proposed closures

None. #626's premise holds on `origin/main` (a32f1aa4): `lnk_presence()` still matches `groups` members with a
case-sensitive `intersect()` (`R/lnk_presence.R`), while move 41 folded case only in `is_present()`. #630 and
#631 were filed on 2026-12-16 with nothing built. Every issue the file already placed was placed by the
2026-12-14 and 2026-12-15 passes; their outside waits were re-read today and all still hold (crate's
self-describing table snapshot contract for move 15; fwapg's decision on the default downstream walk for #366;
fresh's move giving `id_segment` its identity at assignment for #203, all open).

### The moves and their batches

**Move 43, batch 57: upper-case codes in `lnk_presence(groups =)`.** Members: #626.

- **Gate:** none. Fold or refuse is a mechanism the plan decides; folding matches `is_present()`. A refusal
  would change behaviour for outside callers, so the plan would put it to the owner and the build would not be
  headless.
- **Why here:** one function, its test and its roxygen; the package's own runs pass lower case (the bundle
  path lower-cases first), so no output and no token moves.
- **Touches:** `R/lnk_presence.R`, `tests/testthat/test-lnk_presence.R`, `man/lnk_presence.Rd`, `inst/extdata/configs/dictionary_presence_groups.csv`, `inst/extdata/configs/README.md`.
- **Model:** `sonnet` (the rubric's "small fixes": a well-specified one-function fix with tests in place).
- **Headless:** likely (gate `—`).
- **Other repos:** nothing open in fresh on `lnk_presence`.

**Move 44, batches 58 and 59: a crossing-rule scenario drawn on the tiles, and a roll-up table beside them.**
Members: #630 (batch 58), #631 (batch 59).

- **Gates (asked at move 44's plan gate):** batch 58: the bundle's name; whether exactly 0.5 m is a barrier; whether our own field assessments still decide over the outlet-drop rule;
  the mapping code's second token as an optional column of the export's v1 contract (a crate release first,
  as `access` was with #423) or a new contract; tiles contract v2 (the v1 contract forbids a column change and `R/lnk_tiles_build.R` pins its fingerprint) unless the owner reverses that rule; the trial-prefix publish, on the
  owner's word. Batch 59: CSV or Parquet; whether lake and wetland km are split out; the function's name.
- **Why here:** the outlet-drop rule is rule rows only (`outlet_drop` is already read from `pscis_assessment`
  by `R/lnk_barrier_rules.R`; `default_tuned` declares no barrier rules of its own, so the new bundle declares
  the whole file). What costs is drawing it: the export's parts carry one long `access` column and the tiles `<sp>_access`, and neither a
  mapping code, so the second token per species becomes a new export column and a tiles field. One pair of
  BULK and MORR builds, one trial publish and one z14 read-back prove both batches; batch 59's access classes
  read batch 58's column, so it follows.
- **Touches:** batch 58: a new `inst/extdata/configs/default_tuned_outlet_drop/` (placeholder name),
  `R/lnk_scenario_export.R`, `R/lnk_tiles_build.R`, `man/lnk_tiles_build.Rd`, a new `inst/extdata/tiles_habitat_v2.yaml`, `R/lnk_publish.R`,
  `data-raw/habitat_publish.R`, `data-raw/pretest_inputs.csv`, `tests/testthat/test-lnk_scenario_export.R`,
  `tests/testthat/test-lnk_tiles_build.R`, `tests/testthat/test-lnk_publish.R`, `tests/testthat/test-lnk_config.R`,
  `tests/testthat/test-lnk_vocabulary.R`, `tests/testthat/test-lnk_barrier_rules.R`,
  `tests/testthat/helper-export.R`, `RUNBOOK.md`, `research/barrier_rules.md`, a new
  `data-raw/logs/crossing_rule_630/`. Batch 59: a new `R/lnk_tiles_rollup.R` (placeholder name) with its test
  and Rd, `NAMESPACE`, `R/lnk_publish.R`, `R/lnk_scenario_export.R` (the manifest writer), `R/lnk_catalog.R` and
  its Rd (the manifest reader), the Rd of every other `@family export` function (`lnk_db_load`, `lnk_downstream_files`, `lnk_downstream_load`, `lnk_scenario_export`, `lnk_tiles_build`, `lnk_tiles_diff_build`), regenerated by roxygen, `tests/testthat/test-lnk_publish.R`, `data-raw/habitat_publish.R`, `data-raw/pretest_inputs.csv`, `RUNBOOK.md`,
  a new `data-raw/logs/tiles_rollup_631/`.
- **Model:** `opus` (the rubric's default: multi-file code with real design choices, across the export, the
  tiles, a new function and the publish driver).
- **Headless:** `—` for both batches (each has a gate).
- **Other repos:** the export's column contract is crate's, so batch 58 may wait on a crate release, decided
  at the plan gate; no open crate issue asks for a mapping-code column (`repo:NewGraphEnvironment/crate is:open
  habitat segment`, `... mapping code`). Nothing open in the knowledge repository or the Wedzin Kwa webmap's
  repository on a crossing-rule scenario or a roll-up table; the webmap's umbrella draws link's tiles and lists
  neither issue.

### Ranked top three

No open issue names a failure that recurred since it was filed. Ranked by what each gives:

1. **Move 44** (#630, #631): filed by the owner on 2026-12-16 for the habitat map; its plan gate holds the
   owner's decisions, so it is the one to start while the owner is reachable.
2. **Move 42** (#627, already open): a research re-read, headless-likely, on its own lane.
3. **Move 43** (#626): one function, headless-likely, on its own lane; runnable beside either.

Move 17 still waits on the operator's word for the provincial runs; moves 15 and 25 on their outside checks.

### The lanes the pass makes

`backlog_moves.sh lanes` over the draft prints no new `CLASH` or `UNKNOWN`: moves 43 and 44 are `FREE` with
each other and with every open or waiting move (15, 17, 25, 42). They take lanes O and P with nothing in
`waits on`. No existing row's `waits on` changes, and no older batch's Touches line is narrowed.

### Research issues

None new (see "Decided at the gate").

### The umbrellas, as step 7 files them

Title: `Backlog move 43: Upper-case codes in \`lnk_presence(groups =)\``

Body:

```markdown
**If we do it:** `lnk_presence(groups =)` reads a group of upper-case species codes as `is_present()` already reads one code, so a hand-built group promotes what it names. **If we never do:** a caller who writes `groups = list(salmon = c("CH", "CM"))` gets no promotion and no warning, and reads a species absent that the group was meant to make present.

This is move 43 of `planning/backlog.md` (#633's pass). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 43, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 57: Upper-case codes in `lnk_presence(groups =)`

**Why here:** #626 (`lnk_presence()` matches each `groups` member to the presence table's species columns with `intersect(groups[[grp_name]], species_cols)`, case-sensitive, so a hand-built group of upper-case codes promotes nothing and raises nothing). Found while planning move 41, which folded case in `is_present()` (PR #629); the bundle path (`.lnk_presence_groups()`) lower-cases first and is not affected. The issue's two options are to fold case or to refuse a member that is not lower case. A mechanism, so the plan decides it and names it; folding matches `is_present()`. Should the plan choose to refuse, an outside caller passing upper-case groups gets an error where it got a silent no-op, so the plan puts that choice to the owner and the build is no longer one to run headless. The package's own runs pass lower case, so no persisted output and no token moves. Done when: a hand-built upper-case group promotes or errors, a test pins it, and the roxygen `groups` bullet says which. No open move touches these files.

**Touches:** `R/lnk_presence.R`, `tests/testthat/test-lnk_presence.R`, `man/lnk_presence.Rd`, `inst/extdata/configs/dictionary_presence_groups.csv`, `inst/extdata/configs/README.md`

**Decided at the gate:** nothing; the batch has no gate.

| issue | title |
|---|---|
| #626 | `lnk_presence(groups =)` ignores upper-case species codes silently |
```

Title: `Backlog move 44: A crossing-rule scenario drawn on the tiles, and a roll-up table beside them`

Body:

```markdown
**If we do it:** a map shows what an outlet-drop rule for assessed crossings changes against the province's PSCIS result on BULK and MORR, in the mapping-code classes bcfishpass writes, and a published table beside the tiles gives every reader the same kilometres of spawning and rearing per species, access class, config and barrier scenario. **If we never do:** the crossing comparison stays as counts in `research/barrier_rules.md`, nothing can draw it, and every map page recomputes or copies its numbers.

This is move 44 of `planning/backlog.md` (#633's pass). Run `/planning-init <this issue>`: its batches are the scope, one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 44, and places it nowhere in `planning/backlog.md`: the next `/backlog-sweep` reads it as unplaced, and folds it into a move other than this one.

## Batch 58: A crossing-rule scenario drawn on the tiles

**Why here:** #630: a config that is `default_tuned` plus barrier-rule rows under which, for an assessed PSCIS crossing, an outlet drop of 0.5 m or more makes it a barrier and less makes it passable, whatever the province's result says; a crossing with no outlet-drop measurement keeps its status, as does every modelled crossing and dam. `outlet_drop` is already a column the rules read from `pscis_assessment` (`R/lnk_barrier_rules.R`), and a rule's `applies_to` scopes it to PSCIS, so the scenario is rule rows and no rule code; `default_tuned` declares no barrier rules of its own, so the new bundle declares the whole file, `default`'s `dam_status` row kept, and its `status_unassessed` and `field_assessment` rows, scoped to PSCIS and modelled crossings together, split so modelled crossings keep them. A crossing rule never changes `access_<sp>`: it moves barrier-below marks, the mapping code's second token (`ASSESSED`, `MODELLED`, `DAM`, `REMEDIATED`, `NONE`) and per-crossing totals, so it should reach no output token (as with #557) and resolve to `default_tuned`'s tokens, which the plan checks. The export's parts carry one long `access` column and the tiles `<sp>_access`, and neither a mapping code, so the tiles need the second token per species: a column added to the export, whose contract is crate's (as `access` was added with #423), and to the tiles contract. Then BULK and MORR built under the new config beside `default_tuned` at one commit, each in its own persist schema, tiles for both published to the trial prefix with a manifest entry, and read back at z14 against their rows as #593 did. `research/barrier_rules.md` measured under `bcfishpass` a related rule on ADMS and BULK (outlet drop above 0.6 m or slope times length above 120): in place of the province's result (kept where both measurements are null) it took BULK's PSCIS crossings from barrier to not on 779 of 1,564; #630's rule is outlet drop alone, at 0.5 m. No open move touches these files.

**Touches:** a new `inst/extdata/configs/default_tuned_outlet_drop/` (the name is the plan gate's), `R/lnk_scenario_export.R`, `R/lnk_tiles_build.R`, `man/lnk_tiles_build.Rd`, a new `inst/extdata/tiles_habitat_v2.yaml`, `R/lnk_publish.R`, `data-raw/habitat_publish.R`, `data-raw/pretest_inputs.csv`, `tests/testthat/test-lnk_scenario_export.R`, `tests/testthat/test-lnk_tiles_build.R`, `tests/testthat/test-lnk_publish.R`, `tests/testthat/test-lnk_config.R`, `tests/testthat/test-lnk_vocabulary.R`, `tests/testthat/test-lnk_barrier_rules.R`, `tests/testthat/helper-export.R`, `RUNBOOK.md`, `research/barrier_rules.md`, a new `data-raw/logs/crossing_rule_630/`

**Decided at the gate:** to be asked at this move's plan gate: the bundle's name; whether a value of exactly 0.5 m is a barrier (the province reads its own class bounds upward); whether our own field assessments still decide over the outlet-drop rule; the mapping code's second token as an optional column of the export's v1 contract (a crate release first) or a new contract; tiles contract v2 (the v1 contract forbids a column change and `R/lnk_tiles_build.R` pins its fingerprint) unless the owner reverses that rule; the trial-prefix publish, on the owner's word.

| issue | title |
|---|---|
| #630 | A crossing-rule scenario under default_tuned: an outlet drop of 0.5 m or more decides an assessed crossing, on BULK and MORR, with tiles |

## Batch 59: A roll-up table beside the tiles

**Why here:** #631: an exported function that writes one roll-up table from the published parts, one row per group, config, barrier scenario, species, habitat (spawning or rearing) and access class, with its km, written beside the tiles with a manifest entry and read back against `lnk_rollup_wsg()` on the same schema; the `default` against `default_tuned` rows first, batch 58's once that scenario is built. Access class is the parts' `access` and the mapping code's second token, which batch 58 adds to the parts, so this batch follows it. It shares batch 58's publish driver, manifest and read-back, so the move pays for one trial publish.

**Touches:** a new `R/lnk_tiles_rollup.R` (the name is the plan gate's), a new `tests/testthat/test-lnk_tiles_rollup.R`, a new `man/lnk_tiles_rollup.Rd`, `NAMESPACE`, `R/lnk_publish.R`, `R/lnk_scenario_export.R`, `R/lnk_catalog.R`, `man/lnk_catalog.Rd`, `man/lnk_db_load.Rd`, `man/lnk_downstream_files.Rd`, `man/lnk_downstream_load.Rd`, `man/lnk_scenario_export.Rd`, `man/lnk_tiles_build.Rd`, `man/lnk_tiles_diff_build.Rd`, `tests/testthat/test-lnk_publish.R`, `data-raw/habitat_publish.R`, `data-raw/pretest_inputs.csv`, `RUNBOOK.md`, a new `data-raw/logs/tiles_rollup_631/`

**Decided at the gate:** to be asked at this move's plan gate: CSV or Parquet; whether lake and wetland km are split out as `lnk_rollup_wsg()` does; the function's name.

| issue | title |
|---|---|
| #631 | Publish a roll-up table beside the tiles: km of spawning and rearing per species, by access class, config and barrier scenario |
```

### The placed count

The frozen set is 28 open issues (`findings.md`, "Frozen set"): 4 move umbrellas (#500, #502, #537, #627),
9 batched (#491, #490, #510, #201, #83, #623, and #626, #630 and #631 this pass), 5 singles (#203, #366,
#224, #332, #270), 9 on tracks (speed: #377, #410, #411, #418, #487, #616; provenance: #466; habitat map:
#540, #577), none closed or transferred, and #633, this pass, named on its `**Verified:**` line (exempt by
number). None was left open in a ticked batch.

public repo: the file and the umbrella bodies will be scanned before writing.

## Phase 1: Write the pass (after the owner's go)

- [x] `/backlog-sweep` step 0 again (`NWO`, `VIS`, `T`); write `findings.md`'s `## Frozen set` to
  `$GD/backlog_frozen.txt` every time, replacing whatever file is there, and refuse when that section is
  missing or empty
- [x] `/backlog-sweep` step 5 (re-list against the frozen set; apply each `GO-CLOSED`, leave each `GO-NEW`),
  then apply `findings.md`'s "Edits to `planning/backlog.md`" with `#9043` and `#9044` replaced by the
  umbrellas' numbers once step 7 files them, and the coverage check with `SWEEP_ISSUE=633`
- [x] `/backlog-sweep` step 6: draft `umbrella_43.md` and `umbrella_44.md` from the bodies above,
  `UMBRELLAS=2`, and the scan of `planning/backlog.md` and both drafts
- [x] Step 7: file the umbrellas (titles and bodies above, `--body-file`), write their numbers into the Moves
  rows, the Order rows and batches 57 to 59's carry lines, run the tick check, the lanes and the model check;
  no closure to comment
- [x] Step 8 on this branch, never the default branch
- [ ] `/code-check` after the last edit to `planning/backlog.md`
- [ ] `/planning-archive`, then `/gh-pr-push`, the PR body carrying `Closes #633` outside any code span

## Validation

- [x] Coverage: every frozen issue placed but #633
- [x] Tick check: every open move ticks cleanly on a copy
- [x] Lanes: moves 43 and 44 `FREE` with every open move; no new `CLASH`
- [x] Public scan clean on `planning/backlog.md` and both umbrella drafts
- [ ] `/code-check` clean
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion
