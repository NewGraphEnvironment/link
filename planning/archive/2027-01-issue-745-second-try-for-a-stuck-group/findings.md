# Findings — Try a watershed group once more when a stuck statement is cancelled at the bound (#745)

## Issue context

**If we do it:** a watershed group whose modelling statement gets stuck is cancelled and built again in a new session, inside the same run, so a provincial run ends complete. **If we never do:** each stall costs the run a group and the full 30 minute bound, and someone has to rebuild that group and recompute afterwards.

## Problem

`study_area_run.sh` gives every modelling statement a bound (`--statement-timeout`, 30 minutes by default). When a group hits it, `wsg_run_one.R` prints `TIMEOUT after ...`, the driver warns `dispatcher WSG <WSG> failed (continuing)`, and the group is left out.

The statement that hits it is almost always fresh's near-river walk, and the stall belongs to the session, not the group: the cases in #487 that were built again on a quieter database finished in minutes. The latest is STUL, 2027-01-02, in the `default_parent` run: 30 minutes, then cancelled, while the same query on the same table took 11 seconds from a second connection.

## Proposed solution

1. When a group fails on the statement bound, and only then, build it once more in a new R process and a new database session. Any other failure stays a failure.
2. Start the second try from a clean working schema, and check that nothing the first try persisted is left half-written.
3. A second timeout fails the group as now. The run's report names every group that was retried, with both times, so a stall stays visible.
4. Keep the first try's stall samples: the second must not write over them.
5. Same behaviour on every host a run uses.

**To settle in the plan: when to try again.**
- At once, or after the leg's other groups? A stall has come with other load on the database, which argues for later. Groups further up the network read this group's barriers, which argues for sooner; the recompute at the end covers them either way.
- A shorter bound on the first try? The largest groups' walks have run past 10 minutes and finished (QUES, #487), so 10 is too short. Take the number from the recorded walk times, not from a guess.

## Tests

With the existing hook `LNK_TEST_STALL_WSG`, extended so the stall can happen on the first try alone: the group is retried and the run ends complete. Stalled on both tries: the group fails, is named, and the run is INCOMPLETE. A failure that is not a timeout is not retried. Each shown failing before the change.

## Timing

Wanted before the next province-wide run in #502 (the owner, 2027-01-02). The run in flight finishes on the code it started with.

## Not here

Why the walk stalls, and the fix for it: fresh's own issue on the walk.

Relates to #487
Relates to #502

## What the code does today (read at link 0.130.0, b9bcb58b)

- The loop over a host's groups exists twice: `study_area_run.sh` ("run buckets"), and inside the ssh string
  `remote_leg_cmd` builds (`study_area_remote.sh`), which also checks a worker clone's HEAD before each group.
- `wsg_run_one.R` names a cancelled statement in a calling handler (`name_timeout()`), and the error then
  ends R with status 1, like any other. Nothing outside the log text tells the two apart.
- The downstream check's failure path is its own `quit(status = 1)`, so it needs the same treatment.
- `lnk_pipeline_run()` starts with `lnk_pipeline_setup(overwrite = TRUE)`, which drops `working_<wsg>` with
  everything in it, so a second try starts clean.
- The near-river walk runs in classify, before anything is persisted. A timeout later can leave a part:
  `lnk_persist_write()` deletes and inserts table by table with no transaction. A second build of the same
  code replaces every one of those tables for the group, and `.lnk_persist_clear_unmodelled()` the rest.
- A try that fails inside the pipeline leaves its `log` row open; one stalled by the test hook has none, since
  the hook sleeps before the row is opened. `recompute_landed` reads the group's newest row, coverage the same,
  and `study_area_verify.sql` notes an open row that a later finished one supersedes.
- `run_stalls` appends every try's rows in log order under one header, so nothing is written over.
- `run_timeouts` is asked only about missing groups, so a group that finished on its second try is not listed.
- The pre-run gate (`pretest_run.sh`) calls `wsg_run_one.R` itself. Its verdict reads 124 as its own kill and
  any other non-zero status as failed, so 75 stays "failed" there.

## Recorded times

From the run logs' `done in` lines and the stall samples, this branch's and #502's:

| what | minutes |
|---|---|
| longest finished group in a bounded or cloud run | 27.0 (QUES, run 20261103_163715), 24.1 (LNAR; SETN), 21.1 (BULK), 20.9 (QUES), 20.3 (MORK), 20.2 (LSKE) |
| finished walks over 10 minutes that were sampled | QUES, at least 10.9 of 15.0 and at least 10.2 of 14.0 |
| stalled walks at the bound | LNTH and STUL, last sample at 29.5; both cancelled at 30 |
| the same groups built again | LNTH 4.4; STUL's walk 10.8 s from a second connection |

Walk times are not recorded as such: a sample is a lower bound, taken only past 10 minutes.

## Probe: exit status with cleanup

A script with an `on.exit` inside the failing function, a calling handler that flags the timeout, and a
`tryCatch()` outside both: the timeout gives status 75 and the `on.exit` ran; another error gives status 1 with
R's usual message.

## The cause of the stall, as known on 2027-01-02

From #487 and fresh's own issue, both corrected that day. An index built on a table whose rows were just
updated in place, while another transaction that has written is open, is left out of every plan until that
transaction ends. The walk is planned seconds after its indexes are built, and keeps its plan. Shown on
made-up rows in a scratch database, and consistent with the transaction ids of STUL's indexes; not yet made on
purpose on a real group. fresh plans to have the walk read a fresh copy of the table.

For the second try: a new session builds the table and plans again, so it works unless a writer is open at
that moment too.

## Consolidates and the end of the dispatcher's leg

From the committed phase files, runs with remote hosts and 20 or more groups on the dispatcher. Minutes from
the end of the dispatcher's modelling leg:

| run | consolidates (start to end) | one open across the leg's end |
|---|---|---|
| 20261102_203300 | -16 to 32, 57 to 70, 70 to 84, 84 to 97 | yes |
| 20261103_163715 | -12 to 31, 37 to 49, 54 to 66, 67 to 81 | yes |
| 20270101_050028 | -29 to -13, -5 to 9, 16 to 30 | yes |
| 20270101_121209 | 99 to 116, 117 to 133, 134 to 187 | no |

A consolidate is many short transactions and a few long ones, so the table shows when writers are likely, not
that one was open. The long single writes in the consolidate logs: one table's copy took 35 minutes
(20261102_203300) and 29 minutes (20261103_163715), both across the leg's end. Consolidates now stage first and
then replace the bucket in one transaction: about 8 to 10 minutes each in 20270101_050028, and 44 minutes for the
last host of 20270101_121209.

## Killing a run

A probe: with the loop sourced into the driver's subshell, a search for the driver's name matches it; with the
loop run as `bash <file>`, it matches only a search for that file's name. So a separate process would survive
`pkill -f study_area_run` and go on to the next group.
