# Code review, round 4 (enumeration): backlog move 52 (#683)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of every H3 under `## Mechanisms`, without table rows and evidence blocks. The other 25 headings were read as index lines only.
- `code-check-shell.md`: 12 sections, the longest cut at their ends. "Two bash 3.2 traps", "Quoting", "`mktemp` template needs enough X's", "`wait` with no argument", "`if ! cmd; then rc=$?`", "A verification command can be shadowed", "A second `trap … EXIT`", "A failed `cd`", "Over Tailscale SSH to a Mac", "`a && b || c`", "`pipefail` fails", "An `ssh` inside a remote command". The others were read as index lines only.
- `code-check-r.md`: 11 sections, the longest cut at their ends. "`on.exit()` at a script's top level", "Tests that silently do not run", "testthat counts an uncaught error", "A `skip_if_not()` skips only its own block", "Under `R CMD check`", "A library call that dispatches on a global option", "`deparse(body(f))` excludes formal defaults", "`expect_false(identical(x, y))`", "Postgres row order", "An `information_schema` lookup", "`system2(stdout = TRUE)`". The others were read as index lines only.
- `code-check-spatial.md`: index lines only; nothing in the diff is spatial code.

index, diff and changed files read from file

## Findings

- **[severity: bug]** `tests/testthat/test-schema_names.R:133-134` (claim at `:12`; the site is `tests/testthat/test-verify_extra.R:26`) — round 3 counts a random draw as something that makes a name the run's own, and in this suite it does not. `test-study_area_packing.R:193` calls `set.seed(1)` and never puts the stream back. `test-verify_extra.R` runs later in the same process and names its schemas with `sample(letters, 8)` alone, so the names are the same in every run that has both files in one process, as a plain whole-suite run does. This is #676, on a site the refusing test now calls safe.
  - The two files in one process, twice: the same eight schema names both times. `test-verify_extra.R` alone, twice: sixteen different names.
  - Two such runs started together: one run had 3 failures and 2 errors, the other 3 errors (`schema "zz671_…" already exists`, `relation "zz671_….log_input" does not exist`). The seed was changed in a worktree first, so that no other session's run was touched.
  - Five of the six files between them were added and the names held. The sixth, `test-study_area_recompute.R`, did not finish inside my time limit; it makes no random draw.
  - A planted `set.seed(1)` before `paste0('zz_p_', sample.int(1e6, 1))` gives 0 flags. `helper-schema.R:12-13` already gives the reason for not using R's stream ("a test that sets a seed does not fix it").
  - The proof of two suites at once ran the live files only. `test-study_area_packing.R` opens no database, so that proof could not show this. `NEWS.md:5` ("Every live test's schema is named for its run") and `progress.md`'s "1 the gap above (closed)" are not so until it is fixed.
  - Give `ve_schema()` its name from `local_test_schema(conn, "verify_extra", env)`, and take `sample`, `sample.int` and `runif` out of `sn_run_sources`. The other three draws in live names (`test-lnk_barrier_rules.R:60`, `:429`, `test-lnk_stall.R:49`) stand beside a process id and stay covered. The planted `sample.int` case then needs another source. This hits lines changed in rounds 1 to 3.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check-r.md "A library call that dispatches on a global option is not a pure function"
- **[severity: fragile]** `data-raw/state_clean.sh:73`, `:75` and `:147` — an empty `--cy-workspaces=` or `--hosts=` leaves out the hosts that were asked for, and the run still ends "complete" with exit 0. With no workspace in the list the loop never runs, so the refusal on line 147, changed in rounds 1 and 3, is not reached. Through the test's stubs, `--tables=fresh.t --cy-workspaces=` and `--tables=fresh.t --hosts=` each gave "✓ local: dropped", "complete", status 0 and no `ssh` call. The script refuses an empty `--schemas=` and `--tables=` for this very reason (lines 83-86, "the operator forgot to populate $VAR"). Refuse the two the same way.
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things" ; code-check.md "A guard that fails toward pass"

## Enumeration 1: what `state_clean.sh` reads and then uses as a host, schema, table or status

13 values: 4 from options, 9 from another command. "Wrong" means a wrong answer that comes with exit 0.

| Value | A wrong answer with exit 0 | What the run does |
|---|---|---|
| `--cy-workspaces=` (host) | empty | **left out, exit 0** (finding 2) |
| | an empty entry between commas | ends before any drop, on bash's "bad array subscript" |
| `--hosts=` (host) | empty | **left out, exit 0** (finding 2) |
| | an empty or odd entry | refused before any drop |
| `--tables=` (table) | empty, or not schema.table | refused before any drop |
| | a table that is not there | "dropped", as `IF EXISTS` means it to be |
| `--schemas=` (schema) | empty | refused before any drop |
| | only commas, or a schema that is not there | nothing dropped, "dropped", exit 0; the lines are not changed here |
| `ps`, for a live run (status) | prints nothing | read as no run live; not changed here |
| `tofu`, the address (host) | a warning, nothing, or an address with a warning after it | refused when named, a WARN on the default list |
| | four numbers that are no address, or an address no longer the host's | passes the pattern; the drop is then judged by its printed status |
| `awk`, the quoted list (schema) | blanks round a name | trimmed |
| `psql`'s own list of schemas to drop (schema) | a drop that fails part way | `psql` exits 3 (probed with a failing statement), named, exit 1 |
| | no row | nothing dropped, exit 0 |
| the local drop's status | | the process's own |
| a remote drop's status | `ssh` exits 0 | the printed status decides; none printed is 255 |
| the local reload's status | | the process's own |
| a remote reload's status | `ssh` exits 0 | as the remote drop |
| the last check's counts (status) | blank | printed blank (accepted) |

A copy of the script with round 3's pattern taken out fails 5 of the tests, so that fix is held.

## Enumeration 2: what makes a name the run's own in the live test code

Every call was read from the parsed files, with a wider list of sources than the test's: its eight, and `Sys.Date()`, `tempdir()`, `withr::local_tempfile()`, `withr::local_tempdir()`, `digest()`, `rawToChar()`, `Sys.info()`, `proc.time()`, `date()`, `rnorm()`, and in strings `pg_backend_pid()`, `gen_random…`, `random()`, `now()`, `$$` and `mktemp`.

- **The test's population is 90 sites**, and 7 more that name a host and are left out.

| Source | Calls in live code inside a counted name | Outside one | What the ones outside are |
|---|---|---|---|
| `local_test_schema()` | 40 | 0 | |
| `test_schema_name()` | 11 | 0 | |
| `Sys.getpid()` | 53 | 3 | a process id handed over as such |
| `sample.int()` | 3 | 0 | each beside a process id |
| `sample()` | 1 | 0 | **alone, and the same in every whole run** (finding 1) |
| `tempfile()` | 0 | 11 | files, and the helper's own random part |
| `Sys.time()` | 0 | 2 | a duration |
| `runif()` | 0 | 0 | |

The counts take in the helper and the refusing test, which the population leaves out. 108 calls are counted and 16 are not, and none of the 16 names a schema. From the wider list, only `local_tempfile()` (11) and `local_tempdir()` (84) occur in live code: files, never a schema. No name comes from the database or from a shell. So the check sees every site; what it gets wrong is one source, not a place.

## The mechanism

The list of sources is a list of spellings believed to vary, and nothing asks whether the value does. Its reach is the one source here whose value depends on state another test can set, R's random stream: 4 calls in live names, 1 of them alone. The process id, `tempfile()` and the clock do not read that stream. For the script, the refusals are written per entry of a list, so a list with no entries passes them all: 2 of the 4 options.

## Checked and sound

- Tests at HEAD: `state_clean` 93, `schema_names` 153, 0 failures and 0 skips.
- The tree gives 0 flags. Shapes the check does not see (lower-case SQL, `SELECT … INTO`, `CREATE INDEX`, `glue()`) are used by no live test on a schema of its own, by a search of the files and by round 3's log of the server.
- `R/lnk_scenario_export.R` and the numbers in `CLAUDE.md`, `NEWS.md` and the evidence README were read against `rows.csv` and `stats_copy.txt`: 36 rows, all identical; 36.4 and 35.3 s; 23,859 segments; 0 to 3 filled rows a group. The others were not walked again.
- Not re-measured: the whole suite's counts.
- Private text: the lines changed in the last commit were read for home paths, host names, network addresses and credentials; the one address is from the range reserved for documentation.
