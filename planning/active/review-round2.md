# Code-check round 2, branch diff (#745)

## Checklist read

- code-check-python.md: in full (11 headings; the diff has no Python).
- code-check.md: every heading under "## Mechanisms" (14, table rows skipped), and "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "An assertion that matches an interpolated value cannot see the claim around it", "Process Visibility", "Secrets in Committed Files", "Credentials". 22 of 39 read, 17 not.
- code-check-shell.md: 32 of 81 read, 49 not. Read: "Reading a file line-by-line drops the last line…", "Two bash 3.2 traps under `set -u`", "Quoting", "Paths", "Parallel writers sharing one output file…", "BSD vs GNU sed/grep portability…", "On this Mac `stat` and `date` are GNU…", "`&` binds to the whole `&&` list…", "Git plumbing calls…", "A value validated with one numeric grammar…", "`if ! cmd; then rc=$?`…", "A `pgrep -f` waiter…", "A second `trap … EXIT`…", "A `local` statement…", "`grep -c` prints the count…", "macOS `/usr/bin/awk` aborts…", "macOS `sed` dies on an invalid byte…", "A variable in a sed replacement…", "`exit` inside a loop condition…", "`ulimit -f` in a subshell…", "A failed `cd`…", "An apostrophe in a `${VAR:?message}`…", "An apostrophe in a comment inside a single-quoted program…", "Over Tailscale SSH to a Mac…", "awk `==` compares version strings…", "awk reads escapes in a `-v` value…", "`for x in $(cmd | grep … || true)`…", "A sed/awk range can run to EOF", "`a && b || c`…", "An Actions `run:` step…", "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE", "An `ssh` inside a remote command…".
- code-check-r.md: 27 of 145 read, 118 not. Read: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source tree…", "Tests that silently do not run", "testthat counts an uncaught error under `error`…", "A testthat helper file cannot call…", "A `skip_if_not()` skips only its own…", "`expect_gt()` and friends…", "Base name shadowing in formal args", "A database driver's value…", "RPostgres can commit nothing…", "A value compared as `::text`…", "`nzchar(NA)` is TRUE…", "`paste()` with a zero-length argument…", "`identical()` on two reader results…", "Under `R CMD check`, tests run from a temp dir…", "`sort()` and `order()` collate…", "`tryCatch(warning = )` DISCARDS…", "`expect_false(identical(x, y))`…", "`[[` on a named ATOMIC vector…", "Postgres row order is never fixed…", "An `information_schema` lookup…", "Rscript reads a script as it runs…", "A `pkg::` call in a test…", "`system2(stdout = TRUE)` warns…", "`c(name = x)` keeps `x`'s own name…", "A `function(...)` mock…", "`tryCatch()` nests its handlers…".
- code-check-spatial.md: no heading read, 103 not: the diff calls no terra, sf, bcdata or GDAL tool.

## Findings

- **[severity: fragile]** data-raw/study_area_finish.sh:462-463 (`run_retries`' header) — "so `statement bound hit:` does not name a group its second try finished" is false. `run_timeouts` is asked about `COV_MISSING`, which is the union of four classes (line 319), two of which hold groups that did finish: `COV_UNCONS` (the host's consolidate failed) and `COV_LOST` (lost at consolidate). A group on a cloud host that stuck once, finished on its second try, and was then not consolidated is missing and has a `TIMEOUT` line in its host log. Reproduced with the two libraries sourced, a log holding try 1's TIMEOUT, `done in 4.4 min` and `try 2: finished`, and `COV_MISSING=COV_UNCONS=BBBB`. The one report prints both:

  ```
  first try stopped by the statement bound: BBBB
    BBBB on job1: try 1: cancelled at the statement bound after 30.4 min; try 2: finished in 4.9 min
  ...
    not consolidated:                BBBB
    statement bound hit:             BBBB
      BBBB (bound 30min): SELECT walk
    The bound below is the run's; raise it for BBBB if the statement is genuinely slow:
  ```

  It matters because the second block gives the statement bound as a reason the group is missing, and suggests a larger bound, for a group that built in 5 minutes. Before this diff a finished group had no TIMEOUT line, so the case is new. (The last line prints only when the group is not in a held host's list; `statement bound hit:` prints either way.) Either drop from `run_timeouts`' list a group whose last try finished, or make the sentence say which missing groups it can still name. Round 1 already changed this sentence.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** data-raw/logs/statement_retry_745/persist_proof.R:4 and 65-69 — no check that nothing else is building, where driver_proof.sh refuses; the only protection is the comment "on a quiet local database". The script can harm something other than `fresh_745`: `wsg_run_one.R` builds in `working_euch`, a name every session on that database shares whatever its persist schema, and `lnk_pipeline_setup(overwrite = TRUE)` drops it with CASCADE, once in step 1 and again at each try in step 3. Run while another build is on EUCH, it drops that build's working tables under it. The same holds for any other build that reaches EUCH during the proof, which would also break the proof's digests. Give it driver_proof.sh's two refusals (with the fix below) before the first write.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** data-raw/logs/statement_retry_745/driver_proof.sh:8 — the "another build is running here" refusal can pass while one is running. The script sets `pipefail`, and the test is `ps | grep -E | grep -v grep | grep -q .`: `grep -q` leaves at the first match, `grep -v` dies of SIGPIPE, the pipeline returns 141, and the `if` takes that as "nothing found". It happens once the matching lines are larger than about a pipe's buffer. Measured with the same pipeline over fixture text, 40 runs each: refused 40 of 40 at 20 KB, passed 38 of 40 at 70 KB, passed 40 of 40 at 100 KB and above. Against the live process list it refused 40 of 40 at about 6 KB of matches, so it works today; the size is set by other programs' command lines that mention these script names, which can be very long. What is left then is the `pg_stat_activity` count, one sample, which a build between two statements passes. The cost is the one above: `working_nbnk` and `working_euch` dropped under the other build. Capture first: `found=$(ps -axo command= | grep -E '…' | grep -v grep || true)`, then test `[ -n "$found" ]`.
  - **Rule:** code-check-shell.md "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE"

- **[severity: fragile]** RUNBOOK.md, "A stuck group is built once more", "When:", and data-raw/wsg_run_try.R:13-15 — "A cancelled log write or final drop is a warning on a group that is done" does not hold for the log writes in `lnk_pipeline_run()`, checked one by one in R/lnk_log.R:
  - Opening the row (`.lnk_log_run_start`, "Loud by design") is not caught. Cancelled there, the group fails with 75 and is tried again.
  - `.lnk_log_config_snapshot` and `.lnk_log_inputs` do warn, but they run before the model, so the group is not done. It can still fail afterwards, so wsg_run_try.R's "The group is done and the status is 0" does not follow for them either.
  - `.lnk_log_run_finish` warns and the status is 0, but it leaves `date_end` NULL. The group's rows are still consolidated and recomputed in that run, through its `done` marker, but the host's accounting reads closed rows (`host_account`), so the run ends INCOMPLETE and exits non-zero, and a later `--recompute-only` reports the group as "earlier or partial" (RUNBOOK says so itself, "It also cannot rescue a group whose build finished but whose `date_end` UPDATE failed"). So one cancelled UPDATE makes the run INCOMPLETE with no second try, and the sentence tells the reader it is harmless.
  - Only the digest and the habitat-gate counts, written after the row closes, fit the sentence.

  Round 1 already changed both passages. Name the writes, and say that a cancelled close leaves the row open and the run INCOMPLETE.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## What exit status 75 stands for

| a statement the bound cancelled in | status | second try | what the run then sees |
|---|---|---|---|
| the downstream check (`on_fail = "warn"` too: it catches no SQL error) | 75 | yes | no log row from try 1 |
| the stall hook's sleep, the vocabulary and parent-gradient checks before the row opens | 75 | yes | no log row from try 1 |
| opening the log row | 75 | yes | no log row from try 1 |
| any phase from setup to mapping code, re-thrown by `.lnk_db_execute()`, `dbWithTransaction()` or fresh with the message kept | 75 | yes | an open row |
| config snapshot, input log | 0, or what the rest of the build gives | no | a warning |
| closing the log row | 0 | no | row open, run INCOMPLETE (finding 4) |
| habitat-gate counts, streams digest, dropping the working schema | 0 | no | a warning, group done |
| lookups that fall back in silence (`wsg_upstream`, flow coverage, the index list, the view definition) | 0 | no | nothing printed; no modelled row changes |
| `SHOW statement_timeout` and `pg_settings`, before `wsg_try()` | 1 | no | not covered by 75; each returns at once |

Statuses probed by running `wsg_try()` on a plain, a wrapped, a classed and a `finally` error, and one after a warning: 75 each time. An error raised by an `on.exit` during the unwind replaces the cancel and gives 1. The handlers on this path in link and fresh either catch their own error or run one DROP outside a transaction, so no case that reaches it was found.

## Checked and found sound

- Changed tests pass: wsg_run_try 75, study_area_remote 119, study_area_finish 248 (36 skipped, no database), pretest 187 (2 skipped), state_clean 387, wsg_run_bucket 142 (bash 5 and 3.2).
- `run_retries`' `sed` writes real tabs under both macOS and GNU `sed`; the calibrator accepts the printed `--skip` keys and stores the reason tab-separated, so its comma is safe.
- NEWS.md: both claims about the pre-run gate and the parent pairing follow from `pretest_record_check()` and `streams_parent_code_why()`, which count `any` and `unexercised` alike as moved.
- persist_proof.R cannot pass without its claim: every digest must first differ from the clean one, the cancelled statement must be the DELETE on the locked table, and the log must hold two rows.
- driver_proof.sh judges nothing. It records the run's `exit N` and itself exits 0 whatever that was, so its output has to be read.
- Private text: searched the changed scripts, the proof scripts and planning/active (round 1's review left out) for home paths, network addresses, host names and credentials; none found beyond the local database's default login, which the repository's scripts already use.

index, diff and changed files read from file
