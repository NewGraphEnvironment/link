# Task: Backlog move 56: The driver's token check and a busy-machine test, two research files, six small steps (#736)

**If we do it:** the check before a cloud run tests the token that run will use, a red test means a defect on a busy machine too, and six small gaps left by the `CLAUDE.md` cut are closed. **If we never do:** a good run can be stopped, or a bad token passed, by that check, and full test runs on a loaded machine go on failing at random.

Members: #731 and #732 (batch 78), #723 (batch 79), #725 (batch 80). #203 is named by the pull request and stays open.

## Decided at the gate

Nobody was at a plan gate in this pane: these are the planning session's mechanism choices (2027-01-01), each open to the plan review.

- **The token read is one function in `data-raw/study_area_hosts.sh`,** `hosts_tofu_token <dir>`. It sets two shell variables, the token and the file it came from, and prints only when it refuses. The driver's check calls it. The library is where the driver's tested functions live, and `data-raw/recompute_parity.sh` takes nothing from it.
- **It picks the file first, then reads the value.** The file is the last one, in byte order, that assigns `do_token`. A file whose value the reader cannot be sure of is refused by name (the list is in Phase 1). Falling through to an earlier file would probe a token `tofu` will not use, which is the defect #731 reports.
- **Order, from OpenTofu's documentation (v1.13 page, read 2027-01-01):** environment variables, `terraform.tfvars`, `terraform.tfvars.json`, then any `*.auto.tfvars` or `*.auto.tfvars.json` in lexical order of file name, later ones winning. So `TF_VAR_do_token` is the weakest. The check still fails where only it is set, and says so, as the issue asks.
- **The names sort by byte, not by the shell's locale, and a name that begins with a dot counts.** Both measured on OpenTofu 1.11.7, offline, with made-up values (`findings.md`).
- **The check also fails where `terraform.tfvars` is absent or is a link with no target** (plan review). `tofu` passes over it in silence, but the script that makes the cloud machines refuses to start without that file, so a pass would again be followed by a stop.
- **Comparing the accounts behind the two credentials is left out,** as #736 says: it is asked for in the infrastructure repository.
- **The parity test's stubs hold until the event they are for,** with a deadline, in place of `sleep 1`, `2` and `20`. The time limits of 18 and 20 s go. That the job was stopped is shown by its process being gone when the run returns, and that it was not waited for by the absence of its `job end` line; the line alone would not show the first, since a job left behind has not written it yet (plan review).
- **The limit on a whole run is a watchdog in the test's own `run.sh`,** not `system2(timeout =)`. Measured: a limit of 2 s there returned only after the 7 s job had ended, because the script runs in a process group of its own.
- **The overlay refusal sits where a manifest's files are resolved** (`.lnk_config_resolve_files()` in `R/lnk_config.R`), which runs on the merged manifest, so a parent's overlay is refused through its child too, and a child that declares the entry again without one loads.
- **The release hook file names this repository's own script and nothing else.** It is public.
- **The two October research files keep their tables.** Nothing is built or measured again for them.
- **An unanswered open decision is not an answer for #725's box.** With no answer the runbook sentence is written as (a), and the box stays open with the pull request saying so. The pull request then does not close #725.
- **Version:** `Bump: patch`, or `minor` where the owner takes (b) below.

## Where and when the heavy checks run

Move 17's province-wide runs hold the local database of the machine this branch is on, and their minutes set how the next run is packed. So:

- While one of its gates or runs is going, or its checks are not yet reported as passed, this branch runs there only single test files that open no database connection, one at a time. It queries nothing and builds nothing in that database.
- The load proof, the full test suite and the scratch-schema proof (all Phase 5) run on another machine; the last two need a local database there, the load proof needs none. Or they run here in a gap between move 17's runs, after a comment on #502 says the database is free and no later run has been launched.
- Before each of them, read #502's newest comments again. An answer from earlier in the session is not a current one.

## Open decisions

1. **Should the published habitat export carry the fish records behind each lifted barrier?** Today it carries the barriers and the lifts, not the records. This is the gate #736 names and the first box of #725.
   - (a) Recommended: no. The records stay in the database of the machine that built them, where the one reader found takes them, and the runbook gains a sentence that they are left out on purpose. Nothing published changes.
   - (b) yes, as a third table for each group from the next export on. Someone reading the published barriers can see which fish records lifted one. The records' keys and dates, our own sightings among them, become public with the rest when the export is opened, and a copy someone has downloaded by then cannot be taken back. Every machine must update the package before its next one-group run against such an export.
   If not answered: nothing is added to the export, as (a), and the runbook says so.

## Phase 1: Batch 78, the token check (#731)

- [ ] Before building: the backlog's members re-check for batch 78, as /planning-init step 4 gives it
- [ ] Write the failing tests in `tests/testthat/test-study_area_hosts.R`: the three rows of #731's table; two `*.auto.tfvars` where the later name wins, with names that a locale sort would order the other way; a name beginning with a dot; a commented-out line; an `*.auto.tfvars` symlink with no target; `terraform.tfvars` absent, and a link with no target; a JSON variable file beside them (`terraform.tfvars.json` and `*.auto.tfvars.json`), named and refused; no token anywhere, with `TF_VAR_do_token` set and not set. In the row where only an `*.auto.tfvars` has the token, `terraform.tfvars` is there without one. Every case asserts that no output holds the made-up token
- [ ] A test row for each form refused by file name: an empty string, `null`, a heredoc, a value holding a backslash, `${` or `%{`, two assignments in one file, a file with a `/*` comment, and a matching name that is unreadable or a directory
- [ ] `hosts_tofu_token()` in `data-raw/study_area_hosts.sh`, and its line in that file's header of globals
- [ ] The driver's check in `data-raw/study_area_run.sh` calls it. The "not found" and the HTTP 401 messages name the file it read. The token still reaches `curl` on standard input, never on a command line. Both variables are unset afterwards
- [ ] A source test that the driver's check calls the function and names no fixed `terraform.tfvars`
- [ ] `csv_lines()`, `recompute_one()` and `run_recompute_pool()` keep their first lines: `tests/testthat/test-recompute_parity.R` still finds them

## Phase 2: Batch 78, the parity test on a busy machine (#732)

- [ ] Before building: the backlog's members re-check for batch 78, as /planning-init step 4 gives it
- [ ] List in `findings.md` each place in `tests/testthat/test-recompute_parity.R` that rests on the clock, with what it is there to show. At the plan's read: the wait for the `at` line (100 tries of 0.1 s, then the signal goes anyway); the job stub's 20 s and 1 s; the 2 s in `slow_digest`, `slow_restore` and `slow_drop`; the limits of 18 and 20 s
- [ ] The wait for the `at` line gets a deadline (60 s). When it passes, no signal is sent: the run is killed and ends with a status of its own, which the test reports
- [ ] Every run, those with no signal included, has the watchdog: at its limit it says so, kills the script's process group and the reader, and exits with its own status. The limit (240 s) is longer than the deadlines inside one run added up. An environment variable shortens the deadlines for the broken copies. A test shows that a stub which never ends is cut off and leaves no process
- [ ] The job stub writes its process id, then holds until it is released, its deadline (90 s) passes or its temporary directory is gone. Where a signal is sent nothing releases it. Where none is sent (the `0` case) the run releases it once the reader is gone
- [ ] The `slow_digest`, `slow_restore` and `slow_drop` stubs hold until the run has sent its signal, in the process-group cases too. The release is a file written after the signal that stays, since `slow_drop` holds a second time in the exit handler's own restore
- [ ] `expect_lt(r$secs, 18)` and `expect_lt(r$secs, 20)` go. In the signalled cases of both tests `job end` is asserted absent and the job's process gone
- [ ] A new case: a pass fails with a reader present, the stub that ends the sessions holds, and TERM arrives there. The rows still go back, the copy is dropped and the script says "restored". No test sends a signal once the exit handler has started from a plain failure
- [ ] The file passes in both shells it drives (bash 3.2 and the newer one)
- [ ] The fault shown without load: the stub's `job start` line delayed by 11 s, and separately the signal delayed by 3 s. The file from `main` fails each and the new one passes both
- [ ] Broken copies of `data-raw/recompute_parity.sh` through `LNK_TEST_PARITY` each fail at least one test inside the limit: the jobs are not stopped; only the direct job is stopped, not what it started; the signal traps are gone; the trap's body does not ignore the other signals; the exit handler does not (the new case is for this one); the copy is dropped outside the restoring transaction; the rows are not put back. Record which test each fails. One that none fails is reported as redundant code, not counted as proved

## Phase 3: Batch 79, two research files (#723)

- [ ] Before building: the backlog's members re-check for batch 79, as /planning-init step 4 gives it
- [ ] `research/observation_breaks.md`, each section read against `R/lnk_pipeline_break.R`, `R/lnk_observation_records.R`, `R/lnk_pipeline_access.R` and `RUNBOOK.md` §2c. "Owed" goes or says what is true: the province-wide `default` build of 2026-11-03 (link 0.78.2) has the tops. It says that since 0.84.0 a species' records include its alias codes, so its highest record can be filed under another code, and that a record's date can keep it out
- [ ] `research/known_suspected_km.md`, read against `R/lnk_observation_records.R`, `R/lnk_pipeline_access.R`, `R/lnk_rollup_wsg.R` and `RUNBOOK.md` §2c. The header no longer says #398 and #400 block it (both closed 2026-11-17). "What will move these numbers" becomes what moved after them. The export's access column is done (#423, link 0.85.0)
- [ ] Each file says, for each group of tables, the link version and commit it was built at, since a before and an after build can share a version (0.69.1 for both of #396's). The source is the log's README or stamp, or `DESCRIPTION` at the commit it names. Each also says that the record rule of 0.84.0 came after them. The October measurements stay, dated
- [ ] No build is called "the next run": each is named by date and version
- [ ] Each `**Verified:**` line carries the date of this read and says that nothing was built again
- [ ] `research/README.md`: the two rows change only where they no longer describe the file ("what will move them" in the second one)
- [ ] Every statement changed is listed in `findings.md` with the line of code or the issue that settles it

## Phase 4: Batch 80, six small steps (#725), and one join

- [ ] Before building: the backlog's members re-check for batch 80, as /planning-init step 4 gives it
- [ ] **Release hook.** `.claude/release_hook` with `run: Rscript data-raw/vocabulary_version_fill.R {version}` and `writes: inst/extdata/vocabulary.csv`, added with `git add -f`. Proved in a scratch clone by the merge procedure's own hook runner: a planted `next` row is filled and the one file named; with no `next` row nothing changes; before the version is written it refuses and puts the tree back
- [ ] `CLAUDE.md`'s rule on `next`: the hand step goes, the check on the tag stays, and a merge done without the procedure still says what to run. `RUNBOOK.md`, "Adding a token", says the same
- [ ] **Overlay refusal.** Failing tests first, in `tests/testthat/test-lnk_config.R`: each of `parameters_habitat_thresholds`, `parameters_habitat_method`, `species_modelled` and `parameters_mapping_code_rules` with an overlay is refused, by name, in a bundle's own manifest and through a parent; a child that declares the entry again without one loads; an overlay on `wsg_species_presence` still loads; every shipped bundle still loads
- [ ] The refusal in `R/lnk_config.R`, ahead of the check for a missing overlay file so the message names the real fault, its line in the help, and `man/` rebuilt. Grep `R/` once more for a declared file read by path, so the four are all of them
- [ ] `RUNBOOK.md` §7 ("Never put an overlay on the thresholds or the method table") and the one sentence of `CLAUDE.md` say that it is refused, for the four files
- [ ] **Scoring floor.** `data-raw/habitat_variants_score.R` defaults to `--floor=expected`: the option, its comment and the usage line. `research/habitat_scoring.md` changes in both places, the default and what the flag does: it sets the label "floor of record", and a model or bundle variant is decided on the expected count whatever it says. The table's record of step 5 (`found`) stays
- [ ] `RUNBOOK.md` §8d: `--minutes-exclude=KTSU,OKAN` is said to be an example from 2026-10-23, since both groups have been measured again
- [ ] `RUNBOOK.md` §6d: the last sentence of "Not yet" (flow from wet, #331) goes
- [ ] **The export and the lift records,** by the owner's answer. (a): a sentence in `RUNBOOK.md` §6d that `barrier_override_evidence` stays in the building machine's database on purpose. (b): the third table, over the last ten files of the batch's Touches line; where that proves more than a small change, it is filed as an issue of its own naming move 56, and #725's box names it
- [ ] **The join.** The `--bcfp` views of `data-raw/build_species_views.R` join the mapping codes on `id_segment` and `watershed_group_code`. `data-raw/maps/_lnk_map_compare.R` is left
- [ ] #725's boxes ticked in its body, each with what was done

## Phase 5: The checks that need a free machine, and the pull request

- [ ] #502's newest comments read again, and the place for these checks chosen by the section above
- [ ] The load proof: with about twice as many busy loops as the machine has cores, the new parity test passes three times, and its time on a quiet machine is recorded beside the old one's. The file from `main` is run under the same load and its failing lines recorded. Where it passes, that is said, and the proof without load (Phase 2) stands for the fault
- [ ] The view proof: a scratch schema of this branch's own with small `streams`, `streams_habitat_bt` and `streams_mapping_code` tables in which two groups share `id_segment` values. The script from `main` gives more rows than `streams`; the new one gives exactly as many, each with its own group's code. The schema is dropped after, and the output kept under `data-raw/logs/`
- [ ] The full suite through `data-raw/source_tests_run.R`, with its skip list read
- [ ] `lintr` on the changed R files against `main`: nothing new
- [ ] `NEWS.md` under a development heading, in the package's own terms
- [ ] `origin/main` merged in (an open pull request also edits `RUNBOOK.md` and `data-raw/README.md`), and the changed files' tests run again
- [ ] The pull request says that #203 stays open, and that `R/lnk_config.R` and the driver are on the modelling path, so the pre-run gate's record is void for the next run started from `main`. Move 17's branch carries neither
- [ ] It closes #736, #731, #732 and #723, and #725 once its six boxes are ticked. It also says that it adds `.claude/release_hook`, a command every release will run, so the merge is the owner's to make

## Owed at the end (reported, done after merge)

- [ ] The place the cloud token is kept may change only once move 17's (#502) last cloud run has launched, or its branch carries this fix: until then that branch's driver reads `terraform.tfvars` alone. `terraform.tfvars` itself has to stay, since the script that makes the cloud machines stops without it

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: #731 by a test per row that fails on the old read; #732 by the old file failing and the new one passing with the same delays, by the new one passing under load, and by broken copies that still fail; #723 by a claim-by-evidence list; the hook by its runner in a scratch clone; the refusal by tests that fail without it; the view by row counts on two groups.
