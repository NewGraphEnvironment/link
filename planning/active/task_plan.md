# Task: Try a watershed group once more when a stuck statement is cancelled at the bound (#745)

`study_area_run.sh` gives every modelling statement a bound (`--statement-timeout`, 30 minutes by
default). When a group hits it, `wsg_run_one.R` prints `TIMEOUT after ...`, the driver warns that the
group failed, and the group is left out. The statement is almost always fresh's near-river walk, and the
stall belongs to the session, not the group: built again on a quieter database, such groups finished in
minutes. After this change the run itself builds such a group once more, in a new R process and a new
database session, so a provincial run ends complete.

Scope: the second try only. Why the walk stalls is fresh's own issue. Province-wide runs planned in #502
wait for this merge.

## Decided at the gate

All mechanism, decided in the plan on 2027-01-02; none changes stored data.

1. **The second try comes at once, before the leg's next group.** The draft put it after the leg's other
   groups, on the view that later is quieter. Two findings reversed that:
   - The likely cause, found the same day (#487): the walk's indexes are built seconds before it is planned,
     and PostgreSQL leaves them out of the plan while another transaction that has written is still open. So
     what counts is an open writer at the moment of planning, and the session keeps that plan to the end.
     Tested on made-up rows, not on a real group.
   - The end of the dispatcher's leg is when the run's own long writers are busiest. In three of the four
     multi-host runs with recorded phases, a consolidate was running across that moment, for up to 32
     minutes after it. In two of them one table's copy alone wrote for 29 and 35 minutes across it
     (findings, "Consolidates and the end of the dispatcher's leg").

   A try at once plans its walk about 30 minutes after the one that stuck. It also keeps the groups
   downstream-first, and lets the early recompute go on sooner. Its weak case is one writer open across
   both tries: another session's long build, as on 2026-12-07, or the run's own consolidate, whose longest
   single transaction on record held for 29 to 44 minutes. The second try then sticks too, and the group fails
   as it does today. The runbook will say to look for a consolidate across both tries in `<TS>_phases.tsv`. A
   recompute of the run itself can also be writing then; that chance is the same for every group. Nothing waits for a writer to end: the walk is planned minutes into a build, so a check before the
   build would not hold.
2. **One bound for both tries; no shorter first bound.** The record does not support a number below 30
   minutes. Whole groups that finished have taken 27.0 minutes (QUES, 2026-11-03), and 20 to 24 minutes in
   several groups since. The only walks over 10 minutes that finished and were sampled (QUES, 2027-01-01)
   are known only as "at least 10.2 and 10.9 minutes". A cut at 20 would save about 10 minutes per stall and
   could cancel a group that was going to finish. Revisit when walk times are recorded.
3. **The signal is an exit status, not log text.** `wsg_run_one.R` exits 75 when, and only when, its
   failure was a statement cancelled by the statement bound, and 1 for any other error. Not 124: the
   pre-run gate reads 124 as "killed at the wall-clock bound". A probe showed the status can be set with
   `tryCatch()` outside the calling handler, and the `on.exit` that marks the log row still runs.
4. **One loop, in one file, for every host:** a new `data-raw/wsg_run_bucket.sh` that defines one function.
   The dispatcher's leg sources it and calls the function in the subshell it has now; `remote_leg_cmd` runs
   the file on cloud hosts and workers, through a last line that runs the function when the file is executed.
   Sourced, the loop keeps the driver's command line, so `pkill -f study_area_run` still stops it between two
   groups. As a process of its own it would go on through the rest of the bucket after the driver was killed. Today the loop exists twice, once in the driver
   and once inside an ssh string; a retry written twice would drift. It must run on bash 3.2, which a
   worker may have. It adds no exported variable: the HEAD guard and the try number are arguments, so
   nothing in a worker's `~/.Renviron` can beat them.
5. **The test hook takes an optional `:1`:** `LNK_TEST_STALL_WSG=NBNK` stalls every try, as now;
   `NBNK:1` stalls the first alone.
6. **The stall files stay one per group.** Both tries write into the same host log and `run_stalls`
   keeps every row in log order; `query_start` and `pid` tell the tries apart. A test pins it. Recording the
   writer itself (transaction ids of other sessions) is the sampler's, for #487.
7. **The pre-run gate does not retry.** It measures slowdowns, so a stall there stays a failure.

## Run decisions for the proof (Phase 4)

Stated here, as the repository's rule on modelling runs asks. Scratch only; nothing persisted is touched.

- config `default`; schema `fresh_745` (new, dropped afterwards); alternative: `bcfishpass`, not needed
- groups NBNK and EUCH, as an exact bucket (`--buckets-exact`), dispatcher only: under two minutes each on
  record. Species: those `default` models in the two groups
- `LNK_GUARD_DOWNSTREAM_NOTE="driver test of the second try (#745), scratch schema"`: EUCH's recompute
  check reads 23 groups an empty scratch schema does not hold, and since 0.93.0 the driver refuses such a
  run before it starts unless a reason is given
- `--statement-timeout=2 --stall-sample-after=1`, `--pretest-note` (a driver test, not a product run);
  no `--refresh-primitives`; `dams` and mapping code as the driver sets them; recompute width default
- **only while no other build is running on that database.** Check `pg_stat_activity` and the process
  list first

## Phase 1: the group script says which failure it was

**No test in Phases 1 to 3 may reach `lnk_pipeline_run()` for a real group, on the old code or the new.**
The old script reads `NBNK:1` as no hook and would build the group, dropping the `working_<wsg>` of any
build in progress. So these tests use no database, and everything that models is in Phase 4.

**Nor may any test write to the local database while another build runs there:** an open writer is the likely
cause of the stall itself, and `skip_if_no_db()` connects wherever the database answers. Until Phase 4 run only
tests that need none, and the rest where no database answers (a container, or the pull request's checks). The
whole suite against the database runs in Phase 4's quiet window.

What stays in `wsg_run_one.R`'s own text, because the pre-run gate and existing tests read it there: the calls
to `lnk_pipeline_run()`, `lnk_wsg_downstream_check()` and `.lnk_timeout_statement()`, `name_timeout()`, and the
formats of its `TIMEOUT` and `stall samples` lines.

- [x] Tests first, failing, on small functions the script sources (`data-raw/wsg_run_try.R`): reading the
      hook's value with the try number (`NBNK`, `NBNK:1`, and every malformed form refused), and the exit
      status for an error. A stub that raises `canceling statement due to statement timeout` gives 75, and its
      `on.exit` has run; any other error gives 1 with R's usual message; `due to user request` and a lock
      timeout give 1
- [x] `data-raw/wsg_run_one.R` uses those functions for both the downstream check (today its own
      `quit(status = 1)`) and the pipeline call; a structural test holds both to the one function. A timeout on
      dropping the working schema after the group is done stays a warning, exit 0
- [x] `data-raw/wsg_run_one.R`: third argument, the try number (default 1; only 1 or 2 accepted)
- [x] The hook's two other checks take the new form and still refuse anything else: the driver (before
      anything runs) and `remote_leg_cmd`. Existing refusal tests kept, `NBNK:2`, `NBNK:` and a newline
      added
- [x] Header comments: the exit statuses, the third argument, the hook
- [x] `test-pretest.R` passes at the end of the phase, since it reads this script's calls

## Phase 2: one loop for every leg, with the second try

- [x] Tests first, failing, with a stub `Rscript` that exits by group and try, run under both bash 5 and
      `/bin/bash` where that is 3.2:
      - nothing stuck: every group once (the normal case)
      - stuck on the first try alone: that group again straight away, then the rest; script exits 0
      - stuck on both: two tries, never three, and the rest still run
      - first stuck, second fails for another reason: two tries, and the second's reason is said
      - exit 1: one try only
      - a group's own process killed (exit 137 or 143): one try, a `[WARN]`, the loop goes on, exit 0
      - the script itself killed: non-zero, so no end marker
      - the driver's leg killed by `pkill -f` on the driver's name while a group builds: no further group
        starts. Shown to fail with the loop as a separate process
      - HEAD moved: no group runs; moved between the tries: no second try, and the line says why
      - `--head=` given but empty: nothing runs (today an empty SHA matches no HEAD)
- [x] `data-raw/wsg_run_bucket.sh [--head=<sha>] <host label> <config> <WSG>...`: everything in the function,
      and the call and `exit` on one last line, since bash reads a running script from disk as it goes and
      this one runs for hours. For a group that exited
      75 it prints one `[wsg_run_bucket] <WSG> try <n>: ...` line per try, with the minutes and how it ended.
      No line may match what the accounting reads (`[wsg_run_one] <WSG> done` or `SKIP`). Other failures keep
      the `[WARN]` line
- [x] The dispatcher's leg in `study_area_run.sh` sources it and calls the function, with the same
      environment as now, and starts no bash of its own for the loop (a structural test)
- [x] `remote_leg_cmd` calls it; the worker's HEAD check moves into it, and covers the second try. The end
      marker prints only if the script ran to its end, so a missing script or a killed loop is not read as
      an ended leg
- [x] Update the tests that read the old loop's text: `test-lnk_pipeline_prepare.R`,
      `test-study_area_finish.R`, `test-study_area_remote.R`. Each keeps what it guards (gate off, bound,
      threshold, run identity on both legs); the two that run the remote loop run the script instead
- [x] The new files join `PRETEST_LINK_PATHS` and `data-raw/pretest_inputs.csv` (the loop `unexercised`, as
      the driver is; the R file `any`, as `wsg_run_one.R` is). The two checks for a run still alive on a host
      learn the loop's name: `state_clean.sh`'s list, with its test, and the `pgrep` advice in
      `study_area_hosts.sh`, which today finds the loop only because the ssh string names `wsg_run_one.R`

## Phase 3: the run's report names every retried group

- [x] Tests first, failing: a run whose retried group finished is complete, names it with its host and both
      times, and does not list it under `statement bound hit`; stuck on both tries: INCOMPLETE, named with
      both times, its statement and samples as now; second try failed for another reason, and second try not
      run, each with the reason the loop gave; a first try with nothing after it (a leg that died) says so;
      nothing printed when nothing was retried
- [x] `run_retries` in `study_area_finish.sh`, beside `run_timeouts`: reads the `[wsg_run_bucket]` lines of
      the run_uid's host logs, unanchored and byte-wise, never fatal. It only collects, and runs first in
      `run_finish_report`, before the host-speed hint that needs it; the lines are printed before the
      INCOMPLETE branch, so a complete run shows them too
- [x] The host-speed hint: where a leg held a retried group, the hint prints the quoted
      `--skip="<host key>:<reason>"` that leaves it out. A complete run can now hold a 30 minute stall, which
      would be learned as a slow host. The dispatcher's log is named `local` and the calibrator knows it only as
      `dispatcher`, so the name is mapped, and a test reads the printed argument as the calibrator does. The
      hint's variables have defaults, since tests call it alone
- [ ] Two pins on code this work does not change, each shown able to fail by breaking that code. The existing
      `run_stalls` test gains a second pid, so both tries' samples are told apart in the one file. And
      `recompute_landed`'s query does not count a group whose newest row is open, and does once a later row is
      closed: a small scratch schema, written now and run in Phase 4's window
- [x] `RUNBOOK.md`: the sections on a runaway statement, the stall samples, a missing group and persistent
      workers, and the paragraph on killing a run; `data-raw/README.md`'s table; the driver's header. `NEWS.md` entry under the development
      heading: what changed for someone running a build, that the pre-run gate runs again, since
      `wsg_run_one.R` and the driver changed, and that a parent table pairs two builds only when both were
      made before this release or both after it, for the same reason

## Phase 4: proof on the database

Waits until no other build is running on that database. Evidence in `data-raw/logs/statement_retry_745/`,
with the environment stamped and host names redacted. Before the change is already on record:
`data-raw/logs/stall_sample_487/driver_run.out` shows the hook, one try, INCOMPLETE and exit 1.

- [ ] Driver, hook `NBNK:1`, bucket `NBNK,EUCH`: the log's order is NBNK (timeout), NBNK (done), EUCH;
      coverage finds both, recompute and compare run, exit 0, and the report names NBNK with both times
- [ ] Driver, hook `NBNK`, in the same schema: two tries, EUCH still built, INCOMPLETE, NBNK named as holding
      an earlier run's rows (the run above built it), exit 1; the one sample file holds two backend pids
- [ ] The whole test suite against the database, in the same quiet window
- [ ] **A real timeout part way through the persist step, and nothing half-written survives.** All with
      `LNK_SCHEMA=fresh_745 LNK_LOAD=loadall LNK_GUARD_DOWNSTREAM=warn LNK_HABITAT_GATE=0`, a run uid of its
      own in `LNK_RUN_UID`, and the 2 minute bound in both `PGOPTIONS` and `LNK_STATEMENT_TIMEOUT_MIN`:
      1. Build EUCH cleanly. Keep a digest per persisted table for the group (run ids and times aside)
      2. Mark the group in every one of those tables: change a value in its rows, and add a stray row where
         the keys allow. Every digest must now differ. Leave other groups alone, since access reads them
      3. Run `wsg_run_bucket.sh` on EUCH alone while a second session holds one of its `streams_habitat_<sp>`
         tables in `SHARE` mode, released when the log shows the first timeout. That lock lets
         `lnk_persist_init()` past and stops the `DELETE` in `lnk_persist_write()`; confirm it in the named
         statement
      4. At the first timeout, before the release: `streams` matches the clean digest and the locked table is
         still marked, so the group really is half-written
      5. After the second try: every digest equals the clean one. The `log` table holds an open row and a
         later closed one, which `study_area_verify.sql`'s query reads as superseded
- [ ] Drop the scratch schemas

## Owed at the end (reported, done after merge)

- [ ] Run the pre-run gate again before the next provincial run (its record is void once this merges)
- [ ] Tell the session holding #502 that this has merged, since its later runs wait for it, and that a parent
      table built afterwards needs both of its networks built on the same side of this merge

## Validation

- [ ] Tests pass
- [ ] `/code-check` clean (each commit, or once over the branch with `/code-check branch`)
- [ ] PWF checkboxes match landed work
- [ ] `/planning-archive` on completion

How each change is proved: every new test but the two pins is shown failing on the code before it. For the
five that matter most, put the defect back and see the test fail: exit 75 for every error, a retry loop with
no limit, an end marker printed after a failed script, an empty `--head=` read as no guard, and the
dispatcher's loop as a process of its own. Phase 4 is the end-to-end proof. The remote leg is
proved with the stub `ssh` the tests already use, running the same script; no cloud host is started for it.
PR body: `Bump: minor`.
