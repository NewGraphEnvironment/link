## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: 17 of 144 headings read, 127 not. Read: Tests that silently do not run; testthat counts an uncaught error under `error`; A `skip_if_not()` skips only its own `test_that()` block; `$` on a list partial-matches; A database driver's value is not a base R type; A value compared as `::text` in SQL; Inserting a helper between a roxygen block and its function; `paste()` with a zero-length argument; `sort()` and `order()` collate by `LC_COLLATE`; `package_version()` errors on a pre-release version string; `tryCatch(warning = )` DISCARDS the value; `expect_message(expr, regexp)` checks only the FIRST condition; `expect_false(identical(x, y))` cannot fail; Postgres row order is never fixed; Verify a float-formatting fix in its consumer; An `information_schema` lookup by the literal table name; `system2(stdout = TRUE)` warns on a non-zero exit.
- `code-check-shell.md`: 15 of 81 headings read, 66 not. Read: Reading a file line-by-line; Two bash 3.2 traps under `set -u`; Quoting; BSD vs GNU sed/grep portability; `wait` with no argument; `timeout` is GNU coreutils; A second `trap … EXIT` replaces the first; A `local` statement cannot read a variable; macOS `/usr/bin/awk` aborts when a regex meets a byte slice; macOS `sed` dies on an invalid byte; A failed `cd`; An apostrophe in a comment inside a single-quoted program; awk reads escapes in a `-v` value; Put cleanup on the EXIT trap, not RETURN; `a && b || c`.
- `code-check-spatial.md`: no section read, 103 not: the diff writes no raster, geometry or GDAL code.
- `code-check.md`: the prose of all 14 H3 under Mechanisms, tables skipped. Of the other 25, 5 read (Documentation Staleness; An ordered dispatch; An assertion that matches an interpolated value; Process Visibility; Secrets in Committed Files), 20 not.

index, diff and changed files read from file

## Findings

- **[severity: bug]** `research/known_suspected_km.md:159-185` — the section says "These rows have not been measured again, so how far each moved is not known". For LKEL they have been, in a log this repository holds. `data-raw/logs/rb_return_501/km.csv` gives LKEL's `access_1_km` and `access_2_km` under `default` for every species, built at link 0.89.0 (`acc-v6`, state `main`) and at `acc-v7` (state `ship`). Against this file's last table (`data-raw/logs/obs_province_401/rollup.csv`, `post`):

  | LKEL | accessible km, then → `acc-v6` or `acc-v7` | observed km, then → now |
  |---|---|---|
  | BT | 405.00 → 405.00 | 54.14 → 54.14 |
  | CH | 332.03 → 332.03 | 63.33 → 53.66 |
  | CM | 332.03 → 332.03 | 48.22 → 32.17 |
  | CO | 332.03 → 332.02 | 132.59 → 100.44 |
  | PK | 332.03 → 332.03 | 56.77 → 22.70 |
  | ST | 370.19 → 370.19 | 63.18 → 30.11 |
  | RB (`ship`) | 407.36 → 407.57 | 98.84 → 108.63 |

  So three statements fall: that nothing was measured again; the closing "LKEL, where BT can lose lifts", offered as an open effect, since BT's accessible km did not move there; and the `acc-v7` row, which gives RB observed km only, though steelhead records also lift for RB (that log's README: LKEL RB lifts 9 to 14, 6 of them on steelhead records). A reader is told the size of the record rule's effect is unknown here while PK and ST lost more than half their observed km. The section was rewritten in round 1.
  - **Rule:** code-check.md "The probe is broken before the world is"

- **[severity: bug]** `research/observation_breaks.md:41-42` — "A salmon, steelhead, grayling or kokanee record dated before 1990-01-01, or with no date, neither breaks the stream nor makes code 2, however far up the line it is" is false for steelhead since link 0.91.0, the release the bullet just above it describes. Where RB is present a steelhead record counts as RB and takes RB's date floor, which is none, so an old or undated one does cut and does set RB's code 2. `RUNBOOK.md` §7 says so in those words ("undated and pre-1990 ones cut and set RB's code 2"), as does `NEWS.md` 0.91.0. All five groups here have RB present. The same statement stands unqualified in `research/known_suspected_km.md:174-175` ("no longer makes code 2": true at `acc-v6`, not for RB's code 2 since `acc-v7`) and in the claim table of `planning/active/findings.md` ("a date before 1990, or none, keeps a salmon, steelhead … record out"). Say that such a record does not count as steelhead, and still counts as rainbow trout. The passage in `known_suspected_km.md` was rewritten in round 1.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `R/lnk_export_groups.R:112-118` (`.lnk_export_group_rows()`, changed in round 1) — a catalog read that fails is taken for an old table, and wrong `lift_rule` values are then published with no message. `.lnk_schema_columns()` turns any error into an empty frame (`R/lnk_log.R:545-552`), so `have` is empty, `"lift_rule" %in% have` is FALSE, and the query selects `CASE WHEN evidence = 'habitat' THEN 'habitat' ELSE 'own' END` from a table that does have the column. Every bull trout lift under the `salmon` rule (0.100.0) would be written as `own`, and a record counted under both rules would become two equal rows. Probed with an empty catalog read stubbed in: the substituted SQL was sent and nothing stopped. The migration this copies has the missing test, `if (length(have) == 0L) return(...)`, for exactly this case ("A catalog naming none of the table's columns leaves it alone", `R/lnk_persist_init.R`). It needs a failed catalog query followed by a good one, so it is unlikely; the fix is one line: substitute only when `have` names other columns of the table, else stop or select the column as usual.
  - **Rule:** code-check.md "A guard that fails toward pass"

- **[severity: fragile]** `data-raw/study_area_hosts.sh:511` (comment of `hosts_tofu_token()`), and `NEWS.md:6` ("it stops on a file it cannot read for certain") — the check does not stop on "a file tofu itself stops on". Round 1 closed the bracket case, and only where the file names `do_token`. Three made-up `x.auto.tfvars` files beside a good `terraform.tfvars` each returned 0 with the earlier file's token, and OpenTofu 1.11.7, run offline on the same files, stopped on each: an unclosed string (`region = "tor1`, "Invalid multi-line string"), another variable assigned twice ("Attribute redefined"), and `do_token = "made_x"` between the brackets of a list ("Missing item separator"). The third names `do_token` and is answered NONE, which also breaks the rule stated at `:460-463` ("a doubt, never 'not there'"). No wrong token is ever used, since OpenTofu refuses the whole directory, so what is lost is the early stop: the pre-flight passes and the run ends at its first `tofu` command that reads the variables. Either narrow both sentences to what is tested (a duplicate `do_token`, an unreadable file, a dangling link), or doubt a `do_token =` line met inside `[` or `(`.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Checked and found sound

- **Token function:** 15 made-up files through the shipped code under bash 5. A lone carriage return, a semicolon, a colon, a vertical tab, a non-breaking space, a name split from its value and a second assignment on one line are all refused; a `#` inside the value is read whole. The token is in no message and on no command line; the driver sets no `xtrace`.
- **Evidence judgement:** `link_version` is a column of the run log, and a missing value is handled. Every path that writes `barrier_overrides` (persist, consolidate, the partial-group drop) carries the evidence table with it, apart from the downstream load, whose groups are not exported from there.
- **Other readers of per-group parts:** the seed script, the publisher, the regressions judgement and the lister were read; none breaks on the third dataset.
- **Release hook:** its two lines fit the fill script's single argument and the order of its refusals, and `.Rbuildignore` leaves the folder out.
- **View join:** 13 and 7 rows follow from the made-up input; the sibling habitat view already joined on both columns.
- **Numbers walked to their source:** the versions at seven commits, the two added presence cells, kokanee in all five groups, the pooling groups, the record rule's measurements and segment counts, every `acc` token's release, and that KTSU and OKAN were measured again (2026-11-03, `data-raw/logs/build_minutes.csv`).
- **Scoring floor:** ladder rows are refused, so the flag's other uses in the script cannot be reached.
- **Tests run with every Postgres connection refused:** evidence comparison and Parquet forms (2 tests), the token tests (6), the parity harness's own (3). No failure, no skip. Database-backed tests were not run.
- **Private text in the added lines:** a search for home paths, host names, private repository names, address-like numbers and cloud token prefixes found none.
