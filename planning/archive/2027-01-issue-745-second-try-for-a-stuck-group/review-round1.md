# Code review, round 1 (#745)

## Checklist read

- code-check-python.md: in full (no Python in the diff).
- code-check.md: the prose of all 14 H3 under "Mechanisms", tables skipped; and "Do not edit files a long test run is
  reading", "Documentation Staleness", "An assertion that matches an interpolated value cannot see the claim around it".
  22 of 39 headings not read.
- code-check-shell.md, 19 of 81: "Two bash 3.2 traps under `set -u`", "Quoting", "BSD vs GNU sed/grep portability",
  "`&` binds to the whole `&&` list", "`if ! cmd; then rc=$?`", "A `pgrep -f` waiter matches a waiter's command line",
  "A second `trap … EXIT` replaces the first", "A `local` statement cannot read a variable it is assigning",
  "macOS `sed` dies on an invalid byte", "A variable in a sed replacement is parsed", "A failed `cd`",
  "An apostrophe in a comment inside a single-quoted program", "Over Tailscale SSH to a Mac, `ssh` exits 0",
  "awk `==` compares version strings as numbers", "awk reads escapes in a `-v` value", "Put cleanup on the EXIT trap",
  "`a && b || c`", "`pipefail` fails `cmd | head -N | grep -q` on SIGPIPE", "An `ssh` inside a remote command". 62 not read.
- code-check-r.md, 11 of 145: "`on.exit()` at a script's top level never fires", "A `data-raw/` script must load the source
  tree", "Tests that silently do not run", "A `skip_if_not()` skips only its own `test_that()` block",
  "`tryCatch(warning = )` DISCARDS the value", "Do not abort inside a handler for a warning raised from C++", "Rscript reads
  a script as it runs", "`system2(stdout = TRUE)` warns on a non-zero exit", "`Rscript -e` supplies `--args` itself",
  "`tryCatch()` nests its handlers", "`sub()` takes one replacement". 134 not read.
- code-check-spatial.md: 0 of 103; no heading names a tool or shape this diff uses.

The shell and R headings were chosen from each file's own heading list; the index file was read only in its first part.
The diff and every changed script were read from file: `wsg_run_bucket.sh`, `wsg_run_try.R`, `wsg_run_one.R` and
`study_area_remote.sh` whole, the large files at their changed parts and what they call.
Index (in part), diff and changed files read from file.

## Findings

Two false quantifiers in comments and the runbook. No bug in what the code does was found.

- **[severity: fragile]** data-raw/wsg_run_bucket.sh:26-27, RUNBOOK.md:3822-3823 (and the status tables at
  data-raw/wsg_run_try.R:9 and data-raw/wsg_run_one.R, "Exit status"): "exits 75 when, and only when, the bound cancelled a
  statement". The "only when" half holds. The "when" half does not: some statements the bound can cancel are caught before
  `wsg_try()` sees them, and the script exits 0. They are the drop of the working schema (caught in `wsg_run_one.R` itself,
  on purpose) and the soft run-log writes: `.lnk_log_run_finish()`, `.lnk_log_streams_md5()`, `.lnk_log_inputs()`,
  `.lnk_log_config_snapshot()` and `.lnk_log_habitat_gate()` in `R/lnk_log.R`. Probe, no database:
  `.lnk_log_run_finish()` under `wsg_try()`, with its UPDATE raising "canceling statement due to statement timeout", printed
  a warning, returned FALSE, never called the naming function, and the script went on to exit 0. That leaves a finished
  group with an open log row, no second try and no `[wsg_run_bucket]` line. In a run this is covered, since the driver also
  counts the `done` marker, so the behaviour is right and the sentence is wrong. True wording: 75 when the group **failed**
  because the bound cancelled a statement; a cancelled log write or final drop is a warning, and the group stays done.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** data-raw/study_area_finish.sh:462-463: "a group its second try finished is named here and nowhere
  else". The same report names it again on a `stall samples: ..._stall_<WSG>.tsv` line (`run_finish_report`, lines
  1045-1048, which lists every group with a sample file). By default the sampler starts at 10 minutes, or half a shorter
  bound, so a group cancelled at the bound normally has that file. It is also in the printed `--skip=` of the calibration
  command. What is true is that `statement bound hit:` does not name it.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## The token: exit status 75

Computed from one thing: `wsg_timed_out()`, a fixed-text match for "statement timeout" in the message of an error that
reaches `wsg_try()`. Read by `wsg_run_bucket()` as "the bound cancelled this try".

| input | status | covered |
|---|---|---|
| timeout in the downstream check or the pipeline, raised bare | 75 | yes |
| the same re-thrown by `.lnk_db_execute()`, the persist column add, the view build, or fresh's walk-scope, unique-key and near-river wrappers | 75 | yes: each keeps the original text |
| lock timeout, cancel on request, connection ended by an administrator | 1 | yes, one try |
| R killed by a signal | 128 + n | yes, one try |
| timeout in a soft run-log write, or in the final drop | 0 | **no** (first finding); the group is done |
| timeout in the short queries before the first `wsg_try()` (the bound, the backend pid) | 1, or the sampler is off | no; these read settings only and cannot reach a bound of minutes |
| another program exiting 75 | 75 | not told apart; none found on this path |
| a server whose messages are not in English | 1 | no; the `TIMEOUT` line has the same limit, and the group fails as it did before |

## Checked, and held

- Tests: `wsg_run_try` 75 passed, `study_area_remote` 119, `state_clean` 387, `study_area_finish` 248 with 36 skipped (they
  need the database, `recompute_landed` among them), `wsg_run_bucket` 142 under bash 5 and 3.2. No failures. Nothing was run
  against a database.
- Leaving through the restart still runs each `on.exit`, and R still prints its deferred warnings (probed: exit 75, warning
  shown).
- "Never a third try", "any other failure is one try", "HEAD before every try", and "no marker unless the loop ended" match
  the code. So does the claim that a parent table pairs only builds from one side of this release: `wsg_run_one.R` maps to
  `any`.
- "Nothing the first try left half-written survives" holds for a second try that finishes: the setup drops the working
  schema, and the persist step deletes and re-inserts the group per table and clears species no longer modelled. Read in the
  code, not run.
- The host keys in the printed `--skip=` are the ones the calibrator matches.
- Private text, in the diff's added lines and planning/active: addresses, home paths, e-mail addresses, machine
  labels, network and key names, credentials and ports searched. None found.
