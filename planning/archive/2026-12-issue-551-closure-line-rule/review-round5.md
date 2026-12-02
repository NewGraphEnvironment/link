# Code-check round 5 (#551): enumeration of the branch's prose claims

Branch `551-backlog-move-27-closure-runs-model-the-g` at `6cfe8f27`, base `origin/main` `7e254fd8`.
Candidate set: every `+` line of `git diff 7e254fd8...HEAD` (less `planning/` and
`data-raw/logs/study_area_run/`) that is prose, a comment or a printed message and that states
something about the added groups, the narrow check, unchecked/override recording, the calibrator,
the kept-host recovery or the variants base; plus the round-4 commit's code changes.

## Checklist read

- `code-check.md`: `## Mechanisms`, "A guard's scope, escape hatches, and remedies" (prose in full,
  table rows skipped, including "Compression runs both ways" and "Terminating means enumerating
  every claim"); "One fact derived twice" (prose in full).
- `code-check-shell.md`: "Quoting"; "An apostrophe in a comment inside a single-quoted program
  closes the program"; "macOS `/bin/bash` 3.2 quote-matches a heredoc inside `$( )`, so an
  apostrophe in the body is a syntax error" (the round-4 echo lines).
- `code-check-r.md`: "testthat counts an uncaught error under `error`, not `failed`" (for the test
  runs below).

index, diff and changed files read from file.

## Probes run

- `bash -n` (Homebrew bash 5) on `study_area_run.sh`, `study_area_hosts.sh`,
  `study_area_finish.sh`, `study_area_lines.sh`: all parse. `parse()` of
  `study_area_lines_check.R`: ok.
- In a detached scratch worktree at `6cfe8f27` (removed after), `NOT_CRAN=true`,
  `testthat::test_file()` counting `failed > 0 | error`: `test-study_area_hosts.R` 50 blocks, 0
  failing; `test-study_area_lines.R` 11, 0; `test-study_area_finish.R` 54, 0;
  `test-host_speeds_calibrate.R` 17, 0.
- `pick.csv` read with Python: 241 rows, 201 with `n_added > 0`, 3 of those with empty
  `touches_working` (LDEN, NECL, TSAY). KITL's row: closure `TSAY,KITL`, adds 0. UDEN's row:
  closure `LDEN,UDEN`, adds 0. BELA's row: adds `ATNA,NECL`. FINA 5 adds 17; PARS 5 adds 9 and
  BULK 4 adds 9, disjoint and outside each other's closure (18).
- `study_area_531/closure_line_rule.csv`: `527_14` row, closure 35, one level 44, transitive 196;
  FINA and PARS+BULK transitive 192.
- Run evidence: `20261201_235559_recompute.log` lines 8 and 31 (BELA override, NECL pass);
  `line_added.tsv` (BELA, added by NECL, dispatcher); `compare.csv` 6 rows, NECL only;
  `verify.log` lines 92 and 95 (NOTE naming BELA, PASS); `run.log` phases 23:55:59 to 00:07:32
  UTC (11.6 min); `mutations.txt` 8 rows, each 1 failing block.

## Enumeration

| # | location | claim (short) | source of truth checked | verdict |
|---|---|---|---|---|
| 1 | CLAUDE.md:48 | closure mode adds line-rule groups outside the run, unheld, each to host with fewest groups among those naming it; listed in `line_added.tsv` before spend | `.lnk_wsg_line_added()` (R/lnk_wsg_downstream_check.R:827-868); study_area_run.sh:1902-1924, 1957-1962 (before spin, test-study_area_lines.R:185-187) | holds |
| 2 | CLAUDE.md:48 | narrow check: refusal naming a run group fails, outside only is override recorded with `date_end` | `.lnk_wsg_check_added()` R:889-920; wsg_recompute_one.R:295-297; R/lnk_log.R:1634-1650 | holds |
| 3 | CLAUDE.md:48 | `lines_check` skips them, compare leaves them out, summary and verify name unchecked | `.lnk_wsg_run_unread(added=)`; study_area_finish.sh:541; `run_unchecked_report`; verify.sql:788-809 | holds |
| 4 | CLAUDE.md:48 | variants base warn mode, one level over focal, held or not, resume re-models any not built at HEAD | habitat_variants_build.R:747-792 (`keep_held = TRUE`, resume test reads `link_sha`/`link_dirty`) | holds |
| 5 | CLAUDE.md:53 | only 3 single-group closures add a group touching no working schema; names; BELA reads outside, NECL pass + BELA override | pick.csv (probe above); log_recompute.tsv | holds |
| 6 | CLAUDE.md:54 | finish deletes per-job dir once recompute passes, before summary | study_area_finish.sh:736 (`rm -rf "$RC_DIR"`) before `run_finish_report` | holds |
| 7 | CLAUDE.md:55 | dirty flag covers every path but `data-raw/logs` | R/lnk_stamp.R:479 | holds |
| 8 | NEWS.md:4 | after buckets resolve and under `--preflight-only`; decisions block; fewest-groups host; listed before spend | study_area_run.sh:1817-1822, 1777-1786, 1902-1924 | holds |
| 9 | NEWS.md:4 | FINA 5 adds 17, PARS+BULK 9 adds 18, #527's 35 adds 44, empty schema | pick.csv; closure_line_rule.csv | holds |
| 10 | NEWS.md:4 | exact mode adds nothing | study_area_run.sh:1906 (`BUCKETS_EXACT = 0` gate) | holds |
| 11 | NEWS.md:5 | heading "The added groups are recomputed unchecked, and say so" | `.lnk_wsg_check_added()` returns `g` unchanged on pass (R:894); `.rc_note` NA unless `override` (wsg_recompute_one.R:295); finish.sh:921-925 "an added group whose check passed is checked" | **wrong** (finding 3) |
| 12 | NEWS.md:5 | own checks can read outside groups; BELA reads ATNA; KITL reads only TSAY | pick.csv BELA and KITL rows | holds |
| 13 | NEWS.md:5 | fails one only when check names a run group, "and otherwise records an override" | same as #11: a passing check records nothing | **wrong** (finding 3) |
| 14 | NEWS.md:5 | note names #546 and the outside groups, written with `date_end` in one UPDATE | R:907-918; R/lnk_log.R:1640-1650 | holds |
| 15 | NEWS.md:5 | pre-spend check skips them; summary and verify NOTE; compare excludes; `--recompute-only` reads file with or without `--wsgs=`; failure and kept-host hints | lines_check_R:66; finish.sh:541, 946, 1124-1130; study_area_run.sh:1017-1029; hosts.sh:681-684 | holds |
| 16 | NEWS.md:5 | summary says host speeds not learned; calibrator refuses | finish.sh:832-841; host_speeds_calibrate.R:117-128 | holds |
| 17 | NEWS.md:6 | variants: warn before modelling each group, one level over focal, held or not, resume re-models those not built at this commit with clean tree; error check after re-settle stays | habitat_variants_build.R (as #4) | holds |
| 18 | NEWS.md:7 | proof: main refuses before spend; branch runs with no reason; NECL pass, BELA override; verify NOTE names BELA | control_preflight_main.log:39-42; recompute.log; verify.log:92,95 | holds |
| 19 | R/lnk_log.R:1628-1632 | notes appended in the same UPDATE; left out, notes untouched | R/lnk_log.R:1640-1650 | holds |
| 20 | R:740-750 (`.lnk_wsg_run_unread`) | added groups in run, others may read them, not checked; can read outside; narrow check | R:756-781 (`checked <- setdiff`) | holds |
| 21 | R:791-801 (`.lnk_wsg_line_added`) | from 0.93.0 post-condition refuses unheld line-rule group; names modelled deps less run less held unless `keep_held` | R:604-614 check; R:842-850 | holds |
| 22 | R:803-805 | "One level is enough for every closure group's post-condition: dams ... inside its closure" | check folds every modelled group with no FWA streams into `wsgs_unheld` (R:575-577), which the FWA-based line rule cannot name | holds only on a database with every modelled group's FWA (finding 4) |
| 23 | R:805-806 | "The added groups' own recomputes read further groups, and are recorded as unchecked" | pick.csv KITL (adds 0), UDEN (adds 0); R:894; finish.sh:923-924 | **wrong** (finding 1) |
| 24 | R:808-811 | host: fewest groups so far among hosts naming it, earlier on tie | R:855-865 (`which.min` over sorted hosts, `size` incremented) | holds |
| 25 | R:816-819 | `keep_held`: resumed base re-models a held group not built at this commit/clean | habitat_variants_build.R resume test | holds |
| 26 | R:821-824 | `added_by` first group in host then closure order; `host_index` 0-based; sorted by wsg | R:839-866 | holds |
| 27 | R:871-882 (`.lnk_wsg_check_added`) | can read outside; warn mode; refuses only run-group names (unheld, no FWA, unmodelled dam); unlike `run_unread` it refuses a run group's dams; outside-only becomes override naming #546 | R:889-920; R:781 (`run_unread` drops run-group dams) | holds |
| 28 | R:899-904 (stop message) | run group with no rows/streams/unpersisted dam was lost by build or consolidate | the pre-spend check already refuses a run group with no FWA streams (R:776-779), so the narrow check sees it only if FWA vanished mid-run | holds (edge noted, not a finding) |
| 29 | R:908-911 (reason) | "its own check reads groups outside the run (...), so it is recomputed unchecked" | written only on the refusing branch | holds |
| 30 | RUNBOOK.md:2442-2446 | transitive 192 to 196 of 241; one level enough: dams on own path inside closure | closure_line_rule.csv; as #22 | numbers hold; sufficiency as #22 (finding 4) |
| 31 | RUNBOOK.md:2446-2452 | names unheld outside groups; FINA/PARS+BULK/#527 counts; host; decisions; listed before spend; `lines_check` skips | as #8, #9 | holds |
| 32 | RUNBOOK.md:2452-2458 | can read outside (BELA/ATNA, KITL/TSAY); narrow check semantics; note with `date_end` | as #12, #14 | holds |
| 33 | RUNBOOK.md:2458-2463 | summary from `recompute.log`; verify NOTE; compare excludes; `--recompute-only` either form; exact adds nothing, `lines_check` refuses an exact list leaving a group out | finish.sh:928-937; study_area_run.sh:1017-1029, 1866 | holds |
| 34 | RUNBOOK.md:2463-2465 | proof on NECL | as #18 | holds |
| 35 | RUNBOOK.md:3567-3570 | bare `wsg_recompute_one.R`'s "full check refuses it wherever it reads a group outside the run" | `lnk_wsg_downstream_check()` refuses only on unheld/unloaded/unpersisted-dam groups (R:577-614); an outside group the schema holds passes | **wrong** (finding 2) |
| 36 | RUNBOOK.md:3741-3743 | closure mode adds one level, each to one host; exact adds none, so exact list must hold them or run into a schema that does | study_area_run.sh:1906 | holds |
| 37 | RUNBOOK.md:3790-3793 | calibrator not after a run that added groups; summary says so, calibrator refuses | as #16 | holds |
| 38 | habitat_variants_build.R:738-746 | re-settle error mode refuses unheld focal deps; one level over focal; held kept so resume decides | habitat_variants_build.R:747-792 | holds |
| 39 | habitat_variants_build.R:786-790 | warn mode: mutually-reading groups pass in no order under error; gives up DS-first dam check for non-focal groups only | KITL/TSAY rows read each other; focal re-settle check is error mode | holds |
| 40 | host_speeds_calibrate.R:117-119, 124-125 | added after the packer planned, legs not projected; refuses | host_speeds_calibrate.R:120-128; `ts`/`run_dir` from `--phases` (98-99) | holds |
| 41 | study_area_531/README.md:5 | closure mode now adds one level: `../closure_line_546/` | directory exists | holds |
| 42 | closure_line_546/README.md:3-9 | 241 groups, 201 add, 3 touch none of 124 working schemas; NECL/BELA/ATNA; TSAY's KITL reads only TSAY | pick.csv (probe) | holds (124 not re-derivable from pick.csv; findings.md records it) |
| 43 | closure_line_546/README.md:13-27 | main refuses naming BELA; branch passes listing BELA, checks NECL alone; exit 0 in ~11.6 min; line_added/run_wsgs; NECL pass, BELA override; both closed; compare NECL only; verify NOTE BELA; summary missed BELA, now reads `recompute.log` | logs listed under Probes | holds |
| 44 | closure_line_546/README.md:31 | 8 of 8 mutations red | mutations.txt | holds |
| 45 | finish.sh:351-354 | `RO_RUN_ALL` = log rows, run_wsgs.tsv, expected set (and excluded) | finish.sh:394, 408 | holds |
| 46 | finish.sh:538-540 | added group left out of compare: access can read outside | finish.sh:541 | holds |
| 47 | finish.sh:832-835 | calibrator refuses, say so | as #16 | holds |
| 48 | finish.sh:921-929 | unchecked report by what each recompute recorded; an added group whose check passed is checked; operator note "overrides every group" | finish.sh:930-937; operator note yields `override` only where the check refuses | holds (read as "applies to") |
| 49 | finish.sh:1124-1126 (comment) | bare: full check "refuses it wherever it reads a group outside the run" | as #35 | **wrong** (finding 2) |
| 50 | finish.sh:1127-1129 (echo) | except an added group: recompute it with the run via `--recompute-only` | study_area_run.sh:1017-1029 | holds |
| 51 | hosts.sh:678-680 (comment), 681-684 (echo) | added group recomputed only with the run; bare "full check refuses it wherever it reads a group outside the run" | as #35 | **wrong** (finding 2) |
| 52 | lines.sh:14-19 | added not checked here; narrow check, recorded unchecked when it refuses; "a closure run into an empty schema passes here" | `run_unread` keeps FWA-absent modelled groups outside the run (R:772-779 with R:575-577) | holds only with every modelled group's FWA loaded (finding 4) |
| 53 | lines.sh:42-51 | line_added: each to host with fewest; TSV rows; host_index 0 dispatcher; exits driver on failure | lines.sh:52-62 (exit in `$( )`, propagated by the assignment under `set -e`, study_area_run.sh:229); test-study_area_lines.R:127 | holds |
| 54 | lines.sh:64-69, 84-88 | write: header, rows, host key, temp and move; read: return 2 absent, 1 on bad header/uid/code | lines.sh:70-103; test-study_area_lines.R:134-163 | holds |
| 55 | lines_check.R:16-18, 69-72 | added groups not checked here; narrow check; printed line | `run_unread(added =)` | holds |
| 56 | study_area_run.sh:29-39 | header: one level; post-condition; host; listed; narrow check; outside-only records unchecked, run group fails | as #1, #2 | holds |
| 57 | study_area_run.sh:61-64 | exact mode adds none; leaving a group out refused before spend unless note | study_area_run.sh:1866 | holds |
| 58 | study_area_run.sh:208-211 | `--recompute-only`: added groups recomputed under narrow check, with or without `--wsgs=` | study_area_run.sh:1017-1029 | holds |
| 59 | study_area_run.sh:704-714 | LINE_ADDED/ROWS/RUN set at buckets or from file; empty in exact mode | study_area_run.sh:1906-1928, 1025-1029 | holds |
| 60 | study_area_run.sh:829-832 | `recompute_one` passes both with defaults for the parity/sweep copies under `set -u` | recompute_parity.sh:63, recompute_sweep.sh:53 eval the function | holds |
| 61 | study_area_run.sh:1017-1028 | `--recompute-only` reads file either form; refuses another run's | lines.sh `line_added_from_file`; case on `la_rc` | holds |
| 62 | study_area_run.sh:1778-1786 (echo) | exact: none added; added: read by closure groups' checks, recomputed under narrow check; else none added | as #1 | holds |
| 63 | study_area_run.sh:1854-1856 | closure mode adds one level; `lines_check` refuses a run still leaving one out | as #33 | holds |
| 64 | study_area_run.sh:1902-1905 | added never overlap a closure bucket, so overlap check stands | added excludes every group of the run (R:836, 849) and each goes to one host | holds |
| 65 | study_area_run.sh:1957-1958 | closure mode writes the file even with none added | study_area_run.sh:1959-1962 | holds |
| 66 | verify.sql:788-793 | a run group whose newest finished recompute carries `guard(override)` was recomputed without the check passing; an added group "whose own check read groups outside the run", or any group under an operator's note; NOTE not FAIL | verify.sql:794-809; override recorded only where the check refused | set and SQL hold; the added-group condition is the overbroad wording of finding 2 |
| 67 | study_area_wsgs.R:18-26 | `--line-added` prints TSV rows, nothing for none; `LNK_SCHEMA` required | study_area_wsgs.R:37-69 | holds |
| 68 | wsg_recompute_one.R:239-244 | can read outside; refuses only run-group names, rest override, log row says unchecked; operator reason applies to every group | wsg_recompute_one.R:249-262 | holds |
| 69 | wsg_recompute_one.R:290-294 | override (operator's or added group's) writes note in same UPDATE | wsg_recompute_one.R:295-297 | holds |
| 70 | research/study_area_run.md:20 | closure mode adds unheld one-level groups, each to one host, "recomputes them under a narrow check that records them unchecked" | as #11 | **wrong** (finding 1) |
| 71 | research/study_area_run.md:34 | "One level is enough for the closure groups' own post-conditions, so closure mode models that level and records the added groups' recomputes as unchecked" | as #11, #22 | **wrong** (finding 1); sufficiency as finding 4 |
| 72 | tests (comments, `test_that` names) | e.g. KITL/TSAY shape reads only the other; host assignment walk-through; concat_ws over NULLs is '' | the tests' own fixtures and Postgres `concat_ws` semantics | hold |

### Round-4 code changes

- `study_area_lines_check.R:71` printed line: no test matches the old or the new text (grep over
  `tests/`), so no test passes vacuously or fails on it; the old text survives only in the
  committed evidence log `closure_line_546/branch_preflight.log:41`, which is history.
- `study_area_run.sh:1780` decisions echo: no test matches its text; quoting parses under bash 5
  (`bash -n`); the apostrophe sits inside a double-quoted string outside any single-quoted program
  or heredoc. Old text also survives only in `branch_preflight.log:37`.
- `study_area_hosts.sh:684` banner echo: parses; `test-study_area_hosts.R:544` was updated to the
  new text and passes (50 of 50 blocks). But the wording it pins is wrong (finding 2), so the test
  now holds a wrong sentence in place.

## Findings

- **[severity: bug]** R/lnk_wsg_downstream_check.R:805-806; research/study_area_run.md:20 and :34 — the
  round-4 sweep missed three restatements of the property it was correcting. The roxygen says "The
  added groups' own recomputes read further groups, and are recorded as unchecked"; the research
  file's step 2 says the narrow check "records them unchecked", and its line-rule bullet says
  closure mode "records the added groups' recomputes as unchecked". All three state it for every
  added group. An added group is recorded unchecked only when its check refuses on groups outside
  the run: `.lnk_wsg_check_added()` returns the check unchanged on `pass` (R:894), and
  `wsg_recompute_one.R:295` writes a note only for `override`. In 2 of the 3 proof candidates the
  added group's check reads nothing outside the run (`pick.csv`: KITL's row, closure `TSAY,KITL`,
  adds 0; UDEN's row, closure `LDEN,UDEN`, adds 0), and `run_unchecked_report`'s own comment
  (study_area_finish.sh:923-924) says an added group whose check passed is checked.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression gaining a
    quantifier; terminate by enumerating every restatement, not by place)
- **[severity: bug]** data-raw/study_area_hosts.sh:681-684 (printed banner) and :678-680 (comment);
  RUNBOOK.md:3567-3570; data-raw/study_area_finish.sh:1124-1126 (comment); with
  tests/testthat/test-study_area_hosts.R:544 pinning it — round 4 replaced "refuses it by
  construction" with "its full check refuses it wherever it reads a group outside the run", which
  is also wider than the code. `lnk_wsg_downstream_check()` refuses only where a group it reads
  holds no barrier rows (or has no FWA streams), or a group on its path holds an unpersisted dam
  (R:577-614); an outside group the schema holds passes. `.lnk_wsg_line_added()` adds a group
  because it is unheld, but the added group's own outside dependencies can be held: in a schema
  holding ATNA but not BELA, a NECL closure run adds BELA, and BELA's bare full check reads ATNA
  (held) and NECL (in the run) and passes. The advice (use `--recompute-only`) stays safe; the stated
  cause is wrong, and the test now holds the wrong sentence. Sibling wording in the comment at
  data-raw/study_area_verify.sql:791 ("whose own check read groups outside the run"): the set that
  carries the note is the added groups whose check refused naming only outside groups.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" ("a remedy in the
    error message is code the caller will run"; a fix written under a wrong assumption
    reproduces the defect)
- **[severity: bug]** NEWS.md:5 — the bullet's heading "The added groups are recomputed unchecked,
  and say so" and its sentence "`wsg_recompute_one.R` fails one only when its check names a group
  of the run itself, and otherwise records an override" state the override for every added group
  that does not fail, including one whose check passes (which records nothing, R:894 and
  wsg_recompute_one.R:295). The parenthetical round 4 added to the same sentence (KITL reads only
  TSAY) contradicts it. RUNBOOK.md:2453-2455 and CLAUDE.md:48 state it correctly ("one naming only
  outside groups is recorded as an override").
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (compression gaining a
    quantifier)
- **[severity: fragile]** RUNBOOK.md:2445-2446; R/lnk_wsg_downstream_check.R:803-805;
  data-raw/study_area_lines.sh:18-19; research/study_area_run.md:34 — "One level is enough for
  every closure group's post-condition" and "So a closure run into an empty schema passes here"
  are stated unconditionally, justified by dams alone. The check also folds every modelled group
  with no FWA streams in the database into `wsgs_unheld` (R:575-577), and the line rule that
  `.lnk_wsg_line_added()` reads is FWA-based (`.lnk_wsg_line_deps()`), so it can never add those
  groups; `.lnk_wsg_run_unread()` keeps them as refusals for every closure group (R:776-779). On a
  database holding only some groups' FWA (the case CLAUDE.md's #465 and #473 statuses name), a
  closure run into an empty schema is still refused before spend. The outcome fails safe; the
  sufficiency claim needs its condition (every modelled group's FWA loaded), a property of the
  proof database stated for every database.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (promoting a rule out of
    its evidence can drop the condition that made it true)
