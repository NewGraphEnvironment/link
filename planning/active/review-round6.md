# Code review, round 6 (enumeration): backlog move 52 (#683)

## Checklist read

- `code-check-python.md`: in full, the first part with long lines cut (the diff holds no Python).
- `code-check.md`: the 14 H3 sections under `## Mechanisms` and "An assertion that matches an interpolated value", prose only, each cut at about 2,300 characters. The other headings were not read past the index.
- `code-check-shell.md`: 6 sections, cut the same way. "Two bash 3.2 traps", "Quoting", "A `local` statement", "Over Tailscale SSH to a Mac", "`a && b || c`", "`pipefail` fails". The others were read as index lines only.
- `code-check-r.md`: 6 sections, cut the same way. "Tests that silently do not run", "`expect_gt()` and friends", "`strsplit()` drops a trailing empty field", "Under `R CMD check`", "A library call that dispatches on a global option", "`system2(stdout = TRUE)`". Most of the others were read as index lines only.
- `code-check-spatial.md`: the first index lines only; nothing in the diff is spatial code.

index, diff and changed files read from file: the index in part (above); the last commit, both scripts and their tests in full; the shipped code and prose of the diff in full; the other changed test files by search only, as rounds 1 to 5 read them.

## Findings

- **[severity: fragile]** `tests/testthat/test-schema_names.R:160-164` — the refusing test now refuses a schema that is named for the run, when a fixture is handed the time or a draw. The new branch calls any call fixed if a clock or a draw stands anywhere in it and none of the four run sources does. A fixture that makes its schema with `local_test_schema()` and returns the name is such a call: the source is inside the fixture, not in the call. So `s <- local_probe(conn, start = Sys.time())` makes `s` "the same in every run; name it with local_test_schema()", which it already is, and the suite fails on it.
  - Run on a fixture of that shape: `start = '2026-01-01'` passes; `start = Sys.time()` and `start = Sys.time() - 60` are refused, as SQL on `s` and as `cfg$pipeline$schema <- s`. `t0 <- Sys.time()` first, then `start = t0`, passes. The same six probes on the file at `71ec68ed` all pass, so round 5's fix brought it in.
  - It is a shape these tests are close to: `ve_schema()` and `local_crossings_xing()` return their schema and take rows from the test, and log rows carry times. **No live test does it today** (0 refusals in the tree), it fails loudly, and it hides nothing. The cost is a correct new test refused with advice that does not help.
  - A fix that held in a scratch worktree: take the branch only where the call is a draw or a clock itself, or a function of base R (`sn_fun(x) %in% sn_repeats || sn_fun(x) %in% ls(baseenv(), all.names = TRUE)`). The fixture probes pass, and `test-schema_names.R` stays at 162 passed, 0 failed, its three wrapped draws still refused. What it gives up is a draw wrapped by another package's function (`digest::digest(Sys.time())`), which no test writes. This hits lines changed in rounds 4 and 5.
  - **Rule:** code-check.md "A proxy is not the property"

## Enumeration 1: the list options of `state_clean.sh`

**Callers: 0.** No script, workflow or R file in the tree runs `state_clean.sh`; the driver that did was retired (#475). Only its own test runs it. `study_area_run.sh` and `study_area_buckets.R` have options of the same names and parse them themselves.

**Values written down for it: 18, all still accepted.** They come from the script's header, `NEWS.md`, `CLAUDE.md`, the archived plans and the test, and were put through `list_arg()` with the script's four patterns.

| Option | Values | Accepted |
|---|---|---|
| `--cy-workspaces=` | `A,B,C`; `job1,job2,job3`; `job1`; `job1,job2` | 4 of 4 |
| `--tables=` | `s.t,s.t`; `schema.table`; `fresh_default.streams_parent,fresh.scratch_a`; `fresh.t` | 4 of 4 |
| `--hosts=` | `A,B`; `somehost`; `hosta,hostb`; `m1`; `cypher@<address>` | 5 of 5 |
| `--schemas=` | `A,B,C`; `fresh_default`; `fresh`; `fresh_x`; `working_adms,zz_lnk_mc_scratch_1` | 5 of 5 |

Placeholders (`<schema>`, `$SCHEMA`, `...`) are not values and were left out. On the local database, all 264 schema names match the `--schemas=` item pattern, and all 6,233 tables outside `pg_*` match the `--tables=` one, so nothing there has become unreachable.

**Each option by what it is given: 4 options, 12 states, 48 cells,** all through the test's stubs.

| Option | Absent | One item | Two items | The test's 8 bad values | Given twice |
|---|---|---|---|---|---|
| `--tables=` | not table mode | that table, local only | both tables | 8 refused | refused |
| `--schemas=` | the full wipe | that schema, on local, `m1` and the cloud hosts | both schemas, same hosts | 8 refused | refused |
| `--hosts=` | no other host | that host | both hosts, under `--tables=` and under `--schemas=` | 8 refused | refused |
| `--cy-workspaces=` | none under `--tables=`, the three defaults otherwise | that cloud host | both (the stub gives them one address), under either mode | 8 refused | refused |

- The 8 are: empty; a comma; an empty item in the middle; a comma at the end; a second line; a line end first; a blank between; a quote. Every refusal came before any `psql`, `ssh`, `docker` or `tofu` call.
- The accepted cells exit 0, and the SQL and the hosts in the call record are the ones asked for.
- The test sees the defects: with the script as it was at `71ec68ed`, 68 expectations fail; with the repeat check taken out, 12; with only the first line judged, 12.

## Enumeration 2: every place a call in `sn_repeats` appears

**11 calls in 5 test files; 5 are in live code.** Read from the parsed code by the test's own walk, and matched against a text search for the 8 names. There are 433 live units of 2,255.

| Where | Call | Live | Verdict | Right? |
|---|---|---|---|---|
| `test-lnk_barrier_rules.R:60` | `sample.int()` in a schema's name | yes | passes | yes: the process id is in the same call |
| `test-lnk_barrier_rules.R:429` | the same | yes | passes | yes, the same |
| `test-lnk_stall.R:49` | `sample.int()` in a session's name | yes | passes | yes: the process id is there, and it is no schema |
| `test-lnk_stall.R:165` | `Sys.time()` into `t0` | yes | `t0` is held as fixed, nothing refused | yes: a stopwatch, never in SQL |
| `test-lnk_stall.R:168` | `Sys.time()` in `difftime()` | yes | nothing refused | yes |
| `test-lnk_artifact.R:640` (2 calls) | `Sys.time()` as an argument | no | not judged | yes: the connection is `NULL` |
| `test-lnk_publish.R:205`, `:230` | `sample.int()` for a port | no | not judged | yes: no database |
| `test-streams_parent_build.R:24`, `:25` | `Sys.time()` in a data frame | no | not judged | yes: in memory |

- One more hit is a bare name, not a call: `date`, an argument of `rec()` in `test-lnk_presence_check.R:31`. It is not live and nothing follows from it.
- `test-schema_names.R` holds the names again in its own list and in the strings of its probes; those are data.
- Verdicts wrong in the tree: **0 of 11**. The one wrong verdict found is on a shape the tree does not hold yet (the finding).

## The mechanism

The branch asks what a call **contains**, and that stands in for what its value is **made from**. The two agree for functions that only reshape what they are given (`round()`, `format()`, `letters[...]`), and part where a function makes something of its own. It reaches one place, `is_fixed()`, and in it two kinds of call: a function the tests define (the finding), and a base function that reshapes a run's own name together with a draw. The second, `substr(paste0(s, '_', sample.int(9, 1)), 1, 63)`, is refused too; nobody here writes it, and the narrower rule leaves it refused. The opposite error, a repeated name let through, was not found: the three spellings tried (a clock under `[[` inside `paste0()`, the same under `[`, and one through `digest::digest()`) are all refused.

## Seen, and not a finding

- `--schemas=x --hosts=m1` drops on `m1` twice at once, since `m1` is already a default host in that mode. This is older than the branch, and a drop that loses that race would be named as failed, not passed over.
- Accepted class, named once: a host typed twice inside one list.

## Checked and sound

- At `27ca1ec1`: `test-state_clean.R` 202 passed, `test-schema_names.R` 162 passed; 0 failures, 0 skips.
- `list_arg()` runs in the script's own shell, so its `exit 1` ends the run, and it is called before the live-run check, any process kill and any drop.
- `R/lnk_scenario_export.R` read again: the staged table is told apart by source and group, dropped on success and on error, and the caller's `enable_nestloop` comes back.
- `NEWS.md`'s new sentence names the script's four list options, and the test reads those four from the script.
- Not re-measured: the whole suite, the export's seconds, and the numbers rounds 1 to 5 walked.
- Private text: the added lines were searched for home paths and network addresses; the only address is from the range reserved for documentation.
