# Code-check round 3 (enumeration), #745, at f26b7690

No bug in the code that runs. The loop, the exit status and the report behave as intended in every state I
could drive without a database. Seven false or stale statements and one narrow guard, all marked fragile.

## Checklist read

- code-check-python.md: in full (11 headings).
- code-check.md: the prose of all 14 mechanisms (table rows skipped), and 9 more: "Do not edit files a long test run
  is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "A preview flag is only safe if
  it previews", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing
  enforces it", "An assertion that matches an interpolated value cannot see the claim around it", "Process
  Visibility", "Secrets in Committed Files", "Credentials". 16 not read.
- code-check-shell.md: 22 of 81, without their evidence blocks: reading a file line by line, two bash 3.2 traps,
  Quoting, Diagnose env/PATH, Parallel writers, BSD vs GNU sed/grep, Git plumbing defaults, numeric grammar,
  `if ! cmd; then rc=$?`, `pgrep -f`, `local` in one statement, macOS awk, macOS sed, sed replacement, failed `cd`,
  apostrophe in a comment, Tailscale SSH exit 0, awk `-v`, `for x in $(cmd | grep)`, `a && b || c`, pipefail and
  SIGPIPE, ssh inside a stdin script. 59 not read.
- code-check-r.md: 19 of 145, without their evidence blocks: top-level `on.exit()`, `data-raw/` loads the source tree,
  tests that silently do not run, `error` not `failed`, helper and `setup.R`, `skip_if_not()`, RPostgres commits
  nothing, tests under `R CMD check`, `sort()` and locale, `tryCatch(warning = )`, word boundaries, Postgres row order,
  `information_schema`, Rscript reads as it runs, undeclared `pkg::`, `c()` dispatch, `system2()` status,
  `Rscript -e --args`, nested `tryCatch()` handlers. 126 not read.
- code-check-spatial.md: none of 103; the diff touches no spatial call.

## Mechanism

Every earlier false statement came from one assumption: **a cancelled statement has one fate, and a group has one
build per run.** It has four fates (caught in silence, caught with a warning, raised under `wsg_try()`, raised outside
it), and a group now has up to two builds, with a log row for none, one or both. Sentences written for the single case
are where the remaining false ones are.

## Findings

- **[severity: fragile]** RUNBOOK.md:3809-3810 — "It crosses ssh only as a four-letter group code (`remote_leg_cmd`)"
  is false now. `remote_leg_cmd` passes `ADMS:1` as well (data-raw/study_area_remote.sh:112; the test at
  test-study_area_remote.R:275 expects it). The next sentence of the same bullet introduces `:1`, so the bullet
  contradicts itself about what reaches a remote host. Fix: "only as a four-letter group code, with or without `:1`".
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** data-raw/wsg_run_try.R:13-15 — "A cancel that is caught where it happens never gets here, so
  it is a warning and no second try: the final drop of the working schema, and the run-log writes that only warn."
  The second half is false for the catches that say nothing. Probed with no database: a cancelled flow-coverage count
  (`.lnk_log_discharge_coverage()`, R/lnk_log.R:1227) under `wsg_try()` returned NA for both counts, the handler was
  not called, and there were 0 warnings. The same holds for the persisted-groups read (R/lnk_log.R:1147, records an
  empty `wsg_upstream`), the bcfishpass log read (1450), `.lnk_log_run_fail()` (1356), the index and view
  reads (R/lnk_persist_init.R:353, 406) and the `try(..., silent = TRUE)` drops in `on.exit()`. Someone looking for a
  swallowed 30 minute cancel would search the log for a warning that is not there. **This sentence was changed by an
  earlier round.** Fix: "it brings no second try, and not all of them warn", with the two as examples. RUNBOOK.md:3823-3825
  makes no claim about a warning on every catch and holds.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/wsg_run_try.R:10-11, data-raw/wsg_run_one.R (header, "Exit status") — "2 refused
  before anything ran (a missing or malformed setting)", beside "1 any other error". Most malformed settings exit 1:
  `LNK_KEEP_WORKING` (wsg_run_one.R:136), `LNK_GUARD_DOWNSTREAM` (140), a bound that differs from
  `LNK_STATEMENT_TIMEOUT_MIN` (154), `LNK_HABITAT_GATE` (244), the stall hook with no bound (247), and no arguments at
  all (59; run: exit 1). The loop treats 1 and 2 alike, so nothing builds wrongly; a reader of `failed (exit 1)` is told
  the group ran when it did not. Fix: say 2 is the refusals made before link is loaded, and that later ones exit 1.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** RUNBOOK.md:3796-3799 and data-raw/wsg_run_one.R:206-208 — "The log row stays open with notes,
  as for any failed build" and "the try then ends with its exit status, the log row left open". Both are written for the
  downstream check too (the RUNBOOK sentence before names its queries; `name_timeout()` is passed to both calls), and
  there no row exists yet: `.lnk_log_run_start()` runs inside `lnk_pipeline_run()`. The stall hook sleeps before it as
  well, so the documented exercise leaves no row. RUNBOOK's next section says it correctly ("or there is none when it was
  stopped before the pipeline opened one"). Fix: the same clause in both.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** data-raw/study_area_verify.sql:512-515 (and 298-302) — an open row that a later finished row
  supersedes "is the link#348 path (fail, re-model by hand under the run_uid, --recompute-only)". Since this change a run
  makes that pair by itself whenever a second try finishes, so the NOTE the verifier prints on a clean run points the
  reader to a re-model by hand that never happened. The check is right; its stated cause is not. Fix: name both causes.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** research/study_area_run.md:27 — "A statement past `--statement-timeout` ... is cancelled
  server-side ... and named in the report." A complete run no longer names it. Run on a log of a group cancelled and
  then finished, `run_finish_report` printed the group, its host and both tries and no statement, exit 0;
  `run_timeouts` is asked only inside the missing-groups branch (study_area_finish.sh, `run_timeouts "$COV_MISSING"`).
  Step 4 of the same file ("one group at a time, soft-failing per group") also says nothing of the second try. Fix: the
  group is built once more, and the statement is in the host log, and in the report only when the group is missing.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** RUNBOOK.md:3754 (heading, quoted at 964-965) and NEWS.md:3 — two more sentences wider than the
  code. "A runaway statement fails its group" is no longer so for one runaway statement: it costs a try. And "names every
  group whose first try was stopped, with its host and both times": there is no second time when the worker's HEAD moved
  or the leg ended first (`try 2: not run, HEAD moved off ...`, `no second try recorded (the leg ended first)`). Fix: for
  the heading, "A runaway statement is cancelled at the bound", with the quote at 964; for NEWS, "and how each try ended".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/logs/statement_retry_745/driver_proof.sh:3-4, 9 and persist_proof.R (`busy`) — both say they
  refuse "beside any other build", and both look for four process names. `wsg_run_bucket` is not one, though this diff
  added it to `LIVE_RE` in state_clean.sh for the gap between two groups on a worker. `habitat_variants_build.R` is not
  one either, and it builds groups too (under a working-schema prefix of its own, so it would share the load and the
  lock waits, not the working schema). The second test counts sessions whose state is not `idle`, so a build that is
  between statements, in R, passes both. The case that loses work: this machine serving as another dispatcher's worker,
  caught between two groups, where only `wsg_run_bucket` shows; a proof's build then drops `working_<wsg>` if that loop
  reaches the same group. Unlikely, since the proofs build only a few small groups. **These refusals were changed by an earlier
  round.** Fix: add the two names; the session test can stay if the comment says it sees only running statements.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The token: what 75 stands for

75 is computed from one thing: `conditionMessage(e)` holds `statement timeout`, for an error that reached `wsg_try()`.
The loop reads it as "the session was stuck, a new one may not be".

| input | token | covered? |
|---|---|---|
| cancel raised in the downstream check, the hook or `lnk_pipeline_run()` | 75 | yes |
| cancel re-thrown by `.lnk_db_execute()`, `.lnk_views_execute()`, `.lnk_wide_species_align()`, a transaction, or fresh's `.frs_walk_scope()` and `.frs_unique_key_ensure()` | 75 | yes: each keeps the message |
| cancel caught where it happens, silent or warned | 0, or whatever the group ends with | no second try, by design; see the second finding |
| cancel in the script's own two bound queries (`SHOW`, `pg_settings`), outside `wsg_try()` | 1 | not covered; neither waits on a table, so not reachable in practice |
| server messages in another language | 1, and no `TIMEOUT` line | not covered; the databases run in English |
| lock timeout, cancel on request, connection ended | 1 | correctly not 75 |
| a statement that is slow and not stuck | 75 | the token cannot tell them apart; costs one more bound, as RUNBOOK says |
| process killed (137, 143), Rscript missing (127), the gate's 124 | itself | correctly one try |

No case gives 75 without a statement cancelled at the bound.

## (A) Claims: 97 members, 86 hold, 11 false

Built from every added or changed comment and prose line of the diff, in file order, then the copies elsewhere.
Short forms; "F" points to a finding by its order above.

| # | where | claim | verdict, and what decides it |
|---|---|---|---|
| 1 | NEWS 3 | builds a group once more when a statement is cancelled at the bound | holds: bucket.sh, `rc = 75 && try = 1` |
| 2 | NEWS 3 | at once, new process, new session, whichever host | holds: one loop, `Rscript` per try |
| 3 | NEWS 3 | any other failure is one try | holds: bucket.sh `break` |
| 4 | NEWS 3 | stuck twice fails as before, run INCOMPLETE | holds: coverage classes unchanged |
| 5 | NEWS 3 | every retried group, its host and both times, on a complete run too | **false** for a second try not run: F7 |
| 6 | NEWS 3 | the host-speed command leaves that leg out | holds: `RETRY_SKIPS` |
| 7 | NEWS 4 | exits 75, and 1 for any other error | holds of a group that failed; refusals are 1 or 2, F3 |
| 8 | NEWS 5 | `:1` stalls the first try alone | holds: `wsg_stall_hook()` |
| 9 | NEWS 6 | the gate runs again, two files changed | holds: a record clears only files mapped `none`; these are `any` and `unexercised` |
| 10 | NEWS 7 | parent pairs only on one side of the release | holds: `streams_parent_code_why()` refuses any changed file not `none` |
| 11 | NEWS 7 | no output and no token moves | holds: no file in R/ or inst/ changed |
| 12 | RUNBOOK 3672 | open row and a later closed one, finished by the later | holds: `max(date_start)` in `run_coverage` |
| 13 | RUNBOOK 3754 | heading: a runaway statement fails its group | **false** for one: F7 |
| 14 | RUNBOOK 3761 | cancelled, built once more, cancelled again fails like any other | holds |
| 15 | RUNBOOK 3782 | too tight costs a second try, a re-model, a `--recompute-only` | holds |
| 16 | RUNBOOK 3783 | both tries have the same bound | holds: one environment for both |
| 17 | RUNBOOK 3784 | 27.0 min, QUES, 2026-11-03 | holds: research/study_area_run.md |
| 18 | RUNBOOK 3795 | the guard's queries run under the same handler, exit 75 | holds: both calls in `wsg_try()` |
| 19 | RUNBOOK 3797 | a `[wsg_run_bucket]` line, a `[WARN]` after a second cancel | holds |
| 20 | RUNBOOK 3798 | the log row stays open with notes | **false** before the pipeline opens one: F4 |
| 21 | RUNBOOK 3800 | both tries cancelled: class, and `statement bound hit:` | holds: probe; it also lists cancelled-then-failed |
| 22 | RUNBOOK 3809 | crosses ssh only as a four-letter code | **false**: F1 |
| 23 | RUNBOOK 3811 | fails after two tries of a minute, the run carries on | holds |
| 24 | RUNBOOK 3812 | `:1`: second finishes, run ends complete | holds by code; Phase 4 runs it |
| 25 | RUNBOOK 3818 | a stall is the session's; LNTH 4.4 min; a run does that itself | holds: recorded in findings.md |
| 26 | RUNBOOK 3822 | only on 75, a statement the bound cancelled | holds |
| 27 | RUNBOOK 3823 | a cancel caught where it happens brings no second try | holds: examples, not a list |
| 28 | RUNBOOK 3825 | any other failure one try, never a third | holds: tested with a stub stuck six times |
| 29 | RUNBOOK 3826 | the one loop; sourced on the dispatcher, run as a file elsewhere | holds: no other caller but the gate |
| 30 | RUNBOOK 3828 | the second try asks for HEAD again, as every try does | holds: the check is inside `while` |
| 31 | RUNBOOK 3830 | PostgreSQL leaves the new index out while a writer is open; likely cause | holds as worded ("likely") |
| 32 | RUNBOOK 3834 | plans again about 30 minutes later | holds at the default bound |
| 33 | RUNBOOK 3834 | waiting would put it where consolidates write | holds: three of four recorded runs |
| 34 | RUNBOOK 3836 | setup drops and makes `working_<wsg>` | holds: `overwrite = TRUE` |
| 35 | RUNBOOK 3837 | the persist step replaces the group's rows in every table | holds: each delete then insert in `lnk_persist_write()`, the rest in `.lnk_persist_clear_unmodelled()` |
| 36 | RUNBOOK 3838 | row open, or none | holds |
| 37 | RUNBOOK 3840 | one line per try, with these texts | holds: bucket.sh text |
| 38 | RUNBOOK 3842 | the summary line, each group, host and both tries | holds: a missing second try is said |
| 39 | RUNBOOK 3845 | the command already carries the `--skip` | holds: probe, three host kinds |
| 40 | RUNBOOK 3848 | both stick: look for a consolidate across both | holds: phases rows per host |
| 41 | RUNBOOK 3851 | the gate does not do this | holds: pretest_run.sh calls the script itself |
| 42 | RUNBOOK 3917 | both tries in one sample file, told apart by pid and query_start | holds: `run_stalls`, tested |
| 43 | RUNBOOK 4023 | `pkill -f study_area_run` stops the dispatcher's loop | holds: tested against a real kill |
| 44 | RUNBOOK 4025 | the group runs on, no other follows; the remote builds the rest; no later row | holds: the ssh command line has no driver name |
| 45 | RUNBOOK 4418 | HEAD checked before each group and a second try | holds |
| 46 | RUNBOOK 4474 | marker only when the script exited 0, at the end of its loop | holds: `&& echo`, one `return 0` |
| 47 | README 81, 82 | the callers, and what the loop does | holds |
| 48 | inputs.csv 201, 202 | how a try ends; the gate never tries twice | holds |
| 49 | pretest.R 107 | what a run reads from link | holds for the two added |
| 50 | state_clean.sh 141 | what a run's processes are called | holds with the name added |
| 51 | hosts.sh 804 | `pgrep -f 'wsg_run_(one|bucket)'` | holds: an extended pattern on both systems |
| 52 | remote.sh 15 | the marker once the loop ran to its end | holds |
| 53 | remote.sh 94 | same loop; soft-fails; marker only then | holds: failed cd, no script, killed loop all tested |
| 54 | remote.sh 101 | HEAD checked before each try, not run when moved | holds |
| 55 | remote.sh 103 | an empty RUN_SHA runs nothing | holds: tested |
| 56 | remote.sh 105 | a group code with or without `:1`; anything else prints nothing of it | holds |
| 57 | run.sh 163 | cancelled, once more, cancelled again fails and is named with the statement | holds |
| 58 | run.sh 168 | either way the report gives both tries | holds for the two ways named |
| 59 | run.sh 542 | the hook is checked here and where used; `:1` | holds |
| 60 | run.sh 699 | the banner's text | holds |
| 61 | run.sh 732 | the dispatcher's loop; remote legs run the file | holds |
| 62 | run.sh 2262 | both legs through one loop; any other failure is not retried | holds |
| 63 | run.sh 2320 | a process of its own would go on after the driver was killed | holds: tested with the loop apart |
| 64 | finish.sh 38 | what `run_retries` writes | holds |
| 65 | finish.sh 433 | leaves out a group its host finished afterwards | holds: probe |
| 66 | finish.sh 436 | a group that hit it twice keeps its last line | holds: probe gave the second statement |
| 67 | finish.sh 451 | each log in its own order | holds |
| 68 | finish.sh 463 | on any host; a line for each try; never fatal | holds |
| 69 | finish.sh, RETRY_LINES | one line per group and host | holds |
| 70 | finish.sh, RETRY_SKIPS | quoted, per host; log `local`, key `dispatcher` | holds: read back by the calibrator's own lines |
| 71 | finish.sh 874 | a leg that held one is in its `--skip` already | holds |
| 72 | finish.sh 1027 | first, since the hint prints what it finds | holds |
| 73 | finish.sh 1042 | a complete run shows these too | holds: probe, exit 0 |
| 74 | bucket.sh 2-10 | the one loop; sourced keeps the driver's name; apart it would go on | holds |
| 75 | bucket.sh 12-19 | usage, `--head=`, label | holds |
| 76 | bucket.sh 21 | a `[WARN]` per failed group; 0 at the end, else killed or called wrongly | holds |
| 77 | bucket.sh 26 | 75 only on a statement the bound cancelled | holds |
| 78 | bucket.sh 30 | never more than two, one bound, one line per try | holds |
| 79 | bucket.sh 36 | no line reads as `done` or `SKIP` | holds: tested with the accounting's reader |
| 80 | bucket.sh 39 | bash 3.2; exports nothing | holds: tests run under 3.2 |
| 81 | bucket.sh, last comment | one last line, read whole | holds: tested by appending mid-run |
| 82 | one.R header | fails with a status of its own; `:1` | holds |
| 83 | one.R header | the four exit statuses | **false** for refusals that exit 1: F3 |
| 84 | one.R header | a second try starts clean | holds: as 34 and 35 |
| 85 | one.R usage | only the stall hook reads the try | holds |
| 86 | one.R 83 | read before anything connects | holds: tested |
| 87 | one.R 206 | ends with its status, the log row left open | **false** in the downstream check: F4 |
| 88 | try.R 3 | once more when a try ended on a cancelled statement, and only then | holds |
| 89 | try.R 8 | the table of statuses | **false**, as 83: F3 |
| 90 | try.R 13 | a caught cancel is a warning | **false**: F2 |
| 91 | try.R 17, 24 | 124 is the gate's; same text as the `TIMEOUT` line | holds: tested against each other |
| 92 | try.R 31 | named first, on.exit runs, R prints others, message whole | holds: tested |
| 93 | try.R 66 | every try, or the first; anything else an error | holds |
| 94 | both proof scripts | refuse beside any other build | **false**: F8 |
| 95 | study_area_verify.sql 298, 512 | a superseded open row is a re-model by hand | **false**: F5 |
| 96 | research/study_area_run.md 22, 27 | the statement is named in the report | **false** on a complete run: F6 |
| 97 | other copies: cypher_prep.sh 34, R/lnk_preflight_fresh.R 10, R/lnk_stall.R 90, study_area_phases.sh 24-33, study_area_run.sh 2276, RUNBOOK 3128, 3355, 3959, 3989, 4608 | the loop warns and goes on; log markers; the leg's row; the gate's stall; a leg's status | hold: each is still true with two tries |

Row 13's second home, RUNBOOK 964, only quotes the heading. `.claude/` holds no copy of any of these facts.

## (B) Readers: 22 members, all sound

States: a = cancelled, finished; b = cancelled twice; c = cancelled, failed otherwise; d = cancelled, then nothing.
I ran the log readers marked * on logs holding all four states, named for the dispatcher, a cloud host and a worker,
under both tool families; the output was the same. The database readers were judged from their queries only.

| # | reader | a | b | c | d | dispatcher, cloud, worker |
|---|---|---|---|---|---|---|
| 1 | `wsg_run_bucket.sh`, the exit status | one retry, no warning | two tries, warned | two, warned | loop dead, no marker | same file on all |
| 2 | `pretest_run.sh`, `pretest_verdict()`, the exit status | n/a: one try, 75 is `failed` | | | | dispatcher only |
| 3 | `remote_leg_status` | ended | ended | ended | not ended, host kept | cloud and worker |
| 4 | `host_log_reported` done and SKIP * | named | not | not | not | all |
| 5 | `host_account`, `host_finished` | finished (any closed row of the run) | missing | missing | missing | all |
| 6 | `host_split`, `host_consolidate_bucket`, `host_release` | recovered or copied | partial, never copied | partial | partial or unsettled | cloud and worker |
| 7 | `host_drop_partials` | untouched | dropped | dropped | dropped only once released | worker |
| 8 | `run_coverage` | recompute | no rows or partial | same | same | dispatcher, after the copy |
| 9 | `run_expected_from_log` | expected | expected if a row opened | same | same; `run_wsgs.tsv` has it anyway | dispatcher |
| 10 | `run_timeouts` * | left out | last statement | its one statement | its statement | all, each log alone |
| 11 | `RUN_BOUND` in it * | last bound printed; both tries print the same | same | same | same | all |
| 12 | `run_retries` * | both tries | both | reason given | "no second try recorded" | all; `local` read as `dispatcher` |
| 13 | `run_stalls` and the stall files | both tries' rows, one header | same | same | first try's rows | all |
| 14 | `run_calibrate_hint`, then `host_speeds_calibrate.R` | leg left out | left out | left out | left out | all; a leg whose account failed is out anyway |
| 15 | phases rows (`phases_report`) | one row per leg, longer by the stall | same | same | leg `failed` | all |
| 16 | `recompute_landed` | lands at the second row | never | never | never | dispatcher rows; others by consolidate state |
| 17 | `recompute_audit.R` | the closed row | absent | absent | absent | dispatcher |
| 18 | `schema_consolidate.R`, newest row and history copy | newest is the finished one; the open row comes too | not in the bucket | same | same | cloud and worker |
| 19 | `study_area_verify.sql` | open row noted, passes; `n_wsg` in section 1 counts rows, so it reads one high, and nothing asserts on it | fails, rightly | fails | fails | any host's rows |
| 20 | `build_minutes_append.R`, `study_area_buckets.R`, `pretest_verdict.R` | second try's minutes only | none | none | none | any |
| 21 | `recompute_readers_check.R`, `streams_parent_build.R`, `.lnk_streams_parent_builds()`, the export's newest row | newest is finished | refuse an open build | same | same | dispatcher |
| 22 | `redact_log_addresses` and the worker redaction | line by line, no state | | | | all |

For 19, a group whose second try never opened a row in state b or c can have no row at all; `expected_n` is what
catches it, as before.

## Also checked

- Tests run with no database: test-study_area_finish.R 251 passed, 36 skipped; test-wsg_run_try.R 75 passed;
  test-study_area_remote.R 119 passed; test-wsg_run_bucket.R 142 passed. None failed.
- Private text in the planning files: looked for home paths, addresses and host names; nothing found.
- Not checked: anything that needs the database, both proof scripts among them (read, not run).

Index, diff and changed files read from file.
