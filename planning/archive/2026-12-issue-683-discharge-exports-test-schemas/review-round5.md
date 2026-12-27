# Code review, round 5 (enumeration): backlog move 52 (#683)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: 14 of the H3 sections under `## Mechanisms`, prose only, each cut at 25 to 40 lines. The other headings were read as index lines only.
- `code-check-shell.md`: 8 sections, the longest cut at their ends. "Two bash 3.2 traps", "Quoting", "A second `trap … EXIT`", "Over Tailscale SSH to a Mac", "A value validated with one numeric grammar", "`a && b || c`", "An `ssh` inside a remote command", "`pipefail` fails". The other headings were read as index lines only.
- `code-check-r.md`: 13 sections, cut at 22 lines. "`on.exit()` at a script's top level", "Tests that silently do not run", "testthat counts an uncaught error", "A `skip_if_not()` skips only its own block", "Under `R CMD check`", "`strsplit()` drops a trailing empty field", "`paste()` with a zero-length argument", "A library call that dispatches on a global option", "`deparse(body(f))` excludes formal defaults", "`expect_false(identical(x, y))`", "Postgres row order", "An `information_schema` lookup", "`system2(stdout = TRUE)`". The other headings were read as index lines only.
- `code-check-spatial.md`: index lines only; nothing in the diff is spatial code.

index, diff and changed files read from file

## Findings

- **[severity: fragile]** `data-raw/state_clean.sh:95` and `:141-145` — a host asked for in `--hosts=` can still be left out with exit 0. Round 4's guard asks only whether the value is empty, which stands in for "every host asked for is used". Two values pass it. Each was run through the test's stubs with `--tables=fresh.t`:
  - **One host a line**, as `--hosts="$(cat file)"` gives. `read -ra` reads the first line only, so `hosta⏎hostb` drops on local and `hosta`, prints "complete" and exits 0. A value that starts with a line end reaches no named host at all, also with exit 0. The entry check on line 143 sees only what `read` kept.
  - **The option given twice.** `--hosts=hosta --hosts=hostb` keeps the last, so `hosta` is left out, with exit 0.

  The start line prints the host list, so a careful reader could notice. Check the whole value by one pattern before it is split, as round 4 does for `--cy-workspaces=`, which refuses the first case. Refuse an option given a second time. `--cy-workspaces=`, `--tables=` and `--schemas=` have the second case too, and `--tables=` and `--schemas=` the first (enumeration 2); those two are older than this branch. This hits lines changed in round 4.
  - **Rule:** code-check.md "A proxy is not the property" ; code-check.md "A guard that fails toward pass"

## Enumeration 1: every call in live test code that makes a schema

**158 calls in 43 files**, found with a parser of my own, not the test's lists. The makers came from the package: the functions in `R/` whose code holds `CREATE SCHEMA`, and those that call one. Each name was followed back through its assignments and fixtures. `test-schema_names.R` makes one more, through the helper.

| The name comes from | Calls | Could two runs started together make the same one? |
|---|---|---|
| `local_test_schema()` | 51 (40 calls of it, its own SQL, 10 tiles builders given its schema) | no: process id, and a part from `tempfile()` that no seed fixes |
| a process id alone | 90 (21 SQL, 21 log tables, 20 loads, 17 persist inits, 10 downstream loads, 1 setup) | not on one machine (accepted) |
| a process id and `sample.int()` | 2 (`test-lnk_barrier_rules.R:61`, `:430`) | no: a seed fixes the random part, the process id still differs |
| a random draw alone | **0** | |
| a clock, a constant | **0** | |
| `provenance`, shared | 15 | the same on purpose: made only where absent |

**The same question put to the server.** The 59 test files that name a database were each run twice at once, from a worktree at `71ec68ed`, with `set.seed(1)` first in every process and DDL logged:

- 118 runs, 10,978 expectations, 0 failures, 10 skips.
- 331 names: 164 on each side, and 3 shared ones (`provenance`, `fresh`, `ogr_system_tables`), as round 3 found.
- **No name was made by both sides.** With the run's own part taken out, the two sides' lists are the same, so neither run missed one. The `sample.int()` parts came out the same on both sides, which shows that the seed held and that the process id is what separates them.
- The control: `test-verify_extra.R` as it was at `719d18a0`, run the same way, made the same 8 names on both sides and failed (3 failures, 4 errors over the two).
- No schema of the helper's was left behind.

## Enumeration 2: every option of `state_clean.sh`

6 options, 42 runs through the test's stubs. "Left out" means exit 0 with something asked for not done.

| Option | Absent | Empty | Malformed | Given twice |
|---|---|---|---|---|
| `--hosts=` | no other host | refused | blank, odd entry, empty entry: refused. A comma at the end: harmless. **One a line: left out** | **last wins** |
| `--cy-workspaces=` | the three defaults; none under `--tables=` | refused | all refused, one a line too | last wins |
| `--tables=` | not table mode | refused | blank, odd or empty entry: refused. One a line: only the first is dropped, exit 0 | last wins |
| `--schemas=` | full wipe | refused | a quote: `psql` refuses the SQL (exit 3, probed with a harmless statement). A blank, only commas, or one a line: matches no schema, "dropped", exit 0 | last wins |
| `--skip-m1`, `--skip-cy` | the hosts are included | with any value: refused as unknown | | harmless (read, not run) |

An argument the script does not know, an empty argument and `--hosts hosta` in two words are refused. `--cy-workspaces=job1 --skip-cy` skips the cloud host, which is what was typed. Every refusal came before any `psql`, `ssh` or `docker` call.

## The mechanism

A list is judged after it has been cut up, so what the cutting drops is never judged. Round 4 closed one member, the list with nothing in it. The others are the rest of a value past its first line, and an earlier copy of the option. It reaches the 4 options that carry a list, and nothing else in the script. A pattern over the whole value, and one refusal of a repeat, close all of them.

## Seen, and not a finding

- `sn_random` in `test-schema_names.R` knows a draw only where it goes straight into `paste0()` or `sprintf()`. Wrapped in another call it passes: `paste0('p_', paste(letters[sample(26, 8)], collapse = ''))` and `paste0('p_', round(runif(1) * 1e6))` give 0 flags, and so does a clock (`format(Sys.time(), '%H%M%S')`). No live test names a schema so, by both lists above. A name starting `zz_`, `lnk_test_` or `working_` is refused all the same, by its prefix.

## Checked and sound

- Tests at `71ec68ed`: `state_clean` 105; `schema_names` and `verify_extra` together 176; 0 failures, 0 skips.
- The case round 4 took out of the test, a table named by `sample.int()` in a fixed schema, is still refused where the name reaches the database.
- `ve_schema()`: its message setting is put in place before the helper's drop runs, as before.
- `R/lnk_scenario_export.R`: the staged table is keyed by source and group and dropped on success and on error; the caller's `enable_nestloop` comes back.
- Numbers walked to their files: 36 of 36 rows identical (9, 7, 9, 3 and 8 species); 1.31 to 4.81 s a species after; CHWK and BBAR 1.31 to 2.97; ZYMO 1.43 to 1.64; 36.4 and 35.3 s with nested loops left on; 0 to 3 filled rows a group; 23,859 segments.
- Not re-measured: the whole suite's counts.
- Private text: the added lines were searched for home paths and network addresses; the one address is from the range reserved for documentation.
