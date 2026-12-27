# Code review, round 1: backlog move 52 (#683)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of every H3 under `## Mechanisms`, without table rows; also "Do not edit files a long test run is reading", "Documentation Staleness" and "An assertion that matches an interpolated value cannot see the claim around it". The other sections were read as index lines only.
- `code-check-shell.md`: 13 sections read. "`mktemp` template needs enough X's", "Quoting", "Paths", "`wait` with no argument", "`if ! cmd; then rc=$?`", "A verification command can be shadowed", "A second `trap … EXIT`" (the last in part), "Over Tailscale SSH to a Mac", "`a && b || c`", "`pipefail` fails", "An `ssh` inside a remote command", "A failed `cd`", "Two bash 3.2 traps". The other headings were read as index lines only.
- `code-check-r.md`: 9 sections read. "`on.exit()` at a script's top level", "Tests that silently do not run", "A `skip_if_not()` skips only its own block", "Under `R CMD check`, tests run from a temp dir", "An `information_schema` lookup", "A `function(...)` mock", "`deparse(body(f))` excludes formal defaults", "`system2(stdout = TRUE)`", "Postgres row order". The other headings were read as index lines only.
- `code-check-spatial.md`: index lines only; nothing in the diff is spatial code.

index, diff and changed files read from file

## What each guard reads

### `test-schema_names.R`

It judges a parsed unit (a `test_that()` block or a file-level function) by: fixed strings in SQL write positions, `sprintf()` arguments that are a bare name assigned from constants, strings starting with `zz_`, `lnk_test_` or `working`, a bare name in `DBI::Id(schema = )`, a missing `table` argument, and `on.exit()` beside a direct `local_test_schema()` call.

Checked by putting a fixed name back, in memory, into the real files (tree as it is: 0 flags), then with planted blocks. The old test files give 87 flags in 18 files, as `progress.md` says.

| How a live test names what it writes | Real file it was tried on | Verdict |
|---|---|---|
| a variable in a plain `sprintf()` write | `test-lnk_streams_parent.R`, `test-lnk_gradient_parent.R`, `test-verify_extra.R`, `helper-export.R` | refused |
| a `zz_` name | `test-lnk_streams_parent.R` | refused |
| `cfg$pipeline$schema <- "fresh_…"`, then `lnk_persist_init(conn, cfg)` | `test-lnk_downstream.R` | **passes** |
| a per-run table in a fixed schema, `sprintf("zz_….seg_%d", Sys.getpid())` | `test-lnk_tiles_build.R` | **passes** |
| `on.exit()` without `add` after a fixture that made the schema | planted | **passes**, and the schema stays |
| a fixed name as a function's default argument, or a file-level constant, `zz_` included | planted | **passes** |
| a literal in `DBI::Id(schema = "probe")`, or `dbWriteTable(conn, c("probe", "t"))` | planted | **passes** |
| a wrapper `q("CREATE SCHEMA %s", s)`, `s$full`, `paste0(s, ".t")` inside `sprintf()`, `paste("DROP TABLE", x)`, with a name outside the three prefixes | planted | **passes** (the real files using these also hold a plain `sprintf()` write, which is refused) |
| a name outside the prefixes handed to a package writer, `to = "fresh.t"`, `.lnk_log_create_tables(conn, "probe")` | planted | **passes** |

### `state_clean.sh`

| A remote step fails | What the run says |
|---|---|
| the drop's command fails and `ssh` exits 0; no status printed; `ssh` exits 255 | named by host, exit 1 (tests, and a mutant that reads `ssh`'s status fails 11 of them) |
| the reload fails | named by host, exit 1 (a mutant with the bare `wait` fails 11) |
| the step 1 remote `pkill` fails, or its `ssh` does | "✓ killed" (`\|\| true`, not changed here) |
| a cloud host's address cannot be read | a WARN, then "complete", exit 0 (finding 4) |
| the last check's remote counts | blank (already listed as owed) |

## Findings

- **[severity: fragile]** `tests/testthat/test-schema_names.R:215-233` (header claim at 13-16) — the refusing test passes two fixed-name shapes that real live tests use, and several its header says it refuses. (a) With `test-lnk_downstream.R`'s `cfg$pipeline$schema` set to a fixed `fresh_…` name, it reports 0 flags: that test creates the schema through `lnk_persist_init()` and drops it through `sprintf("DROP SCHEMA … %s", cfg$pipeline$schema)`, whose argument is a call, and only a bare name is judged. Two runs would drop each other's schema, which is #676. (b) `test-lnk_tiles_build.R` with `table = sprintf("zz_lnk_tiles_test.seg_%d", Sys.getpid())` reports 0 flags: the process id in the table name exempts the whole string, fixed schema included. (c) The header says a fixed schema in `DBI::Id()` or `dbWriteTable()` is refused and a prefixed string "wherever it is passed", but `DBI::Id(schema = "probe", …)`, `dbWriteTable(conn, c("probe", "t"), d)`, a default argument `s = "zz_probe"` and a file-level `SCH <- "zz_probe"` all pass. `sn_fixed_names()` already returns `is`, which judges calls, but nothing uses it. Probe: `sn_refuse()` on the real files with the name replaced in memory, and on planted blocks.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check-r.md "`deparse(body(f))` excludes formal defaults, so a body scan cannot see a default"
- **[severity: fragile]** `tests/testthat/test-schema_names.R:234-237` — the `on.exit()` check fires only when `local_test_schema` is written in the same unit, so it misses a test whose fixture makes the schema in the test's frame (`local_validate_fixture(conn)`, `local_band_fixture(conn)`, which pass `env`). A bare `on.exit()` after such a fixture throws the drop away. Probe: a `test_that()` block calling a fixture that calls `local_test_schema(conn, tag, env)`, then `on.exit(unlink(…))`, passed and left its schema in the database (I dropped it); `sn_refuse()` on the same shape gives 0 flags. No test does this today, but `CLAUDE.md:27` says "the refusing test names it". Refusing any `on.exit()` without `add = TRUE` in a live `test_that()` block would cover it.
  - **Rule:** code-check-r.md "`on.exit()` at a script's top level never fires" ; code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** `NEWS.md:4` — "Remote calls now connect in batch mode, so a host that would ask for a password or a new host key fails" holds for the drops and reloads only. The step 1 kills (`data-raw/state_clean.sh:162`, `:166`) and the last check (`:309`, `:313`) are still plain `ssh`, and step 1 runs first, so a full run still stops at the prompt. Probe: the test's stubs recording each `ssh` call's options: 4 of 10 calls carried `BatchMode=yes`. Narrow the sentence to the drops and reloads (the script's own header, lines 49-50, already does), or pass the option on the other four lines.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** `data-raw/state_clean.sh:141-144` — a cloud host named by the operator is skipped, and the run still ends "complete" with exit 0, when its address cannot be read for any reason (stderr is discarded). Probe: `--tables=fresh.t --cy-workspaces=job1` with the stub address lookup failing: a WARN, "✓ local: dropped", "complete", status 0. The lines are not changed here and the skip is right for the default list, but where `--cy-workspaces=` is given the asked-for drop did not happen, which is the outcome #677 is about. The same path prints `CY_IPS: unbound variable` from line 152 when no address resolves. Fail when `CY_SAW=1`, or record it as left out.
  - **Rule:** code-check.md "A guard that fails toward pass"
- **[severity: fragile]** `CLAUDE.md:22`, `tests/testthat/helper-schema.R:4-5` — "Live tests take their schemas from `local_test_schema()`" and "every live test that makes one takes its name from here" are not so: 43 assignments in live test code still build a name with `Sys.getpid()` alone (for example `test-lnk_pipeline_load.R:210`, `test-schema_consolidate.R:112`, `helper-export.R:12`). The plan allows that ("a name already made per run may stay"), but the helper's next comment says a process id alone is not enough across hosts or containers, so a reader is told those tests are covered when they are not. Say that the fixed names moved to the helper and that names made with the process id stay.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** `data-raw/logs/export_discharge_681/README.md:16` (and the "One whole export" row above it) — two measurements have no file behind them. The 23 to 35 s a species with the temp table alone, restated as 34 s in `CLAUDE.md:28`, `R/lnk_scenario_export.R:232` and `findings.md:92`, is in neither `timing.csv` nor `stats_copy.txt`, and it is the reason nested loops are turned off. The staged tables seen in the server's log are cited to `rows.csv`, which holds only `part_identical`. Commit the rows and the log lines, or say they were read and not kept.
  - **Rule:** none
- **[severity: fragile]** `planning/active/findings.md:76`, `planning/active/task_plan.md:148` — local database server settings, in a tracked file of a public repo.
  - **Rule:** none

## Checked and sound

- `R/lnk_scenario_export.R`: the staged table is keyed by source and group, dropped on success and on error, and a filled direct call stages and drops its own; the caller's `enable_nestloop` comes back after an error. The one caller passes the table through; no other code in `R/` or `data-raw/` calls `.lnk_export_rows()` but the evidence scripts.
- Tests at HEAD, 0 failures, 0 skips: `schema_names` 65, `state_clean` 69, `lnk_scenario_export` 263. No `zz_lnk_t_` schema was left behind.
- Numbers matched to their files: 36 of 36 rows identical (9, 7, 9, 3 and 8 species); 1.31 to 4.81 s across the after rows; CHWK and BBAR 1.31 to 2.97 s; ZYMO 1.43 to 1.64 s; 0 to 3 filled rows; 49 groups built at `ec033c70`, all wet and filled; 87 flags in 18 files; 11 failures for each of the two mutants.
- Not re-measured: the 8,592 and 5,242 expectation counts, the two suites run at once, and the 29,432 logged statements (no log is committed).
- Private text: searched the added lines for home paths, network addresses, host names on a private network and access keys. The one address is from the range reserved for documentation.
