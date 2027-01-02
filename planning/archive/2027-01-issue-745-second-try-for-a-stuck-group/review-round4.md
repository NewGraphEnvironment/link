# Code-check round 4 (enumeration of what changed since round 3), #745, at ff236868

No bug in code that runs. The three proofs are on file and say what the README says they say, with one false sentence.
Four findings, all marked fragile, all in prose. Three are round 3 fixes that missed a case or a copy.

## Checklist read

- index: every heading of all five files, with the first sentence of most entries.
- code-check-python.md: in full (11 headings).
- code-check.md: the prose of all 14 mechanisms (table rows skipped), and 9 more: "Do not edit files a long test run is
  reading", "Test the cold/create path of idempotent code, not just the warm no-op", "A preview flag is only safe if it
  previews", "Documentation Staleness", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces
  it", "An assertion that matches an interpolated value cannot see the claim around it", "Process Visibility", "Secrets in
  Committed Files", "Credentials". 16 not read.
- code-check-shell.md: 15 of 81, without their evidence blocks: `pgrep -f`, two bash 3.2 traps, Quoting, BSD vs GNU
  sed/grep, a verification command shadowed, `a && b || c`, pipefail and SIGPIPE, `grep -c`, failed `cd`, Diagnose
  env/PATH, psql interpolation, Parallel writers, a heredoc holding its delimiter, `if ! cmd; then rc=$?`, a sed/awk range
  to EOF. 66 not read.
- code-check-r.md: 14 of 145, without their evidence blocks: top-level `on.exit()`, `data-raw/` loads the source tree,
  tests that silently do not run, `error` not `failed`, `skip_if_not()`, RPostgres commits nothing, a driver's value,
  Postgres row order, `information_schema`, Rscript reads as it runs, `system2()` status, `data.frame()` recycling, `[[` on
  an atomic vector, `::text`. 131 not read.
- code-check-spatial.md: none of 103; the diff touches no spatial call.

## Findings

- **[severity: fragile]** data-raw/logs/statement_retry_745/README.md:9-10 — "The two groups' downstream groups are not in
  the schema, so their access is not a product". True of EUCH, false of NBNK, which has no downstream group:
  `data-raw/logs/closure_line_546/pick.csv` gives its closure as NBNK alone with no line-rule group added. Both driver
  outputs agree: one group of the two would be refused by the recompute check, and it is EUCH; only EUCH is listed as
  "recomputed unchecked". As written, the README throws out NBNK's access for a reason that does not apply to it. Fix: say
  it of EUCH (23 of the groups it reads are not in the schema), and say NBNK reads no other group.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: fragile]** RUNBOOK.md:3798-3800 — "The log row stays open with notes, as for any failed build; a cancel in
  the guard comes before the pipeline opens one, and leaves none." The exception names one of the places that come first.
  The test hook's sleep is another (`wsg_run_one.R` runs it before `lnk_pipeline_run()`), and so is the parent-gradient
  check inside `lnk_pipeline_run()` (R/lnk_pipeline_run.R:194-204, before `.lnk_log_run_start()` at 212). The evidence this
  branch adds shows it: after NBNK's first try was cancelled in the hook, `verify_20270102_193154-393728bb.txt` section 1c
  has 0 rows. Someone following "Exercising it" two bullets down would look for an open row that is never written. **Round
  3's fix for this sentence covered the guard only; its finding named the hook too.** Fix: the wording the next section
  already has, "or there is none when it was stopped before the pipeline opened one".
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** data-raw/logs/statement_retry_745/persist_proof.R:32 and README.md:24-25 — "Refused beside any
  other build, as driver_proof.sh is" and "Both refuse while another build is running." Round 3 found this claim wider
  than the check, and its fix narrowed the header of driver_proof.sh only ("by its process name or a statement it is
  running"). The comment in the other script kept "any other build", and the new README says it again. The names are six
  (`study_area_run`, `wsg_run_one`, `wsg_run_bucket`, `wsg_recompute_one`, `schema_consolidate`,
  `habitat_variants_build`); a process running `streams_parent_build.R` matched neither script's pattern in a probe, and
  the session test sees such a build only while it has a statement or a transaction open. Fix: the same qualifier in both
  places.
  - **Rule:** code-check.md "A fix lands in one of two callers that share a harness"

- **[severity: fragile]** NEWS.md:853 — the 0.68.2 entry sends the reader to `RUNBOOK §8d, "A runaway statement fails its
  group"`. Round 3's fix renamed that heading ("A runaway statement is cancelled at the bound") and updated the quote at
  RUNBOOK.md:964-965, not this one, so the pointer names a section that no longer exists. Fix: the new heading, or the
  section without its title.
  - **Rule:** code-check.md "Documentation Staleness"

## The token

Nothing that computes or reads exit status 75 changed since round 3, so its table there stands. The new evidence adds two
measured cases: a cancel in the hook and a cancel in the persist step's `DELETE` each gave 75 and one second try, and a
second 75 brought no third.

## (A) Sentences and comments changed since round 3: 18 members, 15 hold, 3 false

README.md's own sentences are in (B).

| # | where | claim | verdict, and what decides it |
|---|---|---|---|
| 1 | NEWS 3 | names every group whose first try was stopped, with its host and how each try ended | holds: both `.out` files; `run_retries` also words a missing second try |
| 2 | RUNBOOK 964 | quotes the renamed heading | holds: matches 3754 |
| 3 | RUNBOOK 3754 | a runaway statement is cancelled at the bound | holds |
| 4 | RUNBOOK 3798 | row open with notes; a cancel in the guard leaves none | **false** for the hook and what runs before the log opens: second finding |
| 5 | RUNBOOK 3810 | crosses ssh as a four-letter code, with or without `:1` | holds: `remote_leg_cmd` |
| 6 | study_area_verify.sql 298-302 | built again by the run itself, or by hand; open row beside the finished one | holds: third proof, section 1c, superseded `t` |
| 7 | study_area_verify.sql 514-517 | a superseded row is a second try or a re-model by hand, and is noted | holds: the NOTE in the third proof's file |
| 8 | wsg_run_one.R 28-31 | 0, 75, 1, and 2 refused before link was loaded | holds: all five `quit(status = 2)`, the label check's included, come before the load |
| 9 | wsg_run_one.R 208-210 | its log row, if it had opened one, stays open | holds: both cases are in the evidence |
| 10 | wsg_run_try.R 11 | 2 before link was loaded; a setting refused later exits 1 | holds: the five later refusals are `stop()` |
| 11 | research/study_area_run.md 22 | cancelled at the bound, built once more first, straight away | holds |
| 12 | research/study_area_run.md 27 | the report names the group and both tries, and the statement too when the group is still missing | holds: no statement in the first `.out`, named in the second |
| 13 | driver_proof.sh 3-5 | refuses by process name or a statement it is running | holds as qualified |
| 14 | driver_proof.sh 15 | `--pretest-note` is recorded in the schema, so it has to be there | holds: study_area_run.sh 1315; "recorded" in both `.out` |
| 15 | persist_proof.R 34-35 | a Claude session's command line can name these scripts and is not a build | holds |
| 16 | test-study_area_finish.R 1366 | the closed row before an open one does not stand in | holds: see (D) |
| 17 | copy: NEWS 853 | the old heading | **false** pointer: fourth finding |
| 18 | copy: persist_proof.R 32-33 | refused beside any other build | **false**: third finding |

## (B) The evidence

### README.md: 35 members, 30 hold, 2 false, 3 cannot tell

| # | claim | verdict, and the line that decides it |
|---|---|---|
| 1 | 2027-01-02, 19:31 to 20:06 UTC | holds: first `.out` starts 19:31:54; the recompute in the third verify file ended 20:06:28 |
| 2 | no other build on it | holds as far as the record goes: both refusals passed, `n_active` 1 in every sample |
| 3 | scratch schema `fresh_745` | holds: every file |
| 4 | dropped since | cannot tell from the files; the hand-over comment on #502 (20:14 UTC) says so |
| 5 | link 0.130.0 at `7a9bfd96` | holds: verify section 2, and DESCRIPTION at that commit |
| 6 | fresh 0.68.1 at `4102bbc9` | holds: the same, in fresh |
| 7 | bundle `default` | holds |
| 8 | reference `v0.7.15-60-gff36d9f` | holds |
| 9 | bound 2 minutes | holds |
| 10 | NBNK and EUCH, in that order | holds: both host logs |
| 11 | the hook's sleep in the two driver runs | holds: the `TIMEOUT` lines |
| 12 | a real `DELETE` held by another session's lock in the third | holds: persist_retry.log, leader and blocker rows |
| 13 | the two groups' downstream groups are not in the schema | **false** for NBNK: first finding |
| 14 | home paths and host names are redacted | holds: none found |
| 15 | the host logs are cut to the lines that tell the order | cannot tell: the uncut logs are not here; the sample lines kept equal the `.tsv` files byte for byte |
| 16 | row 1: cancelled after 2.0 min | holds |
| 17 | row 1: second try 1.1 min | holds |
| 18 | row 1: then EUCH | holds |
| 19 | row 1: complete, exit 0, NBNK named with both tries | holds |
| 20 | row 1: the files named | holds: all exist |
| 21 | row 2: two tries, each 2.0 min, no third | holds |
| 22 | row 2: same schema, EUCH still built | holds |
| 23 | row 2: INCOMPLETE, exit 1 | holds |
| 24 | row 2: NBNK holds an earlier run's rows | holds: coverage class `not_this_run` |
| 25 | row 2: one sample file, pids 60167 and 60371 | holds: four rows each |
| 26 | row 2: the files named | holds |
| 27 | row 3: 4 of the 12 tables replaced, 8 left | holds: 12 listed, 8 "still marked"; the 4 are `streams` and the bt, ch and ko habitat tables |
| 28 | row 3: all 19 tables match a clean build | holds: 19 "identical" |
| 29 | row 3: no other group's rows moved | holds |
| 30 | row 3: the files named | holds |
| 31 | the verifier passes on the first and third run | holds: both end `verify: OK`. Both checks ran after the third proof (four labelled runs in each), so the first file's EUCH rows are the third proof's |
| 32 | EUCH recomputed by hand; before that refused, "modelled but not recomputed", and 24 segments | cannot tell: no file holds the refusals; both messages exist in the verifier, and the recompute's time does show |
| 33 | the third log holds the open row, read as superseded | holds: section 1c and the NOTE |
| 34 | the two commands to run them again | holds: they match the scripts' arguments |
| 35 | both refuse while another build is running | **false** as worded: third finding |

### progress.md, "Phase 4": 17 members, 9 hold, 8 cannot tell, none false

| # | claim | verdict |
|---|---|---|
| 1 | 19:31 to 20:15 UTC | holds: start in the `.out`; the end matches the comment on #502 (20:14) |
| 2 | all three proofs passed | holds |
| 3 | the driver proof failed once before it ran | cannot tell: no file |
| 4 | the note is recorded in the schema, which has to exist | holds |
| 5 | `driver_proof.sh` creates it now | holds |
| 6 | the persist proof refused once, on a process that only named these scripts | cannot tell: no file |
| 7 | both scripts leave such a process out now | holds for a command line that starts `claude `, the case met; any other that only names them is still refused, the safe way |
| 8 | the verifier refused both runs at first | cannot tell: no file |
| 9 | 24 segments, settled by the recompute | cannot tell: no file |
| 10 | both runs pass after it | holds |
| 11 | six files at a time, 8 minutes | cannot tell: no file |
| 12 | 120 files | holds: the tree has 120 test files |
| 13 | 2,060 tests, 0 failed, 0 errors, 5 skipped, 11,832 passed | cannot tell: no file |
| 14 | the old pin failed when an open row counted and passed when any older closed row did | holds: see (D) |
| 15 | the pin fails on both breaks and passes as is | holds for the query, see (D); that run has no file |
| 16 | run in a throwaway worktree at the same commit | cannot tell: no file |
| 17 | `fresh_745` dropped, #502 told | cannot tell for the drop; the comment is there |

## (C) Ticked boxes: 11 members, none shown false

| box | evidence |
|---|---|
| Phase 3, tests first; `run_retries`; the `--skip` hint | commit `4372b0b5`; test-study_area_finish.R run here with no database: 251 passed, 36 skipped, 0 failed |
| Phase 3, two pins, each shown able to fail | the stall pin runs here; the other skips with no database, and its run is in progress.md only |
| Phase 3, RUNBOOK, README table, NEWS | in the diff |
| Phase 4, hook `NBNK:1` | `driver_first_try.out` and its logs: order, coverage, recompute, compare, exit 0, both times |
| Phase 4, hook `NBNK` | `driver_both_tries.out` and its logs: every part |
| Phase 4, the whole suite | progress.md only; no log in the evidence folder |
| Phase 4, the persist step, points 1 to 5 | `persist_proof.out`, a line for each point; the uid, bound and lock mode are in the script and the log |
| Phase 4, scratch schemas dropped | progress.md and the comment on #502; each group that finished shows its own `dropped working_<wsg>` line |
| Validation, tests pass | as the whole suite |

The first row is three boxes. The unticked boxes are the ones still owed.

## (D) Code lines changed: 4 members, all sound

1. **The refusals.** I ran both filters on the same eleven made-up command lines and they kept the same eight. Leaving out
   lines that start with `claude ` lets no real build through: a build started from a Claude session has a line of its own
   (`bash …`, `/bin/bash -c …`, `R … --file=…`), and each of those was still caught. What is not caught is a build whose
   name is not on the list: third finding. In persist_proof.R an empty `ps` still refuses, since the count is taken after
   the filter.
2. **The added names**, `wsg_run_bucket` and `habitat_variants_build`: both are caught, by both scripts.
3. **The schema creation.** It comes after both refusals and before the run, stops the script if it fails (`set -e`), and
   leaves an existing schema alone, which the second run needed.
4. **The strengthened pin.** I ran `recompute_landed`'s condition on the fixture's rows in an in-memory SQLite table. As
   is: AAAA; AAAA,CCCC; AAAA, the three values the test wants. Counting any closed row gives AAAA,CCCC at the third step, so
   the test fails there, and only there, which is why the third row was needed. Counting an open row gives AAAA,CCCC at the
   first step, so it fails at once. That stands in for the query, not for the PostgreSQL run.

## (E) Private text: 31 added files, and every line the branch adds elsewhere

Searched by kind: home paths, scratch paths, network addresses, host names and short machine names, account names and
logins, e-mail addresses, private repository names, keys and tokens. Nothing found beyond the accepted local container
login. The patterns for home paths, addresses, e-mail and host tools were first tried on lines that hold one, and matched.

## Also run

test-wsg_run_try.R 75 passed; test-wsg_run_bucket.R 142 passed, under bash 5 and 3.2; no failure in either. Not run: both
proof scripts, and anything that needs the database.

Index, diff and changed files read from file.
