# Findings — Backlog move 56 (#736)

## Issue context

**If we do it:** the check before a cloud run tests the token that run will use, a red test means a defect on a busy machine too, and six small gaps left by the `CLAUDE.md` cut are closed. **If we never do:** a good run can be stopped, or a bad token passed, by that check, and full test runs on a loaded machine go on failing at random.

Move 56 of link's backlog, [`planning/backlog.md`](../blob/main/planning/backlog.md). Start it with `/planning-init <this issue>`: one phase per batch, one PR. `/gh-pr-merge` ticks the move on merge. When the plan finds that a batch, or one of its members, is more than one PR's work, it carries the first piece and files each other piece as its own issue naming move 56, and places it nowhere in the backlog file.

**Waits on:** no other move.

## Batch 78: The driver's token check, and a test that fails on a busy machine

**Why here:** the test copies the driver, and the script it tests takes its pool from it, so both are proved by stub tests of the driver's scripts

**Touches:** `data-raw/study_area_run.sh`, `data-raw/study_area_hosts.sh`, `tests/testthat/test-study_area_hosts.R`, `tests/testthat/helper-study_area_hosts.R`, `tests/testthat/test-recompute_parity.R`

#731 (the pre-run check in `data-raw/study_area_run.sh` reads `do_token` from `terraform.tfvars` alone, while `tofu` prefers a value in
any `*.auto.tfvars` beside it). What the plan has to know:
(1) The read sits inside `preflight_local()`, which no test runs. A test for each row of the issue's table needs the read in a
function of its own; `data-raw/study_area_hosts.sh` is the driver's library whose tests already run over stub directories.
(2) The token stays out of the command line and out of every message: the message names the file, never the value. The tests write made-up
tokens to a temporary directory and never read a real one.
(3) The check covers the two kinds of file the issue names. Where a JSON variable file lies beside them, it stops and names that file rather
than guess. Where no file has a token, its message says whether `TF_VAR_do_token` is set. Confirm the order of these in OpenTofu's documentation.
(4) `data-raw/recompute_parity.sh` takes `csv_lines()`, `recompute_one()` and `run_recompute_pool()` out of the driver by their first lines, so
those three keep their shape.
(5) A request open in the infrastructure repository asks the same pre-flight to compare the accounts behind the two credentials. It is
not part of this batch.
#732 (`tests/testthat/test-recompute_parity.R` failed in four tests on a busy machine and passed alone). Which lines failed was not
recorded. Three things in the file rest on the clock, read on 2027-01-01 and not run under load: the wait for the line that says where
to send the signal gives up after 100 tries 0.1 s apart and sends it anyway; some stubs hold a step open for only 1 or 2 s and the signal
has to land inside that; and two tests cap the whole run at 18 and 20 s. Move 55 settled the same fault in `tests/testthat/test-study_area_legs.R` by having
the stubs wait, up to a deadline, for what they need (#707). The proof is the file passing while the machine is loaded, and still failing on a
broken copy of the script (`LNK_TEST_PARITY`).
Neither this load proof nor the full test suite runs on the machine that is building move 17 while one of its gates or runs is going: the
live tests use the same database, and the runs' minutes set how the next one is packed. Use another machine, or the time between runs.
Move 17's runs start from its own branch, and its plan takes nothing from `main` until the last run's checks pass, so this move's code
reaches none of them. **One order holds all the same:** merging #731 lets the place the token is kept be changed, and that branch's driver still
reads the old place. That change waits until move 17's last cloud run has launched, or until its branch carries #731.
Gate: none. Closes when #731's four proposals and (3) are met and #732's file waits for what it needs, with a deadline so that it can fail and
cannot hang.
Members: #731, #732.

| issue | title |
|---|---|
| #731 | study_area_run.sh: the pre-run check reads do_token only from terraform.tfvars, not the *.auto.tfvars tofu prefers |
| #732 | test-recompute_parity.R fails on a busy machine |

## Batch 79: Two research files on fish records re-read against the code

**Why here:** both files rest on the same rule for which records count, and both still call closed issues work to come; no code moves

**Touches:** `research/observation_breaks.md`, `research/known_suspected_km.md`, `research/README.md`

#723 (`research/observation_breaks.md` lists work as owed that is done, and its measurements are from before the rule that a species' records
include its alias codes). The research check flags `research/known_suspected_km.md` on age too, last verified 2026-10-31, and #723 takes it
in whole since 2027-01-01, so the batch re-reads both files and dates both. Stale in the second file at this read: its header says #398 and #400
block it, and "What will move these numbers" has them to come, while both closed on 2026-11-17; the same section leaves `fresh_default` to be modelled again at "the next provincial run"; "Not done, and not filed" still has the export's
access column to build, which #423 added. Read them against `R/lnk_pipeline_break.R`, `R/lnk_observation_records.R`, `R/lnk_pipeline_access.R`,
`R/lnk_rollup_wsg.R` and `RUNBOOK.md` §2c. The October measurements stay, as dated measurements of the builds they name. Nothing is built again for
this: each file says which link version its tables were built at, and that the record rule of 0.84.0 came after them.
A build is named by its date and version, never as "the next run", since move 17's `default` run is about to be one.
`research/README.md` changes only where a file's row no longer describes it.
Gate: none. Closes when #723's list is met for the first file and the second carries a current date with its stale statements corrected.
Members: #723.

| issue | title |
|---|---|
| #723 | Re-verify research/observation_breaks.md and research/known_suspected_km.md |

## Batch 80: Six small steps from the `CLAUDE.md` cut

**Why here:** each is too small for a move of its own, and batch 78 needs the same full suite run

**Touches:** `R/lnk_config.R`, `tests/testthat/test-lnk_config.R`, a new `.claude/release_hook`, `data-raw/habitat_variants_score.R`, `data-raw/build_species_views.R`, `research/habitat_scoring.md`, `RUNBOOK.md`, `CLAUDE.md`, `R/lnk_export_groups.R`, `R/lnk_downstream.R`, `data-raw/habitat_publish.R`, `R/lnk_scenario_export.R`, `tests/testthat/test-lnk_export_groups.R`, `tests/testthat/test-lnk_downstream.R`, `tests/testthat/helper-export.R`, `man/lnk_scenario_export.Rd`, `man/lnk_downstream_files.Rd`, `man/lnk_downstream_load.Rd`

#725 (small steps that stood in the old `CLAUDE.md` or came out of its reviews, and were in no other issue). The two that wait for a book were split from it as #735; the six it
holds are this batch. What the plan has to know:
(1) **The release hook.** The merge procedure runs a tracked `.claude/release_hook` once the version is written: a `run:` line with
`{version}` and a `writes:` line. `data-raw/vocabulary_version_fill.R` takes the version as its one argument and refuses a version already tagged, which
fits. A global ignore rule can hide `.claude/`, so the file is added with `git add -f`. `.Rbuildignore` leaves the folder out of the package
already. The hand step in `CLAUDE.md`'s rule on `next` goes; the check on the tag can stay.
(2) **The overlay refusal.** The model reads four files by path: the thresholds, the method table, `species_modelled.csv` and
`parameters_mapping_code_rules` (`.lnk_mc_rules()` in `R/lnk_mapping_code_rules.R`), which `bcfishpass` and `default` declare, neither with an overlay. The
refusal covers all four where a bundle is loaded, a parent bundle's overlay included. `RUNBOOK.md` §7 ("Never put an overlay on the thresholds or the method
table") and one sentence of `CLAUDE.md` then say that it is refused.
(3) `R/lnk_config.R` and the driver (batch 78) are both on the modelling path in `data-raw/pretest_inputs.csv`, so each voids the pre-run gate's
record for the next run from `main`. Move 17's runs are not touched (batch 78 says why).
(4) **The scoring floor.** `data-raw/habitat_variants_score.R` defaults to `--floor=found`, which `research/habitat_scoring.md` says can hardly ever
reject a loosening. Since #480 the script refuses ladder rows, and the flag sets only the label "floor of record" in a run's `stamp_score.txt`: a model or
bundle variant is decided on the expected count whatever the flag says. The default becomes `expected`, so that the label names the count that decides; no
verdict moves. The research file states the default and says that the flag picks the reading a run reports, and both sentences change with it.
(5) Two passages of `RUNBOOK.md`: §8d's `--minutes-exclude=KTSU,OKAN` is said to be an example, since both groups have been measured again, and the last sentence of §6d's "Not yet" paragraph, on discharge from wet, goes, since
the export has read it since #331.
(6) With them, one line #203's audit turns up: the `--bcfp` views of `data-raw/build_species_views.R` join the mapping codes on `id_segment`
alone, so on a schema that holds more than one group a segment repeats once for each group that uses its number. The join takes `watershed_group_code` too, and a view then has as many
rows as `streams`, shown in a scratch schema and never in one move 17 is building. An old map helper, `data-raw/maps/_lnk_map_compare.R`, has the same join on
a table link no longer writes, and is left. #203 stays open, a single: the pull request names it without closing it.

**Gate:** whether the habitat export carries the records behind each lifted barrier (`barrier_override_evidence`). (a) Recommended: no. The records stay in the database
of the machine that built them, where the one reader found, in the knowledge repository, takes them, and `RUNBOOK.md` §6d, which says nothing of them today, gains a sentence that they are left out on purpose. Nothing
published changes. (b) yes, as a third table for each group from the next export on. Someone who reads the published barriers can then see which
fish records lifted one; the records' keys and dates become public with the rest when `habitat/fwa/v1/` is opened, link's own sightings among them.
A link from before the change refuses a one-group run against an export that holds the third table, so every machine is updated first. `default`, as
move 17 publishes it, will not hold it until it is exported again, and move 25 may change the table's columns once more. For the builder: one-group runs
fetch every table in `.lnk_export_group_tables()` and refuse a manifest that lists others, so the new reader takes both kinds of export and does not load
this table; its two `date` columns have no Parquet mapping yet; and the last ten files on the Touches line are edited for this answer alone. If it proves more than a small change, it becomes an issue of its own.

**Done when:** #725's six boxes are ticked, the export's by the owner's answer, and (6)'s view has as many rows as `streams` on two or more
groups.
Members: #725.

| issue | title |
|---|---|
| #725 | Six small steps the old CLAUDE.md and its reviews left |


## Read while planning (2027-01-01, `origin/main` at 60736a3a, code only, no database)

- **The token read** is inline in `preflight_local()` (`data-raw/study_area_run.sh:1453`), `sed … terraform.tfvars | head -1`. Its pattern needs a non-empty double-quoted value.
- **OpenTofu's order** (its documentation, "Variable Definition Precedence", v1.13 page): environment variables, `terraform.tfvars`, `terraform.tfvars.json`, then `*.auto.tfvars` and `*.auto.tfvars.json` "processed in lexical order of their filenames". It says nothing about names that begin with a dot.
- **The parity test** sends its signal after 100 tries of 0.1 s whether or not the line it waits for came. A 1 s job (`slow` holding `1`) can end before the signal lands, and the run is then in a later step. Which lines failed on 2026-12-31 was not recorded, and nothing was run to find out.
- **The script's own waits** work for a stub that holds: `pool_stop` ends the jobs by process tree, and a foreground `psql` must end before its shell acts on a signal sent to the shell alone.
- **A declared file read by path** in `R/`: the thresholds and the method table (`.lnk_habitat_thresholds_csv()`, `.lnk_habitat_method_csv()`), `species_modelled` (`lnk_config()`), `parameters_mapping_code_rules` (`.lnk_mc_rules()`). Every other `$path` read is in `data-raw/` analysis scripts. Only `wsg_species_presence` carries an overlay, in `bcfishpass` and `default`.
- **The vocabulary has no `next` row now,** so at this pull request's own release the hook changes nothing.
- **Build facts for batch 79:** #398, #400 and #470 closed 2026-11-17 (link 0.84.0); #423 closed 2026-11-17 (0.85.0); #402 closed 2026-11-24.
- **Move 17's branch** changes no tracked file this move touches: outside `planning/` and its logs its diff against `main` is empty. An open pull request edits `RUNBOOK.md` and `data-raw/README.md`.
- **OpenTofu 1.11.7, measured offline with made-up values in an empty directory:** `a.auto.tfvars` beats `B.auto.tfvars`, and `_x` beats `B` (byte order); `.z.auto.tfvars` is read; a later `n.auto.tfvars` beats `m.auto.tfvars.json`, which beats `terraform.tfvars`; an `*.auto.tfvars` that is a link with no target, or a directory, stops it ("Failed to read variables file"); a `terraform.tfvars` that is a link with no target is passed over in silence, and `TF_VAR_do_token` is then used; two assignments in one file stop it ("Attribute redefined"); an assignment inside `/* */` is not one.
- **`system2(timeout = 2)` over a job in its own process group** returned 124 after 7 s, when the 7 s job ended. It does not bound the parity test's runs.
- **Both of #396's builds are link 0.69.1** (`43e34096` before, `71ccc2ce` after). #399's before-build is 0.71.1 (`804276e6`), #401's 0.72.0 (`47bb3dfa`).

## Phase 1, the token read (2027-01-01)

- **Every form the check refuses or reads was put to OpenTofu 1.11.7, offline, with made-up values.** It reads a file that starts with a byte order mark and a value in parentheses (both refused here, since the reader cannot parse them for certain), reads CRLF line ends and a `//` comment after the value (both read here), and stops on a quoted name and on a value on the next line (both refused here). A `do_token` inside a map is not the variable.
- **A slip the tests caught:** a refusal after `terraform.tfvars` had been read left its token in the caller's variable. The function now sets both variables only on success.
- **With the old read in the function's place** five of the six new tests fail; the sixth reads the driver's source.
- Test files are run here with every Postgres connection refused, in shards, so nothing reaches the database move 17's runs use.

## Phase 3, each research statement changed and what settles it (2027-01-01)

| file | statement now | settled by |
|---|---|---|
| both | the version and commit each table was built at | the logs' READMEs and stamps, and `DESCRIPTION` at each commit: `43e34096`, `71ccc2ce` 0.69.1; `735349e0` 0.71.0; `804276e6`, `9a84317d` 0.71.1; `47bb3dfa`, `ff6e7ea2` 0.72.0 |
| both | the record rule came after every table there was before this branch, and was measured on eight other `default` groups | `NEWS.md` 0.84.0; `data-raw/logs/record_rule_470/README.md` |
| both | the `default` build of 2026-11-03 is link 0.78.2, before 0.84.0 | `research/study_area_run.md`; `research/access_columns.md` |
| breaks | a top can be filed under another code | `.lnk_pipeline_break_obs()` groups on `species_code`, the model species that `.lnk_observation_table_build()` writes; RUNBOOK §2c and §7 |
| breaks | RB's top is the higher of the RB and steelhead tops since 0.91.0 | `inst/extdata/vocabulary.csv`, `cut-full-top-3` and `acc-v7` |
| breaks | a date before 1990, or none, keeps a salmon, steelhead, grayling or kokanee record out for its own species (a steelhead one still counts as RB) | the join in `.lnk_observation_table_build()`; `observation_date_min` in `default`'s `parameters_fresh.csv`; `observation_record_date: lift_floor` |
| breaks | what reads or carries code 2 | `R/lnk_rollup_wsg.R`; `access` in `R/lnk_scenario_export.R` (`NEWS.md` 0.85.0); `R/lnk_tiles_build.R`; `inst/extdata/review_segment_v1.yaml` |
| breaks | `bcfishpass` lost its cutthroat alias breaks: 1 segment in BULK, 0 in PARS, 66 in SQAM | `data-raw/logs/record_rule_470/README.md` |
| breaks | "Owed" holds nothing | #398, #400, #470 closed 2026-11-17; #401 and #399 in October; #402 on 2026-11-24; #403 on 2026-10-30 |
| km | no longer blocked; "What will move" is now what moved | the same closures; `vocabulary.csv` `acc-v6`, `acc-v7`, `acc-v9`, `acc-v10` |
| km | lifts take 2 salmon records, not 5 | `NEWS.md` 0.84.0 (#427); `observation_threshold` in `parameters_fresh.csv` |
| km | kokanee is modelled in all five groups | `lnk_load_overrides()` on `default` at this branch |
| km | the export carries the access code | `NEWS.md` 0.85.0 (#423) |

Read and left as they stand: the walk's 1 m rule (`R/lnk_pipeline_access.R`), the rollup's three columns, that the habitat gate stores no flag for the classification, and the two bcfishpass passages, which name the commit they were read at.

## Phase 2, the parity test (2027-01-01)

**What failed on 2026-12-31 was most likely not the clock.** `main`'s file, started from a script with `&`, fails in exactly four tests, the number #732 reports: a signal during a pass, however it ends, a signal during the last restore, a terminal that closes. Only the INT and QUIT cases in them fail. A shell started with `&` in a script without job control inherits INT and QUIT as ignored, passes that on to all it starts, and bash cannot trap a signal that was ignored when it began. The same file, same machine, load 50 to 60, with the signals at their default passes whole. Which lines failed that day was not recorded, so this is a match, not a proof. `run.sh` now starts through perl, which sets the signals back, and a test ignores them first.

**What rested on the clock, and what it was there to show** (`main` at 60736a3a):

| place | shows | now |
|---|---|---|
| 100 tries of 0.1 s for the `at` line, then the signal anyway | that the signal lands in the step named | waits to a deadline; past it nothing is sent, the run is killed and ends 98 |
| the job stub's `sleep 20`, and `1` in "however it ends" | that the job is running when the signal lands | holds until released, 90 s at most |
| `sleep 2` in `slow_digest`, `slow_restore`, `slow_drop` | the same, for that statement | holds until the signal has been sent |
| `expect_lt(secs, 18)` and `(secs, 20)` | that the jobs were stopped, not waited for | no `job end` line, and the job's process gone |
| no limit on a run without a signal | nothing | every run is cut off at 240 s, ends 99, and leaves no process |

**The timing fault without load.** With the stub's `job start` 11 s late, `main`'s "a signal during a pass" fails (4 expectations) and the new one passes. With the signal 3 s late, `main`'s "however it ends" (10) and "last restore" (30) fail and the new ones pass.

**Broken copies** of `data-raw/recompute_parity.sh`, deadlines at 12 s, failed expectations by test:

| copy | during a pass | no reader | however it ends | while put back | last restore | terminal closes | caller ignores | others |
|---|---|---|---|---|---|---|---|---|
| jobs not stopped | 4 | 1 | 20 | | | | 3 | |
| only the direct job stopped | 4 | 1 | 20 | | | | 3 | |
| no signal traps | 3 | | 17 | | 17 | 15 | 2 | |
| the trap's body ignores nothing | | | 4 | | | 27 | | |
| the exit handler ignores nothing | | | | 30 | | | | |
| copy dropped outside the transaction | 4 | 1 | 24 | 10 | 40 | 100 | 3 | 2 |
| rows not put back | 4 | 1 | 48 | 10 | | 80 | 3 | 2 |

Every one fails at least one test, so no line of the script proved redundant. Only "while a failed pass is being put back", the new case, catches the exit handler. None hung: the longest shard took 253 s.

On this Mac at a load near 50 the whole file took 68 s in five shards.

## Phase 5, the checks on a free machine (2027-01-01)

- **The load proof.** On a 10-core machine with 20 busy loops added to what it was already doing (1-minute load 46 to 113), three runs of the new parity test at once all pass: 14 tests, 437 expectations, 289 to 292 s each. `main`'s file beside them, with its signals at the default, passes as well (10 tests, 262 s). So load alone did not bring back the failure of 2026-12-31, and the proof for the clock stands on the planted delays; the ignored signals bring back four failing tests every time.
- **Quiet times** were not taken: neither machine was quiet that day. At a load near 50 on 16 cores the new file took 177 s and `main`'s 163 s, summed over shards.
- **The views** (`data-raw/logs/build_species_views_725/`): 13 rows for 7 segments from `main`'s script, 7 from the new one.
- **The export against a database:** `test-lnk_export_groups.R`, `test-lnk_downstream.R`, `test-lnk_scenario_export.R`, `test-lnk_db_load.R`: 73 tests, 458 expectations, no failure, no skip.

## Code review, round 1 (2027-01-01)

Six findings, all confirmed at their sources and fixed: an evidence table from before 0.93.0 (no `lift_rule`) stopped the export; a later build that had lost every evidence row was exported as if it had never recorded any (now judged by the build's logged link version, as the run's verifier does); a nested template or an open bracket hid a `do_token` line from the token scan; and three statements in the two research files. The list of what moved the kilometres is now taken from every `acc` token of `default` after `acc-v3`, not from memory.

## Code review, round 2 (2027-01-01)

Four findings, all confirmed. Two were inside round 1's fixes: the section on what moved the kilometres said nothing had been measured since, and a failed catalog read was taken for an old table. The first was wider than found: a search of every log for the five groups gave later observed km for BULK, ELKR and PARS as well as LKEL, so the section now opens with those numbers, generated from the two logs. The other two narrowed a sentence each: an old steelhead record still counts as rainbow trout, and the token check does not stop on every file OpenTofu refuses. With defects found inside fixes, the review ends by an enumeration.

## Code review, round 3 (2027-01-01)

The enumeration, by two reviewers. **The claims:** 328 pieces of prose, three wrong, all in the two research files, two of them in text round 2 had written: the builds set beside the baseline were called the newest and were not for two groups, the header still said every table was older than the record rule, and the list of what reads code 2 left out the map tiles and the review set. The section now names each later build and makes no claim to the newest; the later rows were listed by a script over every committed log, not by reading.

**The guards:** 48 conditions, each with every cause of the value it tests; 41 sound, 4 accepted, and two findings. Two old tokens kept in a comment read as a second assignment, so a good set of files was refused with the wrong reason; the doubt is now judged before the count. And the parity harness could hang after all: a changed script that gives its jobs process groups of their own left one holding the output. The job that waits for ever now ends by itself, and a cut-off ends the jobs by id: with such a copy the test takes 8 s, where it was still waiting after 5 minutes.

## Code review, round 4 (2027-01-01)

An enumeration of the 58 things rounds 2 and 3 changed: 54 hold, and five findings, four of them about round 3's own fixes. Judging the doubt before the count let two live assignments in an earlier file pass where OpenTofu stops; the count is now of the lines read before any doubt. **That decision was then checked by construction:** every ordered choice of one to three out of 13 kinds of line (a live assignment, one or two old ones in a block comment, a heredoc, a template, an open or a stray bracket, a map, an empty value and so on), in the earlier and in the later of two files, 3,770 pairs, each read by the check and by OpenTofu 1.11.7 offline with made-up values. Where the check gives a token, OpenTofu uses the same one (1,040) or refuses the files (873); "more than once" is said 192 times and OpenTofu stops on each; it refuses 737 that OpenTofu reads, all for a comment, a heredoc or a template. No pair gives a token other than OpenTofu's.

The cut-off test passed whoever ended the job; it now also asks that the job did not end by itself. Three sentences were narrowed.

## Code review, round 5, and how it ended (2027-01-01)

Two findings in what round 4 changed: the new line of the cut-off test read the log too early to see a job that ended late, and a count here was wrong by one. The log is now read once the script and the job are both gone. A job can go in two ways, by writing its last line or by being killed, so with the line absent it was killed: that closes the question by construction, and the three broken cut-offs found in rounds 4 and 5 each fail the test. The review ends on the enumerations of rounds 3 to 5: 328 pieces of prose and 48 conditions over the whole branch, then the 58 things changed after them, then what that round changed.

**The full suite found what the review did not:** four references by line number, in the dictionary of `species_modelled.csv`, to code that the overlay refusal had moved down. They are pointed at the same lines again, and `configs/README.md` is rendered from them.

## The full suite (2027-01-01)

On the other machine, against its database, with link installed from the branch in a library of its own and five files at a time: 118 files at `a0fc3b78`. 1,997 tests and 11,393 expectations in 117 files; four failures, all in `test-dictionaries.R` (the moved line references, fixed in `64de8f28`); 11 skips, each for that machine: its fwapg is older than one index rule (2) and nothing says which fwapg it is (1), its fresh was not installed from git (6), its GDAL has no Parquet driver (1, `test-lnk_review_build.R`), or the checkout is a linked worktree (1, `test-pretest.R`). The last file, `test-lnk_vocabulary.R`, was still running there and passes here with no skip (33 tests, 157 expectations). `source_tests_run.R` itself runs on the pull request, with its own list of accepted skips.

`lintr`: nothing new in `R/` or `data-raw/`. The changed test files have 24 more lines than `main`'s, of linters those files already trip (indentation, quotes, long lines of shell text, helpers lintr cannot see).
