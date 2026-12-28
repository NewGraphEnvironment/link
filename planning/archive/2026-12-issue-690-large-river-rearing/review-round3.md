# Review round 3 (#690, diff at c7deff3d), an enumeration

## Checklist read

- `code-check-python.md`: in full.
- `code-check.md`: the prose of all 14 headings under Mechanisms, and "Do not edit files a long test run is reading", "Test the cold/create path of idempotent code, not just the warm no-op", "Documentation Staleness", "A preview flag is only safe if it previews", "An assertion that matches an interpolated value cannot see the claim around it", "An ordered dispatch makes severity ordering load-bearing, and nothing enforces it", "Percent-encode a URL at construction, not at consumption", "Process Visibility", "Secrets in Committed Files", "Credentials". The other 15 headings outside Mechanisms not read.
- `code-check-r.md`: 11 headings, the other 128 not. Read: read-back shape; `data-raw/` loads the source tree; `$` partial-matches; database driver's value; compared as `::text`; `identical()` on two reader results; `sort()` and `LC_COLLATE`; `match()` and NA; `expect_false(identical())`; `system2(stdout = TRUE)`; Postgres row order, with a CTE used once and the `information_schema` lookup. The rest were judged from their index line.
- `code-check-shell.md`: 14 headings, the other 64 not. Read: psql `:'var'` and `\quit`; `aws s3 cp` missing key; multipart ETag; BSD and GNU sed/grep; GNU `stat` and `date`; `exit` in a loop condition; last line without a newline; second EXIT trap; `a && b || c`; `local` in one statement; failed `cd`; `wait` with no argument; pathspec excludes; bash 3.2 traps.
- `code-check-spatial.md`: 6 headings, the other 97 not. Read: canonicalize geometry; `upstream_route_measure`; main flow edge types; `GNIS_NAME`; geoarrow; ogr2ogr column order.
- index, diff and changed files read from file

## Enumeration

**The mechanism.** A later step acts on bytes (a schema's rows, an export root, a live prefix), and a guard lets it through because of something that only stands for those bytes: a run id, the word `pass`, a token, a date, a count, the presence of a file. It fails when the bytes can change while the stand-in does not, or, the other way round, when the stand-in stays from an earlier run and stops good bytes.

**Set 1: every place one step goes on because of what an earlier step wrote or read.** Built by walking the six scripts top to bottom. **85 entries**: run.sh 18, proof.R 23, check_export.R 21, publish.sh 10, grade_views.sql 3, review_set_proof.R 10. One is a finding (R11).

### run.sh (18)

| | line | reads | stands for | what could change between | verdict |
|---|---|---|---|---|---|
| R1 | 30 | bash version | a driver that runs | nothing | covers |
| R2 | 31 | three variables set | the right worktree, folder, library | a wrong value | covers: `proof.R` holds link's commit to one value and fresh's to the old build's |
| R3 | 42 | `git status` of the build worktree | the code every step loads | an edit mid-run | covers: each group logs `link_dirty`, which `proof.R:115` refuses |
| R4 | 50-51 | newest `run_uid` per group | the old build's rows | a second recompute under that id | covers: read in the database, no group of that run was recomputed twice |
| R5 | 53 | the list of tables | every table compared later | an empty list copies nothing | covers: a missing table stops `proof.R` |
| R6 | 55-56 | two counts | the copy | nothing | covers |
| R7 | 64 | `CREATE SCHEMA` fails if present | no earlier copy | nothing | covers |
| R8 | 78-79 | the written reason | only cuts and slopes are read | nothing | covers: `proof.R`'s parents check compares both |
| R9 | 81, 101 | barrier rows other groups left | those rows still hold | a rebuild of one | covers: access and barriers are compared whole |
| R10 | 87-91 | `working_<group>.streams`, by id, line and measure | `default_tuned`'s own working table | another build of the group | covers: positions here, and the discharge itself in `check_export.R:157` |
| R11 | 97 | nothing itself; `streams_parent_build.R` refuses an `--out` that holds an earlier record | this is a first run | the chain run again into the same folder | **does not**, finding 1 |
| R12 | 99 | the same for `verify.tsv`, then the run ids in the table | the parent rows are of the newest pair | a rebuild | covers, apart from finding 1's refusal |
| R13 | 101 | link's own judgement of the two newest builds and the parent rows | the parents joined | a rebuild while it models | covers: read again before the gradient is set |
| R14 | 106 | newest `run_uid` in the schema | this issue's run | `verify` before `parent` | covers: `proof.R:119` refuses an old run |
| R15 | 108-109 | psql's status and `PASS` | the run is whole | nothing | covers |
| R16 | 113-115 | four finished recomputes with no override | the downstream checks passed | a fifth row after a retry | covers: refuses, the safe side |
| R17 | 120 | step names | a known step | nothing | covers |
| R18 | 144-148 | the step's exit status | the step's work | a driver that ends 0 on a failed group | covers: the driver ends INCOMPLETE with 1, and named outside groups do not change it |

### proof.R (23)

| | line | reads | stands for | verdict |
|---|---|---|---|---|
| P1 | 52-54 | arguments | the bundle meant | covers: each later check holds `config_name` to it |
| P2 | 55 | removes `verdict.csv` first | no old pass survives a stop | covers |
| P3 | 78-83 | the new table's columns | every column of both | covers: old and new compared in the database after `init`, none differs in name or type |
| P4 | 97-100 | newest `log` row per group | the build the tables hold | covers |
| P5 | 109-114 | newest `log` and `log_recompute` rows, into `ids.csv` | the rows this proof reads | covers. It is written before the reads, so a build or recompute that starts later makes the ids stale and `check_export.R:99` refuses |
| P6 | none | whether that recompute has finished | final access, flags and codes | covers by the checks: with access and `accessible` equal to the recomputed old build, the gate has nothing left to blank. For the exported bundle the manifest also lists finished recomputes only |
| P7 | 115 | finished, clean, four groups, right bundle | a usable build | covers |
| P8 | 119 | run ids, commits, fresh, tokens | one new build | covers |
| P9 | 126-129 | `log_input` of the named runs | the same data | covers what is recorded; the gaps are round 1's (an FWA probe, a comment for discharge), and segments, access and barriers are compared whole |
| P10 | 132-138 | the thresholds logged at each `config_hash` | what classify read | covers |
| P11 | 144 | those cells | only the limits moved | covers |
| P12 | 156 | every column and the line | the same network | covers |
| P13 | 178 | kept rows by position | the discharge judged on | covers |
| P14 | 183-190 | parents by position | the same slopes | covers |
| P15 | 197 | every access column | the same access | covers |
| P16 | 202 | both barrier tables | the same barriers | covers |
| P17 | 206-209 | the new schema's species tables | every species of both | covers: a persist table is never dropped by a build |
| P18 | 220-235 | `--alter` | an altered copy | covers: written to the verdict, which `check_export.R:83` reads |
| P19 | 249-255 | habitat rows and flags, PINE | nothing else moved | covers |
| P20 | 301 | rearing lost | none | covers |
| P21 | 304 | class of each gain | the limit is why | covers |
| P22 | 322 | mapping codes | they follow rearing | covers |
| P23 | 329-334 | the checks | the verdict | covers: any FAIL writes `fail` and exits 1 |

### check_export.R (21)

| | line | reads | stands for | verdict |
|---|---|---|---|---|
| C1 | 30-31 | arguments | the four paths | covers |
| C2 | 36-38 | a condition not plainly FALSE counts as a failure; old verdict removed | fail closed | covers |
| C3 | 43 | `seeded.json` | the live manifest | covers: `publish.sh:45` compares it with the live one at the upload |
| C4 | 47-52 | other configs' parts and entries | they did not change | covers: PUBLISH checks each file against its md5 |
| C5 | 53-55 | md5s of the write-once files | the same files | covers, the same way |
| C6 | 56-57 | the dependency map's groups and rows | not smaller | covers |
| C7 | 58 | `--deps` md5 | the live map | covers |
| C8 | 67 | its pairs | the same map | covers |
| C9 | 69 | tiles, change tiles, roll-up | none dropped | covers |
| C10 | 72-73 | one entry, four groups | the config exported | covers |
| C11 | 74-76 | the tokens | the bundle | covers only with C14, since old and new share them; C14 is there |
| C12 | 79-85, 98 | `verdict.csv` and `ids.csv` of one folder | an unaltered pass on those rows | covers: both come from one run, and a stopped run leaves no verdict |
| C13 | 86-92, 99 | the newest `run_id` and `recompute_id` in the database, both bundles | the rows proved are the rows there | covers. Run here on today's rows through a CSV and back: `identical()` is TRUE for both bundles. A group with no recompute drops out of the merge and refuses |
| C14 | 101-107 | `run_id` and `recompute_keys` in the manifest | the rows exported are the rows proved | covers: closes round 2's finding 1 |
| C15 | 108-110 | the parts, loaded by md5 | the bytes PUBLISH sends | covers |
| C16 | 112 | species | the manifest's | covers |
| C17 | 113-118 | every finished `log` row of the four | what this build modelled | covers: it holds the old run's rows too, so a species lost between builds refuses |
| C18 | 119-123 | the kept discharge, unique per line | one value a line | covers: a second value stops the index |
| C19 | 156-157 | 21 columns, both ways | the export equals the database | covers |
| C20 | 161-183 | barrier parts, row for row | the same | covers |
| C21 | 184-188 | `fail` or `pass <md5 of the manifest>` | the root checked | covers, read at U7 below |

### publish.sh (10)

| | line | reads | stands for | verdict |
|---|---|---|---|---|
| U1 | 14, 21 | variables, a clean worktree | the export's code | covers: PUBLISH refuses an export from a dirty tree |
| U2 | 25 | removes the verdict | no pass for a changed root | covers |
| U3 | 28 | `s3 sync` by size and time, into a root that may be used already | the live bytes | covers: a file it skipped fails its md5 in PUBLISH's own tree check |
| U4 | 30 | live md5 again after the copy | the copy is of one state | covers |
| U5 | 33-35 | whatever root is there | a seeded one | covers: an unseeded root fails C4 to C8 |
| U6 | 38-39 | the map's key from `seeded.json` | the live map | covers, by C7 |
| U7 | 43 | the verdict against the root's manifest md5 | the root that was checked | covers: the manifest names every file's md5, and PUBLISH checks the tree against it before the first put |
| U8 | 45 | live md5 against the seed's | nobody published since | covers, but for the seconds before the first put. A PUBLISH that stops after it has written the version ids and before the manifest changes U7's md5, so it refuses until `check` runs again: the safe side |
| U9 | 49-51 | each downloaded file | what was sent | covers: the first `cmp` alone would not stop the script, but the loop compares the manifest again |
| U10 | 53-63 | the store's ETags | every entry's bytes | covers |

### grade_views.sql (3)

| | line | reads | stands for | verdict |
|---|---|---|---|---|
| G1 | 12-16 | whether `run_uid` was given | a named run | covers: run here with none, an empty one, a wrong one and the current one: exit 3, 3, 3 and 0. Round 2's finding 2 is closed |
| G2 | 19-35 | newest build and recompute of each group, finished, exactly four | the habitat rows are that run's | covers |
| G3 | 36-48 | views, so whatever the tables hold when they are read | the run checked at G2 | covers: a group built or recomputed again under the same id is then logged twice, which the grading script refuses, and under another id leaves the view's rows with the old id and `lnk_review_build()` with a set that no longer matches the export |

### review_set_proof.R (10)

| | line | reads | stands for | verdict |
|---|---|---|---|---|
| S1 | 17-23 | arguments, the live manifests by default | the inputs the set was built from | covers: another export or other grades fail S3 to S6 |
| S2 | 46-50, 88-91 | cached grade files, fetched only when absent, then by sha256 | the published files | covers: a stale one stops, and the build before it refreshes the same cache |
| S3 | 64-66 | three fixed counts | the same segments and accessible rows | covers |
| S4 | 77-101 | grades, classes, key table | the published ones | covers |
| S5 | 104-143 | each config's parts, both ways, and their km | the export | covers |
| S6 | 151-157 | `habitat.csv` in `proof.R`'s folder, without its verdict or ids | the proved build's km | covers: an altered or older file gives other km than the published parts, and this and S9 fail |
| S7 | 160-164 | the file named as the replaced set | the set that was live | covers: the new set given by mistake moves nothing and S9 fails |
| S8 | 170 | every other column, both ways | nothing else moved | covers |
| S9 | 185-191 | km gained, the words of three keys | the limits' own change | covers. The key table now cached reads `part` for exactly those three, with the limit as the only difference in words |
| S10 | 197-286 | the lines, GDAL, the checks | the verdict | covers. `verdict.csv` is not removed first, and no script reads it: the order of proof and publish is the operator's |

**Set 2: every sentence or value the diff wrote or changed in the four files. 43 entries**: RUNBOOK 11, README 9, config.yaml 5, research 18. One is a finding (B3).

| | sentence | checked against | verdict |
|---|---|---|---|
| B1 | a changed threshold rebuilds only the few | `default_tuned_parent`'s case, `run.sh` | holds for that bundle |
| B2 | no cell reaches a barrier or an access code | every reader of the file in `R/`: classify, connect, the rules builder, the validator, the near-river rule, the logs and the export's ratios | holds |
| B3 | "so the rows the others hold in both schemas still stand" | `run.sh:18-19`; `fresh_default_tuned` itself | **does not**, finding 2 |
| B4 | the order, one commit, all exact lists | `run.sh`'s steps and `drive()` | holds |
| B5 | the minimal network again, because the pair is refused | `streams_parent.R`, `pretest_inputs.csv` lines 109 to 111 | holds |
| B6 | `run.sh` is that chain, `proof.R` shows nothing else moved | both | the chain holds; the second half is owed until `proof.R` has passed |
| B7 | export, grade, build, then tiles | `.lnk_review_check_build()` | holds |
| B8 | the grading script refuses two runs | its build check | holds |
| B9 | give it the views | the tables it reads: the two logs, streams, access, habitat, the two logged tables | holds |
| B10 | between export and grades the set cannot be built | `.lnk_review_check_build()` on `run_uid` and `config_hash` | holds, once the export is published |
| B11 | the script opens CH, CO and ST, which no record set and the table lacks | the fill script; round 2 | holds |
| D1 | README's file row | the fill script | holds |
| D2 | only fitted rows fill | the fill script | holds |
| D3 | three more are opened, every other cell is `default`'s | both CSVs, cell by cell | holds |
| D4 | other species and stages keep `default`'s | both CSVs | holds |
| D5 | open at 9999, where `default` stops at 100, 40, 60 | both CSVs | holds |
| D6 | no record set them; they left the Bulkley, and for CO and ST the lower Morice, out | the estimate table in `findings.md` (112 to 188, 67 to 98 m³/s) | holds |
| D7 | `open_cells` refuses a filled or already open cell | the fill script and its two tests | holds |
| D8 | rearing is the whole channel line | how link stores a segment | holds |
| D9 | WCT keeps 40 and 59.15; every other maximum is open or blank in `default` | `default`'s CSV | holds |
| Y1 | config.yaml: the limits are open, and why | both CSVs | holds |
| Y2 | every other cell is `default`'s | both CSVs | holds |
| Y3 | provenance source | the fill script | holds |
| Y4 | `synced` | the commit's date | holds |
| Y5 | checksum | `shasum` of the file | equal |
| H1 | verified 2026-12-28, the open maxima | the diff | holds |
| H2 | issues, #690 added | the diff | holds |
| H3 | unfitted rows leave `default`'s value, but for three | the fill script | holds |
| H4 to H6 | the three table rows | both CSVs | hold |
| H7, H8 | the two cells that lost "until #583" | `default`'s CSV; the old values are still in H13 | hold |
| H9 | no record set them, the rules carry none | round 2 | holds |
| H10 | the Bulkley, and for CO and ST the lower Morice | as D6 | holds; round 2's finding 4 is closed |
| H11 | reads 9999, from `open_cells` | the CSV, the script | holds |
| H12 | drawn bank to bank, the CH records from the margins | link stores a line with no width; the issue says "the whole channel line" | holds in meaning. The folder it cites does not hold that evidence yet |
| H13 | built before #583 and before #690 | the build's commit | holds; round 2's finding 3 is closed |
| H14 | four changes after the rule ran | the old sentence: the same four | holds |
| H15 | spawning width, one sentence cut | the width error is still under FISS site evidence | holds |
| H16 | all-stage use infers rearing from occurrence | the old sentence | holds |
| H17 | the bridge rule has no source | the old sentence | holds |
| H18 | two cuts, the upstream unit and "model behaviour" | nothing else relies on them | holds |

## Findings

- **[severity: fragile]** `data-raw/logs/rearing_limits_690/run.sh:97-99` — running the chain again into the same `LNK690_OUT` stops at `parents`, after both long builds. `streams_parent_build.R` refuses an `--out` folder that already holds `pair.tsv`, `build.tsv` or `verify.tsv`, and `step_parents` always gives it `$LNK690_OUT/streams_parent` and `.../streams_parent_verify`. Run here against a scratch folder holding a `pair.tsv`: "already holds pair.tsv, an earlier run's record", exit 1. `progress.md` plans this case: a later round that changes `R/`, `inst/` or the driver means the chain is run again. An unattended second run then spends about 75 minutes on `minimal` and `tuned` and stops before `parent`. The same refusal meets a plain retry of `parents` after it failed. Nothing wrong is written, and `parents parent verify` finishes it once the folder is moved. Name the two folders by the pair they judge (the run's start time or the commit), or refuse at the start, before the first build, when `parents` is asked for and either folder is held. Do not edit the copy that is running now.
  - **Rule:** code-check.md "Test the cold/create path of idempotent code, not just the warm no-op"
- **[severity: fragile]** `RUNBOOK.md:1353-1354` — "so the rows the others hold in both schemas still stand" is true of their barrier rows and not of the rest. In `fresh_default_tuned` the other 45 groups also hold `streams_habitat_<species>` and mapping codes made under the old limits, and every group there is on `mad`, so the limits acted in all of them. Read in the database: coho rearing is 0 of 84 accessible km on the Fraser in LFRA, and 0 of 115 on the Skeena in LSKE. After the four are rebuilt the schema holds two config hashes, which `findings.md` says and the RUNBOOK does not. Someone following this recipe for another threshold, or exporting or grading `default_tuned` from that schema, would take 45 groups of old habitat as current. `run.sh:18-19` has it right ("their barrier rows still stand"). Say barrier rows, and that the other groups' habitat stays at the old values until they are rebuilt. The passage is new since round 2.
  - **Rule:** code-check.md "Written data outlives the fix" ; code-check.md "A guard's scope, escape hatches, and remedies"

Neither changes what the running build writes. The export gate rebuilt after rounds 1 and 2 (C12 to C14, C21, U7) holds: no path was found from an unproved build to the live export.

## What was run

- Read-only queries on the local database, the `run_uid` guard of `grade_views.sql` inside a transaction rolled back, `check_export.R`'s id comparison on today's rows, and `streams_parent_build.R` up to its refusal, which comes before it connects.
- Not run: `proof.R`, `check_export.R`, `publish.sh`, `review_set_proof.R`, any test suite.
- `review_set_proof.R` against `review_segment_332/proof.R`: only the arguments, the tuned km check and the block on the replaced set differ.
- Two commits landed on the branch during the review; both change `planning/active/` only.
- Private text in the added lines: searched for home paths, library paths, remote access, addresses and passwords; nothing found beyond the local database's default password, which the repo's other scripts carry too.
