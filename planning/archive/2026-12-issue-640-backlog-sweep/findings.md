# Findings — Backlog sweep 2026-12-18 (#640)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.

## What was read and measured (2026-12-18, `origin/main` 3c1f97f5)

- **Unplaced:** #635 and #636, no comments on either. #616 was re-read because #636 names it.
- **#635, CI:** `.github/workflows/R-CMD-check.yaml` calls the shared check workflow, which runs `R CMD check` and prints
  the skips. `main`'s latest run printed `FAIL 0 | WARN 6 | SKIP 618 | PASS 5159`, the tests taking 253 s. By reason: 380
  for a missing source file or git checkout, 223 for a database (219, 3 and 1), 7 on CI, 7 for
  tippecanoe, 1 for a locale.
- **#636, the statement:** `git diff v0.60.1 origin/main -- R/frs_habitat.R` in fresh changes five comment lines and no SQL.
  `.frs_connected_waterbody()` fills its table from a CTE that tests spawning segments against rearing segments
  (`EXISTS` over an `OR`), then, where `lake_adjacent` is true, clusters them and tests each cluster's distance
  to the lake polygons.
- **#636, the inputs:** `zz608_main` (link#608's BABL build, kokanee modelled): KO 199 spawning, 1,176 rearing and 15,123
  accessible segments of 32,411; SK 1,355, 1,276 and 14,156. The spawning counts are after the step, so the
  number it read in is not known.
- **#636, the setting:** `default`'s `dimensions.csv` has `spawn_connected_lake_adjacent` blank for KO and `no` for SK;
  `R/lnk_rules_build.R` writes the key only when the cell is filled, and fresh's default is true.
- **#636, the arm, from builds already on record:** `bcfishpass` sets sockeye's `lake_adjacent` true and `default` false. BABL took
  73.2, 71.1 and 70.2 min under `bcfishpass` and 5.7 to 6.9 under `default` before kokanee returned
  (`data-raw/logs/known_habitat_573/`). SHUL took 43.7 and 45.6 min under `bcfishpass`, at least 41 of the 43.7 in
  `INSERT INTO pg_temp.frs_qual_spawn_sk` (`data-raw/logs/snap_tie_478/`). Found by the Plan review, reproduced here.
- **#636, fresh's versions:** the function's text hashes the same at v0.58.0, v0.60.1 and v0.61.2.
- **Outside waits:** crate's snapshot contract, fwapg's downstream-walk decision and fresh's `id_segment` move are all open.
- **Claims:** moves 42, 43 and 44 carry `in-flight`; move 43's branch is parked on origin.

## Edits to `planning/backlog.md`

Applied to a draft on 2026-12-18: lanes, coverage, the tick and the public scan all passed on it. Each anchor occurs
once in the file at 3c1f97f5.

1. Before the line starting "How to use this file: `/backlog-sweep` writes it.", insert:

```markdown
**Verified:** 2026-12-18 against 32 open issues · **Produced by:** a read of the two open issues the file
did not place (#635, #636) and of #616, which #636 names, and their comments (none carried any); each premise
against `origin/main` (3c1f97f5, link 0.112.2): CI runs `R CMD check` alone (`.github/workflows/R-CMD-check.yaml`
calls the shared check workflow), and the latest run on `main` (2026-12-18) skipped 618 tests, 380 of them
because `data-raw/`, `scripts/`, `R/` or the git checkout is not in the built package, the rest for a database
(223), CI itself (7), tippecanoe (7) or a locale (1), so #635 is open; `.frs_connected_waterbody()` in fresh is
the same at v0.58.0, at v0.60.1 (link's pin) and at v0.61.2 (its latest release), so no newer pin changes #636's
statement, and BABL built under `default` in 5.7 to 5.9 min on v0.60.1 before kokanee returned, so the fresh change
is not BABL's cause; in #608's build of BABL (schema `zz608_main`) kokanee holds 1,176 rearing segments against
sockeye's 1,276, so the rearing count does not explain it (the spawning segments each step read in are not known),
while kokanee's blank
`spawn_connected_lake_adjacent` in `default`'s `dimensions.csv` sends it through the clustering and
lake-distance arm that sockeye's `no` skips, which neither issue names; its parts are not timed, but sockeye takes
the same arm under `bcfishpass`, where BABL took 70 to 73 min (`data-raw/logs/known_habitat_573/`) and SHUL's
`INSERT INTO pg_temp.frs_qual_spawn_sk` ran at least 41 of its 43.7 min
(`data-raw/logs/snap_tie_478/before_bcfishpass_SHUL.log`); open work in the
other repositories on these subjects (`repo:NewGraphEnvironment/fresh is:open kokanee`, `... connected`;
`repo:NewGraphEnvironment/knowledge is:open kokanee`; `repo:NewGraphEnvironment/flows is:open tests`): in fresh
an open move on the connectivity step, which edits the same file and may edit the same function, and in flows
two issues on the check's setup time and on skipping tests for article-only pushes; the outside waits re-read:
crate's snapshot contract (move 15), fwapg's decision on the default downstream walk (#366) and fresh's move
giving `id_segment` its identity at assignment (#203), all still open; the research check (2 files flagged:
`upstream_input_provenance.md` on age, placed in batch 56, and the 2026-05-11 parity record on sections, a
historical file move 24 left as it is) · the pass's own issue, #640 · two umbrellas filed, for moves 45 and 46;
#616 leaves the speed track's queue for batch 60; move 17 waits on move 45

```

2. After the Moves row for move 44, insert:

```markdown
| - [ ] 45 | #9045 | 60: the kokanee spawning step that stops a provincial `default` run (2 issues) | open | Q | — | opus |
| - [ ] 46 | #9046 | 61: tests that need the source checkout run in CI (1 issue) | open | R | — | sonnet |
```

3. In the Moves row for move 17, the `waits on` cell ends `34, 39, 40`: make it `34, 39, 40, 45`.

4. In the "Tracks are separate efforts" paragraph, replace

```markdown
#616 (KOTL's `default` build took about five times as long once kokanee was modelled, cause not measured; a step-timed rebuild of KOTL says which step, and the next provincial run's per-group minutes whether other kokanee groups slowed)
```

with

```markdown
#616 (placed in batch 60, move 45)
```

5. After the Order row for batch 59, insert:

```markdown
| 60 | #9045 | the kokanee spawning step: #636, #616 | 2 | only if the plan would change kokanee's rule rather than fresh's statement, which moves output: whether kokanee keeps the test that spawning above a rearing lake touches the lake, which `default` already dropped for sockeye | — | one timed rebuild of BABL and KOTL answers both issues, and one fresh release and pin fixes both; move 17's `default` runs cannot finish without it |
| 61 | #9046 | source-checkout tests in CI: #635 | 1 | — | likely | one workflow job, proved by one wrong line number failing it |
```

6. Before `## Singles`, insert:

```markdown
### 60. The kokanee spawning step that stops a provincial `default` run

- [ ] Carried by move 45, #9045

**Touches:** `DESCRIPTION`, `R/lnk_preflight_fresh.R`, `inst/extdata/configs/dictionary_parameters_fresh.csv`, `inst/extdata/configs/README.md`, `data-raw/pretest_inputs.csv`, `RUNBOOK.md`, `CLAUDE.md`, a new `data-raw/logs/kokanee_connect_636/`

#636 (BABL under `default` takes about two hours since kokanee returned with #553, against 5.7 to 6.9 min
before, and a provincial run on 2026-12-16 with a 60 min statement bound lost 13 groups, each in
`INSERT INTO pg_temp.frs_qual_spawn_ko`, in fresh's `.frs_connected_waterbody()`) and #616 (KOTL's build took
about five times as long with kokanee, the cause not measured; KOTL is one of the 13). Time the step first, on a
quiet database, on BABL, KOTL and one kokanee group that finished: each part of that statement on its own (the
test of each spawning segment against every rearing segment, the clustering, and the distance from each cluster
to every lake polygon), at kokanee's inputs and at sockeye's. Kokanee takes the last two parts and sockeye does
not, because `default`'s `dimensions.csv` leaves `spawn_connected_lake_adjacent` blank for kokanee and fresh reads
blank as yes. Sockeye takes them under `bcfishpass`, where BABL took 70 to 73 min and SHUL 44 to 46, against 5.7 to
6.9 for BABL under `default` before kokanee returned (`data-raw/logs/known_habitat_573/`,
`data-raw/logs/snap_tie_478/`), so those parts are the likely cause and sockeye there is a second case to time. The
bundles differ in other ways too, so it is not proof. The fix is fresh's, the statement rewritten to return the same segments, as a pull request there
from a branch, with the timings, under fresh's own merge gate; then link pins the release that carries it, which
moves the `R/frs_habitat.R` line references in `dictionary_parameters_fresh.csv` (no test reads them). fresh has an open move on the same
step (`repo:NewGraphEnvironment/fresh is:open connected`), so read it before writing the pull request. Should
fresh's release not be out when the rest is ready, the build stops with its work pushed and the move `**waiting** on`
that release: merging without the pin would tick this move and free move 17 with the step still slow. Setting kokanee's cell to `no` would also skip the two parts, and would credit spawning above a lake that
does not touch it, as `default` already does for sockeye, so it changes output and goes to the owner only if the plan would take it. Done when: each
part's minutes are recorded for the three groups, with the statement's share of KOTL's extra minutes (#616's
question); the rewritten statement gives the same spawning flags as the old one in each, and for sockeye in BABL
and SHUL under `bcfishpass`; BABL and KOTL each build under `default`, alone on a quiet database, within twice their
minutes before kokanee (BABL 5.7 to 6.9, KOTL 4.8); and the other 11 groups the 2026-12-16 run lost are built or
named with their time. KOTL's whole build took 24.7 min in #553 and this one statement passed 60 in that run, so building inside
the bound here would prove nothing. Move 17's provincial `default` runs wait on it.
Members: #636, #616.

### 61. Tests that need the source checkout run in CI

- [ ] Carried by move 46, #9046

**Touches:** `.github/workflows/R-CMD-check.yaml`

#635 (a test that reads `R/`, `data-raw/` or the git history skips under `R CMD check`, which tests the built
package, so #622's merge left `test-dictionaries.R` failing on `main` while CI read green). On `main`'s run of
2026-12-18, 380 of the 618 skips were for a missing source file. The change adds a job that runs the suite from
the checkout (`devtools::test()`), with the live database tests still skipping, beside the shared check job in
link's own workflow; an input of the shared workflow is the alternative, which every package calling it would
carry, and a mechanism the plan decides and names. The checkout needs the whole git history, because the
vocabulary's append-only test reads `origin/main`. The plan measures how long the job takes, and whether any of
the 380 fails or still skips on the runner (they have run on our own machines only). A test that fails there is fixed or given a skip that says why, and the
plan adds its file to the Touches line. Some start `Rscript` on a `data-raw/` script, which can load the installed
link, so the plan checks whether the job must install it. Naming dictionary lines by function rather than number, the issue's other option,
removes one failure and not the class, so it is not this batch. Done when: a wrong `R/` line number in
`dictionary_presence_groups.csv`, put in and taken out again, fails CI on the pull request; the job's log shows no
skip for a file this repository holds, and every other skip not for a database is listed with its reason; and the
job's minutes are in the workflow's header comment.
Members: #635.

```

7. In batch 25, after "so the runs wait on them through it.", insert (with its leading space):

```markdown
 Move 45 (the kokanee spawning step, which stopped 13 groups of the 2026-12-16 run) lands before it too.
```

## Frozen set

#83
#201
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
#540
#577
#616
#623
#626
#627
#630
#631
#635
#636
#637
#638
#640
