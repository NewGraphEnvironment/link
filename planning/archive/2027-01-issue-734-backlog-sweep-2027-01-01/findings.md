# Findings — Backlog sweep 2027-01-01 (#734)

## Issue context

**If we do it:** this repo's `planning/backlog.md` places every open issue in a move again, so the next move can be started. **If we never do:** the issues filed since the last sweep stay in no move, and nothing starts them.

A backlog sweep, run as planned work (`/backlog-sweep`, "At scale the sweep is planned work"). Its plan session runs the sweep's steps 0 to 4 and parks the report as its plan. The plan carries the set of open issues it read, frozen, and its draft of the file, and the build reads the claims, the pull requests and main again at the go and before each review round. The report goes to the owner, whose yes is the go. The build then writes `planning/backlog.md`, files the umbrella issues, comments each agreed closure's reason, and opens one pull request that closes this issue and the agreed closures when it merges. A no closes this issue, with the owner's words as its comment, and the next sweep reads them.

Start it with `/planning-init <this issue> park review`.


## The checks

Each claim the draft makes, with its source, read 2027-01-01 at `origin/main` 9557e8be (link 0.129.3).

| claim | source | verdict |
|---|---|---|
| the token check reads one file | `data-raw/study_area_run.sh:1452` to `1466`, inside `preflight_local()` | held |
| no test runs `preflight_local()` | the tests naming it: `test-driver_config.R` alone, which greps the driver's text for the call | held |
| the parity script takes three functions from the driver | `data-raw/recompute_parity.sh:73` to `75` | held: `csv_lines()`, `recompute_one()`, `run_recompute_pool()` |
| the parity test copies the driver | `tests/testthat/test-recompute_parity.R:18` | held |
| three things in that test rest on the clock | lines 77 (100 tries of 0.1 s), 33, 44, 46 and 53 (holds of 1, 2 or 20 s), and the two `expect_lt(r$secs, ...)` at 18 and 20 | held by reading; not run under load, since move 17's builds are about to use this machine |
| move 17's runs take nothing from `main` | its plan on its branch, Phase 1: merge `origin/main`, "then not again until the last run's checks pass" | held at its push of 2027-01-01 |
| the merge procedure runs a release hook | its step 7, and the hook script's header: `run:`, `writes:`, `{version}` filled in | held |
| a global ignore rule hides `.claude/release_hook` | `git check-ignore -v` | held on this machine |
| four files are read by path, not three | `files$...$path` over `R/`: `lnk_config.R` 145, 385 and 403, `lnk_mapping_code_rules.R` 39 | held |
| two shipped bundles declare the fourth, neither with an overlay | `bcfishpass/config.yaml:26`, `default/config.yaml:31`; the only `overlay:` entries are the presence tables' | corrected in the Plan review: the first read was cut short and said none does |
| `R/lnk_config.R` and the driver void a gate record | `data-raw/pretest_inputs.csv` lines 6 (`any`) and 231 (`unexercised`); `data-raw/pretest.R` counts every mapping but `none` | held |
| the scoring script defaults to `found` | `data-raw/habitat_variants_score.R:107`; both verdicts are written (1226 to 1309) | held |
| the export leaves the lift evidence out | `.lnk_export_group_tables()` in `R/lnk_export_groups.R` lists two tables | held |
| one-group runs fetch every table in that list | `R/lnk_downstream.R` 103, 349 and 370 | held |
| the evidence has one reader found | an open request in the knowledge repository, which reads it from a build's own schema | held by its text |
| #398, #400 and #423 are closed | GitHub, all 2026-11-17 | held |
| `research/known_suspected_km.md` has them to come | its header, "What will move these numbers", "Not done, and not filed" | held |
| §6d's last sentence is out of date | `RUNBOOK.md` 2207; `.lnk_export_discharge_source()` in `R/lnk_scenario_export.R` | held |
| one live join across groups is on `id_segment` alone | #203's audit over `R/` and `data-raw/`, each hit read with the lines around it: `data-raw/build_species_views.R:135`. `data-raw/maps/_lnk_map_compare.R:127` and `144` have it on a table link no longer writes; the others join a working schema or one group | held |
| an older link refuses an export with a third table | `R/lnk_downstream.R:121` to `126`: the manifest's tables must equal its own list | held |
| the evidence table's dates have no Parquet mapping | `.lnk_export_group_col()` stops on any type outside its list; `observation_date` and `observation_date_min` are `date` | held |
| a change to where the token is kept waits on #731 | an open request in the infrastructure repository lists it first | held; move 17's branch reads the old place |
| #203's pin condition is met | `DESCRIPTION`: fresh v0.68.1 | held |
| the book is not held | `data-raw/logs/presence_literature_590/README.md`, 2026-12-13 | held at that date; not searched again |

## Umbrella body

The head below, then the script's output for the move.

**Backlog move 56: The driver's token check and a busy-machine test, two research files, six small steps**

> **If we do it:** the check before a cloud run tests the token that run will use, a red test means a defect on a busy machine too, and six small gaps left by the `CLAUDE.md` cut are closed. **If we never do:** a good run can be stopped, or a bad token passed, by that check, and full test runs on a loaded machine go on failing at random.
>
> Move 56 of link's backlog, [`planning/backlog.md`](../blob/main/planning/backlog.md). Start it with `/planning-init <this issue>`: one phase per batch, one PR. `/gh-pr-merge` ticks the move on merge. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 56, and places it nowhere in the backlog file.

<!-- body56 -->
The script's output for move 56, copied from the draft:

> **Waits on:** no other move.
>
> ## Batch 78: The driver's token check, and a test that fails on a busy machine
>
> **Why here:** the test copies the driver, and the script it tests takes its pool from it, so both are proved by one set of stub tests
>
> **Touches:** `data-raw/study_area_run.sh`, `data-raw/study_area_hosts.sh`, `tests/testthat/test-study_area_hosts.R`, `tests/testthat/helper-study_area_hosts.R`, `tests/testthat/test-recompute_parity.R`
>
> #731 (the pre-run check in `data-raw/study_area_run.sh` reads `do_token` from `terraform.tfvars` alone, while `tofu` prefers a value in
> any `*.auto.tfvars` beside it). What the plan has to know:
> (1) The read sits inside `preflight_local()`, which no test runs. A test for each row of the issue's table needs the read in a
> function of its own; `data-raw/study_area_hosts.sh` is the driver's library whose tests already run over stub directories.
> (2) The token stays out of the command line and out of every message: the message names the file, never the value. The tests write made-up
> tokens to a temporary directory and never read a real one.
> (3) The check covers the two kinds of file the issue names. Where a JSON variable file lies beside them, it stops and names that file rather
> than guess. Where no file has a token, its message says whether `TF_VAR_do_token` is set. Confirm the order of these in OpenTofu's documentation.
> (4) `data-raw/recompute_parity.sh` takes `csv_lines()`, `recompute_one()` and `run_recompute_pool()` out of the driver by their first lines, so
> those three keep their shape.
> (5) A request open in the infrastructure repository asks the same pre-flight to compare the accounts behind the two credentials. It is
> not part of this batch.
> #732 (`tests/testthat/test-recompute_parity.R` failed in four tests on a busy machine and passed alone). Which lines failed was not
> recorded. Three things in the file rest on the clock, read on 2027-01-01 and not run under load: the wait for the line that says where
> to send the signal gives up after 100 tries 0.1 s apart and sends it anyway; some stubs hold a step open for only 1 or 2 s and the signal
> has to land inside that; and two tests cap the whole run at 18 and 20 s. Move 55 settled the same fault in `tests/testthat/test-study_area_legs.R` by having
> the stubs wait, up to a deadline, for what they need (#707). The proof is the file passing while the machine is loaded, and still failing on a
> broken copy of the script (`LNK_TEST_PARITY`).
> Neither this load proof nor the full test suite runs on the machine that is building move 17 while one of its gates or runs is going: the
> live tests use the same database, and the runs' minutes set how the next one is packed. Use another machine, or the time between runs.
> Move 17's runs start from its own branch, and its plan takes nothing from `main` until the last run's checks pass, so this move's code
> reaches none of them. **One order holds all the same:** merging #731 lets the place the token is kept be changed, and that branch's driver still
> reads the old place. That change waits until move 17's last cloud run has launched, or until its branch carries #731.
> Gate: none. Closes when #731's four proposals and (3) are met and #732's file waits for what it needs, with a deadline so that it can fail and
> cannot hang.
> Members: #731, #732.
>
> | issue | title |
> |---|---|
> | #731 | study_area_run.sh: the pre-run check reads do_token only from terraform.tfvars, not the *.auto.tfvars tofu prefers |
> | #732 | test-recompute_parity.R fails on a busy machine |
>
> ## Batch 79: Two research files on fish records re-read against the code
>
> **Why here:** both files rest on the same rule for which records count, and both still call closed issues work to come; no code moves
>
> **Touches:** `research/observation_breaks.md`, `research/known_suspected_km.md`, `research/README.md`
>
> #723 (`research/observation_breaks.md` lists work as owed that is done, and its measurements are from before the rule that a species' records
> include its alias codes). The research check flags `research/known_suspected_km.md` on age too, last verified 2026-10-31, and #723 already names two
> sentences of it, so the batch re-reads both files whole and dates both. Stale in the second file at this read: its header says #398 and #400
> block it, and "What will move these numbers" has them to come, while both closed on 2026-11-17; the same section leaves `fresh_default` to be modelled again at "the next provincial run"; "Not done, and not filed" still has the export's
> access column to build, which #423 added. Read them against `R/lnk_pipeline_break.R`, `R/lnk_observation_records.R`, `R/lnk_pipeline_access.R`,
> `R/lnk_rollup_wsg.R` and `RUNBOOK.md` §2c. The October measurements stay, as dated measurements of the builds they name. Nothing is built again for
> this: each file says which link version its tables were built at, and that the record rule of 0.84.0 came after them.
> A build is named by its date and version, never as "the next run", since move 17's `default` run is about to be one.
> `research/README.md` changes only where a file's row no longer describes it.
> Gate: none. Closes when #723's list is met for the first file and the second carries a current date with its stale statements corrected.
> Members: #723.
>
> | issue | title |
> |---|---|
> | #723 | Re-verify research/observation_breaks.md |
>
> ## Batch 80: Six small steps from the `CLAUDE.md` cut
>
> **Why here:** each is too small for a move of its own, and batch 78 needs the same full suite run
>
> **Touches:** `R/lnk_config.R`, `tests/testthat/test-lnk_config.R`, a new `.claude/release_hook`, `data-raw/habitat_variants_score.R`, `data-raw/build_species_views.R`, `research/habitat_scoring.md`, `RUNBOOK.md`, `CLAUDE.md`, `R/lnk_export_groups.R`, `R/lnk_downstream.R`, `data-raw/habitat_publish.R`, `R/lnk_scenario_export.R`, `tests/testthat/test-lnk_export_groups.R`, `tests/testthat/test-lnk_downstream.R`, `tests/testthat/helper-export.R`
>
> #725 (small steps that stood in the old `CLAUDE.md` and in no issue). Its first two boxes wait for a book and are #90002 now; the other six are
> this batch. What the plan has to know:
> (1) **The release hook.** The merge procedure runs a tracked `.claude/release_hook` once the version is written: a `run:` line with
> `{version}` and a `writes:` line. `data-raw/vocabulary_version_fill.R` takes the version as its one argument and refuses a version already tagged, which
> fits. A global ignore rule can hide `.claude/`, so the file is added with `git add -f`. `.Rbuildignore` leaves the folder out of the package
> already. The hand step in `CLAUDE.md`'s rule on `next` goes; the check on the tag can stay.
> (2) **The overlay refusal.** #725 names three files the model reads by path: the thresholds, the method table and `species_modelled.csv`. A
> fourth is read the same way, `parameters_mapping_code_rules` (`.lnk_mc_rules()` in `R/lnk_mapping_code_rules.R`), which `bcfishpass` and `default` declare, neither with an overlay. The
> refusal covers all four where a bundle is loaded, a parent bundle's overlay included. `RUNBOOK.md` §7 ("Never put an overlay on the thresholds or the method
> table") and one sentence of `CLAUDE.md` then say that it is refused.
> (3) `R/lnk_config.R` and the driver (batch 78) are both on the modelling path in `data-raw/pretest_inputs.csv`, so each voids the pre-run gate's
> record for the next run from `main`. Move 17's runs are not touched (batch 78 says why).
> (4) **The scoring floor.** `data-raw/habitat_variants_score.R` defaults to `--floor=found`, which `research/habitat_scoring.md` says can hardly ever
> reject a loosening. The default becomes `expected`, the floor of record since #302; both readings are written whichever is named, and `found` stays an
> option. The same file states the default, so it changes with it. A command on record that names no floor was run under `found`: where a page
> gives one to run again, it gains the flag.
> (5) Two passages of `RUNBOOK.md`: §8d's `--minutes-exclude=KTSU,OKAN` is said to be an example, since both groups have been measured again, and the last sentence of §6d's "Not yet" paragraph, on discharge from wet, goes, since
> the export has read it since #331.
> (6) With them, one line #203's audit turns up: the `--bcfp` views of `data-raw/build_species_views.R` join the mapping codes on `id_segment`
> alone, so on a schema that holds more than one group each segment repeats. The join takes `watershed_group_code` too, and a view then has as many
> rows as `streams`, shown in a scratch schema and never in one move 17 is building. An old map helper, `data-raw/maps/_lnk_map_compare.R`, has the same join on
> a table link no longer writes, and is left. #203 stays open, a single: the pull request names it without closing it.
>
> **Gate:** whether the habitat export carries the records behind each lifted barrier (`barrier_override_evidence`). (a) Recommended: no. The records stay in the database
> of the machine that built them, where the one reader found, in the knowledge repository, takes them, and `RUNBOOK.md` §6d says that they are left out on purpose. Nothing
> published changes. (b) yes, as a third table for each group from the next export on. Someone who reads the published barriers can then see which
> fish records lifted one; the records' keys and dates become public with the rest when `habitat/fwa/v1/` is opened, link's own sightings among them.
> A link from before the change refuses a one-group run against an export that holds the third table, so every machine is updated first. `default`, as
> move 17 publishes it, will not hold it until it is exported again, and move 25 may change the table's columns once more. For the builder: one-group runs
> fetch every table in `.lnk_export_group_tables()` and refuse a manifest that lists others, so the new reader takes both kinds of export and does not load
> this table; its two `date` columns have no Parquet mapping yet; and the last seven files on the Touches line are edited for this answer alone. If it proves more than a small change, it becomes an issue of its own.
>
> **Done when:** #725's six remaining boxes are ticked, the export's by the owner's answer, and (6)'s view has as many rows as `streams` on two or more
> groups.
> Members: #725.
>
> | issue | title |
> |---|---|
> | #725 | Eight small steps the old CLAUDE.md and its reviews left, in no other issue |
<!-- /body56 -->

## The issue split from #725

Filed first, its number written over #90002.

**Check eleven provisional presence calls against McPhail (2007)**

> **If we do it:** the eleven salmon and steelhead presence calls settled without the standard reference are confirmed or corrected from it. **If we never do:** they stay provisional, and `default` models those species in those watershed groups, or leaves them out, on the sources that were at hand.
>
> Split from #725, whose other steps do not need the book.
>
> - [ ] Read McPhail (2007), *The Freshwater Fishes of British Columbia*, against the eleven calls #590 settled without it (`data-raw/logs/presence_literature_590/README.md`), and correct any it contradicts: a cell is a row in the presence overlay with its reason.
> - [ ] With it, decide whether a native-or-introduced table per species by major drainage, and the "Provincial Fish Ranges - Watersheds" download, are still wanted. Neither was built or read (`research/species_presence.md`, "Range sources").
>
> **Waits on:** the book, which was not held when #590 was settled (2026-12-13). The owner would have to buy or borrow it.
>
> Relates to #590, #725

## Hand edits

- #725: title "Six small steps the old CLAUDE.md and its reviews left". Take out its first two boxes and say they are the split issue, by number. Its opening says "five small gaps close: provisional presence calls are checked against the book they were made without, ..." and "the eleven calls stay provisional": reword both for the six that are left. Name the fourth file in the overlay box, and say that the floor becomes `expected`.
- #723: title "Re-verify research/observation_breaks.md and research/known_suspected_km.md". Its last paragraph becomes the whole second file: flagged on `age`, verified 2026-10-31, with the stale passages batch 79 names. Its second bullet is done: the file marks #398, #400, #402 and #403 done since 2026-12-30.
- #203: a dated line. link's fresh pin is v0.68.1 since 2026-12-31 (#730) and fresh keeps the number per watershed group; the audit finds one live join on the number alone, which backlog batch 80 mends; what is left is the choice, to read again before the provincial builds that follow move 17's.

- #731: one line. Once it merges, the place the token is kept can change; that change waits until backlog move 17's last cloud run has launched, or its branch carries this fix.
- The infrastructure repository's open request on that change, which already waits on #731: the same line, in its own list of what comes first.

## Frozen set

#203
#224
#270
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
#678
#687
#723
#725
#731
#732
#734

frozen: 2027-01-01T03:13:12Z 9557e8bec0c7c1f4d05be5c4ba76d80eb575f549
since: 2027-01-01T03:13:12Z 9557e8bec0c7c1f4d05be5c4ba76d80eb575f549
state: MOVE-STATE: move 15 (#500) unclaimed
state: MOVE-STATE: move 17 (#502) claimed on 502-backlog-move-17-province-wide-builds-at
state: MOVE-STATE: move 25 (#537) unclaimed
state: MOVE-STATE: move 56 (#90001) new, no umbrella yet
