# Code review, round 2: backlog move 52 (#683)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of every H3 under `## Mechanisms`, without table rows. The other sections were read as index lines only.
- `code-check-shell.md`: 13 sections, one or two of them cut at the end of a long section. "Two bash 3.2 traps", "Diagnose env/PATH problems", "Parallel writers sharing one output file", "`mktemp` template needs enough X's", "`wait` with no argument", "`if ! cmd; then rc=$?`", "A verification command can be shadowed", "A second `trap … EXIT`", "A failed `cd`", "Over Tailscale SSH to a Mac", "`a && b || c`", "`pipefail` fails", "An `ssh` inside a remote command". The other headings were read as index lines only.
- `code-check-r.md`: 11 sections, the long ones in part. "`on.exit()` at a script's top level", "Tests that silently do not run", "A `skip_if_not()` skips only its own block", "`$` on a list partial-matches", "`strsplit()` drops a trailing empty field", "`deparse(body(f))` excludes formal defaults", "`expect_false(identical(x, y))`", "Postgres row order", "An `information_schema` lookup", "duckdb in R", "A `function(...)` mock". The other headings were read as index lines only.
- `code-check-spatial.md`: index lines only; nothing in the diff is spatial code.

index, diff and changed files read from file

## What each guard reads

### `test-schema_names.R`

Method: `sn_refuse()` run in memory on the real test files, with one name made for the run replaced by a fixed one each time, then on planted blocks. The tree as it is gives 0 flags; the tree before the branch gives 120 flags in 21 files, as `progress.md` says.

| How a live test names what it writes | Tried on | Verdict |
|---|---|---|
| a `zz_` or `lnk_test_` schema made with the process id, then created or dropped by plain `sprintf()` | every such schema in the live tests | refused, except where a row below says otherwise |
| `to = paste0(s, ".t")`, `to = "fresh.t"`, `table = "fresh.t"` | `test-lnk_aggregate.R`, planted | refused |
| `cfg$pipeline$schema <-`, a per-run table in a fixed schema, a default argument, a file-level constant, `on.exit()` without `add` after a fixture (round 1's gaps) | planted | refused |
| **`dest <- "fresh.t"`, then `to = dest`; `tbl <- "fresh.t"`, then `table = tbl`** | `test-lnk_load.R`, `test-lnk_tiles_diff.R`, `test-lnk_tiles_build.R` | **passes** (finding 1) |
| **`sprintf(paste("INSERT INTO %s.log", …), s)`** | `test-recompute_readers.R` | **passes** (finding 1) |
| a fixed schema handed to a script as `LNK_SCHEMA=` | `test-driver_config.R` | passes, and the header does not list it as not seen |
| a fixed name given by position, or as `schema =`, to a package function that is not listed | `test-lnk_points_snap.R`, `test-lnk_pipeline_prepare.R` | passes; the header says so |
| a fixed name a caller hands to a fixture's argument, or a loop variable of `lapply()` | planted | passes; the header says an argument is not fixed |

### `state_clean.sh`

| A remote step fails | What the run says |
|---|---|
| the drop or reload fails with `ssh` exiting 0; no status printed; `ssh` exits 255 | named by host, exit 1 |
| the address of a cloud host named in `--cy-workspaces=` cannot be read | exits before any kill or drop; a copy without that line fails 3 of the tests |
| the address of a cloud host on the default list cannot be read, for any reason | a WARN, and the run goes on (chosen in round 1) |
| the step 1 remote kills; the last check's remote counts | accepted, not judged again |

## Findings

- **[severity: fragile]** `tests/testthat/test-schema_names.R:314-320` and `:290-302` — the refusing test passes two shapes its header says it refuses, both of them shapes the live tests already use. This file was rebuilt in round 1; these are the same gap one step over.
  - (a) An output table held in a variable. The check on `to`, `table_to` and `table` judges a call or a string and skips a bare name, so `to = dest` is never looked at. In `test-lnk_load.R`, replacing the four `dest <- paste0(local_test_schema(conn, "load"), ".test_ol…")` with `dest <- "fresh.test_ol…"` gives 0 flags; `tbl <- "fresh.diff"` with `table = tbl` in `test-lnk_tiles_diff.R` gives 0 for both tests, and `test-lnk_tiles_build.R` flags one of its four. `local_test_schema()` now does the create and the drop, so a new test copied from these and given a fixed table holds no other write for the check to see. Two runs then write and overwrite one table in a shared schema, which is #676. Adding `is.symbol(v) ||` to the condition on line 317 leaves the tree at 0 flags.
  - (b) SQL put together inside `sprintf()`. In `sprintf(paste("INSERT INTO %s.log …", "VALUES …"), s)` the string is an argument of `paste()`, so the values that fill it are never matched to it. In `test-recompute_readers.R:208`, a fixed `'fresh'` in place of `sc` in that one insert gives 0 flags. `test-study_area_finish.R` and `test-schema_consolidate.R` build SQL the same way.
  - `progress.md` says the question is asked "wherever a name reaches the database", and the header lists only an unlisted package function as not seen. Judge the two shapes, or list them there, with `LNK_SCHEMA=` from the table above.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ; code-check.md "A guard that fails toward pass"

## Checked and sound

- `R/lnk_scenario_export.R`: the staged table is keyed by source and group, kept across the species loop and dropped on success and on error; a direct filled call stages and drops its own; the caller's `enable_nestloop` comes back after an error.
- Round 1's other fixes: the `on.exit()` rule reaches a fixture's schema; the batch-mode sentence in `NEWS.md` is narrowed to drops and reloads; the helper's header and the `CLAUDE.md` sentence no longer claim every test; `stats_copy.txt` holds the 36.4 and 35.3 s that the README, the code comment and `CLAUDE.md` quote.
- Tests at HEAD, 0 failures and 0 skips: `state_clean` 76, `lnk_scenario_export` 263. No `zz_lnk_t_` schema was in the database after them.
- Numbers matched to their files: 36 of 36 rows identical (7, 9, 8, 9 and 3 species); 1.31 to 4.81 s over the after rows; CHWK and BBAR 1.31 to 2.97 s; ZYMO 1.43 to 1.64 s; 0 to 3 filled rows a group; 23,859 segments.
- Not re-measured: the whole-suite expectation counts, the two suites run at once, and the logged statements (no log is committed).
- Private text: read the added lines for home paths, network addresses, host names and credentials. The one address is from the range reserved for documentation, and the database password is the local container's default, already in the repository.
