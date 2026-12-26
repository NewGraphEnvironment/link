# Findings — Backlog sweep 2026-12-26 (#682)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## The append

`planning/active/backlog.patch` is the whole pass against `planning/backlog.md` at 97c007d5, made with 990 as a stand-in for the umbrella's number (`#990` in seven lines: the Moves row, three `## Order` rows and three carry lines). Apply it with `git apply --3way planning/active/backlog.patch`, then write the real number in place of `#990` once the umbrella is filed. What it changes:

- a `**Verified:**` block for this pass, before "How to use this file"
- move 52's row, three `## Order` rows, and sections 69, 70 and 71
- move 25's state cell: the map's target-group build has landed, its grades and layers have not
- the tracks line: #540 closed; #332 moves here from `## Singles`; #577's wait on an export carrying `access` is met
- batch 25: move 51 has merged, and how move 52 sits against the pre-run gate
- batch 34: rewritten for #678, with the files its phases reach and a `Members:` sentence that names only #678
- `## Closed and transferred`: #540, #201 and #83

## Issue bodies to edit in step 7

`U` is the umbrella's number. Each old string was found once in its body on 2026-12-26.

**#502**

- old: `Waiting on the operator's word for the runs, and on move 51. Every other move named below had merged by 2026-12-22, and`
  new: `Waiting on the operator's word for the runs. Every move named below but move 52 had merged by 2026-12-25, and`
- old: `which moves the `acc` token of `default` and the bundles that extend it), so the builds carry it.`
  new: the same, then ` It merged on 2026-12-25 (PR #679). The 2026-12-26 pass (#682) adds nothing to wait on: move 52 (#U) merges before this move's pre-run gate or after its runs if it edits `R/lnk_discharge.R`, which the gate watches, and without its #681 the `default_mad` build needs a planner setting to export.`

**#537**

- old: `until the habitat review map is out (its target-group build is #540): this move`
  new: `until the habitat review map is out (its target-group build, #540, landed on 2026-12-26; its grades and layers are to come): this move`
- old: `**Why here:** one issue, #678, replaced both before any code.`
  new: `**Why here:** one issue, #678, which replaced #201 and #83 before any code.`
- old: `**Touches:** `R/lnk_barriers_unify.R`.`
  new: the Touches line of batch 34 in `planning/backlog.md`, followed by `. The list is a start: the plan searches again for every reader of what it changes.`

**#577**

- old: `- An export that carries `access`. The published root (exported 2026-11-14) predates it. #502's provincial builds, or the next scheduled run, would carry it.`
  new: `- An export that carries `access`: met. The published root's `default` was exported again on 2026-12-25 (241 groups, link 0.115.3) and carries it.`
- old: `is such a host for the 2026-11-14 root.`
  new: `is such a host for the published `default` (2026-12-25).`

**#332**, at the end of the body:

```markdown
## Decisions

- 2026-11-29, in NewGraphEnvironment/knowledge#301: the review map's habitat layer is GeoParquet, not GeoPackage. It covers the target groups (MORR, BULK, PINE and SETN since 2026-12-24), its lines are cut from the Freshwater Atlas at each segment's measures, and it carries each key's status and grade. It goes to a private working path that each build overwrites.
- It waits on NewGraphEnvironment/knowledge#302, which writes the grades and will put their path and columns here. The build it reads is `default_tuned_parent` (#540, link 0.117.0).
- Whether the desktop GeoPackage above is still wanted is for this issue's plan.
```

## The umbrella, as it will be filed

Title: `Backlog move 52: Filled-discharge exports, test schemas named per run, and remote drops that report failure`

````markdown
**If we do it:** a bundle that fills discharge exports in seconds per group on any query plan, two runs of link's test suite can share a database, and `state_clean.sh` ends in an error when a remote drop fails. **If we never do:** such an export can sit for hours unless a planner setting is known, a shared database reads as test regressions, and a failed remote drop prints as `dropped`.

The batches and their order are in `planning/backlog.md`, move 52. Run `/planning-init <this issue>` to plan it: one phase per batch, one PR.

When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 52, and places it nowhere in `planning/backlog.md`.

## Batch 69: The export reads filled discharge once per group

**Why here:** first in the move, because its proof reads `fresh_default_tuned`, a build due to be dropped once the review map's grades are done.

**Touches:** `R/lnk_scenario_export.R`, `R/lnk_discharge.R`, `tests/testthat/test-lnk_scenario_export.R`, `tests/testthat/test-lnk_discharge.R`, `RUNBOOK.md`, `CLAUDE.md`, a new `data-raw/logs/export_discharge_681/`

**Decided at the gate:** nothing to decide. The export loops species first, then groups, so each group's table is kept for the whole export, told apart by group, source and fill. If the plan edits `R/lnk_discharge.R`, which the pre-run gate watches, the move merges before move 17's gate or after its runs.

**Done when:** the exported rows of two groups, one of them CHWK, are identical before and after; every species of CHWK exports in under 60 s at default planner settings, and so does a group the `streams` statistics do not hold, proved on a scratch copy; `CLAUDE.md` no longer tells a reader to set `random_page_cost`.

| issue | title |
|---|---|
| #681 | `lnk_scenario_export()` can stall on a bundle that fills discharge: read the discharge into a temp table first |

## Batch 70: Live tests name their schemas per run

**Why here:** the suite proves the other two batches, and two sessions sharing a database read its collisions as regressions.

**Touches:** `tests/testthat/setup.R`, a new `tests/testthat/helper-schema.R`, a new `tests/testthat/test-schema_names.R`, and the seventeen live test files batch 70 lists in `planning/backlog.md`

**Decided at the gate:** nothing to decide. Every live test that holds a fixed name uses the helper; a name already made per run may stay. A run meant to be offline still reaches a local database, as #676 reports, but with names made per run it can no longer break another run.

**Done when:** two runs of the live suite at once on one database both pass, and the refusing test fails on a fixed name put back.

| issue | title |
|---|---|
| #676 | Live tests that create schemas under a fixed name break each other when two runs share a database |

## Batch 71: `state_clean.sh` reads a remote drop from what it prints

**Why here:** one script and its test, too small for a move of its own; useful before move 17's host steps, and not a wait.

**Touches:** `data-raw/state_clean.sh`, `tests/testthat/test-state_clean.R`

**Decided at the gate:** nothing to decide. `data-raw/study_area_remote.sh` already judges a remote command by a status the remote side prints. The tests stub `docker` as well as `ssh`, and test the reload on a copy of the script in a temporary tree with a stub `snapshot_bcfp.sh` and `HOME` pointed there, so no test reaches a real database or checkout.

**Done when:** a stub `ssh` that runs its command and always exits 0 makes a failed drop, and a failed reload, end the script non-zero and named by host.

| issue | title |
|---|---|
| #677 | state_clean.sh reports a failed drop as dropped where ssh does not pass exit statuses |
````

## What was checked on the draft

With the stand-in number, 2026-12-26: every open move ticks cleanly on a copy; the coverage read leaves only #682, the pass's own; the member read gives batch 34 only #678 (before, it also read #201 and #83, both closed); no pull request is open. `lanes` prints three pairs, each `UNORDERED` and none a wait: 17 with 52 and 17 with 25 on `CLAUDE.md`; 25 with 52 on `CLAUDE.md`, `RUNBOOK.md` and two test files.

The checks on the issues' claims:

| claim | read |
|---|---|
| #681: the discharge is joined inline per species and group | `R/lnk_scenario_export.R`, `.lnk_export_rows()` and its one caller, which loops species, then drainage, then group |
| #681: only bundles that fill are affected | `discharge_fill: true` in `default_tuned`, `default_mad` and `default_minimal_mad`; `default` has none |
| #681: its slow group is still in a build | `fresh_default_tuned` holds CHWK (8,660 segments) among 49 groups, logged as filled, on wet's discharge |
| #676: which files | sixteen live test files with a fixed schema name, and `test-lnk_load.R`'s fixed tables in `working` |
| #677: how a drop is judged | `data-raw/state_clean.sh`: `wait` on each `ssh`'s pid for the drops, one bare `wait` for step 5 |
| #577: does the published root carry `access` | its manifest, read 2026-12-26: `default`, 241 groups, exported 2026-12-25; the segment columns include `access`; no tiles |

## Frozen set

#203
#224
#270
#332
#366
#377
#410
#411
#418
#466
#487
#490
#491
#500
#502
#510
#537
#577
#676
#677
#678
#681
#682
