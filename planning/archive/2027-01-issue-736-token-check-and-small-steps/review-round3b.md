## Checklist read

- `code-check-python.md`: in full.
- `code-check-r.md`: 10 of 144 headings read, 134 not. Read: `package_version()` errors on a pre-release version string; Tests that silently do not run; `$` on a list partial-matches; A database driver's value is not a base R type; An `information_schema` lookup by the literal table name; `paste()` with a zero-length argument; `system2(stdout = TRUE)` warns on a non-zero exit; `sort()` and `order()` collate by `LC_COLLATE`; A `function(...)` mock hides arguments; `match()` treats NA as a matchable VALUE. Long lines of these were cut when printed.
- `code-check-shell.md`: 13 of 81 headings read, 68 not. Read: Two bash 3.2 traps under `set -u`; `wait` with no argument; `timeout` is GNU coreutils; BSD vs GNU sed/grep portability; macOS `/usr/bin/awk` aborts when a regex meets a byte slice; awk reads escapes in a `-v` value; A sed/awk range can run to EOF; An apostrophe in a comment inside a single-quoted program; A failed `cd`; A `local` statement cannot read a variable; Reading a file line-by-line; `exit` inside a loop condition; Put cleanup on the EXIT trap, not RETURN. Long lines cut likewise.
- `code-check-spatial.md`: no section read, 103 not: the diff writes no raster, geometry or GDAL code.
- `code-check.md`: the prose of all 14 H3 under Mechanisms, tables and evidence blocks skipped, long lines cut. Of the other 25, 1 read (An ordered dispatch makes severity ordering load-bearing), 24 not.

index, diff and changed files read from file. The diff was the one taken before commit 32d61b51, which landed during this review and touches prose and `planning/` only.

## Enumeration

Verdicts: SOUND, FAILS OPEN, FAILS CLOSED WRONGLY, ACCEPTED. "Probed" means run here with made-up inputs.

### Package code

| # | file:line | what it tests | causes of the value, and what happens | verdict |
|---|---|---|---|---|
| 1 | `R/lnk_config.R:349-355` | an overlay on one of the four files read by path | key absent or null: no overlay, goes on; declared here or by a parent: refused, before its path is looked for; a child's entry replaces the parent's whole, so none is left; an empty string: refused | SOUND |
| 2 | `R/lnk_config.R:324` | the list of by-path keys | reads of `cfg$files$<key>$path` in `R/` are the thresholds, the method table and the mapping-code rules; `species_modelled` was confirmed in round 1; a by-path read added later is not seen, and RUNBOOK says to add it | SOUND |
| 3 | `R/lnk_export_groups.R:99-106` | the table is not there | an old schema, or a dropped table: NULL for the evidence, judged by row 7; stop for a table a walk reads. A failed catalog read raises, it does not read as absent | SOUND |
| 4 | `R/lnk_export_groups.R:112-117` | `blue_line_key` is not among the table's columns | a failed read or an empty catalog (both give no column): stop, for each of the three tables, which all hold that column; the table dropped between rows 3 and 4: the same stop | SOUND |
| 5 | `R/lnk_export_groups.R:118-122` | the evidence table has no `lift_rule` | only an older table is left once row 4 passed; read as the migration fills it. Any other missing column: the query raises | SOUND |
| 6 | `R/lnk_export_groups.R:173` | no evidence rows | no table, a table with no rows of the group, rows lost, a build that recorded none, a build that lifted nothing: told apart by rows 7 and 8 | SOUND |
| 7 | `R/lnk_export_groups.R:174-175` | the logged version is missing or below 0.84.0 | missing: no part, and the message names version NA (accepted e; a variant pass logs none); older: no part, named; 0.83.0.9000 reads as older, 0.100.0 as newer (probed); a value that is no version, "" or a pre-release suffix: stops with R's own message (probed). `.lnk_export_runs()` adds a missing log column as NA, so the value is never of length zero | SOUND |
| 8 | `R/lnk_export_groups.R:183-189` | the (barrier, species) pairs differ, or there is no table | rows lost in whole or part; rows with no override; a group whose overrides were replaced by a load with `replace = TRUE`: all stop, rightly. A build or consolidate writing the group between the two reads: also stops, and the remedy ("model the group again") is then wrong, where a second export would pass. The export reads every other table without a shared snapshot too | ACCEPTED |
| 9 | `R/lnk_export_groups.R:144-148` | whether to write the evidence part | follows rows 6 to 8; an empty part is written where the build recorded and lifted none | SOUND |
| 10 | `R/lnk_export_groups.R:216` | no staged folder of a table | the config has no evidence part: the old folder goes and none replaces it, as the new manifest says; a table a walk reads always has a part | SOUND |
| 11 | `R/lnk_scenario_export.R:1168-1180` | groups with no evidence part | only a FALSE from rows 6 and 7 gives this; the message gives the versions logged | SOUND |
| 12 | `R/lnk_export_groups.R:200-202` | holders are read from the two walk tables only | evidence without a barrier row cannot persist (the held filter), so no group is lost | SOUND |
| 13 | `R/lnk_downstream.R:129` | the group's parts lack a walk table, or name an unknown one | an export without the evidence, or with it: read alike; a later link's table, or a missing one: refused | SOUND |
| 14 | `R/lnk_downstream.R:359`, `:380` | the held rows and the tables to load | walk tables only; an evidence row in `files` would stop at "not a per-group table" | SOUND |

### Scripts

| # | file:line | what it tests | causes of the value, and what happens | verdict |
|---|---|---|---|---|
| 15 | `data-raw/study_area_hosts.sh:517-522` | the list of variable files | folder missing: empty, then row 17 refuses; a folder that can be entered and not listed: empty here, and OpenTofu passes over the same failure; none there: empty; the subshell could not be started: empty, and only `terraform.tfvars` is read. OpenTofu 1.11.7 knows no other suffix (searched in the binary) | ACCEPTED |
| 16 | `:525-528` | a JSON variable file | any: refused by name, a dangling link included | SOUND |
| 17 | `:529-532` | not a regular readable file | absent, dangling link, folder, no permission: refused by name | SOUND |
| 18 | `:533` | the scan's status | awk missing, a file gone since row 17, a read error: a doubt, whatever was printed | SOUND |
| 19 | `:534-539` | the answer: NONE | no `do_token` in the file, or only in comments, maps or longer names: goes on with the earlier file, as OpenTofu does | SOUND |
| 20 | `:496`, `:536` | the answer: DUP | two live assignments (OpenTofu stops); **or** one live and one in a block comment or heredoc; **or** two in a block comment or heredoc and none live: the last two are refused too, with a cause that is not theirs, whatever a later file says (probed) | FAILS CLOSED WRONGLY (finding 1) |
| 21 | `:497` with `:472-476` | a comment block, heredoc, template or open quote in a file that names `do_token` | a doubt; the last file to name it decides, so an earlier file's doubt does not matter (accepted a) | SOUND |
| 22 | `:487-489` | `do_token` elsewhere on a line | a lone carriage return, a non-breaking space before it, a quoted name: doubt (probed) | SOUND |
| 23 | `:492`, `:495` | brackets that do not balance | a doubt where the file names `do_token`; nothing otherwise (accepted f) | SOUND |
| 24 | `:480-485` | the value is not one plain string | bare, null, empty, escape, template, space, a byte over 7E: a doubt; no final newline, a Windows line end: read (probed) | SOUND |
| 25 | `:541-549` | no file had it | says whether the variable is set, by name, unset and empty told apart | SOUND |
| 26 | `:550-553` | nothing was read from the last file | a doubt, or an empty answer from the scan: refused, with "nothing was read" for the second | SOUND |
| 27 | `data-raw/study_area_run.sh:1452-1466` | the function's status, then the HTTP code | refused: the run fails its check; read: 200 passes, every other code fails; both variables unset on each way out | SOUND |
| 28 | `data-raw/habitat_publish.R:510-511` | stale keys under the evidence folder | a folder that never existed lists nothing; a listing that fails raises; keys the manifest names are kept | SOUND |
| 29 | `data-raw/habitat_variants_score.R:110` | the default `expected` | picks a label and the two columns "of record"; both counts are written, and a wrong value is refused | SOUND |
| 30 | `data-raw/build_species_views.R:135-136` | the join on both columns | a segment with no mapping-code row keeps its row with a null code, as before | SOUND |
| 31 | `.claude/release_hook` | its two keys | read with the reader it is written for; the fill script refuses before the version is cut, and its exit status is the check | SOUND |

### The parity harness, and the other tests

| # | file:line | what it tests | causes of the value, and what happens | verdict |
|---|---|---|---|---|
| 32 | `tests/testthat/test-recompute_parity.R:31-32` | a stub's hold ends | the file is there, the deadline passed, the test's folder is gone: each ends it | SOUND |
| 33 | `:67` | the `stuck` job waits | ends only when its folder goes, which is after the test; no deadline of its own | FAILS OPEN (finding 2) |
| 34 | `:101` | `cut_off` kills the script's process group and the reader | a job in the script's group: killed; a job in a group of its own: not, and the call then waits for it | FAILS OPEN (finding 2) |
| 35 | `:109` | the script ended and the line is not there | looked for once more after the script is gone: status 98 | SOUND |
| 36 | `:110` | no line within the deadline | a broken script, or a machine too busy to get there in 60 s: status 98, which fails the test and names the line | ACCEPTED |
| 37 | `:115` | the signal is sent, its own failure not looked at | the script is held at that moment, so it is there; only a hold that ran out (90 s) between the line and the next look 0.1 s later would lose it. The test at `:206` and three of the four cases at `:228` expect, by reading, what a run with no signal gives, so they alone could not tell | ACCEPTED |
| 38 | `:114` | signal "0": the held job is let go | `job end` is asserted in the calls | SOUND |
| 39 | `:117` | still running at the limit | status 99, which fails the test | SOUND, but for row 34 |
| 40 | `:121-124` | jobs still there after the script ended | none listed also when no job began, but each test that reads it asserts `job start` or `job end`; a job that is slow to go gets 30 s | SOUND |
| 41 | `:134` | status 98 or 99 | fails the test unless it is about them; the script itself ends with neither | SOUND |
| 42 | `:91` | the hold from the environment | not a number: the deadlines are not numbers, and each run is cut off and fails | SOUND |
| 43 | `:22` | no perl | skips; the source-tests list does not hold the reason, so that job fails on it | SOUND |
| 44 | `:125-131` | ignored signals set back | pinned by the test at `:301`; where perl does not start, no call is written and the tests fail | SOUND |
| 45 | `:287-288` | both processes gone | a slow collection gets 10 s; a job left behind fails it, once it is reached | SOUND, but for row 34 |
| 46 | `test-study_area_hosts.R:1154` | root reads any file | skips the unreadable case only, the last in its block | SOUND |
| 47 | `test-lnk_export_groups.R` (the catalog stub) | a part read while the columns are unknown | the query is stubbed to raise, so a pass needs the stop itself | SOUND |
| 48 | `test-lnk_config.R` (every shipped bundle) | bundles found | none found fails on the count | SOUND |

Callers and readers walked: `.lnk_export_evidence_recorded()` (1 caller), `.lnk_export_group_parts()` (1), `.lnk_export_group_rows()` (1), `.lnk_export_walk_tables()` (4), `hosts_tofu_token()` (1), `.hosts_token_scan()` (1), `.lnk_config_resolve_files()` (1). Readers of `group_parts`: the lister, the previous-manifest reader, the regressions judgement, `barriers_seed.R` and `habitat_publish.R`. None breaks on a third dataset or on its absence.

Total: 48 rows. 41 SOUND (2 of them but for row 34), 4 ACCEPTED, 1 FAILS CLOSED WRONGLY, 2 FAILS OPEN.

## Findings

- **[severity: fragile]** `data-raw/study_area_hosts.sh:496` and `:536` — DUP is tested before every doubt, and a count of two has more than one cause. Assignments inside a `/* */` block or a heredoc are counted like live ones. Three made-up files show it, each checked against OpenTofu 1.11.7 run offline on the same folder:
  - one assignment in a block comment and one live: the function says "assigns do_token more than once, which stops tofu"; OpenTofu does not stop, and reads the live one. The same with a heredoc;
  - two in a block comment in `terraform.tfvars`, none live, and the token in `x.auto.tfvars`: refused with the same message. OpenTofu reads `x.auto.tfvars`. With one assignment in that comment the function also reads `x.auto.tfvars`, since an earlier file's doubt does not matter.

  So a token kept in a comment after a rotation stops the pre-flight, and the message sends the operator to look for a second live assignment that is not there. The token stays out of the message, and no wrong one is used. The first case would be refused in any event (accepted a), so there only the cause is wrong; the second is refused only because of the order. Test `seen && why != ""` before `n > 1`: two live assignments in a file with no doubt are still DUP. This is in `.hosts_token_scan()`, changed in earlier rounds; the order is older than those changes.
  - **Rule:** code-check.md "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it"

- **[severity: fragile]** `tests/testthat/test-recompute_parity.R:67` and `:101` — the header says "a broken script fails and cannot hang" (`:11`), and the test at `:279` says such a run "leaves nothing". Both rest on every job being in the script's own process group. `cut_off` kills that group alone, and the `stuck` job has no deadline, where every other stub ends after `HOLD`. Probed with `LNK_TEST_PARITY` naming a copy of the script with `set -m` added to its first line, which gives each pool job a group of its own: the run was due to be cut off at 8 s, and the call was still waiting after 5 minutes. The script was gone, and the job and its parent shell were still there, holding the output `system2()` reads. The test's folder goes only when the test ends, so neither would have ended. I killed the two by PID, and the test then **passed** (8 expectations, 322 s), since its last check found them gone. A change to the script's pool that gives jobs their own group would therefore hang this test file, in CI until the job's limit, instead of failing it. Giving the `stuck` loop a deadline ends the hang; having `cut_off` also kill the ids in `job_pids` ends the process left behind.
  - **Rule:** code-check-shell.md "`timeout` is GNU coreutils — a portable deadline"

No finding hits a change made in rounds 1 or 2, except that the first is in a function those rounds edited.
