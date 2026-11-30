# Code-check round 5 (terminal enumeration), branch 532 at a93a8a4d

## Checklist read

- `code-check.md`: the prose of every H3 under `## Mechanisms` (14 of 14, table rows skipped): A guard that fails toward pass; A fixture that cannot reach the failure mode; A proxy is not the property; Verification that reads its own output; A guard's scope, escape hatches, and remedies; A fix lands in one of two callers that share a harness; Restore the bug and prove the guard fires; A shared working tree, and what generators leave in it; A wrapper's exit is not the work; Zero-length, empty, and unset are three different things; The probe is broken before the world is; Written data outlives the fix; Serialization loses meaning silently; One fact derived twice. Rules that stand alone, Security, Spreadsheets and PDFs: 0 of 20 read in full (index lines only; none names a shape this diff uses beyond "Documentation Staleness", covered by the enumeration).
- `code-check-r.md`: read 5 sections ("An `information_schema` lookup by the literal table name misses what Postgres resolves"; "A value compared as `::text` in SQL has PostgreSQL's spelling, not R's"; "`ifelse()` with an all-NA test returns a logical vector, whatever `yes` and `no` are"; "Postgres row order is never fixed unless the query fixes it, so a pick, a float sum and a presence check can each depend on it"; "A `function(...)` mock hides arguments the real callee no longer accepts"). Not read: the rest (index lines only).
- `code-check-shell.md`: 0 sections read in full (index lines read; the shell changes are a list literal and harness cases built on existing helpers: heredocs with unquoted delimiters carrying only shell variables, `IFS='|' read`, `grep -q` on a log).
- `code-check-spatial.md`: 0 sections read in full (index lines read; no spatial code changed).

index, diff and changed files read from file

## Code review (beyond the enumeration)

Read the R, SQL and shell changes against the live proof schemas (read-only queries on the local database):

- `lnk_persist_write()`: the column check runs before the first DELETE, a missing `match_source` becomes `NULL::text`, the INSERT projection comes from `cols_pscis`. The catalog lookup by literal schema name is the same pattern every other branch of the function uses (pre-existing), and the working schema name is lower case. No defect.
- `.lnk_pipeline_pscis_build()`: `SELECT *, 'snap'::text AS match_source` and the xref INSERT's column list agree with the working table (columns read from `working_bulk.pscis`: all of `pscis_streams_150m` plus `match_source`).
- Verify checks: re-ran their predicates by hand on `zz529_branch`: 1,086 PSCIS barriers, 0 with no placement row or a different line or measure; persisted `pscis` equals each working `pscis` (EXCEPT both ways, 0 rows) for ATNA, ADMS, BULK as they stand now (after the round-1 re-persist).
- Consolidate: a destination lacking `pscis` is refused before deletes (`consolidate_missing_persist`), a source lacking it is a NOTE and the destination's rows stay (only `intersect(src, dest)` tables are deleted per bucket), as RUNBOOK §8d says.
- Negative harness 6q-6t: the scratch schema has no `barrier_overrides` or evidence at that point (dropped after 6o), so the holder and evidence checks cannot fire there, as its comment says.

## Enumeration

Every sentence the diff adds or changes in prose, plus copies of changed facts elsewhere. Source of truth: code line in the worktree, an evidence file, or a query run on the local database (read-only).

| # | file:line | claim | source of truth | verdict |
|---|---|---|---|---|
| 1 | CLAUDE.md:20 | heading: PSCIS placement persisted (#532, #529) | diff | OK |
| 2 | CLAUDE.md:22 | move 20 (#532) lands as one release: #529 | diff scope | OK |
| 3 | CLAUDE.md:22 | build writes `match_source` snap/xref on working pscis | lnk_pipeline_pscis_build.R:333, :465 | OK |
| 4 | CLAUDE.md:22 | init creates `<schema>.pscis`, key, no run_uid, no geometry | lnk_persist_init.R:251-262, :700-703; PK query on zz529_branch | OK |
| 5 | CLAUDE.md:22 | write replaces a group's rows from the working table | lnk_persist_write.R:141-156 | OK |
| 6 | CLAUDE.md:22 | core persist table for consolidate and the partial drop | schema_consolidate.R:253-256; study_area_hosts.sh:434, :449 | OK |
| 7 | CLAUDE.md:22 | verify `-v pscis_from=` (default 0.96.0) checks placement row at line+measure, no assessment in two groups | study_area_verify.sql:103, :922-999 | OK |
| 8 | CLAUDE.md:22 | export does not carry it | grep R/lnk_scenario_export.R, R/lnk_catalog.R: no `pscis` persist read | OK |
| 9 | CLAUDE.md:22 | no other persisted table, token or config_hash moves (42 of 42) | digests.csv (42 TRUE); query: tokens and config_hash equal on both schemas' log rows | OK |
| 10 | CLAUDE.md:22 | mechanics: PSCIS-pick paragraph, §7, §8d | RUNBOOK.md:196 (§2b), :2281 (§7), :3191 (§8d) | OK |
| 11 | CLAUDE.md:24 | merge tags 0.96.0, default moves with another version | verify.sql:103, negative.sh default | OK |
| 12 | CLAUDE.md:24 | pre-run gate owed (`R/` and drivers changed) | diff file list | OK |
| 13 | CLAUDE.md:24 | groups gain rows only when re-modelled | only lnk_persist_write writes it; recompute does not call it (wsg_recompute_one.R) | OK |
| 14 | CLAUDE.md:24 | `lnk_persist_init()` on a schema consolidated outside a driver run | schema_consolidate.R dest_missing refusal | OK |
| 15 | CLAUDE.md:24 | tell knowledge; drop zz529_* and worktrees | instruction | OK |
| 16 | CLAUDE.md:27 | xref placement takes crossing's/line's group; BELA 203322 in ATNA | build.R:493, :522; CSV row (BELA); query zz529_branch.pscis 203322 -> ATNA | OK |
| 17 | CLAUDE.md:27 | CSV row places nothing outside group/host or assessment not in source; QUES 17103605, 17103760 not in PSCIS | build.R:487-522 INNER JOINs; query: 0 rows in pscis_assessment_svw | OK |
| 18 | CLAUDE.md:27 | so the table is not one row per CSV entry | follows from 17 | OK |
| 19 | CLAUDE.md:28 | PSCIS barrier built from its placement row, `id_barrier` raw id, agree by construction | crossings_union.R:131-149 copies p.lfid/blk/drm; barriers_unify.R:184-200 copies them; query: 0 disagreements of 1,086 | OK |
| 20 | CLAUDE.md:28 | non-barrier assessments placement-only | barriers only from barrier-status crossings | OK |
| 21 | CLAUDE.md:29 | xref rows leave both scores NULL | build.R:444-450 column list | OK |
| 22 | CLAUDE.md:29 | BULK 1,462 xref / 102 snap | pscis_summary.csv; query working_bulk.pscis | OK |
| 23 | NEWS.md:3 | placement kept in persist schema (#529, move 20, #532) | diff | OK |
| 24 | NEWS.md:3 | reader can read link's own placement instead of reproducing the match | table contents | OK |
| 25 | NEWS.md:3 | no existing persisted table, token or config_hash moves | as row 9 | OK |
| 26 | NEWS.md:5 | key and columns listed, match_source meanings, xref carries no scores | cols_pscis; build.R | OK |
| 27 | NEWS.md:5 | init creates, write replaces group rows | as rows 4-5 | OK |
| 28 | NEWS.md:5 | pre-release working table (kept variants base) persists NULL | persist_write.R:143-145; habitat_variants_build.R:953 | OK |
| 29 | NEWS.md:5 | xref group can differ from CSV row's (BELA 203322 in ATNA) | as row 16 | OK |
| 30 | NEWS.md:5 | no run_uid; newest log row names the build, as for every persisted table | PK/column query: run_uid only in log tables | OK |
| 31 | NEWS.md:5 | export does not carry it | as row 8 | OK |
| 32 | NEWS.md:6 | consolidate and partial drop treat it as core; copies it, refuses a destination lacking it | schema_consolidate.R:543-551 | OK |
| 33 | NEWS.md:7 | verify checks for groups at version, barrier placement row, no two groups | verify.sql:933-999 | OK |
| 34 | NEWS.md:7 | negative harness proves each check fails | negative_branch.txt 6r/6s/6t | OK |
| 35 | NEWS.md:8 | owed list | as rows 12-14 | OK |
| 36 | lnk_persist_init.R:238 | column shape for placement (#529) | code | OK |
| 37 | lnk_persist_init.R:240-243 | keeps, per group, the build's placement: line, blue line, measure, distance, modelled crossing, two scores | cols_pscis | OK |
| 38 | lnk_persist_init.R:244-246 | snap/xref meaning; xref carries no scores | build.R | OK |
| 39 | lnk_persist_init.R:246-247 | non-barrier assessments kept too | persist_write copies all rows; ATNA 4 rows vs barriers | OK |
| 40 | lnk_persist_init.R:247 | "The primary key mirrors every per-group table's." | PK query: barrier_overrides (blk, drm, species, wsg), barrier_override_evidence (7 cols), streams_near_river (id_segment, wsg, measure, threshold, distance_max) do not share the (own id, wsg) shape | WRONG |
| 41 | lnk_persist_init.R:247-249 | one vector drives DDL and INSERT projection | persist_init.R:700-703; persist_write.R:70, :150-154 | OK |
| 42 | lnk_persist_init.R:442-446 | init creates streams, habitat, beside barriers, overrides, access, mapping-code, near-river, log tables, and pscis | persist_init.R:559-729 | OK |
| 43 | lnk_persist_init.R:698-699 | one row per assessment per group | PK | OK |
| 44 | lnk_persist_write.R:10-13 | where working schema holds them, copies barriers, overrides, access, mapping-code, near-river, and pscis | persist_write.R:106-430 conditional branches | OK |
| 45 | lnk_persist_write.R:61-64 | columns read before any table touched; other missing column refused before any delete; nothing wraps statements in one transaction | persist_write.R:65-78 precede :80; no dbWithTransaction in function or its two callers | OK |
| 46 | lnk_persist_write.R:64 | no rows: working schema has no pscis | :71 | OK |
| 47 | lnk_persist_write.R:135-140 | built by pscis_build, DELETE+INSERT, only when working table exists; pre-#529 table gets NULL; variants harness re-persists | :141-156; habitat_variants_build.R:953 | OK |
| 48 | lnk_pipeline_pscis_build.R:25-28 | Step 5 deletes every snap row whose id the CSV names, inserts one row per assessment by modelled crossing else line | build.R:424-430 (whole staged CSV: 3,657 rows, 47 groups in working_atna's staging), :460 DISTINCT ON, branch_rank | OK |
| 49 | lnk_pipeline_pscis_build.R:29-32 | inserted only when crossing/line in group and on host and assessment in pscis_table; dedup after can drop it | build.R:487-522, :534 | OK |
| 50 | lnk_pipeline_pscis_build.R:34-37 | output carries the listed bcfishpass.pscis columns | working_bulk.pscis columns | OK |
| 51 | lnk_pipeline_pscis_build.R:38-41 | plus distance, scores, match_source; snap row carries every pscis_streams_150m column; xref leaves scores NULL | column lists of working_bulk.pscis vs pscis_streams_150m (equal plus match_source) | OK |
| 52 | lnk_pipeline_pscis_build.R:42-43 | consumed by crossings_union and persisted by persist_write | crossings_union.R:146; persist_write.R:141 | OK |
| 53 | lnk_pipeline_pscis_build.R:327-328 | match_source records snap; Step 5 writes xref | :333, :465 | OK |
| 54 | RUNBOOK.md:196-199 | working pscis carries match_source; xref replaces snap row; xref scores NULL | build.R | OK |
| 55 | RUNBOOK.md:200-203 | persist_write copies to `<schema>.pscis`, key, columns, every placed assessment barrier or not | persist_write.R; cols_pscis | OK |
| 56 | RUNBOOK.md:203-206 | PSCIS barrier built from that row, agree on line and measure, verify checks from pscis_from 0.96.0 | as rows 7, 19 | OK |
| 57 | RUNBOOK.md:206 | reader joining PSCIS fields reads this table | contents | OK |
| 58 | RUNBOOK.md:206-209 | group is the placement's; BELA 203322 in ATNA, measured in the log dir; join on CSV code misses it | query; README names it | OK |
| 59 | RUNBOOK.md:209-214 | CSV row places only when crossing/line in group, on host, assessment in source; dedup can drop; table is not one row per CSV entry | as rows 17, 49 | OK |
| 60 | RUNBOOK.md:214-216 | no run_uid; newest log row names build, as for every persisted table | as row 30 | OK |
| 61 | RUNBOOK.md:2281-2286 | pre-0.96.0 variants base persists NULL; harness re-persists via persist_write; other missing column refused before deletes | persist_write.R; habitat_variants_build.R:953 | OK |
| 62 | RUNBOOK.md:3191-3192 | core table from 0.96.0; both lists held equal by a test | test-study_area_hosts.R:926-928 | OK |
| 63 | RUNBOOK.md:3192-3195 | source without it: NOTE, rest copied, destination rows stay beside replaced barriers | schema_consolidate.R:512-521 (intersect), step 3.5 deletes only `wgc_tables` | OK |
| 64 | RUNBOOK.md:3195-3198 | driver run cannot reach it; destination initialised before refuses newer source; init remedy | each group's lnk_pipeline_run calls lnk_persist_init; dest_missing refusal | OK |
| 65 | study_area_verify.sql:97-101 | pscis_from: section 6 checks judge newest finished build at version, print count, like holder_from; proof passes 0.0.0 | verify.sql:430, :933-945 | OK |
| 66 | study_area_verify.sql:922-927 | from pscis_from on, group persists placement; barrier built from it; checks: placement row, line/blue line/measure, no assessment in two groups; key forbids repeat within one | verify.sql:946-999; PK | OK |
| 67 | study_area_verify.sql:927-929 | "Assessments that are not barriers are placement-only and checked by none of these." | verify.sql:984-993: the third check groups every `pscis` row of the judged groups, barrier or not | WRONG |
| 68 | study_area_verify.sql RAISE texts (:960, :979, :995) | remedies: re-model under run_uid | same remedy as sibling checks | OK |
| 69 | study_area_verify_negative.sh:32-35 | 6q PASS, 6r/6s/6t FAIL | case code :847-930 | OK |
| 70 | study_area_verify_negative.sh:49-51 | PSCIS_FROM default 0.96.0, proof passes 0.0.0 | :818 | OK |
| 71 | study_area_verify_negative.sh:811-817 | copies run's pscis and PSCIS barriers for judged groups; no-table or no-group skipped, not counted; 6q must pass and judge >=1; 6r/6s/6t fail on own check | :819-845, scratch log is the run's rows (:113-114), greps :848, :872, :888, :923 | OK |
| 72 | study_area_verify_negative.sh:837-838 | only PSCIS barriers, so holder check reads no gradient row or override; only placement checks can fail | scratch overrides and evidence dropped at :805-806; verify :899-900 skips absent tables; evidence check :793 needs both | OK |
| 73 | data-raw/logs/pscis_persist_529/README.md:1 | title | diff | OK |
| 74 | README.md:3 | built on a named host's local docker, scratch schemas only | verify_branch.txt section 1 and both schemas' `log.host` record a different host than the one line 3 names; the database is the container on that recorded host | WRONG |
| 75 | README.md:3 | kept until merge, dropped then | plan | OK |
| 76 | README.md:5 | question | n/a | OK |
| 77 | README.md:7 | "every base table both schemas hold digests identical per group (42 of 42)" | compare.R:23-25 leaves out every `log%` table; the log tables are base tables both hold, and they differ (`link_sha`) | WRONG |
| 78 | README.md:7 | persisted equals working row for row (ATNA 4, ADMS 69, BULK 1,564) | pscis_vs_working.tsv; re-query now 0/0 each | OK |
| 79 | README.md:7 | xref ids all in CSV, no snap id in CSV, no xref score; counts | pscis_summary.csv | OK |
| 80 | README.md:7 | ATNA holds 203324 (both ids) and 203322 (CSV row BELA) | CSV rows; query | OK |
| 81 | README.md:11-15 | stamps table: main 67e164ae 0.95.1, branch 0fcfaeba 0.95.1, link_dirty f, fresh 0.56.0 7566f850 = Remotes pin | verify_*.txt section 2; log rows; DESCRIPTION `fresh@v0.56.0`; 0fcfaeba is an ancestor of HEAD | OK |
| 82 | README.md:17 | scratch library, shared library held 0.57.0 untouched | `packageVersion("fresh")` in shared library 0.57.0; run.sh:31 checks 0.56.0 | OK |
| 83 | README.md:17 | fwapg, bcfp reference, crate 0.21.0, obs 375,962 rows and version, modelled crossings version, R 4.5.2, RPostgres 1.4.10 | verify_branch.txt; log, log_input query; R session | OK |
| 84 | README.md:17 | another session ran tests; nothing is a timing | measurement label | OK |
| 85 | README.md:21 | run.sh method: worktree, load_all, guard off with note, 30 min bound, run uid, recompute per group | run.sh:42-55, :75 | OK |
| 86 | README.md:21 | steps one after the other, same group order; status files have minutes and load | status_main.tsv ends 19:18:38, branch starts 19:18:46; start/end and load columns | OK |
| 87 | README.md:22 | compare.R method | compare.R | OK |
| 88 | README.md:23 | verify_branch passes, judges 3; verify_main notes absence and passes | verify_*.txt | OK |
| 89 | README.md:24 | negative harness: every case right, 6q 3 judged, 6r-6t fail; exits 1 for 6a, 6c by design | negative_branch.txt ("2 case(s) wrong" = 6a, 6c) | OK |
| 90 | README.md:25 | each new check neutralised in turn, 6r/6s/6t go to PASSED-but-should-fail | no committed output; consistent with the harness's own messages | OK (not reproducible from committed files) |
| 91 | README.md:26 | BULK re-persisted after round 1; moved eight habitat digests until recompute re-ran; then 42/42 | BULK has 8 `streams_habitat_<sp>` rows in digests.csv; mechanism matches RUNBOOK §3 (gate settles persist only); digests.csv all TRUE; persisted = working now | OK |
| 92 | compare.R:5-13 | header: tables but logs, per group, md5 in name order, stamps out, C order; pscis only on branch, snap/xref, CSV membership; writes two files, stops | compare.R | OK |
| 93 | run.sh:2-19 | header: groups, worktree, R_LIBS, guard, bound, recompute, sequential steps, branch compare after each build, outputs | run.sh | OK |
| 94 | schema_consolidate.R:251-252 (unchanged comment, list changed) | persist tables every species set has; hosts names the same set; a test holds them equal | study_area_hosts.sh:434; test-study_area_hosts.R:926 | OK |
| 95 | study_area_hosts.sh:429-433 (unchanged comment, list changed) | same set as consolidate_persist_core; test holds them equal | as above | OK |
| 96 | man/lnk_persist_init.Rd, man/lnk_persist_write.Rd | regenerated copies of rows 42, 44 | roxygen | OK |
| 97 | test-lnk_persist_init.R:102-103 | one row per assessment per group, with snap/xref | PK, column | OK |
| 98 | test-lnk_persist_write.R:505 | mock returns the working pscis columns, NULL for none | mock returns `data.frame(column_name = cols)` (0 rows for none) | OK |
| 99 | test-lnk_persist_write.R:588-589 | nothing deleted or written | `expect_length(captured, 0L)` | OK |
| 100 | test-lnk_pipeline_pscis_build.R:75, :103-104 | snap and xref rows record source; INSERT lists match_source | build.R | OK |
| 101 | test-lnk_pipeline_pscis_build.R:300, :324-325, :337 | small ADMS source; two xref rows, one by crossing, one with both ids (both branches emit, one survives); xref no scores | test body; build.R:460 | OK |
| 102 | test-schema_consolidate.R:365 (unchanged comment) | what `fresh` held on 2026-10-24 | fixture list now includes `pscis`, which `fresh` did not hold that day (the fixture is a selection test, the comment dates the original list) | OK (the added name tests the new core entry; the comment is history) |
| 103 | elsewhere: RUNBOOK.md:3186 | core persist tables (`streams`, `barriers`, …) | open list | OK |
| 104 | elsewhere: R/lnk_streams_parent.R:30-31 | consolidate copies the persist tables it knows | unchanged fact | OK |

Rows: 104. WRONG: 4 (rows 40, 67, 74, 77).

## Findings

- **[severity: fragile]** data-raw/study_area_verify.sql:927-929 — the comment says assessments that are not barriers "are placement-only and checked by none of these", but the third check (lines 984-993) groups every row of `<schema>.pscis` in the judged groups, barrier or not, so it does check them (an assessment placed in two groups fails the run whether or not it is a barrier). A reader trusting the comment would misread what a failure of that check can mean.
  - **Rule:** code-check.md "A guard that fails toward pass" (Where the guard sits: a comment stating a property is an unexecuted claim; execute it over the population it quantifies over)
- **[severity: fragile]** data-raw/logs/pscis_persist_529/README.md:3 — names a host as where the proof ran (a host label, kind only) that is not the host the run's own provenance records: `verify_branch.txt` and `verify_main.txt` section 1 and every `log.host` row in both proof schemas name another host, and the database at localhost is the container on that recorded host. The measurement label is accepted; the wrong label is not supported by the evidence beside it.
  - **Rule:** code-check.md "Verification that reads its own output" (none closer: the claim contradicts the committed record); otherwise none
- **[severity: fragile]** data-raw/logs/pscis_persist_529/README.md:7 — "every base table both schemas hold digests identical per group" is wider than what was measured: `compare.R` (lines 23-25) leaves out every `log%` table, which both schemas hold and which differ by design (`link_sha`). The Method bullet (line 22) says "but the logs"; the Answer does not. Write "every base table but the logs".
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (a quantifier over a population not enumerated)
- **[severity: fragile]** R/lnk_persist_init.R:247 — "The primary key mirrors every per-group table's." The per-group tables' keys differ in shape: `barrier_overrides` is (blue_line_key, downstream_route_measure, species_code, watershed_group_code), `barrier_override_evidence` seven columns, `streams_near_river` (id_segment, watershed_group_code, measure, threshold, distance_max). Only the streams family and `barriers` have the (own id, watershed_group_code) shape `pscis` takes. Say what is shared (every per-group key carries `watershed_group_code`) or name the tables it mirrors (`streams`, `barriers`).
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies" (universal quantifier, sweep by population)

No defect found in the code changes.
