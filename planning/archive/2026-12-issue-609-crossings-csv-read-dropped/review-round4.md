## Checklist read

- code-check-python.md: in full.
- code-check.md: the prose of all 14 H3s under `## Mechanisms` (table rows skipped). `## Rules that stand alone`, Security, Spreadsheets: not read.
- code-check-r.md, by heading: 5 of 136 (`A data-raw/ script must load the source tree`, `Postgres row order is never fixed`, `Rscript reads a script as it runs`, `load_all() refuses an installed dependency`, `nzchar(NA)`), each cut to its opening. 131 not read.
- code-check-shell.md, by heading: 7 of 77 (`A failed cd`, `a && b || c`, `psql does not interpolate`, `A second trap`, `exit inside a loop condition`, `A verification command can be shadowed`, `grep -c prints the count`). 70 not read.
- code-check-spatial.md: none (no terra, sf, bcdata or GDAL in the diff).

## Findings

No defect in the R, test, gate-map or `run.sh` changes. Four written claims do not match their source.

- **[severity: fragile]** `CLAUDE.md:29`: "`user_crossings_misc` is loaded and never checked: ... a file with an unterminated quote loads as 0 rows." This was measured on a two-line file (`findings.md`, Phase 1) and does not hold for the real one. On copies of `configs/bcfishpass/overrides/user_crossings_misc.csv` (header plus 42 rows), read with the loader's own `read.csv()` call: an unterminated quote on file line 3 makes the load **error** ("more columns than column names"); on line 10 it returns 9 rows, on line 30 it returns 29 rows, each with an "EOF within quoted string" warning that the loader does not muffle. So a truncated load can carry rows, and can be loud. Also, `lnk_config_verify()` does checksum the file (recorded as `config_drift`); what is absent is a content check. The body of #611 (outside the diff) carries the same 0-rows sentence.
  - **Rule:** code-check.md "A fixture that cannot reach the failure mode"

- **[severity: fragile]** `NEWS.md:8`: the digests cover "the working crossings, override-staging and barrier tables". The load writes three staging tables, and `digest.R`'s list holds two of them (`crossing_fixes`, `pscis_fixes`). `crossing_assessments_link`, which the `default` builds staged and `lnk_pipeline_load()` still writes, is in no digest CSV and no `compare.csv` row. Its content is header-only today, so nothing is suspected to have moved; the sentence is wider than the comparison. Name the two tables, as the README does.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `NEWS.md:8`, `data-raw/logs/crossings_csv_604/README.md` (Answer), `CLAUDE.md:24`, `planning/active/findings.md` (Phase 2): "165 equal table digests". `compare.csv` has 165 rows, and two of them are `pscis_fixes` absent on both sides for USKE (`n = -1`, `md5 = ""`): 163 digests, plus two tables absent on both sides. In `CLAUDE.md:24` the same count is also offered for "no output **or token** moves"; `digest.R` drops every `log*` table, where the tokens are, so the digests say nothing about tokens (that half holds from the code: no vocabulary or spec input changed).
  - **Rule:** code-check.md "Zero-length, empty, and unset are three different things"

- **[severity: fragile]** `planning/active/findings.md`, Phase 4: "4729 on main, 4722 on the branch". The branch count predates the last edit to `tests/testthat/test-lnk_pipeline_load.R` in the same commit (`37eaf392`). That file lints 10 at `dfd061d4` and 9 at HEAD. Linting exported copies of both trees here gives a difference of -8 at HEAD (absolute counts differ in this environment, 4886 and 4878) against the recorded -7, so the branch figure is now 4721.
  - **Rule:** code-check.md "Written data outlives the fix"

## Enumeration A

Members of round 3's table that the fix changes or adds, against `run.sh` as it is now. Size: 5.

| # | Member | Verdict | Read from |
|---|---|---|---|
| D4 | the build creates and writes `zz609_<step>` / `zz609_bcfp_<step>` | holds: the launch refuses while either exists. Asked at launch only; only a second launch of the same step could create one later (round 3's D5 limit) | `run.sh:66-69`, and the `LNK_SCHEMA` names in `run()` |
| D10 | `digest.R persist` reads both | holds, given D4; an absent or empty schema stops it at `stopifnot(any(...))` | `run.sh`, `digest.R` |
| D17 (new) | the launch reads `pg_namespace` for the two persist schemas | holds: same names as the writer and the digest calls; a `psql` error exits 2; runs before the CSVs are removed and the status file truncated | `run.sh:66-69` |
| V12 (new) | "exists, and its persist digest would read an earlier run's rows: drop it first" | holds for a leftover. A second launch during a first one is normally refused earlier by the `working_<wsg>` check, so the advice to drop reaches a live run only between its builds | `run.sh:61-69` |
| F1 | the step's digest CSVs are removed at launch | holds as in round 3; the new refusal is one more exit before the removal, which keeps the earlier evidence | `run.sh` |

`bash -n run.sh` passes. A read-only query found no `zz609*` schema and no `working_bulk` / `working_uske`.

## Enumeration B

Claims written since `dfd061d4`. Size: 61 (README 29, NEWS 7, CLAUDE.md 11, pretest reason 1, findings.md 13). Result: 49 hold, 7 rows are wrong or too wide (R5, N3, N5, C5, C10, F1, F8: the four findings above, repeated across files), 3 have no record I could check (R15, R23, R25), 2 were not re-run (F4, F6).

### `data-raw/logs/crossings_csv_604/README.md` (29)

| # | Claim | Verdict | Source |
|---|---|---|---|
| R1 | verified date, issues, six producing scripts | holds (the date is local; the run stamps read 2026-12-13Z) | directory, `run_*.out` |
| R2 | the load read the CSV, appended misc rows, applied two overrides | holds | `5532336b:R/lnk_pipeline_load.R` |
| R3 | the crossings step dropped and rebuilt the table | holds | `R/lnk_crossings_union.R`, findings |
| R4 | nothing the digests cover moves | holds | `compare.csv` |
| R5 | 165 digests equal, 0 differ | **wrong** (163 plus 2 absent) | `compare.csv` |
| R6 | BULK and USKE under both bundles | holds | `compare.csv` |
| R7 | every persisted table but the logs, per group | holds | `digest.R` |
| R8 | 19 tables under `default`, 16 under `bcfishpass` | holds | `compare.csv`, `run_*.out` |
| R9 | the named working tables | holds | `digest.R`, `compare.csv` |
| R10 | `pscis_fixes` absent both sides for USKE, no override | holds | `compare.csv`, `counts.csv` |
| R11 | the two mutations each change their table's digest | holds | `mutate.txt`, `mutate.sh` |
| R12 | load 1.30-1.77 s before, 0.04-0.08 s after | holds | `timing.csv` |
| R13 | five repeats of each | holds | `timing.csv` |
| R14 | one after the other on one host | holds (order of rows; no host column) | `timing.csv`, `timing.R` |
| R15 | no other statement active at the start | **no record**: `timing.R` does not query `pg_stat_activity`, and no column holds it | `timing.R`, `timing.csv` |
| R16 | nothing claimed about a whole build | holds | README |
| R17 | the override counts, same in both bundles | holds | `counts.csv` |
| R18 | 5,578 and 129 working crossings rows | holds | `compare.csv` |
| R19 | how `run.sh` builds (groups, schemas, `load_all`, gate, guard note, no recompute) | holds | `run.sh`, build logs |
| R20 | before `5532336b`, after `4feb480a`, clean worktrees, fresh 0.60.1 | holds | `run_*.out` |
| R21 | nothing under `R/`, `inst/`, `DESCRIPTION`, `wsg_run_one.R` changed after `4feb480a` | holds | `git diff --stat` |
| R22 | digest then drop before the next build, same working name | holds | `run.sh` |
| R23 | another session was building other groups | **no record** (the before step's 0 quiet probes fits) | `run_before.out` |
| R24 | each step waited up to 10 minutes and built either way | holds: before stopped at 10 with 0 probes, after at 6 with 3. The script's default is 20, so 10 was passed in | `run_*.out`, `run.sh` |
| R25 | two launches stopped before any build to add the two checks | **no record** of the launches; commit times fit (`1c79b508`, `20c1cad1`, `e3a8ccb0`, then the before start) | `git log`, `run_before.out` |
| R26 | the persist-schema check was added after both steps ran | holds | `37eaf392`, file times |
| R27 | each step built into schemas that did not exist | holds: the first build into each creates the `log` table with no "already exists" notice | build logs |
| R28 | the re-run recipe | holds | `run.sh`, `compare.R`, `mutate.sh` |
| R29 | scratch schemas dropped after the compare | holds | read-only query |

### `NEWS.md` (7)

| # | Claim | Verdict | Source |
|---|---|---|---|
| N1 | no output moves | holds for what was compared | `compare.csv` |
| N2 | BULK and USKE, both bundles, before and after | holds | `compare.csv` |
| N3 | 165 equal table digests | **wrong** | `compare.csv` |
| N4 | every persisted table but the logs | holds | `digest.R` |
| N5 | the working crossings, override-staging and barrier tables | **too wide** | `digest.R`, `R/lnk_pipeline_load.R` |
| N6 | load step 1.3-1.8 s to under 0.1 s | holds | `timing.csv` |
| N7 | evidence path | holds | directory |

### `CLAUDE.md` status block (11)

| # | Claim | Verdict | Source |
|---|---|---|---|
| C1 | move 39 lands batches 52 and 53: #604, #605 | holds | `planning/backlog.md` |
| C2 | the load writes the two fix tables and the field assessments, no `crossings` | holds | `R/lnk_pipeline_load.R` |
| C3 | it had read the CSV into a table the crossings step dropped | holds | old load, union |
| C4 | misc reaches no table; the missing branch is #611 | holds | grep of `R/`, issue title |
| C5 | no output or token moves (165 equal digests) | **wrong count**, and the digests hold no tokens | `compare.csv`, `digest.R` |
| C6 | gate owed; `R/` and `pretest_inputs.csv` changed; move 17 waits | holds | `git diff`, `planning/backlog.md` |
| C7 | load, prepare, break needs the crossings step, which needs `dams`, written only with `conn_tunnel` | holds | `R/lnk_pipeline_prepare.R`, `R/lnk_pipeline_crossings.R` |
| C8 | the misc file is loaded and never checked | holds for content (its checksum is verified: note in finding 1) | `R/lnk_load_overrides.R`, `R/lnk_config_verify.R` |
| C9 | a missing file fails `lnk_load_overrides()` | holds | `.lnk_load_local()` |
| C10 | an unterminated quote loads as 0 rows | **wrong** | measured on copies of the real file |
| C11 | scratch builds share `working_<wsg>`; the schema comment carries the run uid | holds (the label where there is no uid) | `R/lnk_pipeline_run.R`, `R/lnk_working_schemas.R` |

### `data-raw/pretest_inputs.csv` (1)

| # | Claim | Verdict | Source |
|---|---|---|---|
| P1 | declared and loaded, no table reads it, the union has no misc branch (#611) | holds | grep of `R/` |

### `planning/active/findings.md` (13)

| # | Claim | Verdict | Source |
|---|---|---|---|
| F1 | 165 equal, 0 differ | **wrong count** | `compare.csv` |
| F2 | both mutations change a digest | holds | `mutate.txt` |
| F3 | the load timings | holds | `timing.csv` |
| F4 | `devtools::test()` totals | **not re-run** (the suite writes to the database) | no committed log |
| F5 | the warnings' three test files are untouched here | holds | `git diff --name-only` |
| F6 | `check()` 0/0/3, notes in code this branch does not change | **not re-run**; the named `setNames` calls and `.Rd` are on unchanged lines | grep, `git diff` |
| F7 | `check_pkgdown()` no problems | holds, re-run on an exported copy | this review |
| F8 | lintr 4729 and 4722 | **stale by one** | this review |
| F9 | new lints are indentation notes in the proof scripts | holds (`compare.R` 1, `digest.R` 3) | this review |
| F10 | the scripts left are the scripts that ran | holds for the R scripts and `mutate.sh` (file times precede the runs) | file times |
| F11 | #611: 42 rows, 14 groups, draft listed 8 | holds | the two bundle CSVs |
| F12 | mostly culverts and beaver dams; nothing checks content | holds (38 of 42) | the CSVs |
| F13 | stopped twice, no build started, relaunched with the committed script | holds against commit and start times | `git log`, `run_before.out` |

index, diff and changed files read from file (`since_round3` in full; the code, test and Rd diff through `git diff`; the committed logs and long markdown by grep and targeted reads, not end to end).
