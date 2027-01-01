# Code-check round 3 of #730 (enumeration)

## Checklist read

- `code-check-python.md`: in full (the diff holds no Python).
- `code-check.md`: the prose of all 14 H3s under `## Mechanisms` (table rows skipped, long lines cut at 600 to 800 characters, and a stretch of some 30 lines of "Restore the bug and prove the guard fires" not read), and "Documentation Staleness". 24 other H3s not read.
- `code-check-r.md`: 7 headings, each to its first 45 lines, long lines cut: "A database driver's value is not a base R type", "A value compared as `::text` in SQL", "Postgres row order is never fixed", "An `information_schema` lookup by the literal table name", "`identical()` on two reader results", "`on.exit()` at a script's top level", "`load_all()` refuses an installed dependency". 135 not read.
- `code-check-shell.md`: 5 headings, cut the same way: "Two bash 3.2 traps", "`a && b || c`", "Parallel writers", "An Actions `run:` step", "`pipefail` fails". 74 not read.
- `code-check-spatial.md`: 1 heading, "Canonicalize geometry before hashing it" (first 45 lines). 102 not read.

## Findings

None of these puts the result in doubt: the seven pairs are identical on every table and column compared. 1 to 6 are sentences that claim more than was measured, 7 and 8 are guards.

- **[severity: fragile]** data-raw/logs/fresh_pin_730/README.md:23 and compare.R:9-11 (also compare.R:116 and :218) — "`exercised.csv` counts, for each path the new fresh changed, segments of the after builds". It is not each path, and one row is not a changed path.
  - The rearing cluster check has no row. It is among the code 0.64.0 changed most (`.frs_cluster_both()`, `.frs_cluster_upstream()`, `.frs_cluster_downstream()`), and it runs for eight species under the `default` family (`cluster_rearing` TRUE for BT, CH, CO, SK, ST, WCT, GR, KO). Only its known-spawning option is counted, under `bcfishpass`. If a build gave it nothing to work on, `compare.R` would not stop, though its header says it does.
  - "filled discharge, on" is link's own step, not something fresh changed, and its 1 is a flag in the log, not a count of segments.
  - compare.R:116 ("What the after builds exercised") and :218 ("not exercised") keep the stronger wording that rounds 1 and 2 took out of the header and the README.
  - This is in the paragraph and header both earlier rounds changed: they weakened what a count means, and left which paths are counted.
  - The ground was there: bull trout rearing alone is 2,739 to 9,372 segments in the five groups' after builds.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** data-raw/logs/fresh_pin_730/README.md:27 and predicates.R:2-3 — "each species with a `parameters_fresh.csv` row" (the script: "every bundle, species and size model"). CT and DV have a row in all 13 bundles and are in none of the 564 cases, because `predicates.R` walks `names(params)`, the species with habitat thresholds. The population is the species that have both a threshold row and a `parameters_fresh.csv` row: 11 a bundle, 9 in `bcfishpass`. The 564 and the 44 are right.
  - **Rule:** code-check.md "A proxy is not the property"
- **[severity: fragile]** data-raw/logs/fresh_pin_730/README.md:11 — "The log's other 14 columns name the run, the moment and the code, and differ by design." Five of the 14 are the same in all 14 builds: `host`, `link_version`, `link_dirty`, `fresh_dirty` and `fresh_sha_source`. Read as written, the two arms ran on different hosts and link versions, which would weaken the comparison and contradicts the Stamps section. Nine differ. The sentence came with round 1's fix.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** data-raw/logs/fresh_pin_730/README.md:25-29 — "What no build runs:" reads as the whole list, and leaves out `lnk_aggregate()`, link's per-crossing totals, which is the only caller of `fresh::frs_aggregate()` and which neither `lnk_pipeline_run()` nor the recompute calls. NEWS.md's "No output … moves" covers it with nothing shown. It does hold: `frs_aggregate()` and the three functions under it are the same at both tags.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"
- **[severity: fragile]** data-raw/logs/fresh_pin_730/README.md:43 (and run.sh:60's message) — "It waited once for five quiet minutes". The gate is five probes a minute apart, so four minutes: `run.out` has the wait starting at 15:55:54 and the gate passing at 15:59:54, "waited 4 min". run.sh's header says it correctly.
  - **Rule:** none
- **[severity: fragile]** data-raw/logs/fresh_pin_730/digest.R:5 — "one row per base table but the log tables". The function returns rows for `log_dimensions`, the `log_parameters_*` tables and `log_recompute`; only `log` and `log_input` are left out (line 21). Lines 9 to 13 of the same header say so, so the header contradicts itself. Round 1's fix widened the digest and left this line.
  - **Rule:** code-check.md "Documentation Staleness"
- **[severity: fragile]** data-raw/logs/fresh_pin_730/run.sh:45-49 — the header says the script refuses when a `working_<wsg>` of a group it builds exists, because one it did not make belongs to someone else. The check runs once, before a wait of up to 60 minutes for a quiet database, and is not made again before building. Another session that makes one of those schemas during the wait passes it, and the builds then drop it: `lnk_pipeline_run()` calls `lnk_pipeline_setup(overwrite = TRUE)`, and line 84 drops it with CASCADE after a failure. `lnk_pipeline_run()` refuses only a schema that holds results. It did not happen in this run's 4 minutes as far as the logs show, but the README gives the command to run it again. Found by reading, not by a run.
  - **Rule:** code-check.md "A guard that fails toward pass"
- **[severity: fragile]** data-raw/logs/fresh_pin_730/digest.R:11-12 and 16-32 (README.md:11) — `shape` is said to cover the columns' "names, types and order". It reads `udt_name`, which has no length or geometry subtype, so `varchar(4)` against `varchar(80)`, or a line column against a point column, gives the same shape. In a table with rows a geometry change would still move the row digest; a length change, or either in one of the 38 empty tables, would pass. Nothing is hidden here: I compared the full types and NOT NULL of every column of the 14 schemas and no pair differs. `shape` is from round 1's fix.
  - **Rule:** code-check.md "A guard's scope, escape hatches, and remedies"

## Enumeration

How it was measured: the two tags' `R/` parsed and compared function by function; `pretest_reach_fresh.R` and `predicates.R` run again on both; the scratch schemas and the database server's log read; `compare.R` run on a copy of the directory, which gave the six committed CSVs byte for byte. That run also made `compare.R`'s own temporary table and its planted update, which it rolls back, in the scratch schema `fresh_pin730_after_default_adms`: more than a read-only query. It left no change (the script checks the digests again after the rollback).

### A. Sentences: 119

**README.md (57)**

1. "Verified 2026-12-31 …" true (`status.tsv`).
2. "link pinned fresh v0.62.0, six minor releases behind" true (DESCRIPTION at `dcf44344`; 0.62 to 0.68).
3. "Every machine … has to use one fresh" true (`fresh_sha` is a key of `lnk_preflight_parity()`).
4. "Does moving it … move anything link persists?" a question.
5. "Nothing moves." true of what was compared.
6. "172 table digests, 134 … hold rows" true (`compare.csv`, counted).
7. "columns' names, types and order included" overstated: types without length or subtype (finding 8).
8. "31 columns of each build's log row …" true (`log_compare.csv`).
9. "other 14 columns … differ by design" false for five (finding 3).
10. "Both builds of each pair read the same inputs" true as far as `log_input` records them (12 or 13 tables a build, all 17 columns but `run_id`); row counts there are estimates.
11. "Views and indexes are not compared" true.
12. Table heading "what it holds of what changed": loose, filled discharge did not change (finding 1).
13. ADMS `default` true (`exercised.csv`: SK 869, known 647, pair 2,896).
14. ADMS `default_minimal` true (11,985 segments against 15,783).
15. BABL true (SK 1,340, KO 199, known 461).
16. KOTL true (KO 397; WCT in `log.species`; 693 bull trout lake rearing segments).
17. BULK true (`discharge:3:1000`, `discharge_fill` TRUE, known 1,130).
18. MORR `default_tuned` true (four pairs).
19. MORR `bcfishpass` true (8; 13, 127 and 68).
20. "The comparison could have failed." true (planted change seen).
21. "counts, for each path the new fresh changed, segments …" false (finding 1).
22. "A count shows that the path had ground …" true.
23. "KOTL has no chinook … no wetland rearing; both paths have ground in other builds" true.
24. "One rearing flag … no other, and `default` and `default_minimal` give different digests" true (`planted.csv`, repeated).
25. "What no build runs:" incomplete (finding 4).
26. "`lnk_habitat_validate()` reads fresh's habitat predicates" true.
27. "identical … 564 cases: 13 bundles, each species with a `parameters_fresh.csv` row …" count true, population false (finding 2).
28. "44 … fresh's refusal of a near-river rule given no table, the same on both" true (one message, 44 times).
29. "The recompute was not run here." true (`log_recompute` empty).
30. "The fresh functions it calls, and those they call, are the same" true (4 exports, 15 functions, none differs).
31. "the same 20 fresh files at both tags" true (repeated).
32. "The gate's pick finds no changed file unmapped …" true of fresh (34 changed files under the map, 0 unmapped); link's side read from the map's rows, the pick itself not repeated.
33. "names the same 13 groups for both" true (`pick.csv`).
34. "The gate itself is owed …" true (`pretest.R:614`).
35. "No file under `R/` changed" (crate) true.
36. "adds one table schema and rewords another" true.
37. "wet stays at v0.4.7 … reads the manifest … into a new table" true (`wet_part.txt`).
38. "What a reload meets is the old table's columns, whatever the wet version" true (0.4.7 and 0.18.1 both refuse other columns).
39. "Six of the 14 builds were cancelled … three on each fresh, every one in fresh's near-river walk …" true (six server-log cancellations at the six end times).
40. "Three groups … load average … between 3 and 19" true (3.18 to 19.18).
41. "Each finished on its own afterwards in 2.6 to 9.2 minutes" true (2.63 to 9.23).
42. "The compared builds are the finished ones" true (`date_end`).
43. "The stall is not the new fresh's: it came on both" true.
44. "The retry wrote over the first attempt's log …; `run.sh` now keeps each failed attempt's log" true (line 83).
45. "The statement's name comes from the database server's own log" true.
46. "So the minutes … do not compare …" true.
47. "`run.sh` … builds both arms … no recompute" true.
48. "It waited once for five quiet minutes" false: four (finding 5).
49. "before and after builds run one after the other …" true.
50. "`compare.R` stops on anything outside the answer above; `digest.R` holds its digest" true but for finding 1's missing path and finding 8's lengths.
51. "Before is … after is the next commit … changes `DESCRIPTION` alone" true.
52. "Each fresh sat in a library of its own with crate v0.29.0 … and nothing else …" true (both libraries, commits match the tags).
53. "Everything else came from the shared library." true by construction (`R_LIBS`).
54. "To run it again …" and its command: true, with finding 7's gap.
55. "`LANES=1` … makes the stall less likely" the first half true; the second an inference from six retries alone, all finished.
56. "The scratch schemas were dropped" accepted, due before the merge.
57. Stamps: true (0.129.1, 17.5, 4.5.2).

**reach.md (4)**

58. The command, "run at each tag on 2026-12-31" true.
59. "The two lists are the same, so no row … changes" true.
60. "Reached (20)" true, the set equals a fresh run.
61. "Not reached" true, 26, the same.

**NEWS.md (4)**

62. The pins, "so the next province-wide builds run on the current releases" true (0.68.1 and 0.29.0 are the newest tags).
63. "No output … moves: seven builds …" true of the builds; `lnk_aggregate()` rests on unchanged code, not on a build (finding 4).
64. "Every host needs fresh 0.68.1 … refuses anything below it" true (met on this machine, whose shared fresh is older).
65. "The pin voids the pre-run gate's record …" true.

**RUNBOOK.md (12)**

66. "The pin is fresh v0.68.1 … crate at v0.29.0" true.
67. "Link needs no call or change newer than v0.62.0 …" true.
68. "No persisted output moves, over seven builds a side …" true.
69. "What changed on the modelling path:" incomplete, not misleading: `frs_break_find()`'s refusal and `exits`, the blank `cluster_direction` default and one more refusal are left out, and link's calls meet none (round 2 noted it).
70. "0.64.0 matches … by `linear_feature_id` and both route measures" true.
71. "The working tables … gain the two measure columns, and `lnk_persist_write()` names the columns …" true.
72. "fresh now refuses a streams table …" true.
73. "The persisted `streams_near_river` holds no measures …" true.
74. "0.66.0 reads … rearing segments once" true (`MATERIALIZED`).
75. "`frs_params()` refuses more rules files, none of the bundles'" true (13 load).
76. "0.67.0 and 0.68.0 drop two internals …" true.
77. "It was v0.62.0 from the link release that closed #657" true.

**R/lnk_preflight_fresh.R (1)**

78. "The 0.68.1 floor stands for no call or change … refuses a host still on a fresh older than the pin" true.

**run.sh (13)**

79. Header, first sentence, true.
80. Usage true.
81. Item 1 overstated on the working schema (finding 7); the version test reads whatever R finds first, so a library with no fresh passes if the shared one has the version (`compare.R` then checks the commit).
82. Item 2 true.
83. Item 3 true; "longest group first" was a guess, not measured (KOTL took longer than ADMS).
84. Item 4 true.
85. "Each build goes into a schema of its own …" true.
86. Refusal messages (5 of them, lines 23, 24, 40, 42, 48) true.
87. "no five quiet minutes" the same four (finding 5).
88. "one short write …" true.
89. "its stall samples are in it …" true.
90. "again, alone" true.
91. `RUN730_FAILED` / `RUN730_DONE` true.

**digest.R (9)**

92. "digest every persisted table … " true with line 12's exceptions.
93. "one row per base table but the log tables" false (finding 6).
94. "each row the text of its columns in name order … exact" true.
95. "An empty table is a row with n = 0" true.
96. "The bundle's own tables … digested under it. Any other table … stops it" true.
97. "`shape` … names, types and order" overstated (finding 8).
98. "Left to compare.R … have to be empty" true.
99. `log_facts()` comment true.
100. Its four stop messages true.

**compare.R (12)**

101. Header, "moves no persisted output. Stops on anything outside that" as 50.
102. Item 1 true.
103. Item 2 true as 10.
104. Item 3 true.
105. Item 4 false of "a path the new fresh changed" (finding 1).
106. Item 5 true.
107. "Writes … beside it" true.
108. "Every column of log_input but run_id …" true.
109. "The log names the bundle's pairs … KOTL has no chinook" true (specs read again: CH alone in the `default` ones, BT, CH, CO and ST in `default_tuned`).
110. "What the after builds exercised" / "not exercised" overstated (finding 1).
111. "known habitat … by contain_round as the bundles do" and "lake and wetland rearing have to be exercised somewhere" true.
112. The other halt messages, the planted-change comment and the last message true.

**predicates.R (4)**

113. "for every bundle, species and size model" overstated (finding 2).
114. "No build runs that function. Reads no database" true.
115. "a rule with a near_river pair is refused …" true.
116. Its messages true.

**wet_part.R (3)**

117. "loads one small published part … `area_source` included" true.
118. "Writes only the schema wet_pin_scratch …" true (and a temporary cache).
119. Its messages true.

### B. Checks that decide pass or fail: 38

**run.sh (9)**

1. bash 5: would stop.
2. Four arguments: would stop.
3. fresh's version: reads what R finds first, not the library alone; `compare.R` catches a wrong commit.
4. Clean tree: would stop, untracked files included.
5. No working schema: passes one made during the wait (finding 7).
6. Quiet gate: a failed probe counts as busy; five probes over four minutes.
7. A build's exit status: stopped on six real failures.
8. A tree that is not there: `cd … || exit 1`, would fail the build.
9. The last `failed.txt` test: would exit 1.

**digest.R (6)**

10. No table: would stop.
11. A table with no group column: would stop.
12. `log_recompute` / `log_downstream_load` hold rows: would stop.
13. No finished log row: would stop.
14. A stamp column gone from the log: would stop.
15. `shape`: passes a changed length or subtype (finding 8).

**compare.R (17)**

16. Last status is exit 0: stopped on a copy with a failure added.
17. Commit, version, dirty flag, config and group: stopped on a copy with one digit of the commit changed.
18. `log_input` equal and not empty: would stop; for the Freshwater Atlas tables it reads size, estimated rows and the recorded object, not content.
19. Same tables and groups in both arms: would stop.
20. Same log columns: would stop.
21. Row count, shape and digest equal: would stop, an NA included.
22. Log values equal: would stop.
23. `near_river` NULL: would stop.
24. Every named count at least 1: would stop, for the paths named (finding 1).
25. A near-river pair walked somewhere: would stop.
26. Lake rearing somewhere: would stop.
27. Wetland rearing somewhere: would stop.
28. The planted change touched one row: would stop.
29. The same tables after it: would stop.
30. Seen in its table alone: would stop.
31. Rolled back: would stop.
32. The two bundles differ in `streams`: would stop.

**predicates.R (2)**

33. Not empty and identical: stopped on a copy with one text changed.
34. At least 20 distinct texts: would stop.

**wet_part.R (4)**

35. wet is 0.4.7: would stop.
36. The scratch schema is there already: would stop.
37. One matching part: would stop.
38. `area_source` present, rows equal the manifest's, the live table's comment and size unchanged: would stop; size stands for content there.

### C. Other statements of the changed facts: 26

Searched the tracked files outside `planning/archive` and `data-raw/logs` for both fresh and both crate versions, any `fresh@` / `crate@` pin, and "the pin". `DESCRIPTION` holds the fact itself.

Current, and moved with the pin (4):

1. `NEWS.md:3`, the pins.
2. `NEWS.md:4`, the floor.
3. `RUNBOOK.md:3232`, both pins.
4. `R/lnk_preflight_fresh.R:186`, the floor.

Dated, versioned or past tense, so not stale (22):

5. `NEWS.md:141`, the release that pinned 0.62.0.
6. `NEWS.md:143`, that release's floor.
7. `RUNBOOK.md:3216`, what 0.62.0 exports.
8. `RUNBOOK.md:3251`, "It was v0.62.0 from …".
9. `RUNBOOK.md:2700`, "link pins fresh v0.39.0 from #311": present tense and long out of date, older than this branch; it names the change it dates from.
10. `R/lnk_preflight_fresh.R:183`, since 0.62.0.
11. `R/lnk_preflight_fresh.R:229`, since 0.62.0.
12. `research/recompute_cost.md:3`, "against link 0.127.0 (fresh pinned at v0.62.0)".
13. `research/recompute_cost.md:140`, a run's row.
14. `research/recompute_cost.md:141`, a run's row.
15. `research/habitat_baselines.md:3`, a build's stamp.
16. `research/minimal_network.md:3`, a build's stamp.
17. `research/access_columns.md:49`, "still tests … at 0.62.0".
18. `planning/backlog.md:279`, a dated pass.
19. `planning/backlog.md:297`, a dated pass.
20. `planning/backlog.md:319`, a dated pass.
21. `planning/backlog.md:334`, a dated pass.
22. `planning/backlog.md:353`, a dated pass.
23. `planning/backlog.md:370`, a dated pass.
24. `planning/active/findings.md:9`, the issue as filed.
25. `planning/active/task_plan.md:3`, the issue as filed.
26. `planning/active/progress.md:100`, the tag pinned.

Stale and presented as current because of this diff: 0. `CLAUDE.md` names neither version. Scripts that need the pin (`pretest.R`, `worker_prep.sh`, `cypher_prep.sh`, `update_hosts.sh`) read it from `DESCRIPTION`.

Private text: the added lines outside `planning/` searched for home paths, network addresses, session links, ssh commands, key shapes and host stamps; none found.

### D. Sizes

A: 119 (99 true, 3 a question, a due step or a guess, 17 false, overstated or incomplete, all under the eight findings or item 69). B: 38 (35 would stop on what they speak for, 3 with a gap: 5, 15, 24). C: 26 (0 made stale by this diff).

index, diff and changed files read from file
