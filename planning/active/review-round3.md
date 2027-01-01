# Code review, round 3: enumeration of the branch's claims (#736)

## Checklist read

- `code-check.md`: the prose of all 14 H3 under Mechanisms, tables skipped; the rest as the index prints it.
- `code-check-r.md`, `code-check-shell.md`, `code-check-python.md`, `code-check-spatial.md`: by their index only. This round judges sentences, not code.
- The diff against `origin/main`, every changed file but the earlier review files, and the two earlier rounds. No database was read, no test was run and OpenTofu was not run.

index, diff and changed files read from file

## Enumeration

### NEWS.md, CLAUDE.md, RUNBOOK.md, .claude/release_hook

| # | where | claim | verdict | evidence |
|---|---|---|---|---|
| 1 | NEWS:5 | a third table, one part per group: key, recorded code, date, group, or habitat rows, with the rule as applied | HOLDS | `.lnk_export_group_tables()`; `cols_barrier_override_evidence` |
| 2 | NEWS:5 | a group built before 0.84.0 has no such part and is named in a message | HOLDS | `.lnk_export_evidence_recorded()`; the message in `lnk_scenario_export()`; NEWS 0.84.0 (#434) |
| 3 | NEWS:5 | the export stops where a later build's records and lifts disagree | HOLDS | the `setequal()` stop, and the stop with no table |
| 4 | NEWS:6 | an earlier link refuses an export that holds the third table | HOLDS | `origin/main` `R/lnk_downstream.R`: `if (!setequal(have, want)) stop(` |
| 5 | NEWS:6 | this one reads either kind, lists two tables, refuses an unknown one | HOLDS | `lnk_downstream_files()` at HEAD |
| 6 | NEWS:7 | an overlay on the four files is an error, a parent's included | HOLDS | `.lnk_files_by_path`; the check runs on the merged manifest |
| 7 | NEWS:7 | before, the overlay changed the loaded table and the run log, never the model | HOLDS, loosely | only the thresholds have a log table of their values; for the other three the log moved by `config_hash` alone (`.lnk_config_files()` hashes `f$overlay`) |
| 8 | NEWS:7 | no shipped bundle has one | HOLDS | two `overlay:` lines in the shipped manifests, both on `wsg_species_presence` |
| 9 | NEWS:8 | it read `terraform.tfvars` alone; a value in `*.auto.tfvars` wins | HOLDS | `origin/main` driver; the order in `findings.md` |
| 10 | NEWS:8 | messages name the file, never the value; it stops on a form it cannot read | HOLDS | each `echo` in `hosts_tofu_token()` |
| 11 | NEWS:9 | the join takes both columns, a segment is drawn once | HOLDS | `build_species_views.R`; `view_proof.log` |
| 12 | NEWS:10 | `expected` is the default and decides a variant; no verdict moves | HOLDS | `habitat_variants_score.R`: `decision_size_adjusted` is taken from `expected`; the flag is read only on ladder rows, which are refused |
| 13 | NEWS:11 | both research files name the build behind each measurement | HOLDS | their new sections |
| 14 | NEWS:12 | the pre-run gate runs again, for those two files; no output token moves | HOLDS | `pretest_inputs.csv` rows for both; no vocabulary change, and no `next` row |
| 15 | CLAUDE.md:222 | `/gh-pr-merge` runs the hook, which fills and stages | HOLDS | the merge procedure's step and its hook script: the hook names the file, the step stages it |
| 16 | CLAUDE.md:222 | by hand once the version is in both files; needs git and R only | HOLDS | `vocabulary_version_fill.R` |
| 17 | CLAUDE.md:240 | four files refused when the bundle loads | HOLDS | as 6 |
| 18 | release_hook | `run:` and `writes:` | HOLDS | the form its reader documents; the script's one argument |
| 19 | RUNBOOK:1244 | the same, in §5's recipe | HOLDS | as 15, 16 |
| 20 | RUNBOOK:1592, 1675 | the new key, and the prefixes PUBLISH deletes under | HOLDS | `habitat_publish.R` step 6's loop |
| 21 | RUNBOOK:1723 | no walk reads it, `lnk_downstream_files()` does not list it, nothing loads it | HOLDS | `.lnk_export_walk_tables()` at its three callers |
| 22 | RUNBOOK:1729 | before 0.84.0 none; later ones that disagree or are gone stop the export | HOLDS | as 2, 3 |
| 23 | RUNBOOK:1731 | an earlier link refuses; a published tree gains it when exported again | HOLDS | as 4; parts are replaced per config |
| 24 | RUNBOOK:1758 | `exported` lists the two parts a walk reads | HOLDS | `mine[have %in% want]` |
| 25 | RUNBOOK:2219 | the sentence on discharge from wet is gone | HOLDS | NEWS 0.66.0 (#331) |
| 26 | RUNBOOK:2420 | refused, a parent's included; the four keys; only the thresholds' log shows a value | HOLDS | as 6, 7 |
| 27 | RUNBOOK:4560 | `KTSU,OKAN` was used then, and both are measured again | HOLDS | the packing line in the archive of #441; `build_minutes.csv` 2026-11-02 and 2026-11-03 |

### R/, data-raw/, the log README and the tests

| # | where | claim | verdict | evidence |
|---|---|---|---|---|
| 28 | lnk_config.R:47 | `lnk_load_overrides()` applies the overlay; an error on four files | HOLDS | `R/lnk_load_overrides.R:64` |
| 29 | lnk_config.R:320 | the files the model reads from their own path; the thresholds' run log | HOLDS | every `$path` read in `R/`: lines 150, 405, 423 and `lnk_mapping_code_rules.R:39` are the only ones on a declared file |
| 30 | lnk_config.R:329 | runs on the merged manifest | HOLDS | its call |
| 31 | lnk_downstream.R:29, 128 | no walk reads the evidence; an unknown table may be needed | HOLDS | as 21 |
| 32 | lnk_export_groups.R:1-20 | the header, and `walk` | HOLDS | as 21 |
| 33 | lnk_export_groups.R:100 | a schema last written before 0.84.0 has no evidence table | HOLDS | NEWS 0.84.0 |
| 34 | lnk_export_groups.R:110 | before 0.93.0 no `lift_rule`; read as `lnk_persist_init()` fills it | HOLDS | NEWS 0.93.0; the same `CASE` in `lnk_persist_init.R:783` |
| 35 | lnk_export_groups.R:131 | a part even with no rows; missing means before 0.84.0 | HOLDS | `.lnk_export_evidence_recorded()` |
| 36 | lnk_export_groups.R:161 | builds record from 0.84.0; the same pairs `study_area_verify.sql` holds; no version, judged by rows | HOLDS | that file, lines 869 to 904 |
| 37 | lnk_scenario_export.R:894, 919, 1409 | the layout, the detail, the dropped-part regression | HOLDS | as 1 to 3 |
| 38 | habitat_publish.R:65, 81 | the third prefix, put and deleted | HOLDS | as 20 |
| 39 | habitat_variants_score.R:26, 106 | the default, and that since #480 it sets only the label | HOLDS | as 12; the committed score stamp of #697 reads `found` beside the expected rule |
| 40 | study_area_hosts.sh:45 | the caller unsets both variables | HOLDS | driver line 1466 |
| 41 | study_area_hosts.sh:460 | a quoted string is a value; anything else that may assign it is a doubt | HOLDS | the scan; a line between list brackets reads NONE, and it assigns nothing |
| 42 | study_area_hosts.sh:504 | sets both only on success, never prints the token | HOLDS | the function |
| 43 | study_area_hosts.sh:508 | the order, by byte, dot names included | NOT CHECKABLE here | measured with OpenTofu in `findings.md` and round 2; not run again |
| 44 | study_area_hosts.sh:511 | a file refused for another reason can pass, and then no token is used | HOLDS | round 2's three probes |
| 45 | study_area_hosts.sh:512 | `cypher_up.sh` does not start without `terraform.tfvars` | HOLDS | the script's own test for that file |
| 46 | study_area_run.sh:1450 | the function finds the file or says why not | HOLDS | read |
| 47 | 725 README | 3 and 4 segments sharing 1 to 3; 13 rows for 7, then 7, each its own code | HOLDS | `view_proof.sh`; the log; 3 × 4 + 1 = 13 |
| 48 | 725 README | `eef6167d` against `main` at `2788cad4` | HOLDS | both commits exist; `2788cad4` is `origin/main` |
| 49 | test-recompute_parity.R | every wait has a deadline; 90 s unless set; the others follow from it | HOLDS | `parity_run()`: 60, 240 and 30 s from 90 |
| 50 | test-recompute_parity.R | an ignored signal is inherited and cannot be trapped; perl sets it back | HOLDS | the `exec perl` line; POSIX |
| 51 | test-study_area_hosts.R | made-up tokens in a temporary directory, all beginning `made_` | HOLDS | the fixtures |
| 52 | test-study_area_hosts.R | what tofu does with two assignments, a dangling link, the variable | NOT CHECKABLE here | as 43 |
| 53 | test-lnk_*.R, helper-export.R | the one-line comments on each case | HOLDS | each read beside its expectation |
| 54 | man/ (3 files) | mirrors the roxygen | HOLDS | the added lines match |

### research/

| # | where | claim | verdict | evidence |
|---|---|---|---|---|
| 55 | README:23 | since #470 which records count is one rule | HOLDS | RUNBOOK §7 |
| 56 | README:27 | equalled bcfishpass's after #399 | HOLDS | `record_at_start_399/parity_bcfp.csv` |
| 57 | habitat_scoring:5, 18 | the default since #725 and before; the flag names the label in `stamp_score.txt`, and that is all since #480 | HOLDS | as 12; the stamp's `rule:` line |
| 58 | km:3 | nothing was built or measured again | HOLDS | the branch has no build log for it |
| 59 | km:3 | **every table is older than the record rule of 0.84.0** | **WRONG** | finding 2 |
| 60 | km:3 | the two later sections have the same groups | HOLDS | both logs' READMEs |
| 61 | km:21-29 | commits, versions as logged, dates, three rows | HOLDS | `DESCRIPTION` at the seven commits, as stamped; the three READMEs |
| 62 | km:96 | neither reference view read has the steelhead fix | HOLDS | `v0.7.15-50-g620dbe4`; the fix is a later commit |
| 63 | km:159 | measured again in four of the five groups, for some species | HOLDS | rows 64 to 67 |
| 64 | km:159 | **beside the newest build in this repository that reports observed km** | **WRONG** | finding 1 |
| 65 | km:161 | **BULK, ELKR and PARS at link 0.105.0** | HOLDS as stamped, not the newest | finding 1 |
| 66 | km:162 | LKEL on the branch that became 0.91.0 | HOLDS | `git tag --contains 5b649456` begins at v0.91.0 |
| 67 | km:165-180 | the 14 rows | HOLDS | every pair recomputed from the two logs named |
| 68 | km:182 | accessible hardly moved, observed both ways | HOLDS | the table; PARS GR is the one large accessible move, +3.8 %, and is shown |
| 69 | km:182 | UPCE and the other species have no later observed km | HOLDS | every log file with an observed km column, read for the five groups |
| 70 | km:190 | 0.75.0 `acc-v4`: CM in BULK, SK in LKEL | HOLDS | the review table's `add` rows dated 2026-11-01 |
| 71 | km:191 | 0.76.0 `acc-v5`: KO and RB paused | HOLDS | vocabulary |
| 72 | km:192 | 0.84.0 `acc-v6` | HOLDS | vocabulary |
| 73 | km:193 | 0.91.0 `acc-v7`: RB back, steelhead records lift for it | HOLDS | vocabulary; `rb_return_501/README.md` |
| 74 | km:194 | 0.93.0 `acc-v8`: controls by position | HOLDS | vocabulary |
| 75 | km:195 | 0.100.0 `acc-v9`: two salmon records since 1990 lift for BT | HOLDS | vocabulary |
| 76 | km:196 | 0.109.0 `acc-v10`: KO in all five; the baseline in PARS alone | HOLDS | the review table's four `add` rows, and PARS kept; the baseline table |
| 77 | km:198 | `acc-v11` (0.116.0) reaches none of them | HOLDS | vocabulary: NAZR's coho only |
| 78 | km:200 | records before 1990 or undated no longer count for those species; a steelhead one still counts as RB since 0.91.0 | HOLDS | RUNBOOK §7, "Dates" and "Rainbow trout and steelhead" |
| 79 | km:203 | DV as BT in BULK, ELKR, PARS and UPCE, not LKEL | HOLDS | `species_pooling.csv`: LKEL is named in the row kept apart |
| 80 | km:204 | 2 records where they needed 5, for salmon, steelhead, GR and KO | HOLDS | `parameters_fresh.csv` at v0.83.0 and HEAD |
| 81 | km:207 | the 2026-11-03 build: run, 0.78.2, 241 groups, the first two rows | HOLDS | `study_area_run.md`; `access_columns.md` |
| 82 | km:229 | `access` in the export since 0.85.0 | HOLDS | NEWS 0.85.0 (#423) |
| 83 | breaks:3 | read against the code, nothing built; #396 left `bcfishpass` unchanged; #470 is 0.84.0 | HOLDS | the #396 README's identical `breaks_diff.R` |
| 84 | breaks:24 | every measurement above "Since #399" used the earlier walk | HOLDS | the commits in its table |
| 85 | breaks:33 | one rule for the breaks and code 2; the aliases; ST as RB since 0.91.0 | HOLDS | RUNBOOK §7; `cut-full-top-3` |
| 86 | breaks:41 | the date rule, and a steelhead record as RB | HOLDS | as 78 |
| 87 | breaks:43 | a species with no lift floor counts every record | HOLDS | empty `observation_date_min` for BT, RB, CT and WCT |
| 88 | breaks:46 | under `bcfishpass` its own code only, any date | HOLDS | RUNBOOK §7 |
| 89 | breaks:50-58 | three rows of commits, versions and dates | HOLDS | as 61 |
| 90 | breaks:60 | the record counts are of the same days as the builds | HOLDS | the four files' commits, 2026-10-28 UTC |
| 91 | breaks:61 | the record rule was measured on eight `default` groups, none of the five | HOLDS | `record_rule_470/README.md`: LSKE, KLUM, SQAM, HOMA, VICT, MFRA, UFRT, FINA |
| 92 | breaks:89 | one host's local database | HOLDS | the #396 README |
| 93 | breaks:152 | **two things tell 2 from 1 now** | **WRONG** (a count) | finding 3 |
| 94 | breaks:152 | the rollup in 0.71.1, the export in 0.85.0 | HOLDS | NEWS of both |
| 95 | breaks:228 | since 0.73.0, any group upstream | HOLDS | `git tag --contains ff6e7ea2`; `acc-v3` |
| 96 | breaks:237 | the 2026-11-03 build: what it has, and a top per cutthroat alias | HOLDS | as 81; `v0.78.2` groups tops on `species_code` as recorded |
| 97 | breaks:241 | one of 42,989, none in PARS, 66 of 33,203 | HOLDS | `record_rule_470/README.md`: 42,989 to 42,988, unchanged, 33,203 to 33,137 |
| 98 | breaks:243 | nothing owed; the six issues done | HOLDS | all closed on GitHub |

### planning/active/findings.md

"Issue context" is the issue body as it was copied, not a claim of this branch; its sentences are counted and not judged one by one.

| # | claim | verdict | evidence |
|---|---|---|---|
| 99 | closing dates and versions of #398, #400, #470, #423, #402 | HOLDS | GitHub, in UTC |
| 100 | four declared files read by path; one file carries an overlay, in two bundles | HOLDS | as 8, 29 |
| 101 | the vocabulary has no `next` row | HOLDS | read |
| 102 | the versions at #396's, #399's and #401's builds | HOLDS | as 61 |
| 103 | OpenTofu 1.11.7's behaviour, and its documentation's order | NOT CHECKABLE here | not run again |
| 104 | six new token tests, one reading the driver | HOLDS | six `test_that()` added; that five fail on the old read was not run |
| 105 | claim table, both: **the record rule came after every table** | **WRONG** for the km file | finding 2 |
| 106 | claim table: **two readers of code 2** | **WRONG** | finding 3 |
| 107 | claim table: the other rows | HOLDS | as 61, 70 to 98 |
| 108 | phase 2: four changed tests, what rested on the clock | HOLDS for `main`'s file | the 100 tries, `sleep 20`, `sleep 2`, 18 and 20 s are there |
| 109 | phase 2: cut off at 240 s, ends 98 or 99 | HOLDS | as 49 |
| 110 | phase 2 and 5: failures per broken copy, loads and seconds | NOT CHECKABLE here | test runs with no log kept; 14 and 10 tests do match the two files |
| 111 | phase 5: 73 export tests | HOLDS for its commit | counted at that commit; two were added since |
| 112 | round 1: the list is taken from every `acc` token after `acc-v3` | HOLDS | `acc-v4` to `acc-v11` |
| 113 | round 2: **a search of every log gave the later observed km** | **WRONG** | finding 1 |

**Count.** A script that splits the added prose (comments and roxygen for code) at sentence and table-cell ends finds 328 pieces of four words or more: 163 in `findings.md`, 72 in `research/`, 36 in `NEWS.md`, `CLAUDE.md`, `RUNBOOK.md` and the hook, 57 in code, tests and the log README. The 113 rows above cover them, a row taking several pieces where one source settles them. The rest carry no number, version or quantifier: in the copied issue text, and in the sentences that only point to a section.

### Other copies of each changed fact

Searched in `vignettes/`, `README.md`, `inst/`, `RUNBOOK.md`, `research/`, `data-raw/` and `man/`: the overlay rule, the scoring floor's default, the token's file, the per-group tables, the headings renamed in the two research files, the `next` fill, the excluded groups. None is stale but the sentence in finding 3.

## Findings

- **[severity: bug]** `research/known_suspected_km.md:159-162` — "the newest build in this repository that reports observed km: BULK, ELKR and PARS at link 0.105.0" is false for ELKR and PARS. Three later rows are in committed logs, all under variant `default`:

  | group, species | newest log | link as stamped | accessible km | observed km |
  |---|---|---|---|---|
  | PARS BT | `data-raw/logs/bull_trout_default_697/pars/summary.csv` | 0.127.0 (`d5ac3acd`, 2026-12-30) | 6,882.15 | 953.72 |
  | ELKR BT | `data-raw/logs/bull_trout_default_697/columbia/summary.csv` | 0.127.0 (`d5ac3acd`) | 4,320.75 | 828.42 |
  | PARS GR | `data-raw/logs/grayling_default_580/summary.csv` | 0.106.0 (`c2f22fe8`, 2026-12-06) | 4,608.68 | 369.82 |

  One printed value changes: PARS BT is 953.72, not 953.86. The other two are the same, so what goes wrong is the version: a reader takes the values as of 0.105.0, when BT in PARS and ELKR has been measured after `acc-v11`. BULK at `default_tuned_480` is the newest. That build's commit (`7ddccb74`) is stamped 0.105.0 and first released in 0.106.0, while the same sentence names LKEL's by its release. `planning/active/findings.md` (round 2, "a search of every log for the five groups") repeats the claim. The section was written in round 2.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

- **[severity: bug]** `research/known_suspected_km.md:3` — the header's **Status** says "every table is older than the record rule of link 0.84.0 ("What has moved these numbers since")". The section it points to now opens with a table measured at 0.91.0 and later, so the header denies the numbers the file holds. Round 2 added the table and left the header. True: every table up to "After #401" is older. The same statement is in the claim table of `planning/active/findings.md` ("both | the record rule came after every table"), where it holds for `observation_breaks.md` only. "Which builds the numbers come from" has no row for the new table either, though the section itself names its builds.
  - **Rule:** code-check.md "Documentation Staleness"

- **[severity: fragile]** `research/observation_breaks.md:152-154` — "Two things do now: `lnk_rollup_wsg()` … and the habitat export" leaves out the map tiles. Since link 0.101.0 (#335) they carry `<species>_access` per segment, "access is 0, 1 or 2" (`inst/extdata/tiles_habitat_v2.yaml:10`, `R/lnk_tiles_build.R:390`), and the review set's segments carry the code as well (`inst/extdata/review_segment_v1.yaml:110`). A reader who asks what a change to code 2 reaches, which is that section's question, misses what a map draws. Either name them, or drop the count. `RUNBOOK.md` §2c ("Until #403 nothing in link told 2 from 1 … Now `lnk_rollup_wsg()`'s default …") names the rollup alone, and the claim table of `findings.md` has "two readers of code 2".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

No finding in `NEWS.md`, `CLAUDE.md`, the changed `RUNBOOK.md` passages, the roxygen, the script comments or the log README. Findings 1 and 2 hit text changed in round 2; finding 3 hits text from the first pass.
