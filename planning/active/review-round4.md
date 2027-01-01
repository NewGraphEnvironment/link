## Checklist read

- The index prepared for this round held the Python rules only, and its folder had no copy of `code-check-shell.md` or `code-check.md`. Both were read from round 3's folder, taken 15 minutes earlier. They differ from today's originals in their first bytes, and the rest was not compared.
- `code-check-shell.md`: 8 of 81 headings read, 73 not (by heading alone). Read: `timeout` is GNU coreutils; A `pgrep -f` waiter; `wait` with no argument; Two bash 3.2 traps under `set -u`; BSD vs GNU sed/grep portability; macOS `/usr/bin/awk` aborts when a regex meets a byte slice; An apostrophe in a comment inside a single-quoted program; awk `==` compares version strings as numbers. Each was cut at 45 lines, and long lines were cut.
- `code-check.md`: of each of the 14 H3 under Mechanisms, the first 40 lines of prose, tables skipped; the longer ones were not read to their end. Of the other 25, 3 read (Documentation Staleness; An ordered dispatch; An assertion that matches an interpolated value).
- `code-check-python.md`, `code-check-r.md`: the Python index only; no section of either opened.

index, diff and changed files read from file

## Enumeration

Population: `git diff 6df9e92e..HEAD` over the named paths, at `a0fc3b78`. "km" is `research/known_suspected_km.md`, "breaks" is `research/observation_breaks.md`, "claims" is `planning/active/findings.md`. "Run" means run here.

### Prose outside the two research files

| # | where | changed text | verdict | evidence |
|---|---|---|---|---|
| 1 | NEWS:6 | the check "stops where a file may set the token in a form it cannot read" | **WRONG** | finding 4 |
| 2 | RUNBOOK:412 | the export, the map tiles and the review set carry the code itself | HOLDS | `R/lnk_scenario_export.R:179,260`; `R/lnk_tiles_build.R:390`; `inst/extdata/review_segment_v1.yaml:108-112` |
| 3 | claims | "every table there was before this branch" predates the record rule | HOLDS | `DESCRIPTION` reads 0.69.1, 0.71.1 and 0.72.0 at `71ccc2ce`, `9a84317d`, `ff6e7ea2` |
| 4 | claims | an old steelhead record is out for its own species and still counts as RB | HOLDS | `parameters_fresh.csv`: `observation_date_min` is 1990-01-01 for ST, none for RB; `RUNBOOK.md` §7 |
| 5 | claims | what reads or carries code 2 | HOLDS | the four files named, as row 2, and `R/lnk_rollup_wsg.R` |
| 6 | claims, round 2 | four findings, two inside round 1's fixes | HOLDS | `review-round2.md` |
| 7 | claims, round 2 | later observed km for BULK, ELKR, PARS and LKEL | HOLDS | rows 20 to 33 |
| 8 | claims, round 2 | the section then opened with numbers from two logs | HOLDS | `59d7951c:research/known_suspected_km.md` |
| 9 | claims, round 2 | the other two narrowed a sentence each | HOLDS | the same commit |
| 10 | claims, round 3 | 328 pieces, three wrong, two of them in round 2's text | HOLDS | `review-round3.md`, count and findings |
| 11 | claims, round 3 | each later build is named, with no claim to the newest | HOLDS | km:162-163. One commit named is the wrong one, row 18 |
| 12 | claims, round 3 | 48 conditions: 41 sound, 4 accepted, two findings | HOLDS | `review-round3b.md`: 41 + 4 + 3 rows, two findings |
| 13 | claims, round 3 | with jobs in groups of their own the test takes 8 s | HOLDS | run with such a copy: passes in 8 s |
| 14 | claims, round 3 | the stuck job ends by itself, a cut-off ends the jobs by id | HOLDS | rows 54 and 55 |

### `research/known_suspected_km.md`

| # | where | changed text | verdict | evidence |
|---|---|---|---|---|
| 15 | km:3 | nothing was built again; the tables up to "After #401" predate 0.84.0 | HOLDS | as row 3 |
| 16 | km:3 | the last section sets later builds beside them | HOLDS | km:160-181 |
| 17 | km:30 | LKEL: `5b649456` on `b89d3150` (0.89.0), state `ship`, 2026-11-23 | HOLDS | the log's README; `b89d3150` is an ancestor; both read 0.89.0 |
| 18 | km:31 | BULK, and GR in PARS: `3eda2d94` (0.105.0), 2026-12-04 | **WRONG** (the commit) | finding 5; version and date hold |
| 19 | km:32 | BT in ELKR and PARS: `d5ac3acd` (0.127.0), 2026-12-30 | HOLDS | both stamps, base and variants |
| 20 | km:167 | BULK BT 7,661.08, the same; 519.97 → 1,238.23 | HOLDS | both logs, by script |
| 21 | km:168 | BULK CH 5,164.47, the same; 452.86 → 443.18 | HOLDS | the same |
| 22 | km:169 | BULK CO 5,164.47, the same; 628.18 → 562.82 | HOLDS | the same |
| 23 | km:170 | BULK ST 6,553.47, the same; 513.44 → 448.37 | HOLDS | the same |
| 24 | km:171 | ELKR BT 4,320.75, the same; 809.31 → 828.42 | HOLDS | `bull_trout_default_697/columbia/summary.csv` |
| 25 | km:172 | LKEL BT 405.00 and 54.14, both the same | HOLDS | `rb_return_501/km.csv`, `ship`, the two codes summed |
| 26 | km:173 | LKEL CH 332.03, the same; 63.33 → 53.66 | HOLDS | the same |
| 27 | km:174 | LKEL CM 332.03, the same; 48.22 → 32.17 | HOLDS | the same |
| 28 | km:175 | LKEL CO 332.03 → 332.02; 132.59 → 100.44 | HOLDS | the same |
| 29 | km:176 | LKEL PK 332.03, the same; 56.77 → 22.70 | HOLDS | the same |
| 30 | km:177 | LKEL RB 407.36 → 407.57; 98.84 → 108.63 | HOLDS | the same |
| 31 | km:178 | LKEL ST 370.19, the same; 63.18 → 30.11 | HOLDS | the same |
| 32 | km:179 | PARS BT 6,882.15, the same; 815.31 → 953.72 | HOLDS | `bull_trout_default_697/pars/summary.csv` (953.86 is the 0.105.0 value) |
| 33 | km:180 | PARS GR 4,441.86 → 4,608.68; 590.11 → 369.82 | HOLDS | `default_tuned_480/summary.csv` |
| 34 | km:182 | accessible moved by under 0.1 % but for GR in PARS (+3.8 %) | HOLDS | LKEL RB 0.05 %, LKEL CO 0.003 %, GR 3.76 %, the other 11 none |
| 35 | km:182 | the observed km moved both ways | HOLDS | 4 up, 9 down, 1 the same |
| 36 | km:182-183 | UPCE and the baseline's other species have no later observed km in these logs | HOLDS | listed from the three logs: none for UPCE, BULK PK, RB and SK, ELKR GR, RB and WCT, PARS KO and RB |
| 37 | km:183 | everything released between two builds is in the difference | HOLDS | by construction |
| 38 | km, `acc-v7` row | steelhead records make RB's code 2 and lift barriers for it | HOLDS | `rb_return_501/README.md`: LKEL RB lifts 9 to 14, 6 on steelhead records |
| 39 | km, record rule | an old or undated record no longer counts for those four species | HOLDS | as row 4; CH, CM, CO, PK, SK, ST, GR and KO carry the date |
| 40 | km, record rule | a steelhead one counts as RB all the same, since 0.91.0 | HOLDS | `NEWS.md` 0.91.0; `RUNBOOK.md` §7 |
| 41 | km, record rule | DV counts as BT in BULK, ELKR, PARS and UPCE, not LKEL | HOLDS | `species_pooling.csv`: Mackenzie, Kootenay and the upper Skeena yes; the lower Skeena no, LKEL named |
| 42 | km, record rule | these species lift on 2 records where they needed 5 | HOLDS | 2 in `parameters_fresh.csv`; the 5 is unchanged text, settled in round 3 |

### `research/observation_breaks.md`

| # | where | changed text | verdict | evidence |
|---|---|---|---|---|
| 43 | breaks:41-42 | an old or undated record neither breaks nor makes code 2 for that species | HOLDS | as row 4 |
| 44 | breaks:43-44 | where RB is present such a steelhead record breaks as RB and makes RB's code 2 | HOLDS | `RUNBOOK.md` §7, in the same words |
| 45 | breaks:152 | since then the rollup splits accessible km by it (0.71.1) | HOLDS | `R/lnk_rollup_wsg.R` |
| 46 | breaks:153-154 | the export, the tiles (`<species>_access`) and the review set (`access`) carry it | HOLDS | as row 2 |

### Conditions, code comments and tests

| # | where | changed text or condition | verdict | evidence |
|---|---|---|---|---|
| 47 | `R/lnk_export_groups.R:114-117` | stop where `blue_line_key` is not among the columns | HOLDS | a failed read, an empty catalog, or a table dropped since the check before it: all stop. All three tables hold the column: the test walks each |
| 48 | `study_area_hosts.sh:496` | "a line counted in a comment or a heredoc is no second assignment" | HOLDS | as far as it goes: a doubt has other causes, finding 1 |
| 49 | `study_area_hosts.sh:497-498` | the doubt is judged before the count | **WRONG** for two live assignments | finding 1; the full walk is below |
| 50 | `study_area_hosts.sh:510-512` | JSON stops the check | HOLDS | `:526-528`, whatever the other files hold |
| 51 | `study_area_hosts.sh:512-513` | a file tofu would refuse for another reason can pass; tofu then stops and uses no token | HOLDS | run on OpenTofu 1.11.7, offline. Since row 49 the reasons include a repeated `do_token` |
| 52 | `test-lnk_export_groups.R:171-183` | the column-list test and its comment | HOLDS | passes; with the guard set to `FALSE` it errors on the stub's own message |
| 53 | `test-recompute_parity.R:30-32` | `hold` takes a multiple of HOLD, 1 when not given | HOLDS | bash 3.2 reads `${2:-1}` inside `$(( ))`; each other call passes one argument |
| 54 | `test-recompute_parity.R:68-69` | the stuck job: "past every deadline of the run, and still not for ever" | HOLDS | 5 HOLD against 8/3 + 1/3; at `hold = 3`, 15 s against 9 s. No stub writes a file named `never` |
| 55 | `test-recompute_parity.R:103-104` | `cut_off` kills by id too: "a changed script may give them a group of their own" | HOLDS | run with such a copy. The ids are walked below |
| 56 | `test-recompute_parity.R:281-292` | what the cut-off test shows, now that the stuck job ends by itself | **WRONG** | finding 3 |
| 57 | `test-study_area_hosts.R:1116-1119` | two old tokens in a comment of an earlier file do not matter | HOLDS | passes; OpenTofu reads the later file |
| 58 | `test-study_area_hosts.R:1140-1142` | where the comment is in the file that counts, the message says so | HOLDS | passes |

Total: 58 rows. 54 HOLDS, 4 WRONG (rows 1, 18, 49, 56). Finding 2 is a message that row 49's change now reaches from one more state.

### Row 49, every combination

31 made-up files, each run alone, as the earlier file beside a good later one, and as the later file beside a good earlier one.

| n | why | seen | printed | is the caller's message true? |
|---|---|---|---|---|
| 0 | any | no | NONE | yes: goes on with the other files |
| 0 | not set, depth 0 | yes: a `#` comment, a closed map, a longer name | NONE | yes |
| 0 | set by a comment, a bracket or a name elsewhere on a line; depth above or below 0 | yes | DOUBT | the cause yes; "the file tofu takes it from" not where the file assigns nothing: finding 2 |
| 1 | not set, no `bad` | yes | OK | yes |
| 1 | not set, `bad` | yes | DOUBT its do_token | yes |
| 1 | set, `bad` or not; depth above or below 0 | yes | DOUBT it | the cause yes; the file not where the one assignment is in a comment: finding 2 |
| 2 or more | not set, `bad` or not | yes | DUP | yes: tofu stops |
| 2 or more, all in a comment | set | yes | DOUBT | earlier file: passes, rightly. Later file: finding 2 |
| 2 or more, one live | set | yes | DOUBT | yes |
| 2 or more live | set by a comment, heredoc or template elsewhere, or by depth above or below 0 | yes | DOUBT | earlier file: passes, and tofu stops: finding 1. Last file: refused, with a cause that is not why tofu stops |

`n` above 0 with `seen` not set cannot happen: a counted line names `do_token`. No case used a wrong token.

### Row 55, the ids

- **`job_pids` missing or empty:** `cat` prints nothing, and the kill has the group and the reader only.
- **A job that has already ended:** its id is refused, and the rest are still sent the signal.
- **An id reused by another process of this user:** possible only on a cut-off, which comes at most 240 s after the start at the default hold, and only if the system goes through its whole range of ids in that time. Not reported as a finding. The ids come from the run's own file in its own folder, so no other test's jobs are named.
- **A hang:** none found. Every stub ends by a deadline, in the script's group or out of it.

## Findings

- **[severity: fragile]** `data-raw/study_area_hosts.sh:497` — two live `do_token` lines in an earlier file are no longer refused when that file also holds anything that sets a doubt: a `/* */` comment elsewhere, a heredoc or a template for another variable, a bracket that does not balance. The doubt now hides the count, and an earlier file's doubt is dropped once a later file has a token. Run with `/* c */` and two live assignments in `terraform.tfvars` and a good `x.auto.tfvars`: the check returns 0 with the later file's token, and OpenTofu 1.11.7 stops on the same folder with "Attribute redefined". Before this change it was refused as DUP. So the comment "a line counted in a comment or a heredoc is no second assignment" gives the reason for one cause of `why` and not for the others, and the test's "two in an earlier file stop tofu whatever a later one says" (`test-study_area_hosts.R:1143`) holds only for a file with no doubt. No wrong token is used: the cost is a check that passes and a cloud run that then stops at `tofu`. It is not in the accepted list, whose refusals are unrelated to `do_token`. The scan could count a repeat as DUP unless the doubt is one that can hide a line (a block comment or a heredoc).
  - **Rule:** code-check.md "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it"

- **[severity: fragile]** `data-raw/study_area_hosts.sh:552`, reached by `:497` — the message calls the doubted file "the file tofu takes it from", which is false where that file only holds old tokens in a comment. Run with a good `terraform.tfvars` and an `x.auto.tfvars` of two assignments inside `/* */`: the check refuses, naming `x.auto.tfvars` as the file tofu takes the token from; OpenTofu gives the value in `terraform.tfvars`. Round 3's fix moved this case from one false statement ("assigns do_token more than once, which stops tofu") to another. With one assignment in the comment it read so before. Refusing is right, since the check cannot tell. The message knows only that this is the last file that may set it.
  - **Rule:** code-check.md "An assertion that matches an interpolated value cannot see the claim around it"

- **[severity: fragile]** `tests/testthat/test-recompute_parity.R:69` and `:282-292` — the test "a run that does not end is cut off, with its jobs" now passes when the cut-off ends no job. The stuck job ends by itself after 15 s and the call waits for it, so the closing check that both ids are gone is true whoever ended them. Two runs in a scratch copy, both green with 4 expectations: `cut_off` killing the script's id alone (15 s), and round 3's kill by id taken out, against a script whose jobs have groups of their own (15 s, where the shipped form takes 8 s). So the kill by id added in round 3 has no test, and neither has the group kill. Before the deadline was added, either would have hung instead. The stuck job writes `job end` when it ends by itself: with `expect_false("job end" %in% r$calls)` added, the first of these fails and the shipped form passes, both run.
  - **Rule:** code-check.md "Restore the bug and prove the guard fires"

- **[severity: fragile]** `NEWS.md:6` — "it stops where a file may set the token in a form it cannot read" is false for a file that a later one overrides. Run with `do_token` as a heredoc in `terraform.tfvars` and a plain one in `x.auto.tfvars`: the check returns 0 with the later token, which is the one OpenTofu uses. The behaviour is right, and a test added in this same range expects it (`test-study_area_hosts.R:1116-1119`). True: it stops where the last file that may set the token does so in a form it cannot read, or where any of them is JSON.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** `research/known_suspected_km.md:31` — the row gives `3eda2d94` as the build behind BULK's numbers and GR's in PARS. Accessible and observed km are sums over the access codes, and those were written by the base build at `7ddccb74`: the log's README says so, and `build_480b.log` settles access for PARS at 16:51 and BULK at 16:52, before `3eda2d94` was committed (17:17). At `3eda2d94` only habitat was classified again and the score was run; `build_480_mad.log` recomputes no access. Version (0.105.0) and date hold, and no access code changed between the two commits, so no number moves. The section's reason for the column is that "versions alone do not tell a before from an after, so each has its commit". Round 3's finding named `7ddccb74` for this build.
  - **Rule:** code-check.md "One fact derived twice"

Findings 1, 2, 3 and 5 are in text or code round 3 wrote or moved; finding 4 is in a sentence round 2 wrote.

Tests run here with every Postgres connection refused: the column-list test (3 expectations), the six token tests (163), the cut-off test (4). No failure, no skip. Nothing in the repository was changed but this file.
